# 🚀 SKILLRAKETA

4 kiegészítő a vibe-kódoláshoz Claude Code-ban – és egy állandó szabály: minden kész munka **önellenőrzés után, önállóan GitHubra kerül** (PR + merge), **GitHub-kímélő módban**.

| | Skill | Mit csinál |
|---|---|---|
| 🧩 | **`vibe-csomag`** | elosztó: melyik kiegészítő mikor + az állandó GitHub-élesítési szabály |
| 1️⃣ | **`adatbazis`** | adatbázis-csatlakozó: tábla, migráció, seed, ellenőrzött eredmény (Supabase MCP / Postgres / SQLite) |
| 2️⃣ | **`kitelepites`** | kitelepítés egy mondatból: Vercel / Netlify / GitHub Pages + élő URL ellenőrzés |
| 3️⃣ | **`ugynokcsapat`** | ügynökcsapat: Terv → Specifikáció → Építés → Ellenőrzés → Javítás subagentekkel |
| 4️⃣ | **`bongeszo-szemek`** | szemek a böngészőhöz: konzol, hálózat, képernyőkép (asztali + mobil), teljesítmény |
| ✍️ | **`posztiro`** | magyar posztok a saját játékokról, a projekt tárolójából ellenőrzött adatokkal; adatlapok: `skills/posztiro/projektek.md` |
| ✅ | **`github-eles`** | önellenőrzés → push → PR → squash merge mainbe, kérdés nélkül, minimális GitHub-terheléssel |

## Gyors kezdés
```
bash scripts/kapcsolatok.sh beallit      # Vercel + Chrome DevTools + Playwright (+ Supabase) bekötése
bash scripts/kapcsolatok.sh ellenoriz    # mi működik, mi hiányzik, és hogyan javítsd
bash scripts/kitelepit.sh --proba        # mit tenne a kitelepítés
bash scripts/kitelepit.sh                # build → Vercel → élő URL ellenőrzése
```

## Scriptek
- `scripts/kapcsolatok.sh` – `beallit [--projekt|--globalis] [--web] [--fej-nelkul]` és `ellenoriz`. Titkot nem ír a konfigurációba; a tokeneket a szerverek környezeti változóból olvassák. `--projekt`: commitolható `.mcp.json`; `--web`: a Vercel claude.ai-csatlakozóként (felhős munkamenetben is).
- `scripts/kitelepit.sh` – `[mappa] [--platform vercel|pages] [--elonezet] [--proba]`: felismerés, helyi build, kitelepítés, HTTP 200 + `szemek.cjs` ellenőrzés.
- `scripts/szemek.cjs` – `node scripts/szemek.cjs <URL|fájl> [mappa]` → JSON + `asztali.png`, `mobil.png`; kilépési kód 1, ha hiba van. Playwright kell hozzá.
- `scripts/onellenorzes.sh` – a `github-eles` kapuja: titkok, nagy/generált fájlok, szintaxis, skill-formátum, `lint`/`test`/`build`. GitHub API és CI nélkül, helyben fut.
- `scripts/skill-check.py` – skill-formátum és -mennyiség ellenőrzése.
- `mcp/mcp.pelda.json` – minta MCP-beállítás (Supabase, Vercel, Chrome DevTools, Playwright). Tokenek csak környezeti változóból.

## Telepítés
- **Claude Code:** a `skills/*` mappákat másold a `~/.claude/skills/` alá (vagy a projekt `.claude/skills/` mappájába), a `scripts/` mappát a projekt gyökerébe. MCP-hez a `mcp/mcp.pelda.json` tartalmát tedd a projekt `.mcp.json` fájljába.
- **Claude.ai:** a skill-mappákat egyenként zip-ben töltsd fel a beállításokban.

A `posztiro` ötlete a [blotato/contentskills](https://github.com/blotato/contentskills) (MIT) szövegíró skilljeiből jön, a szövege saját.

## GitHub-kímélő üzemmód röviden
Helyben ellenőriz, nem a CI-n · egy feladat = egy push és egy PR · élesítésenként 2–3 API-hívás, pollozás nélkül · nincs üres commit, CI-újrarúgás, force push · nincs build-kimenet, napló, kép vagy 1 MB feletti fájl a repóban · squash merge.

## GitHub Actions költség és zárolás

> **Figyelem (2027. január 1-jei állapot):** a GitHub-fiók számlázási okból zárolt, a rendezése folyamatban van. Az Actions költségkerete 0 USD, a keret elérésekor a használat leáll. A zárolás alatt egyetlen workflow sem indul: nincs APK-építés, webes kiadás és CI-teszt a GitHubon. Helyben fejleszteni, tesztelni, commitolni és pusholni továbbra is lehet.

Ebben a repóban most nincs workflow; ha készül, rá is ezek a szabályok érvényesek.

Szabályok minden workflow-ra:

1. Minden feladatnak van `timeout-minutes` értéke: 15 vagy 20 perc.
2. `concurrency` + `cancel-in-progress: true`: az új push leállítja a korábbi futást.
3. APK csak `v*` címkére vagy kézi indításra (`workflow_dispatch`) épül, commitra nem.
4. macOS- és Windows-gép csak akkor, ha Linuxon nem megy.
5. Ugyanaz a teszt ne fusson kétszer ugyanarra a kódra.

A zárolás feloldásáig ne várj zöld CI-re: a helyi tesztek eredményét kell jelenteni. Feloldás után ezt a figyelmeztetést frissíteni kell.
