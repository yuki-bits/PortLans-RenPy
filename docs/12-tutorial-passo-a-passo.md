# 12 — Tutorial passo a passo

Do jogo ao pacote final. Este é o caminho completo, na ordem em que
funciona. Cada etapa tem um resultado esperado e o que fazer se falhar.

Tempo médio: uma tarde para o primeiro port, menos nos seguintes.

---

## Etapa 1 — Reconhecer o material

Você precisa da pasta do jogo (a que tem `game/`), não do instalador.

```bash
ls
# game/  lib/  renpy/  renpy.sh

cat game/script_version.txt
# (8, 5, 3)
```

O número é a versão da engine. Anote.

**Se não houver `script_version.txt`:** procure `game/cache/` ou rode o jogo
no PC e veja a versão no log. Sem saber a versão, pare aqui.

---

## Etapa 2 — Escolher o runtime

| Engine do jogo | Runtime |
|---|---|
| 8.3.x | oficial do PortMaster (`renpy_8.3.4.squashfs`) |
| 8.5.x | SDK ARM da mesma versão, montado em `.squashfs` |

Confira o que você tem:

```bash
ls /opt/system/Tools/PortMaster/libs/ | grep renpy
```

Se não existir runtime para a versão do jogo, monte um (doc 02). Confirme a
arquitetura:

```bash
file startRENPY lib/py3-linux-aarch64/librenpython.so
# ARM aarch64
```

**Se falhar:** runtime x86 não roda em handheld. Baixe/compile o ARM.

---

## Etapa 3 — Montar a pasta do port

```bash
cd /roms/ports
mkdir -p jogo
cp -a /caminho/do/jogo/game jogo/game
mkdir -p jogo/libs jogo/conf
```

Coloque o runtime em `jogo/libs/` (ou deixe no PortMaster):

```bash
cp renpy_8.5.3.aarch64.squashfs jogo/libs/
```

Resultado:

```text
jogo/
├── game/
├── libs/
└── conf/
```

**Não copie** `lib/`, `renpy/` e `renpy.sh` do jogo para o port. O runtime
é o seu, não o do PC.

---

## Etapa 4 — Criar o launcher

Copie o modelo:

```bash
cp _modelos/launcher.sh "Jogo.sh"
chmod +x "Jogo.sh"
```

Ajuste no arquivo:

```bash
GAMEDIR=/$directory/ports/jogo
```

Confira a sintaxe:

```bash
bash -n "Jogo.sh"
```

**Se falhar:** erro de aspas ou variável. O `bash -n` aponta a linha.

---

## Etapa 5 — Metadados

`port.json`:

```json
{
  "version": 3,
  "name": "jogo.zip",
  "items": ["Jogo.sh", "jogo"],
  "items_opt": [],
  "attr": {
    "title": "Jogo",
    "porter": ["Yuki Bits"],
    "desc": "Port Ren'Py para handheld Linux ARM64.",
    "runtime": ["renpy_8.3.4.squashfs"],
    "arch": ["aarch64"]
  }
}
```

`gameinfo.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<gameList>
  <game>
    <path>./Jogo.sh</path>
    <name>Jogo</name>
    <desc>Port Ren'Py para handheld Linux ARM64.</desc>
  </game>
</gameList>
```

Valide:

```bash
python3 -m json.tool jogo/port.json >/dev/null && echo json ok
python3 -c "import xml.etree.ElementTree as E; E.parse('jogo/gameinfo.xml')" \
  && echo xml ok
```

**Se falhar:** vírgula sobrando no JSON ou tag sem fechar no XML.

---

## Etapa 6 — Controles

Copie o mapa:

```bash
cp _modelos/game.ini jogo/game.ini
```

O launcher sobe:

```bash
$GPTOKEYB2 "startRENPY" -c "./game.ini" &
```

Teste no aparelho: d-pad navega, `a` confirma, `b` volta. Se o cursor não
aparece, o analógico precisa de `left_analog = mouse_movement`.

**Se falhar:** veja o doc 06 (evdev, deadzone, nome do processo).

---

## Etapa 7 — Primeira execução e log

Rode pelo menu de Ports. O launcher grava tudo em `jogo/log.txt`.

```bash
tail -n 80 jogo/log.txt
```

Procure:

```text
Using runtime: ...
=== TRY: default-env ===
```

Se a tela abriu, ótimo. Se fechou, o log diz o motivo. Vá para a etapa 8.

**Se o arquivo nem existir:** o launcher não rodou (permissão ou caminho).

---

## Etapa 8 — Resolver vídeo

O launcher tenta, nesta ordem:

1. `default-env`
2. `kmsdrm + opengles2`
3. `kmsdrm + software`
4. `wayland + opengles2`
5. `x11`

Erro comum:

```text
No available video device
```

Checklist:

```bash
ls -l /dev/dri
file jogo/renpy/lib/py3-linux-aarch64/librenpython.so
```

Se o runtime é ARM e `/dev/dri` existe, o problema é o SDL/runtime — não é
o jogo. Veja o doc 05.

**Se só `software` abre:** o port funciona, mas lento. Use como diagnóstico,
não como entrega.

---

## Etapa 9 — Save

Teste:

1. abra o jogo;
2. salve;
3. feche;
4. abra de novo;
5. carregue o save.

Confira:

```bash
ls -la jogo/conf/jogo/saves
```

Se estiver vazio, o bind não aconteceu. Revise:

```bash
bind_directories ~/.renpy "$GAMEDIR/conf"
```

**Se o save sumir após reboot:** `conf/` não está no armazenamento
persistente.

---

## Etapa 10 — Otimizações, loading e fontes

Adicione `game/99_port_optimize.rpy` (doc 07) se o aparelho tem 1 GB de RAM.

Adicione a tela de loading (doc 08) com `label before_main_menu`.

Se o jogo reclamar de fonte:

```text
File "game/screens/ui_text.rpy", line 68, in ui_fit_text
```

implemente o stub de fonte com o nome exato citado no log (doc 08).

**Se o jogo travar no load:** reduza o cache ou remova `predictions`.
**Se o texto ficar enorme:** reduza os multiplicadores de fonte.

---

## Etapa 11 — Testes finais

Antes de empacotar, rode o [checklist](10-checklist-e-entrega.md):

- abre, navega, avança, volta;
- salva e carrega;
- troca de idioma (se houver);
- áudio;
- nenhum traceback no log;
- funciona após apagar `conf/` e `log.txt`.

Teste em pelo menos dois CFW se puder.

---

## Etapa 12 — Empacotar e entregar

Limpe o que não deve ir:

```bash
rm -rf jogo/conf jogo/log.txt
```

O pacote final é **o `.sh` + a pasta**, sem zip interno:

```text
Jogo.sh
jogo/
├── game/
├── libs/
├── game.ini
├── port.json
└── gameinfo.xml
```

Gere os hashes:

```bash
sha256sum Jogo.sh
find jogo -type f -print0 | sort -z | xargs -0 sha256sum \
  > SHA256SUMS.txt
```

Instale em uma pasta limpa e abra pelo menu. Se funcionar, está pronto.

**Lembrete:** uso pessoal. Não redistribua o jogo nem assets; não envie ao
PortMaster sem autorização do autor.
