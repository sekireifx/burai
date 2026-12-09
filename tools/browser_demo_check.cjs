// Real Chromium check for the Godot Web build. Run after `./tools/export_web.sh`.
// No game state or canvas rendering is mocked; controls are clicked in the visible app.
const { chromium } = require('/home/burai-dev/.local/share/burai-runner/node_modules/playwright');
const { spawn } = require('node:child_process');
const fs = require('node:fs');
const path = require('node:path');

const root = path.resolve(__dirname, '..');
const shots = path.join(root, 'docs', 'screenshots');
fs.mkdirSync(shots, { recursive: true });
const server = spawn('python3', ['-m', 'http.server', '8765', '--directory', path.join(root, 'build')], { stdio: 'ignore' });
const wait = ms => new Promise(resolve => setTimeout(resolve, ms));

(async () => {
  let browser;
  try {
    await wait(500);
    browser = await chromium.launch({ headless: true, args: ['--no-sandbox'] });
    const page = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1, isMobile: true, hasTouch: true });
    const errors = [];
    page.on('pageerror', error => errors.push(error.message));
    await page.goto('http://127.0.0.1:8765', { waitUntil: 'domcontentloaded', timeout: 15000 });
    await page.locator('canvas').waitFor({ state: 'visible', timeout: 30000 });
    await page.waitForFunction(() => window.__BURAI_STATE?.page === 'intro', null, { timeout: 30000 });
    const canvas = page.locator('canvas');
    const box = await canvas.boundingBox();
    if (!box || box.width < 250 || box.height < 500) throw new Error(`Unexpected game canvas bounds: ${JSON.stringify(box)}`);
    const click = async (x, y) => page.touchscreen.tap(box.x + box.width * x, box.y + box.height * y);
    const waitState = async (predicate, description, timeout = 60000) => {
      try { await page.waitForFunction(predicate, null, { timeout }); }
      catch { throw new Error(`Timed out waiting for ${description}; state=${JSON.stringify(await page.evaluate(() => window.__BURAI_STATE))}`); }
    };
    const capture = async name => {
      const file = path.join(shots, `${name}.png`);
      await page.screenshot({ path: file });
      if (fs.statSync(file).size < 12000) throw new Error(`Screenshot appears empty: ${name}`);
    };
    const clickButton = async text => {
      for (let attempt = 0; attempt < 24; attempt++) {
        const button = await page.evaluate(label => window.__BURAI_STATE?.buttons?.find(item => item.text === label), text);
        if (!button) throw new Error(`Game button not published: ${text}; state=${JSON.stringify(await page.evaluate(() => window.__BURAI_STATE))}`);
        if (button.visible && button.y >= 0.10 && button.y <= 0.92) {
          await click(button.x, button.y);
          return;
        }
        await page.mouse.move(box.x + box.width * 0.9, box.y + box.height * 0.82);
        await page.mouse.wheel(0, button.y > 0.92 ? 280 : -280);
        await wait(160);
      }
      throw new Error(`Game button never entered the visible tap area: ${text}`);
    };

    // Entry screen's first two controls are the wooden and lethal bout buttons.
    await clickButton('木刀戦を見る');
    await waitState(() => window.__BURAI_STATE?.page === 'fight' && window.__BURAI_STATE?.scenario === 'standard', 'wooden fight from entry');
    await capture('wooden-guard');
    await waitState(() => window.__BURAI_STATE?.elapsed >= 1.5, 'wooden exchange time');
    await waitState(() => window.__BURAI_STATE?.events?.some(e => /空を切る|木刀が触れる|退く|払い|斬り|突き/.test(e.text)), 'visible wooden exchange');
    await capture('wooden-exchange');
    await waitState(() => window.__BURAI_STATE?.page === 'result' && window.__BURAI_STATE?.ended, 'wooden finish', 120000);
    await capture('wooden-finish');
    // The rematch button is visible at the end of the result panel. Scroll only
    // after the rematch finishes; scrolling first moves the entry button into
    // the same screen coordinate and used to send the test back to the intro.
    await clickButton('再戦する');
    await waitState(() => window.__BURAI_STATE?.page === 'fight' && window.__BURAI_STATE?.scenario === 'standard' && window.__BURAI_STATE?.elapsed < 1, 'wooden rematch');
    await waitState(() => window.__BURAI_STATE?.page === 'result' && window.__BURAI_STATE?.ended, 'wooden rematch finish', 120000);
    await clickButton('入口に戻る');
    await waitState(() => window.__BURAI_STATE?.page === 'intro', 'wooden return to entry');

    await waitState(() => window.__BURAI_STATE?.page === 'intro', 'entry after return');
    await clickButton('真剣勝負を見る');
    await waitState(() => window.__BURAI_STATE?.page === 'fight' && window.__BURAI_STATE?.scenario === 'first_blood', 'lethal bout from entry');
    await capture('shinken-guard');
    await waitState(() => window.__BURAI_STATE?.page === 'fight' && window.__BURAI_STATE?.elapsed >= 1 && window.__BURAI_STATE?.fighters?.some(f => ['windup', 'strike'].includes(f.phase)), 'lethal attack preparation');
    await capture('shinken-exchange');
    await waitState(() => window.__BURAI_STATE?.events?.some(e => /初太刀決着/.test(e.text)), 'lethal exchange');
    await waitState(() => window.__BURAI_STATE?.page === 'result' && window.__BURAI_STATE?.ended, 'lethal finish', 120000);
    await capture('shinken-finish');
    await clickButton('再戦する');
    await waitState(() => window.__BURAI_STATE?.page === 'fight' && window.__BURAI_STATE?.scenario === 'first_blood' && window.__BURAI_STATE?.elapsed < 1, 'lethal rematch');
    await waitState(() => window.__BURAI_STATE?.page === 'result' && window.__BURAI_STATE?.ended, 'lethal rematch finish', 120000);
    await clickButton('入口に戻る');
    await waitState(() => window.__BURAI_STATE?.page === 'intro', 'lethal return to entry');

    await waitState(() => window.__BURAI_STATE?.page === 'intro', 'entry after return');
    await clickButton('腕負傷の確認戦を見る');
    await waitState(() => window.__BURAI_STATE?.page === 'fight' && window.__BURAI_STATE?.scenario === 'arm_wound', 'arm injury bout from entry');
    await capture('arm-two-handed');
    await waitState(() => window.__BURAI_STATE?.injury === '片手持ち', 'one-handed injury transition');
    await capture('arm-one-handed-transition');
    await waitState(() => window.__BURAI_STATE?.page === 'result' && window.__BURAI_STATE?.ended, 'arm injury finish', 120000);
    await capture('arm-finish');
    if (errors.length) throw new Error(`Browser errors: ${errors.join('; ')}`);
    console.log('BURAI_BROWSER_DEMO_PASS: entry, wooden, lethal, rematch, return, arm transition');
  } finally {
    if (browser) await browser.close();
    server.kill('SIGTERM');
  }
})().catch(error => { console.error(error); process.exitCode = 1; });
