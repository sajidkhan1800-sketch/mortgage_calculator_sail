# Mortgage Calculator — Appian SAIL Auto-Deploy

A fully-featured mortgage calculator built as an **Appian SAIL Interface**, with a
Playwright script that deploys it automatically into Appian Community Edition.

---

## What's Included

```
mortgage_calculator_sail/
├── sail/
│   └── MortgageCalculator.sail     ← SAIL interface source code
├── playwright/
│   └── autodeploy.js               ← Playwright deployment automation
├── package.json
├── .env.example                    ← Credentials template
├── deploy.bat                      ← One-click deploy (Windows)
└── README.md
```

---

## Calculator Features

- **Inputs**: Home price, down payment, interest rate, loan term (10/15/20/25/30 yr), annual property tax, annual home insurance
- **Outputs**:
  - Monthly P&I payment (principal + interest)
  - Total monthly payment (P&I + tax + insurance)
  - Total interest paid over the life of the loan
  - Down payment percentage
- **Amortization table**: First 12 months breakdown (month, payment, principal, interest, remaining balance)
- **Reset to Defaults** button
- All calculations done live with Appian `a!localVariables` — no backend, no database

---

## Prerequisites

| Requirement | Notes |
|---|---|
| Node.js ≥ 16 | https://nodejs.org/ |
| Appian Community Edition | https://community.appian.com/ |
| Appian login credentials | Username + password |

---

## Quick Start (Windows)

1. **Extract** the zip file to a folder of your choice.
2. **Double-click `deploy.bat`**.
3. On first run, `deploy.bat` will:
   - Copy `.env.example` → `.env` and open it in Notepad.
   - Fill in your `APPIAN_URL`, `APPIAN_USER`, `APPIAN_PASS` and save.
4. **Double-click `deploy.bat` again** — it will:
   - Install npm packages (`playwright`, `dotenv`)
   - Download Chromium
   - Launch a browser, log in to Appian, and create/update the interface

---

## Manual Deploy Steps

If you prefer to deploy manually without Playwright:

1. Log in to your Appian Community Edition site.
2. Navigate to **Appian Designer**.
3. Open or create an Application (e.g., `MortgageCalculator`).
4. Click **New Object → Interface**.
5. Name it `MortgageCalculator`.
6. Switch to **Expression Mode**.
7. Delete any placeholder content and **paste the entire contents** of `sail/MortgageCalculator.sail`.
8. Click **Save**.
9. To preview: click the **Preview** button (play icon) in the designer toolbar.

---

## Appian Community Edition Notes

- The Community Edition URL pattern is typically:
  `https://community.appiancloud.com/suite/` or a personal sub-domain.
- Ensure your user account has **Designer** or **Administrator** privileges.
- The auto-deploy script has `headless: false` by default so you can watch
  the browser actions. Set `headless: true` in `autodeploy.js` to run silently.
- If the deploy script stalls, check `error-screenshot.png` generated in the
  project root for a visual of where it stopped.

---

## Troubleshooting

| Issue | Fix |
|---|---|
| `node: not found` | Install Node.js and restart terminal |
| Login fails | Verify credentials in `.env`; check Appian URL includes `/suite/` |
| Editor not found | Appian may have updated its UI; see selector notes in `autodeploy.js` |
| Timeout errors | Increase `timeout` value in CONFIG section of `autodeploy.js` |
| SAIL validation error | Check Appian version compatibility; Community Edition may be 23.x+ |

---

## Customizing the SAIL

Open `sail/MortgageCalculator.sail` in any text editor:

- Change default values in the `a!localVariables` block (line ~6–11)
- Add PMI calculation: `local!pmi: if(local!downPayment / local!loanAmount < 0.20, local!principal * 0.005 / 12, 0)`
- Extend the amortization table from 12 to 360 months (change `enumerate(12)` to `enumerate(local!numPayments)`)
- Re-run `deploy.bat` to push changes to Appian

---

## License

MIT — free to use and modify.
