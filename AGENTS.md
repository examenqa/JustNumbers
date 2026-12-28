# Rules for coding agents

## Local browser tests and screenshots

On Vali's PC, use Playwright's own Chromium for local browser tests and
screenshots. Do not use headless Microsoft Edge: it leaves blank windows behind
in Windows Explorer.

- Do not set Playwright's `channel` to `msedge`, and do not point
  `executablePath` at Edge.
- If a test setup already uses Edge, tell Vali before changing it.
