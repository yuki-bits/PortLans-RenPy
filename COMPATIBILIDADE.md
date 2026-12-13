# Compatibilidade por aparelho

Este documento separa o que foi **confirmado em teste** do que é **esperado
ou apenas documentado**. Não invente compatibilidade.

A referência é um port Ren'Py em andamento. Outros jogos Ren'Py podem exigir
runtime, vídeo, controles ou ajustes diferentes.

## Matriz resumida

| Aparelho / CFW | SoC / GPU | Runtime 8.3.x oficial | Runtime 8.5.x montado | Estado documentado |
|---|---|---|---|---|
| R36S / ArkOS / dArkOS | RK3326 / Mali-G31 | monta e abre | carrega o jogo; vídeo pendente | caminho completo para 8.3.x |
| Anbernic RG35XX Plus/H / Knulli | H700 / Mali-G31 | monta e abre | carrega o jogo; vídeo pendente | caminho completo para 8.3.x |
| Aparelho ARM64 com `/dev/dri` | — | depende do CFW | depende do build do SDL | testar com log |

> **Pendência principal:** o runtime 8.5.3 montado a partir do SDK ARM
> carrega o bytecode do jogo, mas falha com `No available video device` no
> handheld. Até existir um build 8.5.x com SDL2/KMSDRM/GLES funcional, trate
> o 8.5.x como **não jogável no aparelho**.

## R36S / ArkOS / dArkOS

### O que funciona

- Runtime oficial do PortMaster (8.3.4) para jogos 8.3.x.
- Launcher com fallback de vídeo e log em `log.txt`.
- Save em `conf/` via `bind_directories`.
- Controles por `gptokeyb` + `game.ini`.

### Cuidados

- Alguns CFW exportam `LD_PRELOAD` com gl4es; limpe antes de comandos de
  sistema.
- `SDL_VIDEODRIVER` forçado errado derruba com `No available video device`.
- Analógico pode vir invertido; ajuste no `game.ini` ou no mapa do jogo.

## Anbernic RG35XX Plus/H/2024 / Knulli

### O que funciona

- Runtime oficial (8.3.x) e launcher no padrão do PortMaster.
- Controles por evdev, com `gptokeyb`.
- Save persistente em `conf/`.

### Cuidados

- A SDL2 do runtime pode não ter KMSDRM; teste `system`/fallback.
- Modelos sem analógico precisam de D-pad mapeado.
- Start/Select podem vir de `gpio-keys`; confira no log de entrada.

## Engine 8.5.x

### O que foi confirmado

- O runtime 8.5.3 montado do SDK ARM **carrega** o bytecode 8.5.3.
- A engine inicia e chega à interface.
- O vídeo falha no handheld: `No available video device`.

### O que NÃO funciona

- Runtime oficial 8.3.4 com jogo 8.5.x (bytecode incompatível).
- Híbrido de engine 8.5.3 com libs 8.3.4
  (`ModuleNotFoundError: No module named 'renpy.pygame.error'`).

## O que NÃO afirmar

- Não diga que um aparelho funciona se só foi testado em outro.
- Não diga que o áudio funciona se só a imagem foi testada.
- Não prometa 100% sem teste real.
- Não generalize “Mali funciona”: modelo, driver e CFW importam.
- Não trate o runtime 8.5.x como pronto antes do vídeo funcionar.

## Como enviar um relato

Abra uma issue usando o template **Relato de compatibilidade** e informe:

- aparelho e CFW;
- versão da engine (`script_version.txt`);
- runtime usado (nome do `.squashfs`);
- modo de vídeo que funcionou (ou o erro);
- sintoma (imagem, áudio, controles, save);
- trecho do `log.txt`.

Não anexe jogo, assets, saves de terceiros nem dados pessoais.
