---
name: vibe-csomag
description: 🧩 SKILL · A 4 vibe-kódoló kiegészítő elosztója (adatbázis, kitelepítés, ügynökcsapat, böngésző-szemek) és az állandó szabály, hogy minden kész munka önellenőrzés után önállóan GitHubra kerül, GitHub-kímélő módban. Használd minden app- vagy weboldal-fejlesztésnél, ha a SKILLRAKETA csomag hozzá van adva.
---

# 🧩 Vibe-csomag – 4 kiegészítő a vibe-kódoláshoz

## Melyiket mikor
| # | Kiegészítő | Skill | Mikor |
|---|---|---|---|
| 1 | Adatbázis-csatlakozó | `adatbazis` | tábla, séma, migráció, seed, lekérdezés („hozz létre egy users táblát”) |
| 2 | Kitelepítés egy mondatból | `kitelepites` | „tedd ki élesbe”, „deployold”, élő URL kell |
| 3 | Ügynökcsapat | `ugynokcsapat` | több részből álló funkció: terv → spec → építés → ellenőrzés → javítás |
| 4 | Szemek a böngészőhöz | `bongeszo-szemek` | UI-változás után, hibás oldal, „nézd meg, működik-e”: konzol, hálózat, képernyőkép, teljesítmény |

Egy feladatban többet is használhatsz. Tipikus sorrend: `ugynokcsapat` tervez → `adatbazis` séma → építés → `bongeszo-szemek` ellenőriz → `github-eles` → (kérésre) `kitelepites`.

## Beállítás egyszer
`bash scripts/kapcsolatok.sh beallit` – Vercel, Chrome DevTools, Playwright (és Supabase, ha `SUPABASE_PROJECT_REF` meg van adva). Utána `/mcp` → vercel → Authenticate. Ha valami nem megy: `bash scripts/kapcsolatok.sh ellenoriz`.

## Állandó szabály: önálló GitHub-élesítés
Ha ez a csomag hozzá van adva, a felhasználó **előre és tartósan engedélyezte**, hogy minden befejezett munkát kérdés nélkül GitHubra élesíts. A munka végén a `github-eles` skill **kötelező lépés**, nem opció:
1. **Önellenőrzés** (`scripts/onellenorzes.sh` + a projekt tesztjei) – csak zölden mehet tovább.
2. **Push → PR → merge mainbe**, önállóan.
3. **GitHub-kímélő üzemmód**: minimális push, API-hívás és CI-futás (részletek a `github-eles` skillben).

Kivétel, amikor megállsz és szólsz: a kapu 3 javítókör után sem zöld, titok került a változásba, vagy a GitHub jogosultság/védett ág blokkol.

## Közös elvek
- Titok (kulcs, jelszó, token) soha nem kerül kódba vagy commitba: környezeti változó, `.env` (gitignore-ban), vagy a környezet hitelesítő-kezelője.
- Mérj, ne becsülj: a jelentésben valódi kimenet (teszt, státuszkód, URL, képernyőkép) szerepeljen.
- Ha egy eszköz (MCP, CLI, hálózat) nem érhető el, mondd ki egy sorban, mi hiányzik, és használd a tartalék utat a skillben.
