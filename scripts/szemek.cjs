#!/usr/bin/env node
// Szemek a böngészőhöz: megnyit egy oldalt, gyűjti a konzol- és oldalhibákat, a bukott
// hálózati kéréseket, a betöltési időket, és képernyőképet készít asztali + mobil nézetben.
// Használat: node scripts/szemek.cjs <URL vagy helyi fájl> [kimeneti-mappa]
// Kilépési kód: 0 = tiszta, 1 = konzolhiba / oldalhiba / bukott kérés, 2 = használati vagy indítási hiba.
'use strict';
const fs = require('fs');
const path = require('path');
const { pathToFileURL } = require('url');

let chromium, devices;
try {
  ({ chromium, devices } = require('playwright'));
} catch {
  console.error('A playwright nincs telepítve: npm i -D playwright && npx playwright install chromium');
  process.exit(2);
}

const [cel, kimenet = path.join(require('os').tmpdir(), 'szemek')] = process.argv.slice(2);
if (!cel) {
  console.error('Használat: node scripts/szemek.cjs <URL vagy helyi fájl> [kimeneti-mappa]');
  process.exit(2);
}
const url = /^[a-z]+:\/\//i.test(cel) ? cel : pathToFileURL(path.resolve(cel)).href;
fs.mkdirSync(kimenet, { recursive: true });

async function vizsgal(browser, nev, contextOpts) {
  const context = await browser.newContext(contextOpts);
  const page = await context.newPage();
  const konzol = [], oldalHibak = [], bukott = [];

  page.on('console', (m) => {
    if (m.type() === 'error' || m.type() === 'warning') konzol.push({ tipus: m.type(), szoveg: m.text().slice(0, 300) });
  });
  page.on('pageerror', (e) => oldalHibak.push(String(e.message || e).slice(0, 300)));
  page.on('requestfailed', (r) => bukott.push({ url: r.url(), ok: r.failure()?.errorText || 'ismeretlen' }));
  page.on('response', (r) => { if (r.status() >= 400) bukott.push({ url: r.url(), statusz: r.status() }); });

  let fo = null;
  try {
    const valasz = await page.goto(url, { waitUntil: 'load', timeout: 30000 });
    fo = valasz ? valasz.status() : null;
    await page.waitForLoadState('networkidle', { timeout: 5000 }).catch(() => {});
  } catch (e) {
    oldalHibak.push(`Betöltési hiba: ${e.message.split('\n')[0]}`);
  }

  const teljesitmeny = await page.evaluate(() => new Promise((resolve) => {
    const nav = performance.getEntriesByType('navigation')[0];
    const ered = nav ? {
      ttfb_ms: Math.round(nav.responseStart),
      dom_kesz_ms: Math.round(nav.domContentLoadedEventEnd),
      betoltes_ms: Math.round(nav.loadEventEnd),
    } : {};
    let lcp = null;
    try {
      new PerformanceObserver((l) => { const e = l.getEntries(); if (e.length) lcp = e[e.length - 1].startTime; })
        .observe({ type: 'largest-contentful-paint', buffered: true });
    } catch {}
    setTimeout(() => resolve({ ...ered, lcp_ms: lcp === null ? null : Math.round(lcp) }), 300);
  })).catch(() => ({}));

  const kep = path.join(kimenet, `${nev}.png`);
  await page.screenshot({ path: kep, fullPage: true }).catch((e) => oldalHibak.push(`Képernyőkép hiba: ${e.message}`));
  await context.close();
  return {
    statusz: fo,
    konzol_hibak: konzol.filter((k) => k.tipus === 'error'),
    konzol_figyelmeztetesek: konzol.filter((k) => k.tipus === 'warning'),
    oldal_hibak: oldalHibak,
    bukott_keresek: bukott,
    teljesitmeny,
    kepernyokep: kep,
  };
}

(async () => {
  let browser;
  try {
    browser = await chromium.launch();
  } catch (e) {
    console.error(`A böngésző nem indul: ${e.message.split('\n')[0]}\nTelepítsd: npx playwright install chromium`);
    process.exit(2);
  }
  const eredmeny = { url, nezetek: {} };
  try {
    eredmeny.nezetek.asztali = await vizsgal(browser, 'asztali', { viewport: { width: 1366, height: 800 } });
    eredmeny.nezetek.mobil = await vizsgal(browser, 'mobil', devices['iPhone 13'] || { viewport: { width: 390, height: 844 } });
  } finally {
    await browser.close();
  }
  const n = Object.values(eredmeny.nezetek);
  const db = (k) => n.reduce((s, v) => s + v[k].length, 0);
  eredmeny.osszegzes = {
    konzolhiba: db('konzol_hibak'),
    oldalhiba: db('oldal_hibak'),
    bukott_keres: db('bukott_keresek'),
    lcp_ms: eredmeny.nezetek.asztali.teljesitmeny.lcp_ms ?? null,
    tiszta: db('konzol_hibak') + db('oldal_hibak') + db('bukott_keresek') === 0,
  };
  console.log(JSON.stringify(eredmeny, null, 2));
  process.exit(eredmeny.osszegzes.tiszta ? 0 : 1);
})();
