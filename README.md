# PortLans Ren'Py — base de conhecimento de ports

> **Status:** documentação real, escrita a partir de um port em andamento
> para **R36S/ArkOS/dArkOS** e **Anbernic RG35XX/Knulli**. Ainda **não** é
> um motor automatizado de ports.

Base de conhecimento aberta sobre como fazer um jogo **Ren'Py** rodar em
portáteis Linux ARM64, sem Android e sem X11: versão da engine, escolha e
montagem do runtime, launcher, SDL2 + KMSDRM, controles, save, otimizações
para 1 GB de RAM, tela de loading, stubs de fonte e diagnóstico de tela
preta/crash.

> **English (short):** Practical knowledge base for porting Ren'Py games to
> ARM64 Linux handhelds (R36S/ArkOS, Anbernic/Knulli), written from a real
> port. Personal use only; no game files are distributed.

---

## Antes de tudo: leia isto

- **Uso pessoal.** O conhecimento serve para portar a **sua cópia** do jogo
  para o **seu** aparelho.
- **Não distribua** o jogo nem ports prontos sem autorização do autor.
- Este repositório **não inclui jogos, assets, `.rpa`, `.rpyc` nem runtimes
  proprietários**. Só documentação e modelos.
- Os direitos do jogo pertencem ao autor original. O port de referência foi
  feito por **Yuki Bits**.
- Cada jogo Ren'Py é diferente: versão da engine, plugins, fontes e assets
  mudam o resultado. Não existe garantia universal.
- **Runtime e jogo precisam combinar.** Versão errada de engine é a causa
  mais comum de erro que parece “jogo quebrado”.

---

## Comece por aqui

| # | Documento | Conteúdo |
|---|---|---|
| 00 | [Leia primeiro](docs/00-LEIA-PRIMEIRO.md) | visão geral, camadas e regra de ouro |
| 01 | [Como o Ren'Py funciona](docs/01-como-o-renpy-funciona.md) | pastas, `.rpy`/`.rpyc`, `.rpa`, `script_version.txt` |
| 02 | [Versões e runtime](docs/02-versoes-e-runtime.md) | Ren'Py ↔ Python, runtime oficial, SDK e squashfs |
| 03 | [Estrutura do port](docs/03-estrutura-do-port.md) | `.sh`, pasta do port, `libs/`, `conf/`, metadados |
| 04 | [Launcher](docs/04-launcher.md) | montagem do runtime, ambiente, fallback de vídeo |
| 05 | [Vídeo e renderização](docs/05-video-e-renderizacao.md) | SDL2, KMSDRM, GLES2, tela preta |
| 06 | [Controles e save](docs/06-controles-e-save.md) | gptokeyb, `game.ini`, `~/.renpy` |
| 07 | [Otimizações para 1 GB](docs/07-otimizacoes-baixo-ram.md) | cache, FPS, texto e memória |
| 08 | [Tela de loading e fontes](docs/08-tela-de-loading-e-fontes.md) | splash/loading e stubs de fonte |
| 09 | [Diagnóstico e erros](docs/09-diagnostico-e-erros.md) | sintoma, causa e correção |
| 10 | [Checklist e entrega](docs/10-checklist-e-entrega.md) | pacote, hash e testes |
| 11 | [Estudo de caso 8.5.3](docs/11-estudo-de-caso-8.5.3.md) | caso real de runtime novo, sem nome de jogo |
| 12 | [Tutorial passo a passo](docs/12-tutorial-passo-a-passo.md) | do jogo ao pacote final, em 12 etapas |
| 13 | [Perguntas frequentes](docs/13-perguntas-frequentes.md) | respostas rápidas para dúvidas comuns |
| 14 | [Créditos e licenças](docs/14-creditos-e-licencas.md) | engine, componentes e licenças |

Atalhos:

- **Primeira vez?** Leia o [tutorial completo](docs/12-tutorial-passo-a-passo.md).
- **Tela preta?** Vá direto para [diagnóstico](docs/09-diagnostico-e-erros.md).
- **Vai empacotar?** Use o [checklist](docs/10-checklist-e-entrega.md).
- **Runtime novo?** Veja [versões e runtime](docs/02-versoes-e-runtime.md) e o
  [estudo de caso 8.5.3](docs/11-estudo-de-caso-8.5.3.md).

---

## O que funcionou no port de referência

- Ler `game/script_version.txt` e escolher o runtime pela versão da engine.
- Montar um runtime `.squashfs` a partir do SDK ARM quando o PortMaster não
  tem a versão necessária.
- Launcher com lista de runtimes, `PYTHONHOME`/`PYTHONPATH` e fallback de
  vídeo (`default` → `kmsdrm+opengles2` → `kmsdrm+software` → `wayland` →
  `x11`).
- Save em `conf/` via `bind_directories`, sobrevivendo à atualização do
  runtime.
- Controles por `gptokeyb` + `game.ini` (d-pad, botões, analógico como mouse).
- Otimizações para 1 GB de RAM em um `.rpy` extra (`99_port_optimize.rpy`).
- Tela de loading “YUKI BITS” com barra, antes do menu principal.
- Stubs de fonte para pacote enxugado, sem quebrar telas que montam o
  caminho da fonte em tempo de execução.
- Log completo em `log.txt`, com tentativa de vídeo marcada.

## O que ainda não funciona

O caso de referência usa engine **8.5.3**. O runtime oficial do PortMaster é
**8.3.4** e não carrega o bytecode 8.5. O runtime 8.5.3 montado a partir do
SDK carrega o jogo, mas falha no vídeo do handheld:

```text
No available video device
```

Ou seja: a parte de versão foi resolvida; falta um runtime 8.5.x ARM64 com
SDL2/KMSDRM/GLES que funcione no aparelho. O híbrido (engine 8.5.3 + libs
8.3.4) foi descartado por incompatibilidade de ABI. Detalhes no
[estudo de caso](docs/11-estudo-de-caso-8.5.3.md).

## Status por engine

| Engine do jogo | Runtime | Situação documentada |
|---|---|---|
| 8.3.x | oficial do PortMaster | caminho completo: monta, abre e usa save |
| 8.5.x | SDK ARM montado em `.squashfs` | carrega o bytecode; vídeo pendente no handheld |
| 8.5.x | híbrido 8.3.4 + engine 8.5.3 | **não usar**: ABI quebrada |

Teste no aparelho, com log, antes de afirmar compatibilidade. A matriz
completa está em [COMPATIBILIDADE.md](COMPATIBILIDADE.md).

---

## As quatro camadas

1. **Jogo** (`game/`): `.rpyc`, `.rpa`, fontes e assets. Mexa o mínimo.
2. **Runtime** (`renpy/`): engine + Python + libs. Precisa ser da mesma
   versão do jogo.
3. **Launcher** (`Jogo.sh`): monta runtime, define ambiente, sobe controles e
   escolhe vídeo.
4. **Sistema** (CFW/PortMaster): `control.txt`, drivers, `gptokeyb`.

Quando algo falha, descubra **em qual camada** está antes de mexer.

---

## Regras de ouro

1. Leia `game/script_version.txt` **antes** de escolher o runtime.
2. O runtime precisa usar a **mesma versão de engine/Python** do jogo.
3. Não misture arquivos de runtime de versões diferentes (ABI quebra).
4. Use build com **glibc compatível** com o CFW.
5. Não assuma X11: handheld normalmente usa KMSDRM + GLES.
6. Limpe `LD_PRELOAD` antes de qualquer `$(...)` no launcher.
7. Salve em pasta gravável (`conf/`), nunca no runtime montado.
8. Teste no aparelho. Log vale mais que suposição.
9. Não coloque jogo, assets ou save no repositório/pacote.
10. Não distribua o jogo: o port é de uso pessoal.

---

## Erros que mais custam tempo

| Sintoma | Causa comum | Onde está a correção |
|---|---|---|
| fecha na hora, sem tela | runtime não achado/montado | [04](docs/04-launcher.md) |
| `No available video device` | SDL sem driver, `/dev/dri` ou runtime errado | [05](docs/05-video-e-renderizacao.md) |
| `ModuleNotFoundError: renpy.pygame.error` | runtime misturado (ABI) | [02](docs/02-versoes-e-runtime.md) |
| `.rpyc` não carrega | engine diferente da que compilou | [02](docs/02-versoes-e-runtime.md) |
| fonte ausente / erro em `ui_fit_text` | pacote de fontes incompleto | [08](docs/08-tela-de-loading-e-fontes.md) |
| controles mortos | `gptokeyb`/`game.ini` | [06](docs/06-controles-e-save.md) |
| save não persiste | `conf/` sem bind | [06](docs/06-controles-e-save.md) |
| trava no primeiro load | cache/predictions agressivos | [07](docs/07-otimizacoes-baixo-ram.md) |

A lista completa, com correção e confirmação, está em
[09](docs/09-diagnostico-e-erros.md). Dúvidas rápidas em
[13](docs/13-perguntas-frequentes.md).

---

## Estrutura do repositório

```text
PortLans-RenPy/
├── README.md                 # este arquivo
├── COMPATIBILIDADE.md        # resumo por aparelho/CFW
├── CHANGELOG.md              # versões da documentação
├── AGRADECIMENTOS.md         # créditos e licenças
├── LICENSE                   # MIT (documentação)
├── docs/                     # base de conhecimento (00 a 14)
├── _modelos/                 # launcher, game.ini, port.json, gameinfo.xml
├── index.md                  # página inicial da wiki
├── _config.yml               # configuração do GitHub Pages
├── _layouts/default.html     # layout da wiki
└── assets/                   # CSS e favicon da wiki
```

---

## Wiki

A versão navegável fica em
**https://yuki-bits.github.io/PortLans-RenPy/** e é gerada pelo GitHub Pages
a partir de `index.md` + `README.md`.

---

## Créditos

- **Jogo de referência:** os arquivos originais do seu jogo.
- **Port Linux ARM64:** **Yuki Bits**.
- **Engine:** **Ren'Py**.
- **Componentes citados:** Python, SDL2, gptokeyb, squashfs-tools e scripts
  do **PortMaster** (detecção de CFW/ambiente).

Detalhes e licenças em [AGRADECIMENTOS.md](AGRADECIMENTOS.md) e
[docs/14](docs/14-creditos-e-licencas.md).

---

## Licença

Documentação e modelos sob licença **MIT** (veja [LICENSE](LICENSE)).
O jogo, seus assets e nomes **não** estão incluídos e continuam pertencendo
aos seus autores.

> Projeto hobista, didático e em evolução. Use apenas jogos que você possui e
> respeite as leis e licenças do seu país.
