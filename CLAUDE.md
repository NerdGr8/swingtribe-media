# CLAUDE.md

How this repo is published. Read it before you add, move or link a file here.

## Two sites, one repo

This repo, `NerdGr8/swingtribe-media` (renamed from `swingtribe-release-media`
on 2026-12-03), is the source for two Cloudflare Pages sites. Nothing here is
served from GitHub. GitHub redirects the old name, so an old clone or link
still works, but write the new one. Both Pages projects follow the repo by
its id, so the rename needed no change in Cloudflare, though its dashboard may
still show the old name.

| Site | Who can open it | What it holds |
| --- | --- | --- |
| `https://media.swingtribe.app` | Everyone | `help/`, `common/`, `pr-*/`, `index.json`, and `banners/golfday/` served at `/golfday/` |
| `https://artwork.swingtribe.app` | Sign-in only | Every board in `banners/` at the root, plus everything the media site holds |

The rule that decides where a file goes: **anything a golfer, an email or a
public page loads must be on the media site.** A guide picture, a weekly email
image or the golf day strip that only exists on the artwork site shows as a
broken image, because a reader has no way to sign in.

The artwork site is for people who work on SwingTribe: printers' files,
proofs, social boards. Never link it from an app, a guide or an email.

## How a change goes live

1. Push to `main`.
2. Cloudflare's GitHub app sees the push and runs
   `bash scripts/build-site.sh media` and `bash scripts/build-site.sh artwork`.
   Each writes `dist/`, which Cloudflare publishes.
3. Live in a minute or two. Check the build in the Cloudflare dashboard under
   Workers and Pages: `swingtribe-media` and `swingtribe-artwork`.

There is no deploy step to run and no workflow to dispatch.
`.github/workflows/build-index.yml` still runs on `pr-*/` pushes to rebuild
`index.json`, and its commit triggers the Pages builds like any other.

Things that decide something:

- **The repo can be private.** Cloudflare reads it through its GitHub app, not
  over public URLs. One thing still reads it publicly, below.
- **Paths keep the old layout.** `banners/` at the artwork root, `help/` beside
  it. A link moved from the old host only changes its host.
- **No file over 25 MiB.** That is Cloudflare Pages' limit per file, and
  `build-site.sh` fails the build rather than drop it. Split or compress it.
- **A deleted file breaks whatever links it.** Sent emails cannot be changed,
  so nothing in `help/`, `common/` or `pr-*/` is ever deleted or renamed once
  linked. A new picture is a new name.
- **Cache is one hour on the media site** (`_headers`). A re-rendered file at
  the same name can take that long to reach a reader.
- **Cloudflare refuses Python's default user agent** (403). `curl` and Node's
  `fetch` get through. A Python script that checks these URLs sets its own
  `User-Agent`.

## The tutorial videos

The `social-videos` release here holds a copy of every tutorial video, for
people who want the file. The apps do not play it. They play Cloudflare
Stream, and `app-store-submission/social/stream.mjs` in the app repo uploads
each render straight to Stream from the job that made it. So the release can
go private with the repo and no video stops playing. Never point Stream at a
release link again.

## Do not deploy from a cloud session by hand

`wrangler pages deploy` and the direct upload API both fail from a Claude Code
cloud session. Its proxy replaces the upload token with the account token, so
the upload is refused, or worse, the deployment is created with no files and
every URL answers 500. Push to `main` and let the Git build do it.

## The sign-in

The artwork site sits behind Cloudflare Access, app "SwingTribe print
artwork". A visitor types their email, gets a six digit code, and is in if the
email is on the policy "Nerudo and Tjaart". To let someone in, a person with
Cloudflare access adds their email to that policy in Zero Trust > Access >
Applications. It covers `artwork.swingtribe.app` and the
`swingtribe-artwork.pages.dev` preview hosts, so no address skips it.

The media site has no Access app, on purpose.

## DNS

Both hosts are CNAMEs in the `swingtribe.app` zone, pointing at
`swingtribe-media.pages.dev` and `swingtribe-artwork.pages.dev`. A cloud
session cannot edit DNS. A new host is added by a person in the Cloudflare
dashboard, then attached as a custom domain on the Pages project.

## Where the files come from

Nothing here is edited by hand. Each folder has one writer in
`NerdGr8/swingtribe-app`:

| Folder | Written by |
| --- | --- |
| `help/` | `scripts/sync-help-media.mjs`, from the guide media build |
| `pr-*/`, `index.json` | the weekly release email flow, then `build-index.yml` |
| `banners/` | `design/banners/build.mjs` and its proof sheet |
| `banners/golfday/` | the `publish-golfday` flow |

A file changed here and not there is overwritten on the next sync.
