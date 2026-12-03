# swingtribe-release-media

Host for SwingTribe release screenshots, artwork and help media used by the **weekly release
email** (the `weekly-release-email` skill in `NerdGr8/swingtribe-app`).

## Why this repo exists

Emails and guides need pictures on a public URL that never moves. Hosting
them here keeps the app repo free of image bloat, and Cloudflare serves them at
`https://media.swingtribe.app`. How the two sites are built, and what goes on
which, is in [CLAUDE.md](CLAUDE.md).

## Layout

```
pr-<PR_NUMBER>/            one folder per PR
  <image>.jpg             web-sized screenshots (the workflow optimizes these)
  meta.json               optional: titles, captions, which image is the hero
index.json                GENERATED — never edit by hand
```

`meta.json` (all optional):

```json
{
  "title": "Share your round as a card",
  "area": "Sharing",
  "images": {
    "01-share-card.jpg": { "caption": "Shareable round card", "primary": true }
  }
}
```

## How images arrive

- **Auto** — `swingtribe-app`'s `publish-release-media.yml` mirrors a curated
  release's screenshots into `pr-<n>/` here.
- **Curate / override** — add or replace images under `pr-<n>/` directly (drag
  and drop in the GitHub UI, or open a PR), and mark the hero via `meta.json`.

## What the workflow does

On every push under `pr-*/`, `build-index.yml` runs `scripts/optimize-and-index.mjs`:
optimizes images to web-sized JPEG, prunes folders beyond the newest `KEEP_PRS`
(default 60), and regenerates `index.json`. It commits the result with `[skip ci]`
so it never loops. No secrets — it uses this repo's own token.

## Consuming it

The email skill reads:

```
https://media.swingtribe.app/index.json
```

## Where it is published

This repo is **private**. Cloudflare Pages reads it through its GitHub app and
rebuilds two sites on every push to main, with `scripts/build-site.sh`:

- `https://media.swingtribe.app`: open to everyone. Help guide media,
  `common/`, `pr-*/`, `index.json` and the golf day pack. Anything a golfer,
  an email or a public page loads belongs here.
- `https://artwork.swingtribe.app`: every board in `banners/`, behind
  Cloudflare Access (an emailed sign-in code, allow list in the Access app
  "SwingTribe print artwork").

Links to the old GitHub Pages and raw.githubusercontent.com hosts stop
working once the repo is private. Every link in the app repo has moved.

and then fetches each image's `url`.
