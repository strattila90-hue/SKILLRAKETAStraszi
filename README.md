# 🚀 SKILLRAKETA

4 kiegészítő a vibe-kódoláshoz Claude Code-ban – és egy állandó szabály: minden kész munka **önellenőrzés után, önállóan GitHubra kerül** (PR + merge), **GitHub-kímélő módban**.

| | Skill | Mit csinál |
|---|---|---|
| 🧩 | **`vibe-csomag`** | elosztó: melyik kiegészítő mikor + az állandó GitHub-élesítési szabály |
| 1️⃣ | **`adatbazis`** | adatbázis-csatlakozó: tábla, migráció, seed, ellenőrzött eredmény (Supabase MCP / Postgres / SQLite) |
| 2️⃣ | **`kitelepites`** | kitelepítés egy mondatból: Vercel / Netlify / GitHub Pages + élő URL ellenőrzés |
| 3️⃣ | **`ugynokcsapat`** | ügynökcsapat: Terv → Specifikáció → Építés → Ellenőrzés → Javítás subagentekkel |
| 4️⃣ | **`bongeszo-szemek`** | szemek a böngészőhöz: konzol, hálózat, képernyőkép (asztali + mobil), teljesítmény |
| ✅ | **`github-eles`** | önellenőrzés → push → PR → squash merge mainbe, kérdés nélkül, minimális GitHub-terheléssel |

## Scriptek
- `scripts/szemek.cjs` – `node scripts/szemek.cjs <URL|fájl> [mappa]` → JSON + `asztali.png`, `mobil.png`; kilépési kód 1, ha hiba van. Playwright kell hozzá.
- `scripts/onellenorzes.sh` – a `github-eles` kapuja: titkok, nagy/generált fájlok, szintaxis, skill-formátum, `lint`/`test`/`build`. GitHub API és CI nélkül, helyben fut.
- `scripts/skill-check.py` – skill-formátum és -mennyiség ellenőrzése.
- `mcp/mcp.pelda.json` – minta MCP-beállítás (Supabase, Vercel, Chrome DevTools, Playwright). Tokenek csak környezeti változóból.

## Telepítés
- **Claude Code:** a `skills/*` mappákat másold a `~/.claude/skills/` alá (vagy a projekt `.claude/skills/` mappájába), a `scripts/` mappát a projekt gyökerébe. MCP-hez a `mcp/mcp.pelda.json` tartalmát tedd a projekt `.mcp.json` fájljába.
- **Claude.ai:** a skill-mappákat egyenként zip-ben töltsd fel a beállításokban.

## GitHub-kímélő üzemmód röviden
Helyben ellenőriz, nem a CI-n · egy feladat = egy push és egy PR · élesítésenként 2–3 API-hívás, pollozás nélkül · nincs üres commit, CI-újrarúgás, force push · nincs build-kimenet, napló, kép vagy 1 MB feletti fájl a repóban · squash merge.
