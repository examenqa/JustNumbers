# JustNumbers empty-dashboard design QA

- source visual truth path: `.docs/dashboard-empty-scroll-reference.png`
- implementation screenshot path: `test/goldens/home-empty-1266x682.png`
- full-view comparison: `.docs/screenshots/design-comparison-empty-scroll.png`
- viewport: 1266 × 682 CSS pixels
- source pixels: 1309 × 764, cropped at x=22/y=56 to the 1266 × 682 Flutter client
- implementation pixels: 1266 × 682
- devicePixelRatio: 1
- state: Home dashboard with no accounts and no transactions

## Findings

No actionable P0, P1, or P2 differences remain. The complete empty dashboard fits without vertical scrolling.

## Fidelity surfaces

- Fonts and typography: existing Segoe UI hierarchy and financial emphasis are preserved.
- Spacing and layout rhythm: the empty upper band is reduced from 336px to 206px; compact empty panels preserve breathing room while keeping both lower cards above the fold.
- Colors and visual tokens: forest, parchment, sage, clay, and bronze tokens are unchanged.
- Image and icon quality: native Material icons are rendered in the golden harness; no assets were replaced.
- Copy and content: all existing privacy, metric, transaction, and account copy is unchanged.

## Comparison history

1. Reported source — blocked
   - P2: the 336px upper card band pushed both empty-state panels below the 1266 × 682 viewport and created unnecessary scrolling.
2. First compact render — blocked
   - P0: the 204px metric column overflowed vertically by 2px.
   - Fix: increased the compact band to 206px.
3. Final render — passed
   - Evidence: `Scrollable.position.maxScrollExtent == 0`, both empty states are fully visible, and the reference/implementation comparison preserves the existing visual system.

## Verification

- Exact viewport regression test: passed.
- Full Flutter suite: 43 passed.
- Flutter analyzer: no errors or warnings; 25 existing informational lints remain.
- Windows debug build: passed.

Focused comparison was not needed because the scoped issue is overall vertical fit and every affected label, card edge, and empty state is legible in the normalized full-view comparison.

final result: passed
