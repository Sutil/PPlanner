#!/usr/bin/env bash
# Testa o quadro.sh com um `gh` falso: nada sai para o GitHub.
set -uo pipefail
AQUI="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

cat > "$TMP/gh" <<'FAKE'
#!/usr/bin/env bash
echo "$*" >> "$GH_LOG"
case "$1 $2" in
  "api repos/Sutil/pousech/issues/7/sub_issues")
    case "$*" in
      *sub_issue_id*) ;;
      *) printf '%s' "${FAKE_FILHAS:-}" ;;
    esac ;;
  "api repos/Sutil/pousech/issues/8") echo 800 ;;
  "api repos/Sutil/pousech/issues/5") echo 500 ;;
  "api repos/Sutil/pousech/issues/8/dependencies/blocked_by") printf '%s' "${FAKE_BLOQUEIOS:-}" ;;
  "issue create") echo "https://github.com/Sutil/pousech/issues/8" ;;
  "api graphql")
    if [ -n "${FAKE_FORA:-}" ]; then nodes='[]'; else
      nodes="[{\"id\":\"ITEM1\",\"project\":{\"number\":6},\"status\":{\"name\":\"${FAKE_STATUS:-Backlog}\"},\"priority\":null,\"size\":null}]"; fi
    echo "{\"data\":{\"repository\":{\"issue\":{\"number\":7,\"title\":\"t\",\"state\":\"OPEN\",\"url\":\"https://github.com/Sutil/pousech/issues/7\",\"projectItems\":{\"nodes\":$nodes}}}}}" ;;
  "project view") echo '{"id":"PROJ"}' ;;
  "project field-list")
    echo '{"fields":[{"id":"F_STATUS","name":"Status","options":[{"id":"o1","name":"Backlog"},{"id":"o2","name":"Esperando Respostas"},{"id":"o9","name":"Especificado"},{"id":"o3","name":"Planejado"},{"id":"o4","name":"Fazendo"},{"id":"o8","name":"Feito"}]},{"id":"F_SIZE","name":"Size","options":[{"id":"s1","name":"XS"},{"id":"s3","name":"M"}]}]}' ;;
  "project item-list")
    echo '{"items":[{"status":"Backlog","priority":"P2","content":{"number":1,"title":"a","type":"Issue"}},{"status":"Backlog","priority":"P0","content":{"number":2,"title":"b","type":"Issue"}},{"status":"Feito","content":{"number":3,"title":"c","type":"Issue"}}]}' ;;
  "issue view") printf '%s\n' "${FAKE_BODY:-ideia solta}" ;;
  "issue edit") cat "${!#}" > "$GH_LOG.body" ;;
  "project item-add") echo '{"id":"ITEM_NOVO"}' ;;
  *) : ;;
esac
FAKE
chmod +x "$TMP/gh"
export PATH="$TMP:$PATH" GH_LOG="$TMP/log"

falhas=0
caso() { # nome, saída esperada (0|1), padrão no log ou na saída, comando...
  local nome="$1" esperado="$2" padrao="$3"; shift 3
  : > "$GH_LOG"
  local saida rc=0
  saida="$("$AQUI/quadro.sh" "$@" 2>&1)" || rc=1
  if [ "$rc" != "$esperado" ] || ! grep -q -- "$padrao" <<<"$saida
$(cat "$GH_LOG")"; then
    echo "✗ $nome (rc=$rc)"; echo "$saida"; cat "$GH_LOG"; falhas=$((falhas + 1))
  else echo "✓ $nome"; fi
}
sem() { # nome, padrão que NÃO pode estar no log do caso anterior
  if grep -q -- "$2" "$GH_LOG"; then echo "✗ $1"; falhas=$((falhas + 1)); else echo "✓ $1"; fi
}

caso "move em transição permitida" 0 "item-edit --id ITEM1 --project-id PROJ --field-id F_STATUS --single-select-option-id o3" mover 7 Planejado "pronto"
caso "comenta o motivo com a marca" 0 "<!-- pp -->" mover 7 Planejado "pronto"
caso "aceita 'esperando resposta' no singular" 0 "option-id o2" mover 7 "esperando resposta" "falta decidir"
caso "recusa transição que pula etapa" 1 "não permitida" mover 7 Feito "x"
sem "recusa não edita nada" "item-edit"
caso "--forcar libera a transição" 0 "option-id o8" mover 7 Feito "ajuste manual" --forcar
caso "exige motivo" 1 "motivo" mover 7 Planejado
caso "status desconhecido falha" 1 "desconhecido" mover 7 Pronto "x"
FAKE_STATUS=Planejado caso "mover para o status atual não faz nada" 0 "já está" mover 7 Planejado "x"
sem "status igual não comenta" "issue comment"
FAKE_FORA=1 caso "adiciona ao projeto a issue que está fora" 0 "item-edit --id ITEM_NOVO" mover 7 Planejado "x"
caso "preenche campo" 0 "field-id F_SIZE --single-select-option-id s3" campo 7 Size M
caso "valor de campo inválido falha" 1 "inválido" campo 7 Size XXL
caso "lista por status, P0 primeiro" 0 "^#2" listar Backlog 1
caso "resumo conta por status" 0 "Backlog: 2" resumo

caso "Backlog vai para Especificado" 0 "option-id o9" mover 7 especificado "spec aprovada"
FAKE_STATUS=Especificado caso "Especificado vai para Planejado" 0 "option-id o3" mover 7 Planejado "plano pronto"
FAKE_STATUS=Especificado caso "Especificado não pula para Fazendo" 1 "não permitida" mover 7 Fazendo "x"

corpo() { # nome, condição sobre o corpo enviado
  if eval "$2"; then echo "✓ $1"; else echo "✗ $1"; cat "$GH_LOG.body"; falhas=$((falhas + 1)); fi
}
printf '## Problema\nspec um\n' > "$TMP/spec.md"
caso "grava a spec na descrição" 0 "issue edit 7" spec 7 "$TMP/spec.md"
corpo "spec vem antes do original" '[ "$(grep -n "spec um" "$GH_LOG.body" | cut -d: -f1)" -lt "$(grep -n "ideia solta" "$GH_LOG.body" | cut -d: -f1)" ]'
antigo="$(cat "$GH_LOG.body")"
printf 'spec dois\n' > "$TMP/spec.md"
FAKE_BODY="$antigo" caso "regrava a spec" 0 "issue edit 7" spec 7 "$TMP/spec.md"
corpo "troca a spec anterior" '! grep -q "spec um" "$GH_LOG.body"'
corpo "mantém um só original" '[ "$(grep -c "ideia solta" "$GH_LOG.body")" = 1 ] && [ "$(grep -c "Texto original" "$GH_LOG.body")" = 1 ]'
: > "$TMP/vazia.md"
caso "recusa spec vazia" 1 "vazia" spec 7 "$TMP/vazia.md"
sem "spec vazia não edita" "issue edit"

echo "corpo da tarefa" > "$TMP/sub.md"
FAKE_FORA=1 caso "cria a sub-issue" 0 "issue create -R Sutil/pousech --title \[backend\] rota" sub 7 "[backend] rota" "$TMP/sub.md" 5
corpo "vincula à mãe" 'grep -q "issues/7/sub_issues -F sub_issue_id=800" "$GH_LOG"'
corpo "registra a dependência" 'grep -q "issues/8/dependencies/blocked_by -F issue_id=500" "$GH_LOG"'
corpo "entra em Planejado" 'grep -q "option-id o3" "$GH_LOG"'
FAKE_FILHAS=$'8\t[backend] rota\n' FAKE_BLOQUEIOS=$'5\n' FAKE_STATUS=Fazendo caso "rodar de novo não duplica" 0 "já existe" sub 7 "[backend] rota" "$TMP/sub.md" 5
sem "não recria a issue" "issue create"
sem "não repete a dependência" "issue_id=500"
sem "não puxa de volta quem já andou" "item-edit"

[ "$falhas" = 0 ] && echo "todos passaram" || { echo "$falhas falha(s)"; exit 1; }
