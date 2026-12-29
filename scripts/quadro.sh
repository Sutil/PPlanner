#!/usr/bin/env bash
# Única porta de escrita no quadro. Uso em skills/quadro/SKILL.md.
set -euo pipefail

OWNER="${PP_OWNER:-Sutil}"
PROJECT="${PP_PROJECT:-6}"
REPO="${PP_REPO:-Sutil/pousech}"
MARCA="<!-- pp -->"

erro() { echo "quadro: $*" >&2; exit 1; }

normalizar_status() {
  case "$(echo "$1" | tr '[:upper:]' '[:lower:]')" in
    backlog) echo "Backlog" ;;
    "esperando resposta"|"esperando respostas") echo "Esperando Respostas" ;;
    especificado) echo "Especificado" ;;
    planejado) echo "Planejado" ;;
    fazendo) echo "Fazendo" ;;
    "em revisão"|"em revisao") echo "Em revisão" ;;
    "aguardando teste") echo "Aguardando Teste" ;;
    testando) echo "Testando" ;;
    feito) echo "Feito" ;;
    implantado) echo "Implantado" ;;
    *) erro "status desconhecido: '$1'" ;;
  esac
}

destinos() {
  case "$1" in
    "Backlog") echo "|Esperando Respostas|Especificado|Planejado|" ;;
    "Esperando Respostas") echo "|Backlog|Especificado|Planejado|" ;;
    "Especificado") echo "|Backlog|Esperando Respostas|Planejado|" ;;
    "Planejado") echo "|Backlog|Esperando Respostas|Especificado|Fazendo|" ;;
    "Fazendo") echo "|Esperando Respostas|Planejado|Em revisão|" ;;
    "Em revisão") echo "|Fazendo|Aguardando Teste|" ;;
    "Aguardando Teste") echo "|Fazendo|Testando|" ;;
    "Testando") echo "|Fazendo|Aguardando Teste|Feito|" ;;
    "Feito") echo "|Fazendo|Implantado|" ;;
    "Implantado") echo "|Backlog|Fazendo|" ;;
  esac
}

issue_json() {
  gh api graphql -F owner="${REPO%/*}" -F repo="${REPO#*/}" -F n="$1" -f query='
    query($owner:String!,$repo:String!,$n:Int!){repository(owner:$owner,name:$repo){issue(number:$n){
      number title state url
      projectItems(first:20){nodes{id project{number}
        status:fieldValueByName(name:"Status"){... on ProjectV2ItemFieldSingleSelectValue{name}}
        priority:fieldValueByName(name:"Priority"){... on ProjectV2ItemFieldSingleSelectValue{name}}
        size:fieldValueByName(name:"Size"){... on ProjectV2ItemFieldSingleSelectValue{name}}
      }}}}}' |
    jq --argjson p "$PROJECT" '.data.repository.issue
      | {number, title, state, url} + ((.projectItems.nodes | map(select(.project.number == $p)) | .[0])
        | {item: .id, status: .status.name, priority: .priority.name, size: .size.name})'
}

itens() { gh project item-list "$PROJECT" --owner "$OWNER" --format json --limit 2000; }

# $1 issue_json, $2 nome do campo, $3 valor
editar() {
  local item campos campo opcao projeto
  campos="$(gh project field-list "$PROJECT" --owner "$OWNER" --format json)"
  campo="$(echo "$campos" | jq -r --arg c "$2" '.fields[] | select(.name == $c) | .id')"
  opcao="$(echo "$campos" | jq -r --arg c "$2" --arg v "$3" '.fields[] | select(.name == $c) | .options[] | select(.name == $v) | .id')"
  [ -n "$opcao" ] || erro "valor inválido para $2: '$3'"
  item="$(echo "$1" | jq -r '.item // empty')"
  if [ -z "$item" ]; then
    item="$(gh project item-add "$PROJECT" --owner "$OWNER" --url "$(echo "$1" | jq -r .url)" --format json | jq -r .id)"
  fi
  projeto="$(gh project view "$PROJECT" --owner "$OWNER" --format json | jq -r .id)"
  gh project item-edit --id "$item" --project-id "$projeto" --field-id "$campo" --single-select-option-id "$opcao" >/dev/null
}

cmd="${1:-}"; [ $# -gt 0 ] && shift

case "$cmd" in
  resumo)
    itens | jq -r '.items | group_by(.status) | .[] | "\(.[0].status // "sem status"): \(length)"' ;;
  listar)
    status="$(normalizar_status "${1:?status}")"; limite="${2:-20}"
    itens | jq -r --arg s "$status" --argjson n "$limite" '
      [.items[] | select(.status == $s)]
      | sort_by([.priority // "P9", .content.number]) | .[:$n][]
      | "#\(.content.number) [\(.priority // "-") \(.size // "-")] \(.content.title)"' ;;
  ver)
    issue_json "${1:?número da issue}" ;;
  mover)
    n="${1:?número da issue}"; destino="$(normalizar_status "${2:?status}")"; motivo="${3:-}"
    [ -n "$motivo" ] && [ "$motivo" != "--forcar" ] || erro "informe o motivo do movimento"
    info="$(issue_json "$n")"
    origem="$(echo "$info" | jq -r '.status // "Backlog"')"
    if [ "$origem" = "$destino" ]; then echo "#$n já está em $destino"; exit 0; fi
    if [ "${4:-}" != "--forcar" ]; then
      case "$(destinos "$origem")" in
        *"|$destino|"*) ;;
        *) erro "transição não permitida: $origem → $destino" ;;
      esac
    fi
    editar "$info" Status "$destino"
    gh issue comment "$n" -R "$REPO" --body "$MARCA
**$origem → $destino**: $motivo" >/dev/null
    echo "#$n: $origem → $destino" ;;
  campo)
    n="${1:?número da issue}"; nome="${2:?Priority ou Size}"; valor="${3:?valor}"
    editar "$(issue_json "$n")" "$nome" "$valor"
    echo "#$n: $nome = $valor" ;;
  spec)
    n="${1:?número da issue}"; arquivo="${2:?arquivo com a spec}"
    [ -s "$arquivo" ] || erro "spec vazia ou inexistente: $arquivo"
    atual="$(gh issue view "$n" -R "$REPO" --json body --jq .body | tr -d '\r')"
    if grep -q '^<!-- pp:original -->$' <<<"$atual"; then
      original="$(awk 'achou && !(n++ < 2 && ($0 == "## Texto original" || $0 == "")) {print} $0 == "<!-- pp:original -->" {achou=1}' <<<"$atual")"
    else
      original="$atual"
    fi
    novo="$(mktemp)"; trap 'rm -f "$novo"' EXIT
    { echo "<!-- pp:spec -->"; cat "$arquivo"; printf '\n<!-- pp:original -->\n## Texto original\n\n%s\n' "$original"; } > "$novo"
    gh issue edit "$n" -R "$REPO" --body-file "$novo" >/dev/null
    echo "#$n: spec gravada na descrição" ;;
  filhas)
    n="${1:?número da issue}"
    gh api "repos/$REPO/issues/$n/sub_issues" --paginate --jq \
      '.[] | "#\(.number) [\(.state), bloqueios abertos: \(.issue_dependencies_summary.blocked_by // 0)] \(.title)"' ;;
  sub)
    mae="${1:?issue mãe}"; titulo="${2:?título}"; arquivo="${3:?arquivo com o corpo}"; depois="${4:-}"
    [ -s "$arquivo" ] || erro "corpo vazio ou inexistente: $arquivo"
    n="$(gh api "repos/$REPO/issues/$mae/sub_issues" --paginate --jq '.[] | "\(.number)\t\(.title)"' |
      awk -F'\t' -v t="$titulo" '$2 == t {print $1; exit}')"
    if [ -n "$n" ]; then
      echo "#$n já existe: $titulo"
    else
      url="$(gh issue create -R "$REPO" --title "$titulo" --body-file "$arquivo")"
      n="${url##*/}"
      echo "#$n criada: $titulo"
      id="$(gh api "repos/$REPO/issues/$n" --jq .id)"
      gh api "repos/$REPO/issues/$mae/sub_issues" -F sub_issue_id="$id" >/dev/null ||
        erro "#$n foi criada mas não vinculada a #$mae; vincule à mão antes de rodar de novo"
    fi
    if [ -n "$depois" ]; then
      atuais="$(gh api "repos/$REPO/issues/$n/dependencies/blocked_by" --jq '.[].number')"
      for d in ${depois//,/ }; do
        grep -qx "$d" <<<"$atuais" && continue
        id="$(gh api "repos/$REPO/issues/$d" --jq .id)"
        gh api "repos/$REPO/issues/$n/dependencies/blocked_by" -F issue_id="$id" >/dev/null
      done
    fi
    info="$(issue_json "$n")"
    case "$(echo "$info" | jq -r '.status // "Backlog"')" in
      Backlog) editar "$info" Status Planejado ;;
    esac ;;
  *)
    erro "uso: quadro.sh resumo | listar <status> [n] | ver <issue> | mover <issue> <status> <motivo> [--forcar] | campo <issue> <Priority|Size> <valor> | spec <issue> <arquivo> | filhas <issue> | sub <mãe> <título> <arquivo> [dep,dep]" ;;
esac
