#!/bin/bash
# Modelo de launcher para port Ren'Py (PortMaster).
# Copie para a pasta de ports como "Jogo.sh" e ajuste GAMEDIR/items.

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
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR=/$directory/ports/jogo
cd "$GAMEDIR"

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

# Ajuste a lista para os runtimes que o seu port aceita.
# O primeiro que existir é usado.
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
  $ESUDO "$controlfolder/harbourmaster" --quiet --no-check runtime_check "renpy_8.3.4.squashfs"
  RUNTIME_SRC="$controlfolder/libs/renpy_8.3.4.squashfs"
fi

echo "Using runtime: $RUNTIME_SRC" | tee -a "$GAMEDIR/log.txt"

renpydir="$GAMEDIR/renpy"
$ESUDO mkdir -p "$renpydir"
$ESUDO umount "$renpydir" 2>/dev/null
$ESUDO mount "$RUNTIME_SRC" "$renpydir"

mkdir -p "$GAMEDIR/conf"
bind_directories ~/.renpy "$GAMEDIR/conf"

export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
export PYTHONHOME="$renpydir"
PYLIB=$(ls -1d "$renpydir/lib/python"* 2>/dev/null | head -n1)
export PYTHONPATH="$PYLIB:${PYLIB}/site-packages"

# Ajustes para handheld com pouca RAM. Remova o que quebrar o jogo.
export RENPY_RENDERER="${RENPY_RENDERER:-gles2}"
export RENPY_LESS_MEMORY="1"
export RENPY_LESS_UPDATES="1"
export RENPY_GL_VSYNC="0"
export RENPY_SOUND_BUFSIZE="4096"
export SDL_AUDIODRIVER="${SDL_AUDIODRIVER:-alsa}"

if [ -f "${controlfolder}/libgl_${CFW_NAME}.txt" ]; then
  source "${controlfolder}/libgl_${CFW_NAME}.txt"
else
  source "${controlfolder}/libgl_default.txt"
fi

$GPTOKEYB2 "startRENPY" -c "./game.ini" &

run_renpy_try() {
  local label="$1"
  echo "=== TRY: $label ===" | tee -a "$GAMEDIR/log.txt"
  if [ -x "$renpydir/lib/py3-linux-aarch64/startRENPY" ]; then
    pm_platform_helper "$renpydir/lib/py3-linux-aarch64/startRENPY"
  elif [ -x "$renpydir/startRENPY" ]; then
    pm_platform_helper "$renpydir/startRENPY"
  fi
  "$renpydir/startRENPY" "$GAMEDIR/game"
}

try_launch() {
  unset SDL_VIDEODRIVER SDL_RENDER_DRIVER
  run_renpy_try "default-env" && return 0

  export SDL_VIDEODRIVER="kmsdrm"
  export SDL_RENDER_DRIVER="opengles2"
  run_renpy_try "kmsdrm+opengles2" && return 0

  export SDL_VIDEODRIVER="kmsdrm"
  export SDL_RENDER_DRIVER="software"
  run_renpy_try "kmsdrm+software" && return 0

  export SDL_VIDEODRIVER="wayland"
  export SDL_RENDER_DRIVER="opengles2"
  run_renpy_try "wayland+opengles2" && return 0

  export SDL_VIDEODRIVER="x11"
  unset SDL_RENDER_DRIVER
  run_renpy_try "x11" && return 0

  return 1
}

try_launch
rc=$?

if [[ "$PM_CAN_MOUNT" != "N" ]]; then
  $ESUDO umount "$renpydir" 2>/dev/null
fi

pm_finish
exit $rc
