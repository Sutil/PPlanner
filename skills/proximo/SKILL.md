---
name: proximo
description: Mostra o quadro do Pousech e sugere a próxima ação. Use quando perguntarem o que fazer agora, como está o quadro, ou invocarem /pp:proximo.
---

Use a skill `pp:quadro` para as leituras. **Não mova nada.**

1. `resumo`.
2. Percorra os status nesta ordem e pare no primeiro que tiver item: o que está mais perto de produção vem antes de começar coisa nova.
   - Testando ou Aguardando Teste → `/pp:testar N`
   - Em revisão → `/pp:revisar N`
   - Fazendo → `/pp:implementar N` (retomar)
   - Esperando Respostas → veja se há comentário sem `<!-- pp -->` depois das perguntas; havendo, `/pp:triar N`
   - Planejado → `/pp:implementar N`. Confira com `filhas`: issue mãe não se implementa, e filha com bloqueio aberto não é a próxima
   - Especificado → `/pp:planejar N`
   - Backlog com Priority → `/pp:especificar N`
   - Backlog sem Priority → `/pp:triar 10`
`/pp:revisar`, `/pp:testar`, `/pp:implementar` e `/pp:implantar` ainda não existem: ao sugerir um deles, diga isso.

3. Itens em Feito: cite quantos esperam `/pp:implantar`.

Responda com a contagem, a ação sugerida (uma só, com o número e o título) e o porquê em uma frase.
