# PPlanner

Plugin do Claude Code (`pp`) que move as tarefas do [Pousech](https://github.com/Sutil/pousech) pelo [Project 6](https://github.com/users/Sutil/projects/6).

## Instalar

### Antes

- `gh` autenticado, com acesso ao projeto: `gh auth refresh -s project`
- `jq` instalado (`brew install jq`)
- A coluna **Especificado** no [quadro](https://github.com/users/Sutil/projects/6), entre "Esperando Respostas" e "Planejado". Crie pela tela do projeto.

### Pelo GitHub

O repositório é privado: a sua chave SSH (ou credencial do git) precisa ter acesso a `Sutil/PPlanner`.

De dentro do checkout do `pousech`:

```bash
claude plugin marketplace add Sutil/PPlanner
claude plugin install pp@pplanner --scope local
```

`--scope local` liga o plugin só para você e só no `pousech`, sem alterar arquivo versionado de lá.

### Atualizar

O plugin instalado é uma cópia da `main`. Depois de um push no PPlanner:

```bash
claude plugin marketplace update pplanner
claude plugin update pp@pplanner --scope local
```

Depois, abra uma sessão nova.

### Remover

```bash
claude plugin uninstall pp@pplanner --scope local
claude plugin marketplace remove pplanner
```

### Desenvolver o plugin

Para testar uma mudança antes do push, carregue a pasta do clone só naquela sessão:

```bash
claude --plugin-dir /caminho/para/PPlanner
```

### Conferir

Na sessão, digite `/pp:` e veja os comandos, ou rode `/pp:proximo`, que só lê o quadro.

### Primeiro teste do planejamento

```
/pp:especificar #N
/pp:planejar #N
```

O `planejar` exige a issue em Especificado. Nada é criado sem a sua aprovação.

## O que já existe

| Comando | O que faz |
|---|---|
| `/pp:proximo` | mostra o quadro e sugere a próxima ação |
| `/pp:triar [#issue \| quantidade]` | define Priority, Size e o próximo status, com a sua aprovação |
| `/pp:especificar [#issue \| ideia]` | conversa até fechar a spec, grava na descrição da issue e move para Especificado |
| `/pp:planejar #issue` | divide a spec em sub-issues pequenas, uma por camada, todas em Planejado |
| skill `pp:quadro` | regras de status; toda escrita passa por `scripts/quadro.sh` |

`/pp:proximo` cita `/pp:implementar`, `/pp:revisar`, `/pp:testar` e `/pp:implantar`, que ainda não foram criados.

O quadro precisa da coluna **Especificado**, entre "Esperando Respostas" e "Planejado". Crie pela tela do projeto.

## Testes

```
bash scripts/quadro.test.sh
```

## Licença

Software proprietário e confidencial, todos os direitos reservados. Sem fork, cópia ou publicação sem autorização por escrito. Ver [LICENSE](./LICENSE).
