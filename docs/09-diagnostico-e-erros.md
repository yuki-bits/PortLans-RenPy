# 09 — Diagnóstico e erros

Regra número um: **leia o log**. O launcher redireciona tudo para
`jogo/log.txt`.

```bash
tail -n 80 log.txt
grep -nE "Error|Traceback|Exception|ERROR" log.txt | tail -30
```

## Sintoma -> causa -> correção

| Sintoma | Causa provável | Correção |
|---|---|---|
| Fecha na hora, sem tela | runtime não achado/montado | confira `RUNTIME_SRC` e `mount` no log |
| `No available video device` | SDL sem driver / `/dev/dri` / runtime errado | doc 05; teste `kmsdrm` e `software` |
| Tela preta com áudio | render falhou | `SDL_RENDER_DRIVER=software`, revise GL |
| `ModuleNotFoundError: renpy.pygame.error` | runtime misturado (ABI) | use um runtime inteiro da versão do jogo |
| Erro ao carregar `.rpyc` | engine diferente da que compilou | runtime da mesma versão (`script_version.txt`) |
| Fonte não encontrada / erro em `ui_fit_text` | pacote de fontes incompleto | stub de fonte (doc 08) |
| Menu abre, controles não | `gptokeyb` não subiu / mapa errado | doc 06; veja processo e `game.ini` |
| Save some ao reiniciar | `conf/` sem bind | doc 06; `bind_directories` |
| Trava no primeiro load | cache/predictions agressivos | doc 07; suba cache ou desligue ajuste |
| Fecha ao trocar idioma | fonte/tradução ausente | stub de fonte; confira `tl/` |
| Áudio picotado | buffer pequeno / ALSA | `RENPY_SOUND_BUFSIZE=4096` |

## `No available video device`

Não é erro do jogo. O SDL não achou driver. Teste nesta ordem:

```bash
ls -l /dev/dri
SDL_VIDEODRIVER=kmsdrm SDL_RENDER_DRIVER=opengles2 \
  RUNTIME/startRENPY "$GAMEDIR/game"
```

Se falhar igual, o problema está no runtime/CFW. Confira arquitetura:

```bash
file RUNTIME/lib/py3-linux-aarch64/librenpython.so
```

## `ModuleNotFoundError: renpy.pygame.error`

Assinatura de runtime **misturado**: engine de uma versão com libs de
outra. Não existe “copiar o módulo que falta”: o próximo import quebra.

Solução: refaça o runtime completo com a versão certa (doc 02).

## Erro de `.rpyc`

Mensagens típicas: “could not load”, “bad magic”, “incompatible
bytecode”. O jogo foi compilado por uma engine diferente da que está
rodando.

```bash
cat game/script_version.txt
# use runtime dessa versão
```

## Fonte ausente

Traceback aponta `ui_fit_text`, `renpy.loadable` ou função de fonte.
Implemente o stub do doc 08 com o **nome exato** citado no log.

## Controles

```bash
ps | grep gptokeyb
```

Se não aparece, o launcher não subiu o tradutor. Se aparece e não
funciona:

- o nome do processo em `$GPTOKEYB2` não bate com o binário real;
- `game.ini` com tecla inválida;
- `SDL_GAMECONTROLLERCONFIG` vazio.

## Save

```bash
ls -la "$GAMEDIR/conf"
```

Se vazio, o bind não rodou. Se tem conteúdo mas o jogo não vê, o nome da
pasta do jogo mudou (Ren'Py usa esse nome no caminho de save).

## Memória

```bash
free -m
dmesg | tail -20
```

Se o processo morre sem traceback, pode ser OOM killer. Reduza cache e
predictions (doc 07).

## Como pedir ajuda

Junte sempre:

1. `log.txt` completo;
2. saída de `cat game/script_version.txt`;
3. modelo do aparelho e CFW;
4. qual runtime foi usado (nome do `.squashfs`);
5. o que você já tentou.
