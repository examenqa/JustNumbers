# JustNumbers logo system

The **Ledger Mark** is an original geometric JN monogram built from three ascending financial-data bars. It is intentionally calm, heavy, and flat so it remains useful in financial software without resembling a bank, trading product, crypto product, password manager, or AI assistant.

## Selected concept

Concept D — Balanced N hybrid is the production mark. It keeps Concept C's clean ledger columns and adds a correctly descending, one-quarter-bar-width diagonal between only the middle and right columns.

| Concept | Bar recognition | JN recognition | 16 px clarity | Distinctiveness | Total |
| --- | ---: | ---: | ---: | ---: | ---: |
| A — Bar-first JN | 5 | 3 | 5 | 4 | 17 |
| B — Monogram-first JN | 3 | 5 | 2 | 4 | 14 |
| C — Ledger-column | 5 | 2 | 5 | 3 | 15 |
| D — Balanced N hybrid | 5 | 5 | 5 | 4 | **19** |

Concept B communicates the initials directly but its diagonal is too heavy at small sizes. Concept C is the purest ledger/chart silhouette but its N is too subtle. Concept A's rising bridge can read as an M-like graph. Concept D uses Concept C's columns with a much thinner, correctly oriented N diagonal at larger sizes, while its 16–32 px form returns to the clean three-column silhouette.

All three source concepts and their 256, 32, and 16 px renders remain in `concepts/`.

## Color tokens

- Ledger Forest: `#183B32`
- Ledger Cream: `#F3F0E6`
- Ledger Ochre: `#B98538`
- Monochrome Dark: `#1C2925`

The cream/forest pairing has strong contrast. Ochre is supplementary and must never carry meaning.

## Usage

- Use `justnumbers-mark.svg` for the primary tile.
- Use `justnumbers-mark-small.svg` at 16–32 px.
- Use the flat or monochrome sources for single-color and high-contrast contexts.
- Wordmarks reference Segoe UI with Arial/system fallback. No font is embedded or redistributed.
- Do not stretch, rotate, add gradients, add internal shadows, or place finance/security pictograms inside the mark.
- Keep clear space around the mark equal to at least one bar width.

## Small-size construction

At 32 px and below the ochre cap and N bridge are removed. The three bars, larger negative spaces, and compact J terminal remain. Windows ICO frames at 16, 20, 24, and 32 px use this simplified geometry rather than a shrink of the master.

## Platform sources

- Windows: `platform/windows/justnumbers.ico`
- Android: adaptive foreground and solid background in `platform/android/`
- iOS: opaque 1024 px source in `platform/ios/`

Run `python tool/generate_branding.py --concepts --production` from the repository root to regenerate lossless exports and platform icon files.

