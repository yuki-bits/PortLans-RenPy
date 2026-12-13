# 08 — Tela de loading e fontes

Dois ajustes que salvam a primeira impressão: uma tela de abertura
enquanto a engine aquece e um fallback para fontes que o jogo espera e
não existem no pacote.

## Tela de loading

O Ren'Py permite rodar um label antes do menu principal:

```python
label before_main_menu:
    call port_loading
    return
```

Exemplo de tela (fundo preto + barra):

```python
transform port_bar_fill:
    xsize 0
    linear 2.4 xsize 456

transform port_fade_in:
    alpha 0.0
    linear 0.4 alpha 1.0

screen port_loading_screen():
    add Solid("#000000")

    vbox:
        align (0.5, 0.42)
        spacing 14
        text "YUKI BITS" size 62 color "#FFFFFF" xalign 0.5 bold True \
            outlines [(2, "#000000", 0, 0)] at port_fade_in
        text "Port para R36S / Ambernic" size 24 color "#CFCFCF" xalign 0.5
        text "Carregando... / Loading..." size 20 color "#9A9A9A" xalign 0.5

    fixed:
        align (0.5, 0.68)
        xsize 460
        ysize 20
        add Solid("#222222")
        add Solid("#FFFFFF") at port_bar_fill:
            ysize 20

    text "Otimizando primeira inicializacao..." size 16 color "#666666" \
        align (0.5, 0.78)

label port_loading:
    scene black
    show screen port_loading_screen
    $ renpy.pause(0.2, hard=True)
    $ renpy.pause(2.6, hard=True)
    hide screen port_loading_screen
    return
```

Detalhes:

- `before_main_menu` roda uma vez, antes do menu;
- `hard=True` ignora clique e garante a duração;
- o tempo serve para warm-up de shader no primeiro boot;
- mantenha curto (2–3 s). Mais que isso irrita;
- se o jogo já tem splash próprio, chame o loading antes dele.

Se o jogo não tiver menu principal (vai direto para a cena), use
`label splashscreen:` — roda antes de tudo.

## O problema das fontes

Jogos costumam trazer uma pasta `fonts/` grande. Ao enxugar o pacote, é
tentador apagar fontes não usadas. O problema: o código do jogo pode
chamar funções que montam o caminho da fonte em tempo de execução.

Sintoma real:

```text
File "game/screens/ui_text.rpy", line 68, in ui_fit_text
...
```

ou erro de arquivo não encontrado em `renpy.loadable`, ou ainda
`AttributeError` numa função de fonte que não existe mais.

## Stub de fonte

Adicione um `.rpy` com `init -10` (roda cedo) que devolve sempre uma
fonte carregável:

```python
init -10 python:
    def port_font(fallback="DejaVuSans.ttf"):
        for cand in (
            "fonts/NotoSans-SemiBold.ttf",
            "DejaVuSans.ttf",
            fallback,
        ):
            try:
                if renpy.loadable(cand):
                    return cand
            except Exception:
                pass
        return fallback

    def port_resolve_font(*args, **kwargs):
        return port_font(kwargs.get("fallback", "DejaVuSans.ttf"))

    def port_apply_language_fonts(*args, **kwargs):
        return None

    def port_get_font(*args, **kwargs):
        return port_font()
```

Regras:

- mantenha o **nome** que o jogo chama (aqui `port_*` é exemplo; use o
  nome real da função do jogo);
- devolva `DejaVuSans.ttf`, que existe no `renpy/common`;
- envolva tudo em `try/except` para não quebrar jogos que não usam;
- não substitua a função de tradução inteira: só a parte de fonte.

## Como saber qual função falta

No log, procure a última linha do traceback que aponta para `game/`:

```bash
grep -nE "AttributeError|NameError|IOError|Couldn't find" log.txt | tail -20
```

O nome citado é o que precisa de stub. Se for uma função de fonte,
implemente como acima. Se for tela, o caminho é outro (doc 09).

## Licenças

Fontes têm licença própria (OFL, etc.). Ao redistribuir um pacote com
fontes, mantenha os arquivos de licença que vieram com elas. `DejaVuSans`
já acompanha a engine.
