# JustNumbers cabinet-ledger redesign

## Design direction

The selected direction is a modern private ledger with the organizational feel of a records cabinet: calm, tactile, substantial, and deliberately less glossy than a conventional fintech dashboard. The implementation keeps the existing Flutter runtime, local database, encryption, application lock, encrypted backup, and private device-to-device sync architecture intact.

## Shared visual tokens

| Token | Value | Use |
| --- | --- | --- |
| ink | #17251F | Primary text |
| forest | #174B38 | Primary action and positive structure |
| forestDeep | #0D3327 | Navigation and combined-balance anchor |
| mint | #DDE7D7 | Icon wells and selected support surfaces |
| paper | #F2EEE5 | Recessed application canvas |
| parchment | #FFFCF5 | Raised ledger surfaces |
| surfaceLow | #E9E4D9 | Inset/empty states |
| line | #D8CFBE | Warm hairline borders |
| muted | #687168 | Secondary copy |
| clay | #9B5038 | Expense/error state |
| bronze | #B58A42 | Restrained indexing and selection detail |
| transferColor | #496A78 | Transfer state |

Spacing follows a 4px base rhythm, with primary layout gaps of 12, 14, 18, and 24px. Main cards use a 12px radius; controls use 9–12px. Elevation is expressed as recessed canvas, raised ledger card, and stronger balance/action surface.

## Shared components

- LedgerNavigation: desktop cabinet sidebar and compact drawer
- TopBar: shared page title, lock action, and context-aware add action
- PageBody: centered responsive scroll canvas
- SectionCard: reusable parchment ledger panel with eyebrow and trailing control
- LedgerEyebrow: section/index label
- LedgerIcon: consistent accessible icon well
- BrandMark: local-ledger book mark
- EmptyState: calm shared zero-data treatment
- InfoBanner: shared privacy/information surface
- FactCard: reusable reporting summary drawer
- BalanceAnchor, MetricDrawer, AccountBalanceRow, and compact EntryTile: selected Home composition

## Screens updated

- Home: fully rebuilt to the selected asymmetric cabinet-ledger layout
- Transactions: shared controls, ledger surface, compact transaction rows, and deletion behavior preserved
- Recurring: shared information and ledger surfaces
- Loans: shared calculator inputs, result panels, and schedule surface
- Reports: tactile summary drawers and category ledger
- Accounts: parchment account cards and neutral type glyphs
- Sync: shared surface, control, dialog, and status styling; encrypted LAN behavior unchanged
- Settings: shared privacy, security, backup, and local-data surfaces
- Security setup, recovery confirmation, unlock, privacy shield, and security settings: migrated through the same theme
- Account/transaction dialogs and destructive confirmations: migrated through the global theme

No requested screen remains pending.

## Accessibility and responsive behavior

- Desktop sidebar becomes a full navigation drawer below 900px.
- Every destination remains reachable at compact widths.
- Financial grids stack below their content thresholds.
- Primary controls use practical 44px minimum targets.
- Navigation exposes semantic selected and button state.
- Long names and values truncate instead of overflowing.
- Strong forest/parchment contrast is paired with icons and text; state is not color-only.
- Existing privacy shield and locked-screen tests continue to ensure financial details are absent while locked.

## Verified resolutions

- 1440 × 1024: full selected Home composition
- 1280 × 800: compact desktop composition
- 720 × 900: mobile/tablet-style drawer and destination navigation

## Screenshots

- .docs/screenshots/home-option-3-1440x1024.png
- .docs/screenshots/home-option-3-1280x800.png
- .docs/screenshots/navigation-drawer-720x900.png
- .docs/screenshots/design-comparison-pass-1.png
- .docs/screenshots/design-comparison-dashboard.png
- .docs/screenshots/design-comparison-ledgers.png

## Intentional limitations

The implementation omits literal brass drawer hardware and third-party bank logos from the generated concept. Bronze is retained as a restrained UI accent, and neutral account-type icons keep the app trademark-free and consistent for user-created accounts. No network font, analytics, cloud design service, or new remote dependency was introduced.