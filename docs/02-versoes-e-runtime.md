# 02 — Versões e runtime

Aqui se decide se o port vai abrir ou morrer na primeira tela.

## Regra única

> Runtime e jogo precisam ser da **mesma versão de engine**.

A versão está em `game/script_version.txt`:

```text
(8, 5, 3)   -> Ren'Py 8.5.3
(8, 3, 4)   -> Ren'Py 8.3.4
```

## Engine x Python

O runtime embute a engine **e** o Python. O bytecode `.rpyc` é compilado
para os dois. Referência aproximada:

| Engine | Python | Observação |
|---|---|---|
| 7.x | 2.7 | legado; runtime separado |
| 8.0 – 8.3 | 3.9 | confira `lib/python*` no runtime |
| 8.4 – 8.5 | 3.12 | SDK ARM 8.5.3 usa 3.12 |

Confira sempre no runtime:

```bash
ls -d RUNTIME/lib/python*
# lib/python3.9  lib/python3.12
```

E no jogo:

```bash
cat game/script_version.txt
```

Se o runtime oficial trouxer mais de uma pasta `python`, não conclua nada
só por isso: quem valida é a engine. O `.rpyc` de 8.5 não carrega em
engine 8.3 mesmo com Python 3.12 presente.

## As três opções de runtime

### 1. Runtime oficial do PortMaster

```text
/opt/system/Tools/PortMaster/libs/renpy_8.3.4.squashfs
```

Vantagens: pronto, testado, montado pelo `control.txt`.
Limite: só serve para jogos da mesma engine (8.3.x).

```bash
RUNTIME="$controlfolder/libs/renpy_8.3.4.squashfs"
```

### 2. Runtime empacotado com o port

Coloque o `.squashfs` em `jogo/libs/` e monte você mesmo. Serve quando o
jogo usa uma engine que o PortMaster não tem (ex.: 8.5.x).

```text
jogo/
├── libs/
│   └── renpy_8.5.3.aarch64.squashfs
└── ...
```

### 3. Build a partir do SDK

Para engine nova, o caminho é montar o runtime a partir do SDK:

1. baixe o SDK da versão exata do jogo;
2. use a variante ARM (`sdkarm`) quando existir — ela já traz
   `lib/py3-linux-aarch64/`;
3. confirme a arquitetura:

```bash
file startRENPY lib/py3-linux-aarch64/librenpython.so
# ambos devem ser ARM aarch64
```

4. remova o que não é necessário (`doc/`, `tutorial/`, `the_question/`,
   `gui/`, `launcher/`, `update/`) para reduzir o pacote;
5. mantenha `renpy/`, `lib/`, `startRENPY`, `startRENPY.py`;
6. gere o squashfs:

```bash
mksquashfs squashfs-root renpy_8.5.3.aarch64.squashfs \
  -comp gzip -noappend
```

7. confira a glibc máxima exigida:

```bash
aarch64-linux-gnu-objdump -T lib/py3-linux-aarch64/librenpython.so \
  | grep -o 'GLIBC_[0-9.]*' | sort -V | tail -1
```

Se a glibc for maior que a do CFW, o binário não abre. Aí é rebuild com
toolchain mais antigo — não é ajuste de launcher.

## O que NÃO fazer

**Não misture runtime de versões diferentes.** Exemplo real:

- engine 8.5.3 + libs/launcher do runtime 8.3.4;
- resultado: `ModuleNotFoundError: No module named 'renpy.pygame.error'`.

É incompatibilidade de ABI, não falta de arquivo. Copiar o módulo que
falta só empurra o erro para o próximo import. Use um runtime inteiro da
mesma versão.

## Como conferir a versão do runtime

```bash
unsquashfs -l renpy_8.5.3.aarch64.squashfs | grep -E 'lib/python|startRENPY$'
```

Se não bater com o `script_version.txt`, troque o runtime — não tente
“ajustar” o jogo.
