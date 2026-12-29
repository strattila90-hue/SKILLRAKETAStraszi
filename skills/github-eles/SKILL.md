---
name: github-eles
description: 🧩 SKILL · Önálló GitHub-élesítés kérdés nélkül – önellenőrzés, push, Pull Request és merge mainbe, GitHub-kímélő üzemmódban (minimális push, API-hívás és CI-futás). Ha hozzá van adva, minden befejezett kódmunka végén kötelezően fut. Használd minden kész munka végén.
---

# 🧩 GitHub-élesítés – önellenőrzés + önálló PR és merge, kímélő módban

A felhasználó ezzel a skillel **előre és tartósan engedélyezte**: a kész munkát kérdés nélkül commitold, pushold, nyiss PR-t és mergeld mainbe. Ne kérdezz rá – a kapu dönt, nem a kérdés. Ha a skill be van töltve, a munka végén ez **kötelező lépés**.

## 1. Kapu – önellenőrzés (kötelező)
Futtasd a repó gyökerében:
```
bash scripts/onellenorzes.sh
```
(Ha a projektben nincs, a SKILLRAKETA repóból másold át, vagy végezd el kézzel ugyanezt.) Ellenőrzi: titkok a változásban, túl nagy fájlok, szintaxis (sh/js/py/json), skill-formátum, és a `package.json` `lint`/`test`/`build` scriptjeit.

Csak akkor mehet tovább, ha:
1. `onellenorzes.sh` → **RENDBEN** (kilépési kód 0),
2. a projekt saját tesztjei zöldek (vagy nincsenek, és ez ki van mondva),
3. UI-változásnál a `bongeszo-szemek` tiszta,
4. `git diff --stat` csak a feladathoz tartozó fájlokat mutatja.

Ha nem zöld: javíts, futtasd újra. **3 kör után** sem megy át → állj meg, pushold az ágat, de ne mergelj, és mondd el, mi blokkol.

## 2. Folyamat
1. **Ág.** A környezet által kiosztott munkaág; ha nincs, egy `munka` ág a friss mainből. Mainre közvetlenül nem commitolsz.
   - Üres repónál (nincs `main`): egy minimális kezdő commit (README) mainre, hogy legyen PR-alap.
2. **Commit.** Fájlokat név szerint add hozzá (nem vakon `git add -A`). Egy logikai változás = egy commit; üzenet: első sor ≤ 70 karakter, felszólító mód, utána rövid „miért”.
3. **Push.** `git push -u origin <ág>` – hálózati hibánál max. 4 újrapróbálás, növekvő várakozással.
4. **PR.** Előbb egy hívással nézd meg, van-e már nyitott PR erről az ágról; ha van, azt használd. Ha nincs:
   `gh api repos/{owner}/{repo}/pulls -f title=… -f head=<ág> -f base=main -f body=…`
   A PR leírás: mi változott, hogyan ellenőrizted (az önellenőrzés valódi kimenete).
5. **Merge.** Ha nincs kötelező CI: azonnal. Ha van: várd meg a CI végét – PR-esemény-feliratkozással, vagy egyetlen lekérdezéssel a CI szokásos futásideje után (nem `sleep`-ciklussal) –, és zöldnél mergelj:
   `gh api -X PUT repos/{owner}/{repo}/pulls/<n>/merge -f merge_method=squash`
6. **Ellenőrzés – ne higgy a kimenetnek.** `git fetch origin main` után `git log --oneline -1 origin/main` mutassa a squash-commitot, és `git diff origin/main <ág> --stat` legyen üres (tartalmilag azonos).
7. **Jelentés** (1–3 sor): PR-szám és link, merge-commit hash, kapu eredménye.

## 3. GitHub-kímélő üzemmód (mindig aktív)
- **Helyben ellenőrizz, ne a CI-n.** A CI nem tesztfuttató a próbálgatáshoz; csak zöld, kész állapot kerül fel.
- **Egy feladat = egy push, egy PR.** Félkész munkát, „wip” commitot nem pusholsz. Több apró javítást egy commitba/pushba gyűjts.
- **API-takarékosság.** Ami gitből megy (`fetch`, `log`, `diff`), azt ne API-val kérdezd. Egy élesítés tipikusan **2–3 API-hívás** (PR keresés, PR nyitás, merge). Ne pollozz `sleep` + lekérdezés ciklusban; ha van PR-esemény-feliratkozás, azt használd.
- **CI-takarékosság.** Nem indítasz újra futást ok nélkül, nincs üres commit és PR bezár-újranyit a CI rúgására. Ha workflow-t írsz: `concurrency: { group: ${{ github.ref }}, cancel-in-progress: true }`, és dokumentáció-only változásra `paths-ignore`.
- **Tárhely-takarékosság.** Nincs build-kimenet, `node_modules`, képernyőkép, napló, adatbázisfájl vagy 1 MB feletti bináris a commitban – ezek a `.gitignore`-ba.
- **Squash merge**, hogy a main története tiszta és kicsi maradjon.
- **Rate limit.** Csak 403/429 hibánál nézd meg (`gh api rate_limit`), és várj a visszaállásig – ne ismételd vakon.

## Soha (kérdés nélkül sem)
- `push --force` mainre vagy közös ágra; pusholt előzmény átírása.
- Teszt, lint, CI kikapcsolása vagy kihagyása (`--no-verify`, kikommentelt teszt) a zöld kedvéért.
- Titok, token, `.env`, személyes adat commitolása. Ha bekerült: állj meg, ne pusholj, jelezd.
- Más még nem mergelt munkájának felülírása: távoli új commitnál előbb `git fetch` + `git merge`.
- Más által létrehozott ág, címke vagy PR törlése/lezárása.

## Ha elakad
Védett main, hiányzó jogosultság, piros CI, feloldhatatlan konfliktus: ne kerüld meg. Hagyd az ágat pusholva (és a PR-t nyitva), és pontosan jelentsd, mi blokkol. A repó saját szabályai (`CONTRIBUTING.md`, `CLAUDE.md`) felülírják az itteni alapértelmezést.
