# 10 — Checklist e entrega

## Antes de empacotar

- [ ] runtime é da **mesma versão** de `game/script_version.txt`;
- [ ] `lib/pythonX.Y` do runtime confere com o Python da engine;
- [ ] jogo abre no aparelho, não só no PC;
- [ ] tela de loading aparece e some;
- [ ] menu principal navega com o controle;
- [ ] diálogo avança, volta e abre menu;
- [ ] salvar, fechar e abrir de novo mantém o progresso;
- [ ] troca de idioma (se houver) não quebra;
- [ ] vídeo funciona no CFW alvo (ou fallback abre);
- [ ] `log.txt` sem traceback no fluxo normal;
- [ ] sem caminho absoluto do seu PC no launcher;
- [ ] sem jogo, save ou log antigo dentro do repositório.

## Pacote

Estrutura:

```text
Jogo.sh
jogo/
├── game/
├── libs/
│   └── renpy_<versao>.aarch64.squashfs
├── game.ini
├── port.json
└── gameinfo.xml
```

Conferências:

```bash
bash -n Jogo.sh
python3 -m json.tool jogo/port.json >/dev/null && echo "json ok"
python3 -c "import xml.etree.ElementTree as E; E.parse('jogo/gameinfo.xml')" \
  && echo "xml ok"
```

- `port.json` -> `items` lista exatamente `Jogo.sh` e `jogo`;
- `gameinfo.xml` -> `<path>./Jogo.sh</path>`;
- `.sh` com permissão de execução;
- sem `.zip` dentro da pasta.

## Teste de instalação limpa

1. copie só o `.sh` e a pasta para `ports/`;
2. remova `conf/` e `log.txt` antigos;
3. reinicie o frontend;
4. abra pelo menu de Ports;
5. confira save em pasta nova.

Se falhar em instalação limpa, você tem dependência escondida na sua
máquina.

## Hashes

Registre o que você entregou:

```bash
sha256sum Jogo.sh
sha256sum jogo/libs/*.squashfs
find jogo -type f -print0 | sort -z | xargs -0 sha256sum \
  > SHA256SUMS.txt
```

Hash prova que o arquivo é o mesmo. Não prova que o aparelho vai rodar.

## Matriz de teste

| Aparelho/CFW | Vídeo | Controles | Save | Resultado |
|---|---|---|---|---|
| R36S / ArkOS | | | | |
| R36S / dArkOS | | | | |
| Anbernic / Knulli | | | | |

Teste pelo menos dois CFW. Um funciona e o outro não é comum.

## Distribuição

- uso pessoal;
- não redistribua o jogo nem assets;
- não envie ao PortMaster sem autorização do autor;
- se publicar apenas a documentação/técnica, não inclua arquivos do
  jogo.

## Atualização

Ao trocar o runtime:

1. mantenha `conf/` (save);
2. substitua o `.squashfs`;
3. rode de novo o checklist;
4. teste um save antigo (compatibilidade de save entre versões não é
   garantida).
