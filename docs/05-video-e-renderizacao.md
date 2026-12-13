# 05 — Vídeo e renderização

O handheld não tem X11. O alvo é **KMSDRM + GLES2**, direto no
framebuffer/DRM.

## Pilha

```text
Ren'Py -> SDL2 -> KMSDRM (vídeo) -> /dev/dri
                -> GLES2 (render) -> driver GL do CFW (gl4es/mesa)
```

Camadas diferentes, erros diferentes:

| Camada | Variável | Erro típico |
|---|---|---|
| Janela | `SDL_VIDEODRIVER` | `No available video device` |
| Render SDL | `SDL_RENDER_DRIVER` | tela preta / fallback |
| Render Ren'Py | `RENPY_RENDERER` | shader/GL error |
| GL do CFW | `libgl_*.txt` / `LD_LIBRARY_PATH` | símbolo/`libGL` faltando |

## Ambiente base

```bash
export RENPY_RENDERER="gles2"
export RENPY_GL_VSYNC="0"
export SDL_VIDEODRIVER="kmsdrm"
export SDL_RENDER_DRIVER="opengles2"
```

`RENPY_RENDERER` aceita `gles2` (recomendado em handheld) e `gl2`
(desktop/GL). Não é a mesma coisa que `SDL_RENDER_DRIVER`.

## Fallback em sequência

1. **default-env** — sem forçar nada. Deixa o SDL/CFW decidir.
2. **kmsdrm + opengles2** — caso mais comum.
3. **kmsdrm + software** — último recurso; lento, mas abre.
4. **wayland + opengles2** — CFW com compositor.
5. **x11** — só para testes em ambiente com X.

Se a tentativa 1 abre, as outras nunca rodam. Cada tentativa deve
registrar no log:

```text
=== TRY: kmsdrm+opengles2 ===
```

Assim você sabe qual pilha funcionou no aparelho.

## `No available video device`

É a mensagem do SDL quando **nenhum** driver de vídeo pôde ser
inicializado. Não é erro do jogo.

Checklist:

```bash
ls -l /dev/dri
# card0, renderD128 ...

id
# veja se o usuário está no grupo video/render

echo "$SDL_VIDEODRIVER"
# vazio? tente kmsdrm
```

Causas comuns:

- runtime x86_64 em aparelho ARM (ou vice-versa);
- SDL compilado sem KMSDRM;
- `/dev/dri` inexistente ou sem permissão;
- `LD_PRELOAD` do CFW apontando para lib incompatível;
- launcher exportando `SDL_VIDEODRIVER` inválido (`kmsdrm2`, `drm`, etc.);
- processo sem acesso ao DRM mestre (outro app segurando a tela).

Teste mínimo, sem Ren'Py, ajuda a isolar:

```bash
SDL_VIDEODRIVER=kmsdrm SDL_RENDER_DRIVER=opengles2 \
  RUNTIME/startRENPY /caminho/game
```

Se o erro continuar igual, o problema é SDL/runtime — não é o jogo.

## Tela preta com áudio

Se o som toca e a imagem não aparece:

- o jogo está rodando; o render falhou;
- tente `SDL_RENDER_DRIVER=software`;
- remova `RENPY_GL_VSYNC=0` e teste;
- verifique se o CFW carregou gl4es (`libgl_*.txt`);
- olhe o log por `GL vendor`, `renderer`, `version`.

## gl4es

Em GPU antiga, o CFW costuma usar gl4es (GL -> GLES). Ele é ativado pelo
`source "${controlfolder}/libgl_${CFW_NAME}.txt"`.

Sintomas de gl4es errado:

- banner do gl4es no terminal;
- crash em shader;
- textura preta;
- `libGL.so.1` não encontrada.

Se o CFW já tem GLES nativo, **não** force gl4es: remova o preload e
teste `gles2` puro.

## Ordem de diagnóstico

1. `ls /dev/dri` e permissões;
2. rodar com `SDL_VIDEODRIVER=kmsdrm`;
3. rodar com `SDL_RENDER_DRIVER=software`;
4. conferir arquitetura do runtime (`file`);
5. conferir glibc máxima (`objdump -T`);
6. só então mexer no jogo.
