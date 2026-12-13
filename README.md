# PortLans-RenPy

Documentação prática de port de jogos **Ren'Py** para handhelds Linux ARM64
(R36S/ArkOS/dArkOS, Anbernic/Knulli, PortMaster), a partir da sua própria
cópia do jogo.

Aqui não entra nome de jogo: o material é sobre a engine, o runtime e o
launcher. O jogo é tratado como “o jogo”.

> **English (short):** Practical notes for porting Ren'Py games to ARM64
> Linux handhelds. Personal use only; no game files are distributed.

---

## Antes de tudo: leia isto

- **Uso pessoal.** O conhecimento serve para você portar a **sua cópia** do
  jogo para o **seu** aparelho.
- **Não distribua** o jogo nem ports prontos sem permissão do autor.
- Este repositório **não inclui jogos, assets, `.rpa`, `.rpyc` nem runtimes
  proprietários**. Só documentação e modelos.
- Cada jogo Ren'Py é diferente: versão da engine, plugins, fontes e assets
  mudam o resultado. Não existe garantia universal.
- Runtime e jogo precisam combinar. Versão errada de Python é a causa mais
  comum de erro que parece “jogo quebrado”.

---

## Comece por aqui

| # | Documento | Conteúdo |
|---|---|---|
| 00 | [`docs/00-LEIA-PRIMEIRO.md`](docs/00-LEIA-PRIMEIRO.md) | visão geral, camadas e regra de ouro |
| 01 | [`docs/01-como-o-renpy-funciona.md`](docs/01-como-o-renpy-funciona.md) | pastas, `.rpy`/`.rpyc`, `.rpa`, `script_version.txt` |
| 02 | [`docs/02-versoes-e-runtime.md`](docs/02-versoes-e-runtime.md) | Ren'Py ↔ Python, runtime oficial e bundle |
| 03 | [`docs/03-estrutura-do-port.md`](docs/03-estrutura-do-port.md) | `.sh`, pasta do port, `libs/`, `conf/`, metadados |
| 04 | [`docs/04-launcher.md`](docs/04-launcher.md) | montagem do runtime, env, fallback de vídeo, limpeza |
| 05 | [`docs/05-video-e-renderizacao.md`](docs/05-video-e-renderizacao.md) | SDL2, GLES, KMSDRM, tela preta |
| 06 | [`docs/06-controles-e-save.md`](docs/06-controles-e-save.md) | gptokeyb, `game.ini`, `~/.renpy` |
| 07 | [`docs/07-otimizacoes-baixo-ram.md`](docs/07-otimizacoes-baixo-ram.md) | 1 GB de RAM, cache, 30 fps, texto |
| 08 | [`docs/08-tela-de-loading-e-fontes.md`](docs/08-tela-de-loading-e-fontes.md) | splash/loading e stubs de fonte |
| 09 | [`docs/09-diagnostico-e-erros.md`](docs/09-diagnostico-e-erros.md) | sintoma → causa → correção |
| 10 | [`docs/10-checklist-e-entrega.md`](docs/10-checklist-e-entrega.md) | checklist, pacote, hash e testes |
| 11 | [`docs/11-estudo-de-caso-8.5.3.md`](docs/11-estudo-de-caso-8.5.3.md) | caso real de runtime 8.5.x, sem nome de jogo |

Modelos prontos para copiar em [`_modelos/`](_modelos/).

---

## Situação do projeto

O **motor automatizado** ainda está em desenvolvimento. Esta pasta reúne o
conhecimento real de um port concluído, incluindo o que funcionou e o que
ainda depende de um runtime/vídeo compatível.

O que já está documentado:

- identificação da versão da engine e do Python;
- escolha/montagem do runtime;
- launcher com `PYTHONHOME`/`PYTHONPATH`, save e fallback de vídeo;
- controles por gptokeyb;
- otimizações para aparelhos com 1 GB de RAM;
- tela de loading e stubs de fonte;
- diagnóstico de erro, tela preta e runtime incompatível.

O que ainda falta:

- runtime `8.5.x` aarch64 que funcione com o vídeo do handheld;
- validação em mais aparelhos/CFWs;
- automação completa (o objetivo do projeto PortLans).

---

## Regras de ouro

1. Leia `game/script_version.txt` **antes** de escolher o runtime.
2. O runtime precisa usar a **mesma versão de Python** do jogo.
3. Não misture arquivos de runtime de versões diferentes (ABI quebra).
4. Compile/empacote com glibc compatível com o CFW.
5. Não assuma X11: handheld normalmente usa KMSDRM/framebuffer + GLES.
6. Limpe `LD_PRELOAD` antes de qualquer `$(...)` no launcher.
7. Salve o progresso em pasta gravável (`conf/`), nunca no runtime montado.
8. Teste no aparelho. Log vale mais que suposição.
9. Não coloque jogo, assets ou anotações internas no repositório/pacote.
10. Não distribua o jogo: o port é de uso pessoal.

---

## Estrutura do repositório

```text
PortLans-RenPy/
├── README.md
├── LEIA-ME.txt
├── docs/                  # guias 00 a 11
├── _modelos/
│   ├── launcher.sh
│   ├── port.json
│   ├── gameinfo.xml
│   └── game.ini
└── .gitignore             # impede jogo/assets no repositório
```

---

## Créditos

- **Port e adaptação Linux ARM64:** Yuki Bits.
- **Engine:** Ren'Py.
- **Componentes citados:** Python, SDL2, PortMaster (scripts de detecção de
  CFW/ambiente).
- O jogo e seus assets pertencem aos autores originais.

> Projeto hobista, didático e em evolução. Use apenas jogos que você possui e
> respeite as leis e licenças do seu país.
