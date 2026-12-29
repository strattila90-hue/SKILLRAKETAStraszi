---
name: ugynokcsapat
description: 🧩 SKILL · Ügynökcsapat – Claude egyedül helyett csapatként dolgozik – Terv → Specifikáció → Építés → Ellenőrzés → Javítás, subagentekkel. Használd több részből álló funkciónál, új appnál vagy nagyobb refaktornál, amikor egy menetben nem lehet biztonságosan megcsinálni.
---

# 🧩 Ügynökcsapat – tervtől a javításig

A főmodell a **csapatvezető**: tervez, dönt, összeilleszt. A rutinmunkát subagentek végzik. Ha a `kis-botok` skill is be van töltve, annak költségszabályai érvényesek.

## Mikor ne
Egy fájlos változtatás, rövid kérdés, vagy egymásra épülő apró lépések → csináld magad, csapat nélkül.

## A csapat lépései
1. **Terv** (főmodell). Egy bekezdés: mi a cél, mi NEM része, milyen fájlokat érint. Nézd meg előbb a meglévő kódot – ne találgass.
2. **Specifikáció** (főmodell). Rövid, ellenőrizhető lista:
   - elfogadási feltételek (pl. „a /users oldal listázza a táblát, üres állapotnál üzenet”),
   - adatmodell (→ `adatbazis` skill),
   - részfeladatok 2–5 db, mindegyiknél: fájlok, bemenet, kimenet.
   A spec a munka mércéje; az ellenőrzés ehhez mér, nem érzéshez.
3. **Építés** (subagentek, párhuzamosan, ha függetlenek). Egy subagent = egy részfeladat, szűk megbízással: fájlok, elvárt kimenet, mit NE csináljon. Egymásra épülő részeket sorban, vagy a főmodell maga írja.
4. **Ellenőrzés** (külön ellenőrző subagent, `sonnet`, nem az építő). Megkapja a specet és a diffet. Ellenőriz: elfogadási feltételek, tesztek/lint/build, UI esetén `bongeszo-szemek`. Kimenet: hibalista súlyosság szerint, reprodukcióval.
5. **Javítás** (főmodell vagy célzott subagent). Csak a talált hibák. Utána újra 4. lépés. **Max. 3 kör**; ha utána sem tiszta, állj meg, és mondd el, mi blokkol.

## Subagent-típusok
- Ha nincs saját típus (felhős munkamenet): `general-purpose` + `model` (`haiku` keresés/olvasás, `sonnet` ellenőrzés), a megbízás első mondata nevezze meg a szerepet („Te vagy az ellenőrző…”).
- Max. 5 subagent egy feladatra. Ugyanazt a fájlt ne írja két bot egyszerre.

## Kimenet
- A felhasználónak: mi készült, melyik elfogadási feltétel teljesült (mérve), mi maradt nyitva.
- Utána: `github-eles` – az ellenőrzés zöld eredménye a kapu része.
