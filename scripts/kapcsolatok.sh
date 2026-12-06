#!/usr/bin/env bash
# Kapcsolatok beállítása és ellenőrzése: Vercel, böngésző (Chrome DevTools, Playwright), Supabase.
# Használat:
#   bash scripts/kapcsolatok.sh beallit [--projekt|--globalis] [--web] [--fej-nelkul]
#   bash scripts/kapcsolatok.sh ellenoriz
#   --globalis   (alapértelmezett) minden projektedben elérhető (user scope)
#   --projekt    a projekt .mcp.json fájljába kerül (commitolható, titok nélkül)
#   --web        a Vercelt claude.ai-csatlakozóként adja hozzá (felhős munkamenetben is látszik)
#   --fej-nelkul a böngészők ablak nélkül futnak (szerveren, felhőben automatikus)
# Supabase: export SUPABASE_PROJECT_REF=… (+ SUPABASE_CSAK_OLVAS=1 éles adatbázishoz)
# Titok soha nem kerül a konfigurációba: a tokeneket a szerverek környezeti változóból olvassák.
set -uo pipefail

PARANCS="${1:-}"; shift || true
SCOPE=user; WEB=0; FEJNELKUL=0
for a in "$@"; do
  case "$a" in
    --projekt) SCOPE=project ;;
    --globalis) SCOPE=user ;;
    --web) WEB=1 ;;
    --fej-nelkul) FEJNELKUL=1 ;;
    *) echo "Ismeretlen kapcsoló: $a"; exit 2 ;;
  esac
done
# Kijelző nélküli Linuxon (szerver, felhő) a böngésző csak fej nélkül indulhat.
[[ "$(uname)" == "Linux" && -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]] && FEJNELKUL=1

ok()   { echo "  ✓ $*"; }
nem()  { echo "  ✗ $*"; HIANY=1; }
tipp() { echo "    → $*"; }
HIANY=0

van_mar() { claude mcp get "$1" >/dev/null 2>&1; }

hozzaad() {  # név, majd a claude mcp add argumentumai
  local nev="$1"; shift
  if van_mar "$nev"; then ok "$nev: már be van állítva"; return; fi
  if claude mcp add -s "$SCOPE" "$nev" "$@" >/dev/null 2>&1; then ok "$nev: hozzáadva ($SCOPE)"; else nem "$nev: nem sikerült hozzáadni"; fi
}

beallit() {
  command -v claude >/dev/null || { echo "A Claude Code CLI nincs telepítve: npm i -g @anthropic-ai/claude-code"; exit 1; }
  command -v npx >/dev/null || { echo "Node.js kell (18+): https://nodejs.org"; exit 1; }
  echo "Kapcsolatok beállítása (scope: $SCOPE)"
  local fej=(); [[ $FEJNELKUL == 1 ]] && fej=(--headless)

  # 1) Vercel – távoli MCP, OAuth-bejelentkezéssel (nincs token a gépen)
  if [[ $WEB == 1 ]]; then
    if claude mcp add --web vercel https://mcp.vercel.com >/dev/null 2>&1; then ok "vercel: claude.ai-csatlakozóként hozzáadva"
    else nem "vercel: claude.ai-csatlakozó nem sikerült (claude.ai bejelentkezés és fizetős csomag kell)"; fi
  else
    hozzaad vercel --transport http https://mcp.vercel.com
  fi

  # 2) Böngésző-szemek
  hozzaad chrome-devtools -- npx -y chrome-devtools-mcp@latest "${fej[@]}"
  hozzaad playwright -- npx -y @playwright/mcp@latest "${fej[@]}"

  # 3) Supabase – csak ha a projekt azonosítója meg van adva; a token környezeti változóból jön
  if [[ -n "${SUPABASE_PROJECT_REF:-}" ]]; then
    local ro=(); [[ "${SUPABASE_CSAK_OLVAS:-0}" == 1 ]] && ro=(--read-only)   # éles adatbázishoz
    hozzaad supabase -- npx -y @supabase/mcp-server-supabase@latest "${ro[@]}" "--project-ref=$SUPABASE_PROJECT_REF"
    [[ -z "${SUPABASE_ACCESS_TOKEN:-}" ]] && tipp "állítsd be: export SUPABASE_ACCESS_TOKEN=… (supabase.com → Account → Access Tokens)"
  else
    echo "  – supabase: kihagyva (állítsd be: export SUPABASE_PROJECT_REF=… és futtasd újra)"
  fi

  echo
  echo "Következő lépés:"
  echo "  1. Indítsd (újra) a Claude Code-ot, írd be: /mcp"
  echo "  2. vercel → Authenticate → a böngészőben lépj be és engedélyezd"
  echo "  3. Ellenőrzés: bash scripts/kapcsolatok.sh ellenoriz"
  [[ $HIANY == 1 ]] && exit 1 || exit 0
}

elerheto() { curl -s -o /dev/null -m 8 -w "%{http_code}" "$1" 2>/dev/null | grep -qv '^000$'; }

ellenoriz() {
  echo "1) Eszközök"
  if command -v node >/dev/null; then
    local v; v=$(node -p 'process.versions.node.split(".")[0]')
    (( v >= 18 )) && ok "node $(node --version)" || { nem "node $(node --version) túl régi"; tipp "Node 18+ kell"; }
  else nem "node hiányzik"; tipp "https://nodejs.org"; fi
  command -v npx >/dev/null && ok "npx" || nem "npx hiányzik"
  command -v claude >/dev/null && ok "claude $(claude --version 2>/dev/null | cut -d' ' -f1)" || { nem "claude CLI hiányzik"; tipp "npm i -g @anthropic-ai/claude-code"; }

  echo "2) Beállított kapcsolatok"
  if command -v claude >/dev/null; then
    local lista; lista=$(claude mcp list 2>/dev/null)
    for n in vercel chrome-devtools playwright supabase; do
      local sor; sor=$(echo "$lista" | grep -E "^$n:" | head -1)
      if [[ -z "$sor" ]]; then
        [[ $n == supabase ]] && echo "  – supabase: nincs beállítva (nem kötelező)" || { nem "$n: nincs beállítva"; tipp "bash scripts/kapcsolatok.sh beallit"; }
      elif echo "$sor" | grep -qiE '✓|- connected'; then ok "$n: kapcsolódik"
      elif echo "$sor" | grep -qi 'auth'; then echo "  ! $n: bejelentkezés kell"; tipp "Claude Code-ban: /mcp → $n → Authenticate"
      elif echo "$sor" | grep -qi 'not checked'; then echo "  – $n: beállítva, de ebben a mappában nem ellenőrizhető"; tipp "indítsd itt a claude-ot, és fogadd el a mappát"
      elif echo "$sor" | grep -qi 'ERR_PROXY\|403'; then nem "$n: a hálózat nem engedi"; tipp "felhős munkamenetben kérd Claude-tól a host engedélyezését"
      else nem "$n: nem kapcsolódik"; tipp "részletek: claude mcp get $n"; fi
    done
  fi

  echo "3) Beépített böngésző-script (szemek.cjs)"
  if node -e "require('playwright')" 2>/dev/null; then
    if node -e "require('playwright').chromium.launch().then(b=>b.close()).catch(()=>process.exit(1))" 2>/dev/null; then ok "playwright + chromium indul"
    else nem "playwright megvan, de a chromium nem indul"; tipp "npx playwright install chromium"; fi
  else nem "playwright nincs telepítve"; tipp "npm i -D playwright && npx playwright install chromium"; fi

  echo "4) Hálózat és kulcsok"
  elerheto https://registry.npmjs.org && ok "npm registry elérhető" || { nem "npm registry nem érhető el"; tipp "a böngésző-MCP-k npx-szel töltődnek le, ehhez kell"; }
  if elerheto https://api.vercel.com; then ok "api.vercel.com elérhető"
  else nem "api.vercel.com nem érhető el"; tipp "felhős munkamenetben a Vercel-tokennel együtt engedélyezhető (kérd Claude-tól)"; fi
  [[ -n "${VERCEL_TOKEN:-}" ]] && ok "VERCEL_TOKEN beállítva" || echo "  – VERCEL_TOKEN nincs (csak a CLI-s kitelepítéshez kell; MCP-nél a bejelentkezés elég)"

  echo
  [[ $HIANY == 1 ]] && { echo "EREDMÉNY: hiányos – kövesd a → tippeket"; exit 1; } || { echo "EREDMÉNY: minden kapcsolat rendben"; exit 0; }
}

case "$PARANCS" in
  beallit) beallit ;;
  ellenoriz) ellenoriz ;;
  *) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
