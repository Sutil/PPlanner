---
name: triar
description: Faz a triagem de issues do Pousech em Backlog ou Esperando Respostas - define Priority e Size, levanta dúvidas e diz se segue para Planejado, Esperando Respostas ou se precisa de spec. Use com /pp:triar, seguido de um número de issue (#123) ou de uma quantidade (10).
argument-hint: "[#issue | quantidade]"
---

Argumento `$ARGUMENTS`: `#123` é uma issue; número sem `#` menor que 100 é quantidade; sem argumento, 5. Acima de 20, faça em levas de 20.

1. Com a skill `pp:quadro`, escolha as issues. Primeiro as de Esperando Respostas que ganharam resposta do dono (comentário sem `<!-- pp -->` depois das perguntas), depois as de Backlog.
2. Dispare um agente `pp:triador` por issue, no máximo 5 ao mesmo tempo, passando `issue: N`.
3. Mostre o lote: número, título, Priority, Size, destino e, se houver, as perguntas. Marque as que parecem já resolvidas ou duplicadas; **não feche issue**.
4. Peça aprovação com `AskUserQuestion` (aprovar tudo, ou dizer o que mudar). Nada é escrito antes disso.
5. Para cada aprovada: `campo` Priority e Size; se o destino for Esperando Respostas, comente as perguntas (começando com `<!-- pp -->`, numeradas, cada uma com a sua recomendação); depois `mover`. Destino Backlog não se move: diga que falta `/pp:especificar N`.
