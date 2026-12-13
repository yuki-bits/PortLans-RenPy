# 13 — Perguntas frequentes

## Preciso do APK do jogo?

Não necessariamente. O port parte da pasta do jogo para PC/Linux (a que tem
`game/`). Se você só tem o APK Android, extraia os assets e o bytecode
primeiro e monte a pasta `game/`.

## Posso usar o runtime oficial com qualquer jogo?

Não. O runtime precisa ser da **mesma versão de engine** do jogo. O oficial
do PortMaster cobre até 8.3.4; jogos 8.5.x precisam de runtime próprio.

## Por que o jogo 8.5.x abre no PC e não no handheld?

O runtime 8.5.3 montado carrega o jogo, mas o SDL não encontra driver de
vídeo no aparelho: `No available video device`. É vídeo, não bytecode. Veja
o [estudo de caso](11-estudo-de-caso-8.5.3.md).

## O que é o `.squashfs`?

É a imagem comprimida do runtime (engine + Python + libs). O launcher monta
em `jogo/renpy/` e executa de lá. Vantagem: ocupa menos e é somente leitura.

## Dá para editar o `.rpyc`?

Não de forma prática. Se o jogo não trouxe `.rpy`, a correção entra por
arquivos `.rpy` extras na pasta `game/`, stubs, `game.ini` e ambiente. Não
tente “descompilar” para corrigir o jogo.

## O jogo só tem `.rpyc`. Consigo mudar a interface?

Sim, em parte: um `.rpy` novo pode sobrescrever `config`, `gui`, estilos e
funções com `init` adequado. Foi assim que entraram otimizações, loading e
stubs de fonte.

## Tela preta, mas o áudio toca. O que faço?

O jogo está rodando; o render falhou. Tente `SDL_RENDER_DRIVER=software`,
revise `RENPY_RENDERER=gles2` e confira o GL do CFW. Veja o
[doc 05](05-video-e-renderizacao.md).

## Preciso do PortMaster instalado?

Recomendado, porque o launcher usa `control.txt`, `get_controls`,
`bind_directories` e `pm_finish`. Dá para adaptar sem ele, mas você terá que
reimplementar essas funções.

## Onde fica o save?

Em `jogo/conf/` (bind de `~/.renpy`). Não fica dentro do runtime montado.
Se não houver bind, o save vai para o HOME do sistema e pode sumir.

## Como adiciono uma tela de loading?

Com `label before_main_menu` chamando um screen com fundo preto, texto e
barra. Código pronto no [doc 08](08-tela-de-loading-e-fontes.md).

## O analógico está invertido ou o cursor treme.

Ajuste `deadzone_scale` e `deadzone_mode` no `game.ini`. Se o eixo estiver
trocado, remapeie no `game.ini` ou no mapa do próprio jogo. Veja o
[doc 06](06-controles-e-save.md).

## Os controles não fazem nada.

Confira se o `gptokeyb` está rodando (`ps | grep gptokeyb`), se o nome do
processo bate com o binário (`startRENPY`) e se o `game.ini` está no
caminho certo.

## Erro de fonte depois de enxugar o pacote.

O jogo chama uma função que monta o caminho da fonte. Implemente o stub com
o **nome exato** da função citada no log e devolva `DejaVuSans.ttf` como
fallback. Veja o [doc 08](08-tela-de-loading-e-fontes.md).

## Posso distribuir o port?

Só com autorização do autor do jogo. O port é de uso pessoal. Este
repositório distribui apenas documentação e modelos, sem jogo nem assets.

## Como sei qual runtime está sendo usado?

O launcher grava no log:

```text
Using runtime: /caminho/renpy_8.5.3.aarch64.squashfs
```

E cada tentativa de vídeo aparece como `=== TRY: ... ===`.

## O jogo fecha na hora, sem mensagem.

Rode pelo terminal, se possível, ou leia `jogo/log.txt`. As causas mais
comuns são runtime não montado, caminho errado do `game/` e permissão.
