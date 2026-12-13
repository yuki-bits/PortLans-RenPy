# 04 — Launcher

O `.sh` é a única coisa que o PortMaster executa. Ele precisa funcionar
em CFW diferentes, com ou sem `ESUDO`, com ou sem runtime na pasta do
port.

Modelo pronto: [`_modelos/launcher.sh`](../_modelos/launcher.sh).

## Blocos, em ordem

### 1. Achar o PortMaster

```bash
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source "$controlfolder/control.txt"
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && \
  source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls
```

`control.txt` define `ESUDO`, `directory`, `GPTOKEYB2`,
`pm_platform_helper`, `pm_finish`, `bind_directories` e as variáveis de
vídeo. Sem ele, o script quebra em CFW que usa `/opt/tools`.

### 2. Pasta do port e log

```bash
GAMEDIR=/$directory/ports/jogo
cd "$GAMEDIR"

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
```

Tudo o que o jogo escrever em stdout/stderr cai no `log.txt`. Sem isso,
“tela preta” fica sem prova.

### 3. Escolher o runtime

```bash
runtime_candidates=(
  "renpy_8.5.3.aarch64.squashfs"
  "renpy_8.3.4.aarch64.squashfs"
)

RUNTIME_SRC=""
for f in "${runtime_candidates[@]}"; do
  if [ -f "$GAMEDIR/libs/$f" ]; then RUNTIME_SRC="$GAMEDIR/libs/$f"; break; fi
  if [ -f "$controlfolder/libs/$f" ]; then RUNTIME_SRC="$controlfolder/libs/$f"; break; fi
done

if [ -z "$RUNTIME_SRC" ]; then
  $ESUDO "$controlfolder/harbourmaster" --quiet --no-check \
    runtime_check "renpy_8.3.4.squashfs"
  RUNTIME_SRC="$controlfolder/libs/renpy_8.3.4.squashfs"
fi
```

Ordem: runtime do port primeiro, PortMaster depois. O `harbourmaster` só
é necessário quando o runtime não está em lugar nenhum.

### 4. Montar

```bash
renpydir="$GAMEDIR/renpy"
$ESUDO mkdir -p "$renpydir"
$ESUDO umount "$renpydir" 2>/dev/null
$ESUDO mount "$RUNTIME_SRC" "$renpydir"
```

`umount` antes evita “mount point busy” de um run anterior. Guarde o
caminho em `renpydir` para desmontar no fim.

### 5. Save

```bash
mkdir -p "$GAMEDIR/conf"
bind_directories ~/.renpy "$GAMEDIR/conf"
```

`bind_directories` (do PortMaster) faz bind-mount. Se o CFW não tiver a
função, use `$ESUDO mount --bind`.

### 6. Ambiente

```bash
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
export PYTHONHOME="$renpydir"

PYLIB=$(ls -1d "$renpydir/lib/python"* 2>/dev/null | head -n1)
export PYTHONPATH="$PYLIB:${PYLIB}/site-packages"
```

`PYTHONHOME` aponta para a raiz montada. `PYTHONPATH` usa a primeira
pasta `pythonX.Y` encontrada — funciona em runtime 8.3 e 8.5 sem editar
o script.

### 7. Ajustes de memória e vídeo

```bash
export RENPY_RENDERER="${RENPY_RENDERER:-gles2}"
export RENPY_LESS_MEMORY="1"
export RENPY_LESS_UPDATES="1"
export RENPY_GL_VSYNC="0"
export RENPY_SOUND_BUFSIZE="4096"
export SDL_AUDIODRIVER="${SDL_AUDIODRIVER:-alsa}"
```

Veja o efeito de cada um em `07-otimizacoes-baixo-ram.md`. Se algum
quebrar o jogo, remova — não deixe “por garantia”.

### 8. GL do CFW

```bash
if [ -f "${controlfolder}/libgl_${CFW_NAME}.txt" ]; then
  source "${controlfolder}/libgl_${CFW_NAME}.txt"
else
  source "${controlfolder}/libgl_default.txt"
fi
```

Isso configura `LD_LIBRARY_PATH`/`LD_PRELOAD` do CFW (gl4es etc.).

### 9. Controles

```bash
$GPTOKEYB2 "startRENPY" -c "./game.ini" &
```

O nome precisa bater com o processo que o `gptokeyb` deve observar. Em
runtime novo, confira o binário real (`startRENPY` ou `renpy`).

### 10. Executar com fallback de vídeo

```bash
run_renpy_try() {
  local label="$1"; shift
  echo "=== TRY: $label ===" | tee -a "$GAMEDIR/log.txt"
  pm_platform_helper "$renpydir/lib/py3-linux-aarch64/startRENPY"
  "$renpydir/startRENPY" "$GAMEDIR/game"
}
```

Cada tentativa:

```bash
unset SDL_VIDEODRIVER SDL_RENDER_DRIVER
run_renpy_try "default-env" && rc=0

SDL_VIDEODRIVER=kmsdrm SDL_RENDER_DRIVER=opengles2 \
  run_renpy_try "kmsdrm+opengles2" && rc=0

SDL_VIDEODRIVER=kmsdrm SDL_RENDER_DRIVER=software \
  run_renpy_try "kmsdrm+software" && rc=0

SDL_VIDEODRIVER=wayland SDL_RENDER_DRIVER=opengles2 \
  run_renpy_try "wayland+opengles2" && rc=0

SDL_VIDEODRIVER=x11 \
  run_renpy_try "x11" && rc=0
```

Se a primeira tentativa abrir, pare. Se cair, tente a próxima. O log
mostra qual funcionou.

### 11. Limpeza

```bash
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
  $ESUDO umount "$renpydir" 2>/dev/null
fi

pm_finish
exit $rc
```

Sem `umount`, o próximo run pode falhar ao montar. Sem `pm_finish`, o
frontend pode ficar travado.

## Cuidado com `LD_PRELOAD`

Alguns CFW exportam `LD_PRELOAD` com bibliotecas do sistema. Se você usar
`$(...)` ou chamar binário do sistema, o preload entra junto e pode
quebrar tudo.

Regra prática:

```bash
unset LD_PRELOAD
```

antes de qualquer comando de sistema; exporte de novo só quando o
`libgl_*.txt` do CFW mandar.
