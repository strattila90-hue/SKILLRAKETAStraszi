#!/usr/bin/env bash
# Önellenőrzés a GitHub-élesítés előtt (a github-eles skill kapuja).
# Helyben fut, nem használ GitHub API-t és CI-t (GitHub-kímélő).
# Használat: bash scripts/onellenorzes.sh [--gyors]   (--gyors: kihagyja a lint/test/build futtatást)
# Kilépési kód: 0 = RENDBEN, 1 = HIBA.
set -uo pipefail
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

NAPLO=$(mktemp -d); GYORS=0; [[ "${1:-}" == "--gyors" ]] && GYORS=1
HIBA=0; FIGY=0
hiba() { echo "  ✗ HIBA: $*"; HIBA=1; }
figy() { echo "  ! FIGYELEM: $*"; FIGY=1; }
ok()   { echo "  ✓ $*"; }

# Az ellenőrizendő fájlok: a main-hez képest változott + nem követett (új) fájlok.
# Ha nincs origin/main (pl. üres repo), minden követett és új fájl.
if git rev-parse --verify -q origin/main >/dev/null; then
  BASE=$(git merge-base HEAD origin/main 2>/dev/null || echo origin/main)
  mapfile -t FAJLOK < <( { git diff --name-only --diff-filter=ACMR "$BASE"; git ls-files --others --exclude-standard; } | sort -u)
else
  mapfile -t FAJLOK < <( { git ls-files; git ls-files --others --exclude-standard; } | sort -u)
fi
LETEZO=(); for f in "${FAJLOK[@]}"; do [[ -f "$f" ]] && LETEZO+=("$f"); done
echo "Önellenőrzés: ${#LETEZO[@]} változott fájl"

echo "1) Titkok"
TILTOTT_NEV='(^|/)(\.env(\..*)?|id_rsa|id_ed25519|.*\.pem|.*\.p12|credentials\.json|service-account.*\.json)$'
MINTA='(AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{40,}|sk-[A-Za-z0-9_-]{32,}|sk_live_[A-Za-z0-9]{20,}|xox[abpr]-[A-Za-z0-9-]{10,}|AIza[0-9A-Za-z_-]{35}|-----BEGIN [A-Z ]*PRIVATE KEY-----|eyJhbGciOi[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{20,}|postgres(ql)?://[^:@/ ]+:[^@/ ]{3,}@)'
talalt=0
for f in "${LETEZO[@]}"; do
  [[ "$f" =~ \.env\.(example|pelda|sample)$ ]] && continue
  if [[ "$f" =~ $TILTOTT_NEV ]]; then hiba "titkos fájl a változásban: $f"; talalt=1; continue; fi
  [[ "$f" == "scripts/onellenorzes.sh" ]] && continue   # a mintákat maga tartalmazza
  if grep -IEnq "$MINTA" -- "$f" 2>/dev/null; then hiba "titoknak látszó érték: $f:$(grep -IEn "$MINTA" -- "$f" | head -1 | cut -d: -f1)"; talalt=1; fi
done
[[ $talalt == 0 ]] && ok "nincs titok"

echo "2) Méret és felesleg"
nagy=0
for f in "${LETEZO[@]}"; do
  s=$(stat -c %s -- "$f" 2>/dev/null || echo 0)
  (( s > 1048576 )) && { hiba "1 MB feletti fájl: $f ($((s/1024)) KB)"; nagy=1; }
  [[ "$f" =~ (^|/)(node_modules|dist|build|\.next|coverage|__pycache__)/ || "$f" =~ \.(log|db|sqlite)$ ]] && { hiba "generált/napló/adatbázis fájl: $f (tedd .gitignore-ba)"; nagy=1; }
done
[[ $nagy == 0 ]] && ok "méret rendben"

echo "3) Szintaxis"
szint=0
for f in "${LETEZO[@]}"; do
  case "$f" in
    *.sh)  bash -n "$f" 2>/dev/null || { hiba "bash szintaxis: $f"; szint=1; } ;;
    *.js|*.cjs|*.mjs) command -v node >/dev/null && { node --check "$f" 2>/dev/null || { hiba "js szintaxis: $f"; szint=1; }; } ;;
    *.py)  python3 -m py_compile "$f" 2>/dev/null || { hiba "python szintaxis: $f"; szint=1; } ;;
    *.json) python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$f" 2>/dev/null || { hiba "érvénytelen JSON: $f"; szint=1; } ;;
  esac
done
[[ $szint == 0 ]] && ok "szintaxis rendben"

echo "4) Skillek"
if find . -name SKILL.md -not -path './.git/*' -not -path '*/node_modules/*' | grep -q .; then
  CHECK="scripts/skill-check.py"
  if [[ -f "$CHECK" ]]; then
    if out=$(python3 "$CHECK" . 2>&1); then
      echo "$out" | grep -q '^FIGYELEM' && figy "$(echo "$out" | grep '^FIGYELEM' | head -3 | tr '\n' ' ')"
      ok "skill-formátum rendben"
    else
      echo "$out" | grep '^HIBA' | sed 's/^/    /'; hiba "skill-check hibát talált"
    fi
  else
    figy "van SKILL.md, de nincs scripts/skill-check.py"
  fi
else
  ok "nincs skill a repóban"
fi

echo "5) Projekt: lint / test / build"
if [[ $GYORS == 1 ]]; then
  ok "kihagyva (--gyors)"
elif [[ -f package.json ]]; then
  for s in lint test build; do
    if python3 -c 'import json,sys; sys.exit(0 if sys.argv[2] in json.load(open(sys.argv[1])).get("scripts",{}) else 1)' package.json "$s"; then
      if npm run -s "$s" >$NAPLO/"$s".log 2>&1; then ok "npm run $s"; else hiba "npm run $s elbukott (napló: $NAPLO/$s.log)"; tail -15 $NAPLO/"$s".log | sed 's/^/    /'; fi
    fi
  done
elif [[ -f pyproject.toml || -d tests ]] && command -v pytest >/dev/null; then
  if pytest -q >$NAPLO/pytest.log 2>&1; then ok "pytest"; else hiba "pytest elbukott"; tail -15 $NAPLO/pytest.log | sed 's/^/    /'; fi
else
  ok "nincs futtatható teszt/build (ezt mondd ki a jelentésben)"
fi

echo
if [[ $HIBA == 1 ]]; then echo "EREDMÉNY: HIBA – ne élesíts, előbb javíts."; exit 1; fi
[[ $FIGY == 1 ]] && echo "EREDMÉNY: RENDBEN (figyelmeztetéssel)" || echo "EREDMÉNY: RENDBEN"
exit 0
