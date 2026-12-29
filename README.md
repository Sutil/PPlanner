# PPlanner

Plugin do Claude Code (`pp`) que move as tarefas do [Pousech](https://github.com/Sutil/pousech) pelo [Project 6](https://github.com/users/Sutil/projects/6).

## Instalar

### Antes

- `gh` autenticado, com acesso ao projeto: `gh auth refresh -s project`
- `jq` instalado (`brew install jq`)
- A coluna **Especificado** no [quadro](https://github.com/users/Sutil/projects/6), entre "Esperando Respostas" e "Planejado". Crie pela tela do projeto.

Os caminhos abaixo supõem os dois repositórios em `~/projects/neos/`. Ajuste se for diferente.

### Para testar (só nesta sessão)

```bash
cd ~/projects/neos/pousech
claude --plugin-dir ~/projects/neos/PPlanner
```

Lê direto da pasta do PPlanner e não instala nada. Depois de editar o plugin, rode `/reload-plugins` ou abra uma sessão nova.

### Para deixar instalado

```bash
cd ~/projects/neos/pousech
claude plugin marketplace add ~/projects/neos/PPlanner
claude plugin install pp@pplanner --scope local
```

`--scope local` liga o plugin só para você e só no `pousech`, sem alterar arquivo versionado de lá.

O plugin instalado é uma cópia. Depois de editar o PPlanner, reinstale:

```bash
claude plugin uninstall pp@pplanner --scope local
claude plugin marketplace update pplanner
claude plugin install pp@pplanner --scope local
```

Para remover de vez: o `uninstall` acima e `claude plugin marketplace remove pplanner`.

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
