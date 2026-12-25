# JustNumbers design QA

- source visual truth path: .docs/design-reference-option-3.png
- implementation screenshot path: .docs/screenshots/home-option-3-1440x1024.png
- full-view comparison: .docs/screenshots/design-comparison-pass-1.png
- focused dashboard comparison: .docs/screenshots/design-comparison-dashboard.png
- focused ledger comparison: .docs/screenshots/design-comparison-ledgers.png
- viewport: 1440 × 1024 CSS pixels
- source pixels: 1488 × 1058, normalized with contain-fit to 1440 × 1024
- implementation pixels: 1440 × 1024
- devicePixelRatio: 1
- state: seeded Home dashboard with five accounts and seven recent transactions

## Findings

No actionable P0, P1, or P2 differences remain.

- [P3] Decorative cabinet hardware is intentionally restrained
  - Location: metric cards, ledger panels, and sidebar.
  - Evidence: the selected mock uses literal brass drawer handles and hinges; the implementation uses a bronze selection rail, icon borders, and warm edge accents.
  - Impact: the app remains less skeuomorphic and more resilient across mobile and desktop while preserving the cabinet-ledger character.
  - Follow-up: generate and integrate a small platform-neutral index-tab asset only if the literal hardware metaphor becomes a product requirement.

- [P3] Account identity uses neutral type glyphs
  - Location: Account balances.
  - Evidence: the mock includes recognizable bank-logo treatments; the implementation uses Material account-type icons.
  - Impact: avoids third-party trademark imagery and keeps locally created/custom accounts visually coherent.
  - Follow-up: add user-selected account colors or locally stored icons in a future account-customization feature.

## Required fidelity surfaces

- Fonts and typography: Segoe UI with Roboto/Noto Sans fallback matches the humanist sans-serif direction. Display, section, body, eyebrow, and financial hierarchy are clear at both tested desktop sizes. Long labels truncate safely.
- Spacing and layout rhythm: the selected asymmetric 4:5 upper grid and 3:2 lower grid are preserved. Warm 12px radii, hairline borders, 12–24px gaps, inset canvas, raised cards, and stronger action/anchor elevation establish three depth levels.
- Colors and visual tokens: deep forest navigation/anchor, warm stone canvas, parchment surfaces, sage support, clay expense state, and restrained bronze accents map directly to the brief. No gradients, glassmorphism, or neon treatments are used.
- Image quality and asset fidelity: the target contains no required photographic content. Standard UI imagery uses Flutter Material icons rather than custom drawings, emoji, inline SVG, or placeholders. Trademark-like bank logos and ornamental hardware are intentionally not reproduced.
- Copy and content: privacy language remains direct and neutral. Existing sync, backup, security, and ledger terminology is preserved.

## Accessibility and interaction evidence

- 44px minimum primary control height and practical mobile drawer targets.
- Selected navigation exposes semantic selected/button state.
- Lock, Add entry, View all, drawer navigation, Accounts navigation, empty states, and existing forms remain interactive.
- Compact drawer flow was exercised at 720 × 900 and successfully navigated to Accounts.
- Existing lock/privacy widget tests continue to pass and expose no financial content while locked.
- Visible focus, hover, selected, error, and disabled colors come from the shared Material theme.
- Contrast is strong on forest/parchment surfaces; every status also has text and/or an icon.

## Comparison history

1. First render — blocked
   - Findings: P0 unbounded-height failure in the wide dashboard row; P2 drawer brand overflow.
   - Fixes: constrained the desktop dashboard band and made drawer branding responsive.

2. Second render — blocked
   - Findings: P2 navigation-label overflow and P2 15px balance-card vertical overflow.
   - Fixes: flex-constrained navigation labels and increased the dashboard band to 336px.

3. Third render — passed
   - Evidence: the 1440 × 1024 comparison plus focused dashboard and ledger boards show matching information architecture, hierarchy, palette, density, and component proportions.
   - Responsive evidence: 1280 × 800 Home and 720 × 900 open-drawer captures complete without overflow.

## Verification

- Primary interactions tested: open compact navigation drawer, select Accounts, verify Home Add entry action.
- Rendering errors: none in the final widget captures.
- Flutter analyzer: no errors or warnings; 25 existing informational lints remain.
- Full tests: 40 passed after adding three responsive design tests.
- Windows debug build: passed.
- Android debug APK build: passed.

## Implementation checklist

- [x] Shared tokenized theme
- [x] Responsive cabinet navigation
- [x] Selected asymmetric Home composition
- [x] Shared ledger surfaces on every screen
- [x] Security/setup/unlock theme migration
- [x] Desktop and compact interaction verification
- [x] Design comparison artifacts

## Follow-up polish

- Optional P3: user-configurable account colors/icons.
- Optional P3: a restrained generated bronze index-tab asset if stronger literal cabinet character is desired.

final result: passed