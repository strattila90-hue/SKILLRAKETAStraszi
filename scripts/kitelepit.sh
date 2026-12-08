#!/usr/bin/env bash
# Kitelepítés egy paranccsal: felismerés → helyi build → deploy → élő URL ellenőrzés (szemek.cjs).
# Használat:
#   bash scripts/kitelepit.sh [projekt-mappa] [--platform vercel|pages] [--elonezet] [--proba]
#   --platform   vercel (alapértelmezett) vagy pages (GitHub Pages, csak build nélküli statikus oldal)
#   --elonezet   Vercel előnézeti (preview) URL éles helyett
#   --proba      mindent elvégez a tényleges kitelepítés előtt, és kiírja, mit futtatna
# Vercelhez: VERCEL_TOKEN környezeti változó, vagy előzetes `npx vercel login`.
# Kilépési kód: 0 = élő és tiszta, 1 = hiba, 2 = használati hiba.
set -uo pipefail

SAJAT="$(cd "$(dirname "$0")" && pwd)"
MAPPA="."; PLATFORM=vercel; ELONEZET=0; PROBA=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --platform) PLATFORM="${2:-}"; shift ;;
    --elonezet) ELONEZET=1 ;;
    --proba) PROBA=1 ;;
    -h|--help) sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "Ismeretlen kapcsoló: $1"; exit 2 ;;
    *) MAPPA="$1" ;;
  esac
  shift
done
[[ "$PLATFORM" =~ ^(vercel|pages)$ ]] || { echo "Platform: vercel vagy pages"; exit 2; }
cd "$MAPPA" || { echo "Nincs ilyen mappa: $MAPPA"; exit 2; }

lepes() { echo; echo "▶ $*"; }
hiba()  { echo "✗ $*"; exit 1; }

# 1) Felismerés
lepes "Felismerés"
TIPUS=statikus; BUILD=0
if [[ -f package.json ]]; then
  pkg() { node -e "const p=require('./package.json');const d={...p.dependencies,...p.devDependencies};process.stdout.write(String($1))"; }
  BUILD=$(pkg '!!(p.scripts&&p.scripts.build)?1:0')
  if   [[ $(pkg '!!d.next') == true ]]; then TIPUS=nextjs
  elif [[ $(pkg '!!d.astro') == true ]]; then TIPUS=astro
  elif [[ $(pkg '!!d.vite') == true ]]; then TIPUS=vite
  else TIPUS=node; fi
elif [[ -f index.html ]]; then TIPUS=statikus
else hiba "Nem ismerem fel a projektet (nincs package.json és index.html)"; fi
echo "  típus: $TIPUS · build: $([[ $BUILD == 1 ]] && echo van || echo nincs) · platform: $PLATFORM"
[[ -f vercel.json || -d .vercel ]] && echo "  meglévő Vercel-beállítás: használom"
if [[ $PLATFORM == pages && $BUILD == 1 ]]; then
  hiba "buildelős projekthez a GitHub Pages Actions-t igényelne – használd: --platform vercel"
fi

# 2) Helyi build – ami itt nem megy, azt nem deployoljuk
if [[ $BUILD == 1 ]]; then
  lepes "Helyi build"
  if [[ ! -d node_modules ]]; then
    if [[ -f package-lock.json ]]; then npm ci --no-audit --no-fund >/dev/null 2>&1 || hiba "npm ci elbukott"
    else npm install --no-audit --no-fund >/dev/null 2>&1 || hiba "npm install elbukott"; fi
  fi
  NAPLO=$(mktemp)
  npm run -s build >"$NAPLO" 2>&1 || { tail -20 "$NAPLO"; hiba "a build helyben elbukott – előbb javítsd"; }
  echo "  ✓ build zöld"
fi

# 3) Kitelepítés
URL=""
if [[ $PLATFORM == vercel ]]; then
  ARGS=(deploy --yes); [[ $ELONEZET == 0 ]] && ARGS+=(--prod)
  TOKENES=0; [[ -n "${VERCEL_TOKEN:-}" ]] && TOKENES=1
  lepes "Kitelepítés: Vercel ($([[ $ELONEZET == 1 ]] && echo előnézet || echo éles))"
  if [[ $PROBA == 1 ]]; then
    echo "  [próba] futtatnám: npx -y vercel@latest ${ARGS[*]}$([[ $TOKENES == 1 ]] && echo ' (token: VERCEL_TOKEN környezeti változóból)')"
    [[ $TOKENES == 0 ]] && echo "  [próba] figyelem: nincs VERCEL_TOKEN – élesben előtte: npx vercel login"
    exit 0
  fi
  # A token nem kerül a parancssorba (ps-ben látszana): a Vercel CLI magától olvassa a VERCEL_TOKEN-t.
  KIMENET=$(mktemp)
  npx -y vercel@latest "${ARGS[@]}" >"$KIMENET" 2>"$KIMENET.err" || {
    tail -15 "$KIMENET.err" | grep -v -i token
    grep -qi 'credentials\|not authorized\|login' "$KIMENET.err" && echo "  → nincs bejelentkezés: export VERCEL_TOKEN=… vagy npx vercel login"
    grep -qi 'fetch failed\|ENOTFOUND\|ECONNREFUSED\|403 Forbidden' "$KIMENET.err" && echo "  → a Vercel nem érhető el a hálózatról (felhős munkamenetben: a host és a token engedélyezése kell)"
    hiba "a Vercel-kitelepítés elbukott"; }
  URL=$(grep -hEo 'https://[A-Za-z0-9.-]+\.vercel\.app' "$KIMENET" "$KIMENET.err" | tail -1)
  [[ -n "$URL" ]] || hiba "a kitelepítés lefutott, de nem találom az URL-t"
else
  lepes "Kitelepítés: GitHub Pages"
  [[ -f index.html ]] || hiba "GitHub Pages-hez index.html kell a gyökérben"
  REMOTE=$(git remote get-url origin 2>/dev/null) || hiba "nincs git origin"
  REPO=$(echo "$REMOTE" | sed -E 's#(\.git)?$##; s#^.*github\.com[:/]##; s#^.*/git/##' | awk -F/ '{print $(NF-1)"/"$NF}')
  [[ "$REPO" == */* ]] || hiba "nem GitHub-repó: $REMOTE"
  if [[ $PROBA == 1 ]]; then
    echo "  [próba] repó: $REPO · a main ág gyökeréből szolgálnám ki"
    echo "  [próba] futtatnám: gh api -X POST repos/$REPO/pages -f source[branch]=main -f source[path]=/"
    exit 0
  fi
  # GitHub-kímélő: egy lekérdezés, és csak ha még nincs bekapcsolva, egy beállítás
  URL=$(gh api "repos/$REPO/pages" --jq .html_url 2>/dev/null) || \
    URL=$(gh api -X POST "repos/$REPO/pages" -f "source[branch]=main" -f "source[path]=/" --jq .html_url) || \
    hiba "a GitHub Pages bekapcsolása nem sikerült (jogosultság? privát repóhoz fizetős csomag kell)"
  echo "  (az első közzététel 1–2 percig tarthat; a mainre pusholt változás automatikusan kikerül)"
fi
echo "  élő URL: $URL"

# 4) Ellenőrzés – az élő oldal válaszol-e, és tiszta-e
lepes "Ellenőrzés"
KOD=000
for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
  KOD=$(curl -s -o /dev/null -m 15 -w "%{http_code}" "$URL" || true)
  [[ "$KOD" == 200 ]] && break
  sleep 10
done
[[ "$KOD" == 200 ]] || hiba "az élő URL nem 200-at ad ($KOD): $URL"
echo "  ✓ HTTP 200"
KEPEK=$(mktemp -d)
if node "$SAJAT/szemek.cjs" "$URL" "$KEPEK" >"$KEPEK/eredmeny.json"; then
  echo "  ✓ szemek: tiszta · képek: $KEPEK/asztali.png, $KEPEK/mobil.png"
else
  node -e "const d=require(process.argv[1]).osszegzes||{};console.log('  ✗ szemek:',JSON.stringify(d))" "$KEPEK/eredmeny.json" 2>/dev/null
  hiba "az élő oldalon hiba van – részletek: $KEPEK/eredmeny.json"
fi
echo; echo "KÉSZ: $URL"
