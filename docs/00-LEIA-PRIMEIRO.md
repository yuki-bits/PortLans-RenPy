# 00 — Leia primeiro

Esta pasta é a base de conhecimento de port de jogos **Ren'Py** para
handhelds Linux ARM64 (R36S/ArkOS/dArkOS, Anbernic/Knulli, PortMaster).

Ela foi escrita a partir de um port real, testado no aparelho. Aqui não
existe nome de jogo: o material é sobre a **engine**, o **runtime** e o
**launcher**. O jogo é sempre “o jogo”.

## As quatro camadas

Entenda o port como quatro camadas separadas:

| Camada | O que é | Exemplo |
|---|---|---|
| Jogo | scripts e assets | `game/` (`.rpyc`, `.rpa`, fontes, imagens) |
| Runtime | engine + Python + libs | `renpy/` montado do `.squashfs` |
| Launcher | script de entrada | `Jogo.sh` |
| Sistema | CFW, drivers, PortMaster | ArkOS, Knulli, `control.txt` |

O erro mais comum é misturar camadas: colocar save dentro do runtime,
editar arquivos do jogo, ou usar runtime de uma versão com launcher de
outra.

## Regra de ouro

> O jogo é da engine. Não reescreva o jogo.
> Faça o runtime certo executar o jogo e neutralize o que for exclusivo
> de Android.

Se o jogo só tem `.rpyc` (sem `.rpy`), você não tem o código-fonte. Nesse
caso, a correção entra por fora: runtime compatível, `game.ini`, arquivos
`.rpy` extras carregados no boot, stubs de fonte e ajustes de ambiente.

## O que você precisa

- o jogo completa, na pasta com `game/` e `script_version.txt`;
- handheld ARM64 com CFW Linux;
- PortMaster instalado (recomendado, não obrigatório);
- paciência para ler log. Chute não resolve tela preta.

## Caminho rápido

1. Leia `game/script_version.txt` (versão da engine).
2. Escolha o runtime com a **mesma versão de Python** (doc 02).
3. Monte a pasta do port (doc 03).
4. Ajuste o launcher (doc 04).
5. Rode no aparelho e capture o log (doc 09).
6. Corrija vídeo, controles, save e memória (docs 05–07).
7. Só então empacote (doc 10).

## O que este repositório não faz

- não distribui jogo, assets, `.rpa`, `.rpyc` nem runtime proprietário;
- não transforma qualquer jogo em port sem teste no aparelho;
- não substitui a leitura do log.

## Aviso

Uso pessoal. Porte apenas a sua cópia do jogo e respeite a licença e as
leis do seu país. Não publique ports de jogos de terceiros sem
autorização.
