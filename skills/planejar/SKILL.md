---
name: planejar
description: Divide a spec de uma issue do Pousech em sub-issues pequenas, uma por camada, revisadas por agente e criadas em Planejado. Invoque com /pp:planejar #issue.
argument-hint: "#issue"
model: opus
effort: medium
disable-model-invocation: true
---

Você conduz o planejamento da issue `$ARGUMENTS`. O plano **são as sub-issues**: nada de arquivo de plano no repositório, branch ou código.

## 1. Conferir a entrada

Com `pp:quadro`: `ver` e `filhas`. A issue precisa estar em Especificado, com `<!-- pp:spec -->` na descrição; sem isso, pare e indique `/pp:especificar`. Já havendo filhas, mostre-as e pergunte o que mudar em vez de planejar de novo.

## 2. Planejar e revisar

1. Crie um diretório temporário com `mktemp -d`.
2. Agente `pp:planejador`: `issue: N`, `saida: <dir>`.
3. Agente `pp:revisor-de-plano`: `issue: N`, `plano: <dir>`.
4. Achado que bloqueia volta ao planejador (com `achados:`) e depois a uma **nova** revisão. Se o mesmo achado (arquivo + resumo) voltar, pare e leve ao dono; com achados novos a cada rodada, o teto é 6.

`AskUserQuestion` só para decisão em que qualquer caminho geraria trabalho a desfazer. O resto você decide e registra.

## 3. Aprovar

Mostre a lista: ordem, título, camada, tamanho e de quem depende; a decisão sobre feature flag e o motivo. Peça aprovação com `AskUserQuestion`. **Nada é criado antes disso.**

## 4. Criar

Na ordem das dependências, uma por vez:

1. `quadro.sh sub N "[camada] título" <dir>/NN-nome.md <números das issues de que depende>`
2. `quadro.sh campo M Size ?` e `Priority ?` (a da mãe).

Os arquivos citam dependências pelo número de ordem (`01`, `02`): troque pelo número da issue criada. Se um comando falhar, pare e diga o que foi criado; rodar de novo com os mesmos títulos não duplica.

Por fim: `quadro.sh mover N Planejado "dividida em K sub-issues"`.
