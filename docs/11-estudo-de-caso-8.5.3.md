# 11 — Estudo de caso: jogo em 8.5.3

Registro do que aconteceu num port real, sem citar o jogo. Serve para
você reconhecer o mesmo padrão.

## Situação inicial

- jogo distribuído para PC/Linux com engine **8.5.3**;
- `game/script_version.txt` = `(8, 5, 3)`;
- só `.rpyc` (sem `.rpy`), com interface modificada e um pacote de fontes
  próprio;
- runtime oficial disponível no PortMaster: **8.3.4**.

Ou seja: a engine do jogo era mais nova que a do runtime.

## Tentativa 1 — runtime oficial 8.3.4

Montagem normal, launcher padrão. Resultado:

- a engine 8.3.4 inicia;
- falha ao carregar o bytecode compilado por 8.5.3.

Conclusão: não é problema de jogo nem de launcher. É incompatibilidade
de versão de engine/bytecode. Trocar arquivos não resolve.

## Tentativa 2 — runtime montado do SDK 8.5.3 ARM

Foi montado um `.squashfs` a partir do SDK ARM 8.5.3:

```bash
mksquashfs squashfs-root renpy_8.5.3.aarch64.squashfs \
  -comp gzip -noappend
```

Resultado:

- a engine 8.5.3 carrega o jogo;
- o bytecode 8.5.3 é aceito;
- o processo chega a iniciar a interface;
- falha no vídeo: `No available video device`.

Ou seja: o problema de versão foi resolvido; sobrou o vídeo do handheld
(KMSDRM/GLES), que depende do build do SDL/GL do runtime.

## Tentativa 3 — híbrido (descartada)

Ideia: usar o launcher/libs do runtime 8.3.4 com a engine 8.5.3.
Resultado:

```text
ModuleNotFoundError: No module named 'renpy.pygame.error'
```

Isso é ABI: módulos internos da 8.5.3 esperam a estrutura da própria
engine. Copiar o módulo que falta só move o erro adiante.

**Decisão:** descartar o híbrido. Runtime tem que ser inteiro.

## O que já funciona no port

Independente do vídeo, o restante ficou pronto e documentado:

- launcher com escolha de runtime, `PYTHONHOME`/`PYTHONPATH` e fallback
  de vídeo;
- save em `conf/` via bind;
- controles por `gptokeyb` + `game.ini`;
- otimizações para 1 GB de RAM (`99_port_optimize.rpy`);
- tela de loading com barra;
- stubs de fonte para o pacote de fontes enxugado;
- log completo em `log.txt`.

## Lições

1. `script_version.txt` manda mais que “funcionou no PC”.
2. Runtime oficial serve até a versão dele; acima disso, é build próprio.
3. Montar runtime é fácil; montar runtime **com vídeo** no handheld é o
   difícil.
4. Híbrido de versões não é atalho: é ABI quebrada.
5. O que não depende da engine (launcher, save, controles, loading,
   fontes) pode ser finalizado antes do vídeo.

## Pendência aberta

Falta um runtime 8.5.x aarch64 cujo SDL/GL funcione com KMSDRM no
aparelho. Enquanto isso não existe:

- o jogo não abre no handheld com a 8.5.3 montada;
- a 8.3.4 não carrega o bytecode 8.5.3;
- o híbrido está descartado.

Próximo passo técnico: build do runtime com SDL2 + KMSDRM + GLES
compatível com a glibc do CFW, ou um runtime 8.5.x oficial que já venha
com esse suporte.
