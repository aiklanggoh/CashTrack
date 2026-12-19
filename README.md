# SpendTrack — card spending & budget tracker with an iOS widget

A minimal iOS app + WidgetKit extension that tracks card spending against a
monthly budget. The widget shows % of budget used, remaining amount, and top
spending categories, and refreshes the moment you log a purchase.

> **No Claude app on your iPhone is required.** The widget is just an extension
> bundled inside the SpendTrack app. Everything below uses only Apple tooling.

---

## What it does

- **App** — log card purchases (amount, category, date, note), set a monthly
  budget and per-category limits. Swipe/context-menu a transaction to delete it.
- **Widget** — small / medium / large. Circular % ring, spent vs. remaining,
  category breakdown. Data lives in an **App Group** (`group.com.spendtrack.shared`),
  so the widget reads exactly what the app writes.
- **Shortcuts** — an App Intent (`Log Card Expense`) lets a Shortcut or the
  Action button log a purchase in one tap: `Log RM 12.50 → Food`. The widget
  updates instantly.

## Why manual entry?

Apple does **not** allow third-party apps to read the transaction history of the
payment cards in Wallet (`PassKit` only handles passes you *add*, not card
transactions). There is no public API, no Shortcut action, and it's a deliberate
sandbox restriction. So the realistic, honest MVP is:

- **Manual + Shortcuts** (what this project ships) — every purchase is a 1–2 tap
  log via the app or a Shortcut.
- **Bank/issuer API** (Plaid, TrueLayer, Yapily, or your bank's developer portal)
  — the *only* genuinely automatic route, but it depends entirely on whether
  your bank/card issuer exposes an API. This project leaves a clean slot to add
  one later without touching the widget.

---

## Build it (3 options)

### Option A — Local, free Xcode (easiest)
1. Install **Xcode** free from the App Store.
2. Open `SpendTrack.xcodeproj` in Xcode.
3. Sign in with your **free personal Apple ID** (Settings → General → Device
   Management on the phone; a free account sideloads to your own device).
4. In the Signing & Capabilities tab, pick your **Team**. The widget target's
   bundle ID is `com.spendtrack.app.widget` — keep the app + widget team the same.
5. Plug in your iPhone, select it, press **Run**.

### Option B — Cloud build via GitHub Actions (this repo's default)
1. Push this project to a GitHub repo. (You'll need to `gh auth login`.)
2. **If you want it signed and installable**, set repo secrets:
   - `APPLE_ID`, `APPLE_TEAM_ID`, `APPLE_PASSWORD` (app-specific password)
   - `CERTIFICATE_P12_BASE64`, `CERTIFICATE_P12_PASSWORD` (an Apple Distribution
     cert exported as `.p12` — from a paid Apple Developer account; a free
     account can't create an archive/distribution cert for device install).
   Without these, the workflow still builds **unsigned** — it proves the code
   compiles, but the app can't be installed on a real phone.
3. Run the **Build SpendTrack IPA** workflow (Actions → Run workflow).
4. Download the artifact (`SpendTrack.ipa`), then sideload:
   - **Xcode** → Devices & Simulators → drag the `.ipa` onto your device, or
   - **AltStore** / **Sideloadly** (free).

### Option C — Build on this Mac
Install full Xcode (not just Command Line Tools), then follow Option A. The
project is already generated — no manual project setup.

---

## Files

```
SpendTrack/
  App/            App target: entry point, list, add, budgets
  Shared/         Models, App Group store, shared UI (ProgressRing)
  Widget/         WidgetKit extension + LogExpenseIntent (Shortcuts)
project.yml       XcodeGen spec → regenerate the .xcodeproj anytime
.github/workflows/build-ipa.yml   Cloud build
```

Regenerate the project after adding/removing files:
```bash
brew install xcodegen   # if needed
xcodegen generate
```

---

## Widget setup on your phone

1. Long-press the home screen → **+** (top-left).
2. Search **SpendTrack** → choose size → **Add Widget**.
3. The widget shows `0%` / "No budget set" until you set a budget in the app.

## Shortcuts setup (optional, one-tap logging)

1. Open the **Shortcuts** app → **+** → **Add Action**.
2. Search **"Log Card Expense"** → add it.
3. Set Amount / Category / Note.
4. (Optional) Add it to your **Action Button** or a Home Screen icon.

---

## Notes & limits

- App Group: `group.com.spendtrack.shared` — must match in **both** entitlements
  files and in the project. Both targets already use it.
- Currency symbol defaults to `RM`. Change it in `SpendStore` / `BudgetView` if
  you track a different currency.
- Data is stored **locally** in the App Group container (JSON). It never leaves
  your phone. No account, no cloud sync (iCloud would be a future step).
- Minimum iOS 17 (needed for `@Observable`, `containerBackground(for:)`, and
  the App Intents pattern).
