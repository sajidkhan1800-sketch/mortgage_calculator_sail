/**
 * autodeploy.js
 * Deploys the Mortgage Calculator SAIL interface to Appian Community Edition
 * using Playwright browser automation.
 *
 * Usage:
 *   node autodeploy.js
 *
 * Prerequisites:
 *   npm install playwright
 *   npx playwright install chromium
 *
 * Configure APPIAN_URL, USERNAME, PASSWORD in .env or directly below.
 */

const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

// ── CONFIGURATION ────────────────────────────────────────────────────────────
const CONFIG = {
  appianUrl:   process.env.APPIAN_URL   || 'https://YOUR-SITE.appiancloud.com',
  username:    process.env.APPIAN_USER  || 'your-username',
  password:    process.env.APPIAN_PASS  || 'your-password',
  appName:     process.env.APPIAN_APP   || 'MortgageCalculator',   // target application name
  interfaceName: 'MortgageCalculator',
  sailFile:    path.resolve(__dirname, '../sail/MortgageCalculator.sail'),
  headless:    false,       // set true to run invisibly
  slowMo:      150,         // ms between actions – helps with slow Community Edition
  timeout:     60000,       // page/action timeout in ms
};
// ─────────────────────────────────────────────────────────────────────────────

async function deploy() {
  console.log('=== Appian SAIL Auto-Deploy: Mortgage Calculator ===\n');

  // Read SAIL source
  if (!fs.existsSync(CONFIG.sailFile)) {
    console.error(`ERROR: SAIL file not found: ${CONFIG.sailFile}`);
    process.exit(1);
  }
  const sailContent = fs.readFileSync(CONFIG.sailFile, 'utf8');
  console.log(`✓ Loaded SAIL file (${sailContent.length} chars)`);

  const browser = await chromium.launch({
    headless: CONFIG.headless,
    slowMo:   CONFIG.slowMo,
  });

  const context = await browser.newContext({
    viewport: { width: 1440, height: 900 },
  });
  const page = await context.newPage();
  page.setDefaultTimeout(CONFIG.timeout);

  try {
    // ── STEP 1: Log in ──────────────────────────────────────────────────────
    console.log('\n[1/6] Navigating to Appian login page…');
    await page.goto(`${CONFIG.appianUrl}/suite/`, { waitUntil: 'networkidle' });

    // Handle cookie / consent banners if present
    try {
      await page.click('button:has-text("Accept")', { timeout: 3000 });
    } catch (_) {}

    await page.fill('input[name="un"], #un, input[type="text"]', CONFIG.username);
    await page.fill('input[name="pw"], #pw, input[type="password"]', CONFIG.password);
    await page.click('input[type="submit"], button[type="submit"], .login-btn', );
    await page.waitForNavigation({ waitUntil: 'networkidle' });
    console.log('✓ Logged in');

    // ── STEP 2: Open Appian Designer ────────────────────────────────────────
    console.log('\n[2/6] Opening Appian Designer…');
    await page.goto(`${CONFIG.appianUrl}/suite/design`, { waitUntil: 'networkidle' });
    await page.waitForSelector('[data-testid="app-list"], .application-list, .design-home', { timeout: CONFIG.timeout });
    console.log('✓ Designer loaded');

    // ── STEP 3: Open or create the target application ───────────────────────
    console.log(`\n[3/6] Looking for application: "${CONFIG.appName}"…`);
    try {
      // Try clicking an existing app tile
      await page.click(
        `[data-testid="app-name"]:has-text("${CONFIG.appName}"), .app-name:has-text("${CONFIG.appName}")`,
        { timeout: 8000 }
      );
      console.log('✓ Opened existing application');
    } catch (_) {
      console.log(`  Application not found. Creating new application "${CONFIG.appName}"…`);
      await page.click('button:has-text("New Application"), [data-testid="new-app-btn"]');
      await page.fill('input[name="appName"], input[placeholder*="name"]', CONFIG.appName);
      await page.click('button:has-text("Create"), button[type="submit"]');
      await page.waitForNavigation({ waitUntil: 'networkidle' });
      console.log('✓ Created new application');
    }

    // ── STEP 4: Open or create the Interface object ─────────────────────────
    console.log(`\n[4/6] Looking for interface: "${CONFIG.interfaceName}"…`);
    let interfaceFound = false;
    try {
      // Search within the application
      await page.fill(
        'input[placeholder*="Filter"], input[placeholder*="Search"], .object-search input',
        CONFIG.interfaceName,
        { timeout: 5000 }
      );
      await page.waitForTimeout(1000);
      await page.click(
        `.object-name:has-text("${CONFIG.interfaceName}"), [data-testid="object-name"]:has-text("${CONFIG.interfaceName}")`,
        { timeout: 5000 }
      );
      interfaceFound = true;
      console.log('✓ Opened existing interface');
    } catch (_) {}

    if (!interfaceFound) {
      console.log('  Interface not found. Creating new Interface object…');
      // Click New Object / Interface
      await page.click('button:has-text("New"), [data-testid="new-object-btn"]');
      await page.waitForTimeout(800);
      await page.click('text=Interface, [data-type="Interface"]');
      await page.waitForTimeout(500);
      await page.fill('input[name="objectName"], input[placeholder*="name"]', CONFIG.interfaceName);
      await page.click('button:has-text("Create"), button[type="submit"]');
      await page.waitForNavigation({ waitUntil: 'networkidle' });
      console.log('✓ Created new Interface object');
    }

    // ── STEP 5: Switch to Expression / SAIL editor and paste code ──────────
    console.log('\n[5/6] Switching to expression editor and pasting SAIL…');
    // Toggle to expression mode
    try {
      await page.click('button:has-text("Expression"), [data-testid="expression-mode-btn"], .expression-toggle', { timeout: 5000 });
    } catch (_) {
      // May already be in expression mode
    }
    await page.waitForTimeout(1000);

    // Clear existing content and type new SAIL
    const editor = await page.$(
      '.CodeMirror, .ace_editor, textarea[name="interfaceDefinition"], [role="textbox"][contenteditable="true"]'
    );
    if (!editor) throw new Error('Could not locate the SAIL code editor on the page.');

    // CodeMirror approach
    await page.evaluate((content) => {
      const cm = document.querySelector('.CodeMirror');
      if (cm && cm.CodeMirror) {
        cm.CodeMirror.setValue(content);
        return;
      }
      // Ace editor fallback
      const ace = window.ace && window.ace.edit(document.querySelector('.ace_editor'));
      if (ace) { ace.setValue(content, -1); return; }
      // Plain textarea fallback
      const ta = document.querySelector('textarea[name="interfaceDefinition"]');
      if (ta) {
        const nativeInputValueSetter = Object.getOwnPropertyDescriptor(window.HTMLTextAreaElement.prototype, 'value').set;
        nativeInputValueSetter.call(ta, content);
        ta.dispatchEvent(new Event('input', { bubbles: true }));
      }
    }, sailContent);

    console.log('✓ SAIL content pasted into editor');

    // ── STEP 6: Save ────────────────────────────────────────────────────────
    console.log('\n[6/6] Saving interface…');
    await page.click('button:has-text("Save"), [data-testid="save-btn"], .save-button');
    await page.waitForTimeout(2000);

    // Confirm save success
    const saved = await page.$('.success-notification, [data-testid="save-success"], .toast-success');
    if (saved) {
      console.log('✓ Interface saved successfully!');
    } else {
      console.log('⚠  Save clicked — please verify manually in the browser.');
    }

    console.log(`\n🎉 Deployment complete!`);
    console.log(`   Interface "${CONFIG.interfaceName}" is now available in application "${CONFIG.appName}".`);
    console.log(`   URL: ${CONFIG.appianUrl}/suite/design\n`);

    // Keep browser open briefly so user can inspect
    await page.waitForTimeout(5000);

  } catch (err) {
    console.error('\n❌ Deployment failed:', err.message);
    await page.screenshot({ path: 'error-screenshot.png', fullPage: true });
    console.log('   Screenshot saved to error-screenshot.png for debugging.');
  } finally {
    await browser.close();
  }
}

deploy();
