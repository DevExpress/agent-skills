# Visual Check

**When you need to:** Prove that a DevExtreme page really renders and works: serve it, take a headless screenshot, read the browser console, and exercise the main interactions. Applies to Angular, React, Vue, jQuery, and ASP.NET Core Controls.

## Overview

A passing build or a 200 response does not prove a control appears. A missing theme import, a script-order mistake, a license problem, or a runtime exception all build cleanly. Run this check after setup and after any change that affects rendering, and report what it found.

The procedure is framework-neutral: only the way to serve the app differs. If the session has a browser tool, use it for the same steps. Otherwise use the headless script below. Do not add Playwright (or any test dependency) to the user's project; install it in the scratchpad or a temp folder.

## 1. Serve the app

Start the server in the background, wait until the port answers, and stop it when the check is done.

| Framework | Serve command | Default URL |
|---|---|---|
| React / Vue (Vite) | `npm run dev` (or `npm run build` then `npm run preview`) | `http://localhost:5173` |
| Angular | `npx ng serve` | `http://localhost:4200` |
| jQuery (static) | `npx http-server -p 8080` from the page folder | `http://localhost:8080` |
| ASP.NET Core | `dotnet run` (rebuild first; see [aspnet-core-setup.md](aspnet-core-setup.md)) | URL printed at startup |

Read the actual URL from the server output instead of assuming the default; ports shift when they are busy. Do not open `file://` pages for module-based apps. Stop the server afterwards (ASP.NET Core locks its output files while running).

## 2. Run the headless check

Use installed Chrome or Edge through `playwright-core`, so no browser download is needed.

```text
cd <scratchpad>/visual-check
npm init -y
npm install playwright-core
```

Save as `check.mjs` in that folder:

```js
import { chromium } from 'playwright-core';

const url = process.argv[2];
const out = process.argv[3] ?? 'shot';
const problems = [];

// Try installed Edge, then Chrome.
let browser;
for (const channel of ['msedge', 'chrome']) {
  try { browser = await chromium.launch({ channel }); break; } catch {}
}
if (!browser) { console.error('No Chrome/Edge available: visual check NOT done'); process.exit(2); }

for (const [name, viewport] of [['desktop', { width: 1440, height: 900 }], ['mobile', { width: 390, height: 844 }]]) {
  const page = await browser.newPage({ viewport });
  page.on('console', (m) => ['error', 'warning'].includes(m.type()) && problems.push(`[${name} console.${m.type()}] ${m.text()}`));
  page.on('pageerror', (e) => problems.push(`[${name} pageerror] ${e.message}`));
  page.on('requestfailed', (r) => problems.push(`[${name} requestfailed] ${r.url()}`));
  page.on('response', (r) => r.status() >= 400 && problems.push(`[${name} ${r.status()}] ${r.url()}`));

  await page.goto(url, { waitUntil: 'networkidle' });
  const widgets = await page.locator('.dx-widget').count();
  if (!widgets) problems.push(`[${name}] no .dx-widget elements rendered`);
  await page.screenshot({ path: `${out}-${name}.png`, fullPage: true });
  console.log(`${name}: ${widgets} DevExtreme widgets, screenshot ${out}-${name}.png`);
  await page.close();
}

await browser.close();
console.log(problems.length ? `PROBLEMS:\n${problems.join('\n')}` : 'Console clean, no failed requests.');
process.exit(problems.length ? 1 : 0);
```

Run `node check.mjs http://localhost:PORT/ shot`, then **open the PNGs and look at them**. A file that exists is not evidence; check for unstyled controls (plain browser buttons or inputs), overlapping or clipped content, missing icons, and mobile overflow.

## 3. Read the findings

Treat these as failures to fix or report, not noise:

- **License message or orange "For evaluation purposes only" banner:** not a code bug. Follow [licensing.md](licensing.md) and tell the developer.
- **404 on theme CSS, icon fonts (`.woff2`), or scripts:** wrong import path or script order.
- **Controls render as plain HTML (no `dx-` styling):** theme CSS not imported or loaded after the components.
- **`E1035 - The editor cannot be created`:** an editor type used by name (for example `editorType="dxTextArea"` in a Form, or a column or item `editorType`) was never imported, so it is not registered. Import its module (React/Vue: `import 'devextreme/ui/text_area'`; the same applies to other editors) or use the framework's component directly. The build does not catch this, and the field silently disappears from the page, which is why the screenshot matters.
- **`pageerror` or console errors:** read the first one; later errors are often consequences.
- **Zero `.dx-widget` elements:** scripts missing or failing before initialization (jQuery: the initializer never ran; ASP.NET Core: scripts not in `<head>`).

Ignore only warnings you can name and justify, and say so in the report. Two are expected in development:

- `W0019` / `W0021` license warnings, while no key is registered (report them; see [licensing.md](licensing.md)).
- "You are running production build of Inferno in development mode": a harmless dev-server notice from DevExtreme's renderer that disappears in a production build.

## 4. Exercise the interactions

Static rendering is not enough. Extend the script (or drive the browser tool) to do the page's main flow, then re-read the console for new errors:

- Click each primary button, menu item, and navigation link; confirm the visible result. For the setup sample, click "Ready" and confirm the button now reads "Clicked" (`await page.getByRole('button', { name: 'Ready' }).click(); await page.getByRole('button', { name: 'Clicked' }).waitFor({ timeout: 5000 });`, or a text check in the browser tool). Clicking a control that has no handler doesn't count as an interaction check; report it as unverified rather than as passed.
- Switch tabs; open a dropdown, popup, or date picker and pick a value.
- Submit any form once empty (validation messages must appear) and once valid (success path must run).
- For data components, confirm rows or items appear and that sorting, filtering, or paging responds.

Prefer role and text selectors (`page.getByRole('button', { name: 'Send' })`, `page.getByText(...)`) over generated `dx-` class names, and take a screenshot after the step that matters. DevExtreme editors keep the real `<input>` inside a `.dx-texteditor`; use `page.locator('.dx-texteditor-input').nth(i)` or the field label when there is no accessible name.

## 5. Report

State what was actually checked: URL, viewports, screenshot paths, the console result, and which interactions were exercised. If no headless browser could be started, say that the visual check was not done and why; never imply it passed.

## Sources

- [Playwright: browsers and channels](https://playwright.dev/docs/browsers#google-chrome--microsoft-edge)
- [Headless Chrome](https://developer.chrome.com/docs/chromium/headless)
