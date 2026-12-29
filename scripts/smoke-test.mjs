import { spawn } from 'node:child_process';
import { setTimeout as delay } from 'node:timers/promises';
import { chromium } from 'playwright';

const server = spawn('npm', ['run', 'dev', '--', '--host', '127.0.0.1'], { stdio: 'ignore', shell: process.platform === 'win32' });
let browser;
try {
  let ready = false;
  for (let i = 0; i < 40; i++) {
    try { const r = await fetch('http://127.0.0.1:5173/Cyrus_the_great/'); if (r.ok) { ready = true; break; } } catch {}
    await delay(500);
  }
  if (!ready) throw new Error('Vite dev server did not become ready.');
  browser = await chromium.launch({ headless: true, args: ['--use-gl=swiftshader', '--enable-webgl', '--ignore-gpu-blocklist'] });
  const page = await browser.newPage({ viewport: { width: 1365, height: 768 } });
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  await page.goto('http://127.0.0.1:5173/Cyrus_the_great/', { waitUntil: 'domcontentloaded' });
  await page.getByRole('button', { name: /برای ورود کلیک کنید/ }).click();
  await page.getByRole('button', { name: 'شروع بازی' }).click();
  await page.getByRole('button', { name: /رد کردن/ }).click();
  const world = page.locator('[aria-label="محیط سه‌بعدی بازی"]');
  await world.waitFor({ state: 'visible' });
  await page.waitForFunction(() => document.querySelector('[aria-label="محیط سه‌بعدی بازی"]')?.getAttribute('data-webgl') === 'ready', null, { timeout: 15000 });
  await page.keyboard.press('Escape');
  await page.getByRole('button', { name: 'ذخیره‌ی سریع' }).click();
  const saved = await page.evaluate(() => Object.keys(localStorage).some(k => k === 'cyrus.kian.save.auto'));
  if (!saved) throw new Error('Autosave was not written to local storage.');
  await page.reload({ waitUntil: 'domcontentloaded' });
  await page.getByRole('button', { name: /برای ورود کلیک کنید/ }).click();
  await page.getByRole('button', { name: 'ادامه بازی' }).click();
  await page.locator('[aria-label="محیط سه‌بعدی بازی"]').waitFor({ state: 'visible' });
  if (errors.length) throw new Error('Browser errors: ' + errors.join(' | '));
  console.log('PASS: menu, chapter start, WebGL world, pause, local autosave, reload and continue.');
} finally {
  if (browser) await browser.close();
  server.kill();
}
