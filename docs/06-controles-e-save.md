# 06 — Controles e save

## Controles: gptokeyb

O Ren'Py espera teclado/mouse. O `gptokeyb` traduz botões do controle em
teclas e movimento de mouse, usando o `game.ini` do port.

O launcher sobe o tradutor antes da engine:

```bash
$GPTOKEYB2 "startRENPY" -c "./game.ini" &
```

- o nome (`startRENPY`) é o processo observado;
- `-c` aponta o mapa;
- o `&` deixa rodando em paralelo;
- o `pm_finish` encerra no fim.

## `game.ini`

Duas seções: `[config]` (analógicos) e `[controls]` (botões).

```ini
[config]
deadzone_mode = axial
deadzone_scale = 7
deadzone_x = 1000
deadzone_y = 1000

[controls]
overlay = clear

up = up
down = down
left = left
right = right

left_analog = mouse_movement

a = enter
b = esc
x = space
y = h
l1 = pageup
r1 = pagedown
l2 = mouse_left
r2 = ctrl
start = esc
select = tab
```

Leitura:

| Tecla | Ação no jogo |
|---|---|
| `a = enter` | confirmar / avançar |
| `b = esc` | voltar / menu |
| `x = space` | atalho comum de avanço |
| `y = h` | esconder interface (quando o jogo usa) |
| `l1/r1` | páginas de save/load |
| `start = esc` | menu |
| `select = tab` | atalho de interface |
| `left_analog` | mouse (cursor) |

Ajuste ao jogo: cada engine/tela usa teclas diferentes. Teste uma por
uma e mantenha o mapa mínimo.

### Deadzone

`deadzone_mode = axial` com `deadzone_scale = 7` costuma dar controle
fino sem “andar sozinho”. Se o cursor tremer:

- aumente `deadzone_scale`;
- ou use `deadzone_mode = radial`.

Se o cursor não chega à borda, reduza.

### Analógico como mouse

`left_analog = mouse_movement` é o que faz o cursor andar. Jogos com
navegação por teclado não precisam; nesse caso mapeie o analógico para
`up/down/left/right`.

### Teste de botões

```bash
cat /dev/input/eventX | hexdump -C
```

ou use `evtest` se o CFW tiver. Aperte um botão e veja se o evento
aparece. Se não aparece, o problema é driver/CFW — não é o `game.ini`.

## Save: onde o Ren'Py grava

Ren'Py grava em `~/.renpy/<nome-do-jogo>/`:

```text
~/.renpy/jogo/
├── saves/
├── persistent
└── ...
```

No port, `~` é o HOME do sistema e pode ser volátil. Redirecione:

```bash
mkdir -p "$GAMEDIR/conf"
bind_directories ~/.renpy "$GAMEDIR/conf"
```

Resultado:

```text
jogo/conf/
└── jogo/            # conteúdo de ~/.renpy
    ├── saves/
    └── persistent
```

Vantagens:

- sobrevive a reboot e atualização do runtime;
- fica junto do port (fácil de backup);
- não tenta escrever no squashfs montado (somente leitura).

## Save não persiste

Checklist:

1. `conf/` existe e é gravável?
2. `bind_directories` rodou antes da engine?
3. o jogo abriu com o mesmo nome de pasta? (mudar o nome muda o
   diretório de save);
4. rodou como root e o bind falhou silenciosamente?
5. testou salvar, fechar e abrir de novo?

Teste rápido:

```bash
ls -la "$GAMEDIR/conf/jogo/saves"
```

Se está vazio depois de salvar, o bind não aconteceu.

## Não inclua save no pacote

Save pessoal não vai para distribuição:

- contém progresso e configuração do seu aparelho;
- pode ter caminho absoluto;
- não é necessário para jogar.

Se quiser preservar, faça backup fora da pasta do port antes de atualizar.
