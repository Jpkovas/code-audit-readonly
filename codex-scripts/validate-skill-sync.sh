#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo_skill="$repo_root/code-audit-readonly/SKILL.md"
repo_agent="$repo_root/code-audit-readonly/agents/openai.yaml"
repo_refs="$repo_root/code-audit-readonly/references"
installed_root="${1:-$HOME/.agents/skills/code-audit-readonly}"
required_skill_phrases=(
  "Use when the user asks for a full read-only repository audit"
  "Read these files as soon as the skill triggers:"
  "references/audit-workflow.md"
  "references/real-world-findings.md"
  "references/report-format.md"
  "references/review-scope.md"
  "Report only findings that are reachable in realistic project use"
  'The only project artifact this skill may create or update is `improvements.md`'
)

required_reference_files=(
  "audit-workflow.md"
  "real-world-findings.md"
  "report-format.md"
  "review-scope.md"
)

for phrase in "${required_skill_phrases[@]}"; do
  grep -F "$phrase" "$repo_skill" >/dev/null
done

for ref_file in "${required_reference_files[@]}"; do
  test -f "$repo_refs/$ref_file"
done

grep -F "Read-only repository audit with reachable findings in one improvements.md report" "$repo_agent" >/dev/null
grep -F "Reportable Finding Gate" "$repo_refs/real-world-findings.md" >/dev/null
grep -F "Common Non-Findings" "$repo_refs/real-world-findings.md" >/dev/null
grep -F "Severity Calibration" "$repo_refs/real-world-findings.md" >/dev/null

if [[ ! -d "$installed_root" ]]; then
  echo "Skill installation missing at $installed_root" >&2
  exit 1
fi

for file in SKILL.md agents/openai.yaml "${required_reference_files[@]/#/references/}"; do
  if ! cmp -s "$repo_root/code-audit-readonly/$file" "$installed_root/$file"; then
    echo "Missing or different installed file: $file" >&2
    exit 1
  fi
done

if [[ -n "${PLUGIN_EVAL:-}" ]]; then
  node "$PLUGIN_EVAL" analyze "$repo_root/code-audit-readonly" --format markdown | grep -F "Score: 100/100" >/dev/null
fi

echo "Skill sync validated."
