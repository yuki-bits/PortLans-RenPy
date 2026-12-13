# 03 — Estrutura do port

O port do PortMaster é simples: **um `.sh` + uma pasta**. Nada de zip
dentro da pasta, nada de caminho absoluto do PC.

## Estrutura final

```text
ports/
├── Jogo.sh
└── jogo/
    ├── game/                     # conteúdo do jogo
    │   ├── script.rpyc
    │   ├── *.rpa
    │   └── ...
    ├── libs/
    │   └── renpy_8.5.3.aarch64.squashfs
    ├── conf/                     # save/config (criado no 1º run)
    ├── game.ini                  # mapa de controles (gptokeyb)
    ├── port.json                 # metadados do PortMaster
    ├── gameinfo.xml              # metadados do EmulationStation
    └── log.txt                   # criado no run
```

Regras:

- o `.sh` fica **fora** da pasta do jogo;
- o nome do `.sh` é o nome exibido no menu de Ports;
- `port.json` lista o `.sh` e a pasta em `items` — os nomes precisam
  bater exatamente;
- `conf/` é gravável; `libs/` pode ser somente leitura;
- o runtime nunca deve ser desmontado no meio da execução.

## O launcher (`.sh`)

Responsabilidades:

1. achar o PortMaster (`control.txt`) e carregar `get_controls`;
2. definir `GAMEDIR`;
3. escolher e montar o runtime;
4. preparar `HOME`/save;
5. exportar ambiente (Python, SDL, GL);
6. subir o `gptokeyb` com `game.ini`;
7. executar a engine com fallback de vídeo;
8. desmontar e finalizar (`pm_finish`).

O modelo completo está em [`_modelos/launcher.sh`](../_modelos/launcher.sh)
e a explicação linha a linha em `04-launcher.md`.

## `port.json`

```json
{
  "version": 3,
  "name": "jogo.zip",
  "items": [
    "Jogo.sh",
    "jogo"
  ],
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

- `items` = o que vai no pacote;
- `runtime` = nome do runtime esperado pelo PortMaster;
- `arch` = `aarch64`;
- não invente campo que o PortMaster não lê.

## `gameinfo.xml`

Usado por frontends (EmulationStation e derivados):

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

O `<path>` é relativo à pasta de ports e aponta para o `.sh`.

## `game.ini`

Mapa do `gptokeyb`: transforma botões e analógicos em teclas/mouse. Fica
na pasta do port e é passado no launcher:

```bash
$GPTOKEYB2 "startRENPY" -c "./game.ini" &
```

Modelo em [`_modelos/game.ini`](../_modelos/game.ini).

## `conf/` e save

Ren'Py grava em `~/.renpy`. No handheld isso precisa ser redirecionado
para uma pasta gravável do port:

```bash
mkdir -p "$GAMEDIR/conf"
bind_directories ~/.renpy "$GAMEDIR/conf"
```

Assim o progresso sobrevive a atualização do runtime e à montagem
somente leitura do squashfs.

## Permissões

```bash
chmod +x Jogo.sh
```

O runtime montado já vem com `startRENPY` executável. Se você montar um
squashfs próprio, confira com `unsquashfs -ll`.

## O que não colocar na pasta

- `.zip` do port (o PortMaster já entrega pasta);
- jogo duplicado em dois lugares;
- `log.txt` antigo com caminho do seu PC;
- save pessoal;
- runtime de outra arquitetura (`x86_64`).
