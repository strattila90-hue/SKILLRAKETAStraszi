---
name: adatbazis
description: 🧩 SKILL · Adatbázis-csatlakozó vibe-kódoláshoz. Claude maga hoz létre táblát, írja és futtatja a migrációt, szúr be adatot és ellenőrzi az eredményt (Supabase MCP, Postgres vagy SQLite). Használd, ha táblát, sémát, migrációt, seedet vagy lekérdezést kérnek, pl. „hozz létre egy users táblát”.
---

# 🧩 Adatbázis-csatlakozó

Cél: a felhasználó egy mondatban kér (`hozz létre egy users táblát`), te megírod, lefuttatod és bizonyítod (`✓ migráció lefutott`, `✓ 3 sor beszúrva`).

## Csatlakozás (ebben a sorrendben próbáld)
1. **Supabase MCP** (`mcp__supabase__*`: `list_tables`, `apply_migration`, `execute_sql`). Beállítás: `export SUPABASE_PROJECT_REF=… SUPABASE_ACCESS_TOKEN=…` majd `bash scripts/kapcsolatok.sh beallit`. Éles adatbázishoz `SUPABASE_CSAK_OLVAS=1` (csak olvasható mód) – ott migráció csak kérésre, a fejlesztői projekten kipróbálva.
2. **Postgres CLI**: `psql "$DATABASE_URL"` – a kapcsolati szöveg csak környezeti változóból jöhet.
3. **Helyi SQLite** prototípushoz: `sqlite3 data/dev.db` (a `.db` fájl a `.gitignore`-ba).
Ha egyik sincs: írd meg a migrációs fájlt, és mondd ki, hogy futtatni nem tudtad és miért.

## Munkamenet
1. **Felmérés.** Nézd meg a meglévő sémát (`list_tables` / `\dt` / `.tables`) és a migrációs mappát. Ne hozz létre duplikált táblát.
2. **Migrációs fájl.** Minden sémaváltozás fájlba kerül, időbélyeggel: `supabase/migrations/20261201120000_users_tabla.sql` (vagy a projekt meglévő mappája, pl. `prisma/`, `drizzle/`). Idempotens legyen: `create table if not exists`, `add column if not exists`.
3. **Jó alapértékek** új táblánál: `id` (uuid vagy identity) elsődleges kulcs, `created_at timestamptz default now()`, `not null` ahol értelmes, idegen kulcs + index. Supabase-nél **RLS bekapcsolva** (`alter table … enable row level security`) és legalább egy policy.
4. **Futtatás.** Előbb fejlesztői/branch adatbázison. Éles adatbázison csak a felhasználó kifejezett kérésére.
5. **Seed** (ha kérik): kevés, valószerű, nem személyes adat.
6. **Ellenőrzés – kötelező.** Utána kérdezd le: létezik-e a tábla, mik az oszlopok, hány sor van (`select count(*)`). A jelentésben ezt a valódi kimenetet add meg.
7. **Típusok/kód.** Ha a projektben van ORM vagy generált típus (`supabase gen types`, `prisma generate`), frissítsd.

## Tilos megerősítés nélkül
- `drop table`, `drop column`, `truncate`, `delete`/`update` `where` nélkül, éles adat módosítása.
- Ilyenkor írd le, mi veszne el, és kérdezz. Ha jóváhagyták: előtte mentés (`pg_dump -t <tábla>` vagy `create table <t>_backup as select …`).

## Biztonság
- Kulcs, jelszó, `DATABASE_URL`, `service_role` kulcs soha nem kerül kódba, commitba, logba vagy a válaszba.
- Kliens oldalon csak publikus (`anon`) kulcs; a `service_role` csak szerveren.
- Felhasználói bemenet csak paraméterezett lekérdezésben (`$1`, `?`), soha string-összefűzéssel.

Munka végén: `github-eles` (a migrációs fájl is a commitba kerül).
