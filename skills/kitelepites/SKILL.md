---
name: kitelepites
description: 🧩 SKILL · Kitelepítés egy mondatból – a projektet felismeri, buildeli, kiteszi élesbe (Vercel, Netlify vagy GitHub Pages), majd megnyitja az élő URL-t és ellenőrzi. Használd, ha azt kérik, hogy „tedd ki élesbe”, „deployold”, „kell egy link”, vagy élő URL kell a teszteléshez.
---

# 🧩 Kitelepítés egy mondatból

A felhasználó egy mondatot mond („tedd ki élesbe”), te a végén **egy működő, ellenőrzött URL-t** adsz vissza.

## 1. Felismerés
- `package.json` (Next.js, Vite, React, Astro…), `index.html` (statikus), `requirements.txt`/`pyproject.toml` (Python).
- Van-e már beállítás: `vercel.json`, `.vercel/`, `netlify.toml`, `.github/workflows/*pages*`. Ha van, azt használd, ne hozz létre másikat.

## 2. Célplatform (ha a felhasználó nem mondja)
| Projekt | Alapértelmezett |
|---|---|
| Next.js, szerveroldali kód, API route | **Vercel** |
| Statikus / Vite / SPA | **Vercel** vagy **Netlify** (ami már be van állítva) |
| Tisztán statikus HTML, token nincs | **GitHub Pages** (ágról, Actions nélkül – GitHub-kímélő) |

## 3. Előfeltétel: helyi build zöld
`npm ci && npm run build` (vagy a projekt saját parancsa). Ha helyben nem buildel, nem deployolsz – előbb javítod. A szerveren nem próbálgatunk.

## 4. Kitelepítés
**Egy paranccsal (ajánlott):** `bash scripts/kitelepit.sh [mappa] [--platform vercel|pages] [--elonezet]`
→ felismer, helyben buildel, kitelepít, majd ellenőrzi az élő URL-t (HTTP 200 + `szemek.cjs`). Előtte `--proba` kapcsolóval megnézheted, mit tenne. Ha nem tiszta, 1-es kóddal kilép, és kiírja, hol a hiba.

Kézzel, ha a script nem illik a projekthez:
- **Vercel MCP** (`mcp__vercel__*`), ha be van állítva (`bash scripts/kapcsolatok.sh beallit`, utána `/mcp` → vercel → Authenticate). Különben CLI: `npx vercel@latest deploy --prod --yes` (a token a `VERCEL_TOKEN` környezeti változóból jön, ne add át `--token`-nel, mert a folyamatlistában látszana).
- **Netlify**: `npx netlify-cli@latest deploy --prod --dir <build-mappa>` (`NETLIFY_AUTH_TOKEN` környezeti változóból).
- **GitHub Pages**: a statikus kimenet a `main` (vagy `gh-pages`) ágra, `/docs` vagy gyökér; bekapcsolás egyszer: `gh api -X POST repos/{owner}/{repo}/pages -f "source[branch]=main" -f "source[path]=/"`. URL: `https://{owner}.github.io/{repo}/`.
- Környezeti változók (pl. Supabase URL, anon kulcs) a platform beállításaiba kerülnek, nem a kódba.
- Felhős munkamenetben, ha a host vagy a token hiányzik: mondd ki egy sorban, és kérd a környezet hitelesítő-/hálózati eszközével (`request_credential`, `update_environment`), ne a chatben.

Ha nem megy: `bash scripts/kapcsolatok.sh ellenoriz` megmondja, mi hiányzik (bejelentkezés, token, hálózat).

## 5. Ellenőrzés – kötelező (a `kitelepit.sh` elvégzi)
1. `curl -sS -o /dev/null -w "%{http_code}" <URL>` → 200 legyen.
2. `bongeszo-szemek`: `node scripts/szemek.cjs <URL>` – nincs konzolhiba, nincs bukott kérés, képernyőkép kész.
3. Ha hibás: nézd a build-logot, javíts, deployolj újra (max. 3 kör), utána szólj.

## Jelentés
Egy sor: **élő URL**, platform, státuszkód, a `szemek` eredménye (konzolhiba/bukott kérés szám), képernyőkép útvonala.

## Tilos
- Token, kulcs a kódba, commitba vagy a válaszba.
- Éles domain, DNS vagy fizetős csomag módosítása kérés nélkül.
- Más projekt / más csapat Vercel/Netlify projektjének felülírása.
