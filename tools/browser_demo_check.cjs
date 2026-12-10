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
    const initialBox = await canvas.boundingBox();
    if (!initialBox || initialBox.width < 250 || initialBox.height < 500) throw new Error(`Unexpected game canvas bounds: ${JSON.stringify(initialBox)}`);
    // Godot keeps the 720x1280 game viewport aspect ratio inside the browser's
    // wider 390x844 canvas. The unused top/bottom bands are letterbox space;
    // a raw canvas-relative click lands above the actual game UI.
    const gameBox = box => {
      const scale = Math.min(box.width / 720, box.height / 1280);
      const width = 720 * scale;
      const height = 1280 * scale;
      return { x: box.x + (box.width - width) / 2, y: box.y + (box.height - height) / 2, width, height };
    };
    const canvasBox = async () => {
      const current = await canvas.boundingBox();
      if (!current) throw new Error('Game canvas disappeared');
      return current;
    };
    const click = async (x, y) => {
      const box = gameBox(await canvasBox());
      await page.mouse.click(box.x + box.width * x, box.y + box.height * y);
    };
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
      const buttonHistory = [];
      for (let attempt = 0; attempt < 24; attempt++) {
        const button = await page.evaluate(label => window.__BURAI_STATE?.buttons?.find(item => item.text === label), text);
        if (!button) {
          // Page transitions rebuild Godot controls over deferred frames. The
          // page state can be published before the new control tree is ready.
          const state = await page.evaluate(() => window.__BURAI_STATE);
          buttonHistory.push({ page: state?.page, buttons: state?.buttons?.map(item => item.text) ?? [] });
          await wait(100);
          continue;
        }
        const box = await canvasBox();
        buttonHistory.push({ visible: button.visible, x: button.x, y: button.y });
        // Buttons near the bottom edge are still inside the 720x1280 Godot
        // viewport. The result page's return control is centered at y=0.964;
        // excluding the last 4% made the runner scroll forever at its limit.
        if (button.visible && button.y >= 0.01 && button.y <= 0.99) {
          await click(button.x, button.y);
          // Canvas input can be delayed while Godot Web processes a resize or
          // the previous scene is being freed. Confirm that the real game has
          // removed/replaced this control before continuing; retry the same
          // visible control if no UI transition occurred.
          await wait(700);
          let stillPublished = await page.evaluate(label => window.__BURAI_STATE?.buttons?.some(item => item.text === label), text);
          if (stillPublished) {
            const tapBox = gameBox(await canvasBox());
            await page.touchscreen.tap(tapBox.x + tapBox.width * button.x, tapBox.y + tapBox.height * button.y);
            await wait(700);
            stillPublished = await page.evaluate(label => window.__BURAI_STATE?.buttons?.some(item => item.text === label), text);
          }
          if (!stillPublished) return;
        }
        // Scroll over the center of the actual canvas so Godot's ScrollContainer
        // receives the wheel event, then re-read the button's viewport position.
        const scrollBox = await canvasBox();
        await page.mouse.move(scrollBox.x + scrollBox.width * 0.5, scrollBox.y + scrollBox.height * 0.72);
        await page.mouse.wheel(0, button.y > 0.50 ? 260 : -260);
        await wait(180);
      }
      const state = await page.evaluate(() => window.__BURAI_STATE);
      throw new Error(`Game button did not become tappable: ${text}; recent=${JSON.stringify(buttonHistory.slice(-6))}; state=${JSON.stringify(state)}`);
    };
    const tapButton = async text => {
      const button = await page.evaluate(label => window.__BURAI_STATE?.buttons?.find(item => item.text === label), text);
      if (!button || !button.visible) throw new Error(`Game button is not visible: ${text}`);
      await click(button.x, button.y);
      await wait(150);
    };

    // Entry screen's first two controls are the wooden and lethal bout buttons.
    await clickButton('木刀戦を見る');
    await waitState(() => window.__BURAI_STATE?.page === 'fight' && window.__BURAI_STATE?.scenario === 'standard', 'wooden fight from entry');
    await waitState(() => window.__BURAI_STATE?.arena_3d === true, 'real 3D arena from entry');
    await capture('wooden-guard');
    await capture('bokken-guard');
    await capture('combat-3d-overview');
    await capture('combat-3d-guard');
    await waitState(() => window.__BURAI_STATE?.fighters?.some(f => f.pose === 'advance'), 'wooden footwork');
    await capture('combat-3d-footwork');
    await waitState(() => window.__BURAI_STATE?.elapsed >= 1.5, 'wooden exchange time');
    await waitState(() => window.__BURAI_STATE?.events?.some(e => /空を切る|木刀が触れる|退く|払い|斬り|突き/.test(e.text)), 'visible wooden exchange');
    await capture('wooden-exchange');
    await capture('combat-3d-attack-impact');
    await waitState(() => window.__BURAI_STATE?.page === 'result' && window.__BURAI_STATE?.ended, 'wooden finish', 120000);
    await capture('wooden-finish');
    await capture('bokken-finish');
    await capture('combat-3d-finish');
    // The rematch button is visible at the end of the result panel. Scroll only
    // after the rematch finishes; scrolling first moves the entry button into
    // the same screen coordinate and used to send the test back to the intro.
    await clickButton('再戦する');
    await waitState(() => window.__BURAI_STATE?.page === 'fight' && window.__BURAI_STATE?.scenario === 'standard' && window.__BURAI_STATE?.elapsed < 1, 'wooden rematch');
    await capture('rematch');
    await capture('combat-3d-rematch');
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
    // The arm scenario must reach its natural FightSim finish in a reasonable
    // browser session even when software rendering slows the page. This uses
    // the visible in-game speed control through the normal canvas input path.
    await tapButton('4×');
    await waitState(() => window.__BURAI_STATE?.injury === '片手持ち', 'one-handed injury transition');
    await capture('arm-one-handed-transition');
    await capture('arm-injury-one-hand');
    await capture('combat-3d-arm-transition');
    await waitState(() => window.__BURAI_STATE?.page === 'result' && window.__BURAI_STATE?.ended, 'arm injury finish', 240000);
    await capture('arm-finish');
    if (errors.length) throw new Error(`Browser errors: ${errors.join('; ')}`);
    console.log('BURAI_BROWSER_DEMO_PASS: entry, wooden, lethal, rematch, return, arm transition');
  } finally {
    if (browser) await browser.close();
    server.kill('SIGTERM');
  }
})().catch(error => { console.error(error); process.exitCode = 1; });
