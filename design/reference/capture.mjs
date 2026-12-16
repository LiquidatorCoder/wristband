// Renders the approved web design and saves the reference pictures and measurements.
// Usage, from design/reference:  npm i playwright@1 && npx playwright install chromium && node capture.mjs [outDir]
// The test pages must exist first:  node ../src/build.mjs .. && node ../src/previews.mjs ..
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const out = path.resolve(process.argv[2] || here);
const pw = await import(process.env.PW || 'playwright');
const chromium = pw.chromium || pw.default.chromium;
const SCREENS = ['home', 'show', 'log-a-night', 'printed-band', 'you', 'year', 'welcome', 'make-your-pass', 'explore', 'pick-a-show', 'one-night', 'list'];
const browser = await chromium.launch(process.env.CHROME ? { executablePath: process.env.CHROME } : {});
const layout = {};

// Every element's box relative to the item, plus font and colour where it holds text.
function measure(el) {
  const o = el.getBoundingClientRect();
  const r = (n) => Math.round(n * 100) / 100;
  const skip = ['path', 'rect', 'circle', 'g'];
  const nodes = [...el.querySelectorAll('*')].filter((e) => !skip.includes(e.tagName.toLowerCase())).map((e) => {
    const q = e.getBoundingClientRect();
    const c = getComputedStyle(e);
    const own = [...e.childNodes].filter((n) => n.nodeType === 3).map((n) => n.data).join('').trim();
    const v = { el: e.tagName.toLowerCase(), cls: e.getAttribute('class') || undefined, x: r(q.x - o.x), y: r(q.y - o.y), w: r(q.width), h: r(q.height), text: own || e.value || undefined };
    if (v.text) { v.font = `${c.fontSize}/${c.lineHeight} ${c.fontFamily}`; v.color = c.color; }
    return v;
  });
  return { w: r(o.width), h: r(o.height), nodes };
}

for (const [theme, name] of [['light', 'day'], ['dark', 'night']]) {
  for (const dpr of [1, 2, 3]) {
    const dir = path.join(out, name, `${dpr}x`);
    fs.mkdirSync(dir, { recursive: true });
    const ctx = await browser.newContext({ viewport: { width: 900, height: 1000 }, deviceScaleFactor: dpr, reducedMotion: 'reduce' });
    // Fixed noise, so the stand-in "real photo" is the same on every run.
    await ctx.addInitScript(() => { let s = 1; Math.random = () => { s = (s * 16807) % 2147483647; return s / 2147483647; }; });
    for (const k of ['a', 'b', 'c', 'scr']) {
      const page = await ctx.newPage();
      page.on('pageerror', (e) => { console.error(k, theme, e.message); process.exitCode = 1; });
      await page.goto(pathToFileURL(path.join(here, '..', `test-${k}-${theme}.html`)).href);
      await page.evaluate(() => document.fonts.ready);
      await page.waitForTimeout(700);
      const items = [];
      if (k === 'scr') (await page.$$('.wb-phone')).forEach((e, i) => items.push([`screen-${SCREENS[i]}`, e]));
      else for (const e of await page.$$('[id^=r_]')) items.push([(await e.getAttribute('id')).slice(2), e]);
      for (const [id, e] of items) {
        await e.screenshot({ path: path.join(dir, `${id}.png`) });
        if (dpr === 1 && name === 'day') layout[id] = await e.evaluate(measure);
      }
      await page.close();
    }
    await ctx.close();
  }
}
fs.writeFileSync(path.join(out, 'layout.json'), JSON.stringify(layout, null, 1));
await browser.close();
console.log(Object.keys(layout).length, 'items measured');
