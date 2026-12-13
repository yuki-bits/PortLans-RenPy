# 14 — Créditos e licenças

## Jogo de referência

- Os direitos do jogo pertencem ao autor original.
- O jogo e seus assets **não** são distribuídos neste repositório.
- A documentação não usa nome de jogo: ela descreve a engine, o runtime e o
  processo de port.

## Port

- **Yuki Bits** — runtime, launcher, controles, save, otimizações, tela de
  loading, stubs de fonte e empacotamento.

## Engine

**Ren'Py** — engine de jogos, majoritariamente sob licença MIT, com partes
derivadas de código LGPL. Consulte o `LICENSE.txt` da versão usada.

## Componentes e licenças

| Componente | Uso | Licença (confirme no oficial) |
|---|---|---|
| Ren'Py | executa o jogo | MIT + partes LGPL |
| Python | runtime da engine | PSF |
| SDL2 | vídeo/áudio/entrada/KMSDRM | zlib |
| FreeType | fontes | FTL |
| libpng | PNG | libpng/zlib-style |
| zlib | compressão | zlib |
| OpenAL Soft | áudio | LGPL |
| OpenSSL | cripto/save | OpenSSL/SSLeay |
| SQLite | banco local | domínio público |
| gptokeyb | controle → teclado/mouse | projeto PortMaster |
| squashfs-tools | imagem do runtime | GPL |
| PortMaster | detecção de CFW/ambiente | projeto PortMaster |

## Ferramentas

Python 3, git, `mksquashfs`/`unsquashfs`, `file`, `objdump`, `readelf`, `nm`.

## Observações

- Confirme a licença da versão exata antes de redistribuir.
- LGPL (OpenAL, partes do Ren'Py e outras) exige atenção com modificação e
  link estático.
- Mantenha avisos de copyright da engine e das bibliotecas.
- Não remova créditos do jogo, do port ou das ferramentas.
- Se redistribuir a documentação/modelos, inclua a licença MIT deste
  repositório.

## Licença deste repositório

Documentação e modelos: **MIT** (veja [LICENSE](../LICENSE)).
O jogo, assets e nomes continuam com seus autores.
