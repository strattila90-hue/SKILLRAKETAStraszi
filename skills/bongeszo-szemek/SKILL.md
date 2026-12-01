---
name: bongeszo-szemek
description: 🧩 SKILL · Szemek a böngészőhöz: Claude megnyitja az oldalt egy valódi böngészőben, és látja a konzolt, a hálózati kéréseket, a teljesítményt, és képernyőképet készít (asztali + mobil). Használd UI-változás után, deploy után, vagy ha „nem működik az oldal”, „nézd meg, jól néz-e ki”.
---

# 🧩 Szemek a böngészőhöz

Ne higgy vakon a kódnak: nyisd meg az oldalt, és nézd meg, mit lát a felhasználó.

## Eszköz (ebben a sorrendben)
1. **Beépített script** (Playwright, nem kell MCP):
   ```
   node scripts/szemek.cjs <URL vagy helyi fájl> [kimeneti-mappa]
   ```
   Kimenet: JSON összefoglaló (konzolhibák, bukott kérések, betöltési idők, LCP) + `asztali.png` és `mobil.png`. Kilépési kód 1, ha van konzolhiba, oldalhiba vagy bukott kérés.
2. **Chrome DevTools MCP** vagy **Playwright MCP** (`mcp/mcp.pelda.json`), ha be van állítva – interaktív lépésekhez (kattintás, űrlap).
3. Ha a Playwright nincs telepítve: `npm i -D playwright && npx playwright install chromium` (felhős munkamenetben előre telepítve van, ott ne telepítsd újra).

## Munkamenet
1. **Indítsd az appot** helyben (`npm run dev` háttérben), várd meg, hogy válaszoljon (`curl` a portra), vagy add meg az élő URL-t.
2. **Futtasd a scriptet.** Nézd meg a JSON-t és **nézd meg a képernyőképeket** (Read eszközzel), ne csak a számokat.
3. **Értékelés:**
   - `konzol_hibak` / `oldal_hibak` → JS-hiba, javítandó.
   - `bukott_keresek` (4xx/5xx, megszakadt) → hibás API-út, hiányzó fájl, CORS, rossz env változó.
   - `teljesitmeny`: LCP > 2500 ms vagy load > 4000 ms → jelezd, javasolj konkrét okot (nagy kép, blokkoló script).
   - Képernyőkép: üres oldal, szétesett mobil nézet, átfedés, olvashatatlan kontraszt.
4. **Javíts, majd futtasd újra**, amíg tiszta (max. 3 kör). A végén a mért eredményt jelentsd.

## Jelentés
`konzolhiba: 0 · bukott kérés: 0 · LCP: 820 ms · képek: <mappa>/asztali.png, mobil.png` – és egy mondat arról, mit láttál a képen.

## Tilos
- Bejelentkezett, valódi felhasználói fiókkal tesztelni kérés nélkül; éles űrlapot elküldeni, vásárlást indítani.
- A képernyőképet commitolni (a kimeneti mappa legyen gitignore-ban vagy ideiglenes).

Munka végén: `github-eles`.
