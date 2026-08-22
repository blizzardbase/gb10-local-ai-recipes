#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

required=(README.md LICENSE SECURITY.md CONTRIBUTING.md CODE_OF_CONDUCT.md CLAUDE.md AGENTS.md tech-stack.md context.md .gitignore .env.example)
for path in "${required[@]}"; do
  test -f "$path" || { echo "FAIL: missing $path" >&2; exit 1; }
done

while IFS= read -r script; do
  bash -n "$script"
done < <(find . -type f -name '*.sh' -not -path './.git/*' | sort)

patterns='(/Users/|/home/[A-Za-z0-9._-]+|100\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}|192\.168\.[0-9]{1,3}\.[0-9]{1,3}|Harish|hvroma|itshv|hvswayu|sparkmyson|Minitech782|notion\.so|app\.notion\.com|BEGIN [A-Z ]*PRIVATE KEY|gh[opusr]_[A-Za-z0-9_]{20,})'

if rg -n --hidden --glob '!.git/**' --glob '!scripts/check-public.sh' "$patterns" .; then
  echo "FAIL: a banned private pattern was found." >&2
  exit 1
fi

if git ls-files | rg '(^|/)(\.env|.*\.pem|.*\.key)$' | rg -v '(^|/)\.env\.example$'; then
  echo "FAIL: a credential bearing file is tracked." >&2
  exit 1
fi

git check-ignore -q .env.example && {
  echo "FAIL: .env.example is ignored." >&2
  exit 1
}

echo "PASS: structure, shell syntax, ignore rules, and private pattern scan."
