# Créditos e licenças

## Jogo de referência

- Os direitos do jogo pertencem ao autor original.
- Os assets e o jogo **não** são distribuídos neste repositório. Todos os
  direitos continuam com o autor original.
- Nenhum nome de jogo é usado na documentação: o material é sobre a engine,
  o runtime e o launcher.

## Port

- **Yuki Bits** — port e adaptação para Linux ARM64, incluindo runtime,
  launcher, controles, save, otimizações, tela de loading e empacotamento.

## Engine e componentes

| Componente | Uso no port | Licença (confirme no projeto oficial) |
|---|---|---|
| Ren'Py | engine que executa o jogo | majoritariamente MIT; partes LGPL |
| Python | runtime da engine | PSF License |
| SDL2 | vídeo, áudio, entrada, KMSDRM | zlib |
| FreeType | rasterização de fontes | FTL (FreeType License) |
| libpng | leitura de PNG | libpng/zlib-style |
| zlib | compressão | zlib |
| OpenAL Soft | áudio | LGPL |
| OpenSSL | cripto (quando aplicável) | OpenSSL/SSLeay |
| SQLite | preferências/banco local | domínio público |
| gptokeyb | tradução de controle para teclado/mouse | confirme no projeto PortMaster |
| squashfs-tools | montagem do runtime | GPL |
| PortMaster (`control.txt`) | detecção de CFW/ambiente | scripts do projeto PortMaster |

## Ferramentas de desenvolvimento

- Python 3 (extração, validação e empacotamento).
- `mksquashfs`/`unsquashfs` (imagem do runtime).
- `aarch64-linux-gnu-objdump`, `file`, `nm`, `readelf` (diagnóstico).
- Git.

## Observações de licença

- As licenças acima são as mais comuns para cada projeto. **Confirme no
  repositório oficial** da versão usada antes de redistribuir.
- Ren'Py é majoritariamente MIT, mas partes derivadas de código LGPL exigem
  atenção na distribuição de jogos/engine.
- Bibliotecas LGPL (OpenAL, GnuTLS e outras) exigem cuidado se você
  modificar o código ou fizer link estático.
- Não remova créditos do jogo, do port ou das ferramentas.
- Se distribuir a documentação ou os modelos, inclua este arquivo e a licença
  MIT do repositório.

## Licença deste repositório

A documentação e os modelos estão sob **MIT** (veja [LICENSE](LICENSE)).
O jogo, seus assets e nomes pertencem aos seus autores e **não** estão
cobertos por essa licença.
