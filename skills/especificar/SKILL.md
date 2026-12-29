---
name: especificar
description: Transforma uma ideia ou issue do Pousech em uma spec aprovada, conversando com o dono uma pergunta por vez, grava na descrição da issue e move para Especificado. Use com /pp:especificar seguido de #issue ou de uma ideia, ou quando pedirem para especificar, detalhar ou amadurecer uma tarefa do Pousech.
argument-hint: "#issue | ideia em texto"
---

Alvo: `$ARGUMENTS`. Sem argumento, liste o Backlog com `pp:quadro` e pergunte qual.

Aqui se decide **o que** fazer e por quê. **Não escreva código, não crie branch, não monte plano de tasks**: isso é do passo seguinte. Vale para tarefa que parece simples também; nela a spec só fica curta.

## 1. Entender antes de perguntar

- Com `#N`: `gh issue view N --comments`. Já havendo `<!-- pp:spec -->`, é uma revisão: parta dela.
- Leia o código, o `CLAUDE.md` e o `docs/dominio/` da área. O que dá para descobrir lendo não se pergunta.
- Diga em poucas linhas o que existe hoje, com `arquivo:linha`. Se já está resolvido, diga e pare.
- Se forem várias entregas independentes, proponha a divisão antes de detalhar e especifique uma por vez. As outras viram issues só se o dono quiser.

## 2. Perguntar

- **Uma pergunta por mensagem**, com `AskUserQuestion`: 2 a 4 opções, a recomendada primeiro.
- Pergunte sobre objetivo, quem é afetado, comportamento nas bordas, o que fica de fora e como saber que ficou pronto.
- Decisão de negócio é do dono. Decisão técnica reversível é sua: tome e registre.

## 3. Propor

Apresente 2 ou 3 caminhos com o custo de cada um e a sua recomendação primeiro. Corte o que não é necessário para o objetivo.

## 4. Desenhar

Apresente o desenho em partes proporcionais ao tamanho (comportamento, dados, telas e rotas, erros, testes), conferindo com o dono a cada parte. Só siga com ele aprovado.

## 5. Gravar

Escreva a spec em um arquivo temporário:

```markdown
## Problema
## Decisões
## Desenho
## Fora de escopo
## Critérios de aceite
- [ ] verificável, um por linha
```

Releia: nada de "a definir", contradição ou critério que não dá para verificar. Mostre ao dono e, aprovada:

1. Ideia sem issue: `gh issue create -R Sutil/pousech` com título curto e a ideia, nas palavras do dono, como corpo.
2. `quadro.sh spec N arquivo` (preserva o texto original ao final).
3. `quadro.sh campo N Size ?` e `Priority ?` se estiverem vazios ou tiverem mudado.
4. `quadro.sh mover N Especificado "spec aprovada"`.

## Se o dono parar no meio

Comente na issue o que já foi decidido e as perguntas em aberto, numeradas e com recomendação, começando com `<!-- pp -->`, e mova para Esperando Respostas. Ao retomar, leia o comentário e não pergunte de novo o que está decidido.
