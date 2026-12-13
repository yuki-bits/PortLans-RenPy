# 07 — Otimizações para 1 GB de RAM

Handheld com 1 GB de RAM e CPU fraca precisa de ajustes. O segredo é
**não reescrever o jogo**: adicione um `.rpy` novo na pasta `game/` e
sobrescreva só o necessário.

Arquivo de exemplo: `game/99_port_optimize.rpy`.

## Arquivo de otimização

```python
init 999 python:
    # --- memória / desempenho ---
    try:
        config.image_cache_size = None
        config.image_cache_size_mb = 32
    except Exception:
        pass

    try:
        config.predict_statements = 0
        config.predict_screens = False
    except Exception:
        pass

    try:
        config.autosave_on_choice = False
        config.autosave_on_quit = False
    except Exception:
        pass

    try:
        config.hard_rollback_limit = 10
        config.rollback_length = 10
    except Exception:
        pass

    try:
        preferences.gl_powersave = True
        preferences.gl_framerate = 30
    except Exception:
        pass

    try:
        preferences.video_image_fallback = True
    except Exception:
        pass

    try:
        config.fadeout_audio = 0.25
    except Exception:
        pass
```

Por que cada bloco:

| Ajuste | Efeito |
|---|---|
| cache 32 MB | limita texturas na RAM |
| `predict_* = 0/False` | para de pré-carregar imagens |
| autosave off | evita picos de I/O e save indesejado |
| rollback 10 | limita histórico em RAM |
| 30 fps + powersave | menos GPU/calor/bateria |
| `video_image_fallback` | evita crash com vídeo ausente |
| fadeout 0.25 | transições mais leves |

Todos em `try/except`: se o jogo não tiver o atributo, nada quebra.

## Texto legível em 640x480

```python
    def _pm_scale(v, m=1.25):
        try:
            return max(12, int(v * m))
        except Exception:
            return v

    for _n, _m in [("text_size", 1.35), ("name_text_size", 1.30),
                   ("choice_button_text_size", 1.30),
                   ("interface_text_size", 1.20),
                   ("button_text_size", 1.20),
                   ("label_text_size", 1.20),
                   ("notify_text_size", 1.15)]:
        try:
            if hasattr(gui, _n):
                setattr(gui, _n, _pm_scale(getattr(gui, _n), _m))
        except Exception:
            pass
```

Isso aumenta a fonte da interface sem tocar nos assets. Verifique se o
texto não estoura botões; ajuste os multiplicadores.

## Estilo de diálogo

```python
init 999:
    style say_dialogue:
        line_spacing -1
        outlines [(1, "#00000088", 0, 0)]

    style choice_button_text:
        line_spacing -1
```

`line_spacing -1` ganha espaço em tela pequena; o outline melhora
contraste.

## Variáveis de ambiente

No launcher:

```bash
export RENPY_LESS_MEMORY="1"
export RENPY_LESS_UPDATES="1"
export RENPY_GL_VSYNC="0"
export RENPY_SOUND_BUFSIZE="4096"
```

| Variável | Efeito |
|---|---|
| `RENPY_LESS_MEMORY` | reduz alocações/cache |
| `RENPY_LESS_UPDATES` | menos redraws |
| `RENPY_GL_VSYNC=0` | tira o travamento em 60 Hz |
| `RENPY_SOUND_BUFSIZE=4096` | áudio mais estável em ALSA |

Ative uma por vez e teste. Se o jogo engasgar, remova.

## O que evitar

- `config.image_cache_size_mb` muito baixo (troca RAM por travamento de
  disco);
- desligar áudio “para ganhar FPS” (quebra cenas);
- `rollback_length = 0` (o jogo pode depender de rollback);
- forçar 60 fps em aparelho fraco;
- mexer em `config.developer` sem saber o efeito.

## Como medir

```bash
free -m
```

antes e depois de abrir o jogo. Se a RAM livre chega perto de zero, corte
cache e predictions. Se o jogo trava no load, o cache está baixo demais.
