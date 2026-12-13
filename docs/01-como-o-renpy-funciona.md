# 01 — Como o Ren'Py funciona

Antes de portar, separe o que é **jogo** do que é **engine**. Quase todo
erro de port nasce dessa confusão.

## A pasta do jogo

Um jogo Ren'Py distribuído para PC/Linux tem esta cara:

```text
Jogo/
├── game/
│   ├── script.rpy      # código-fonte (nem sempre presente)
│   ├── script.rpyc     # bytecode compilado (sempre presente)
│   ├── *.rpa           # arquivo de assets
│   ├── fonts/
│   └── script_version.txt
├── lib/
│   ├── py3-linux-x86_64/
│   └── python3.12/
├── renpy/
└── renpy.sh
```

O que importa para o port:

| Item | Papel |
|---|---|
| `game/` | conteúdo do jogo. É isso que o runtime vai executar |
| `script_version.txt` | versão da engine que compilou o jogo |
| `.rpy` | fonte legível (pode não existir) |
| `.rpyc` | bytecode; **não edite**, recompile ou contorne |
| `.rpa` | arquivo de assets (imagens, áudio, fontes) |
| `renpy/common/` | telas e regras padrão da engine |
| `lib/pythonX.Y/` | biblioteca padrão do Python daquela engine |

## O que o runtime faz

O runtime é a engine pronta para executar:

```text
Runtime/
├── startRENPY              # binário (ou script) de entrada
├── startRENPY.py
├── renpy/                  # código da engine
├── lib/
│   ├── py3-linux-aarch64/  # librenpython.so, python, renpy
│   └── python3.12/         # stdlib compilada
└── game/                   # jogo de exemplo (pode remover)
```

A chamada é simples:

```bash
RUNTIME/startRENPY /caminho/do/port/jogo/game
```

O primeiro argumento é a pasta que **contém** `script.rpyc`. Errar esse
caminho é uma das causas de “abriu e fechou”.

## Versão da engine

Leia sempre:

```bash
cat game/script_version.txt
# exemplo: (8, 5, 3)
```

Isso significa Ren'Py 8.5.3. O runtime **precisa** combinar com essa
versão:

- a engine valida a versão do bytecode `.rpyc`;
- o Python do runtime precisa ser o mesmo da engine;
- `.rpyc` de 8.5 não roda em runtime 8.3 (e vice-versa).

## `.rpyc` sem `.rpy`

Jogos comerciais normalmente vêm só com `.rpyc`. Consequências:

- não dá para “corrigir o script” no arquivo original;
- dá para adicionar um `.rpy` novo na pasta `game/` — a engine compila e
  executa junto;
- dá para sobrescrever `config`, telas e funções com `init` apropriado;
- dá para substituir fontes e assets por arquivos soltos.

É assim que entram as otimizações, a tela de loading e os stubs de fonte
deste repositório.

## `.rpa`: mexer ou não

O `.rpa` guarda assets. Extrair pode ajudar a trocar uma fonte quebrada,
mas também aumenta o pacote e o risco. Prefira:

1. manter o `.rpa` fechado;
2. colocar o arquivo substituto **fora** do `.rpa`, em `game/` (a engine
   procura primeiro no disco);
3. só extrair/repackar se não houver outra saída.

## Android não é Linux

O APK do jogo não é um executável Linux. Ele contém assets + bytecode +
uma engine Android. O port não “roda o APK”: ele extrai o conteúdo do
jogo e usa uma engine Linux ARM64 equivalente.

Por isso:

- Java/Android APIs não existem no handheld;
- plugins Android precisam de stub;
- caminhos absolutos do Android não valem;
- a engine precisa ser a mesma família/versão do jogo.
