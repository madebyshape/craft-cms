<img src="https://github.com/madebyshape/craft-cms/blob/master/src/public/images/favicon.png" width="60">

# Craft CMS 5 Starter

This is a [Craft CMS 5.x](https://github.com/craftcms/cms) starter that [MadeByShape](https://madebyshape.co.uk) use internally for projects. We open sourced it so anybody can use it.

## Contents

-   [The Stack](#the-stack)
-   [Requirements](#requirements)
-   [Features](#features)
-   [Plugins](#plugins)
-   [Install](#install)
-   [Production](#production)
-   [CLI commands](#cli-commands)
-   [Fields](#fields)
-   [Nice to know](#nice-to-know)
    -   [Switching branches](#switching-branches)
    -   [Device Testing with Tailscale](#device-testing-with-tailscale)
    -   [File system type](#file-system-type)
    -   [Database](#database)
    -   [Email](#email)
    -   [HTTPS recommended](#https-recommended)
    -   [License keys](#license-keys)

## The Stack

-   [Craft CMS 5.x](https://craftcms.com) Content management system
-   [DDEV](https://ddev.com) Local development environment
-   [Vite 8.x](https://vitejs.dev) Front-end build tool with HMR
-   [Tailwind CSS 4.x](https://tailwindcss.com) Utility-first CSS framework
-   [Alpine.js 3.x](https://alpinejs.dev/) Minimal JS framework
-   [Mailgun](https://www.mailgun.com/) Email API
-   [Servd](https://servd.host) Craft CMS first hosting provider
-   [Craft Cloud](https://craft.cloud) Craft CMS hosting provider
-   [Tailscale](https://tailscale.com) Device testing via secure tunnels

## Requirements

-   [Docker](https://www.docker.com)
-   [DDEV](https://ddev.com)
-   [Tailscale](https://tailscale.com/download) (optional, for device testing)

## Features

-   Templates
    -   Layout templates setup ready with header and footer globals
    -   Exception templates for 404, offline/maintenance and generic errors
    -   Page templates setup for use with matrix fields
    -   Email template for sending prettier system emails (Forgot password etc)
-   Fields
    -   Predefined fields for text, rich text, media, video, links and page building ([See all](#fields))
    -   Video field lets editors choose a file upload or a YouTube/Vimeo URL
    -   Aspect Ratio field matches the Imager X named transforms
-   Config
    -   Configs for all Craft CMS plugins
    -   Customised general config with required features that hook into .env vars
-   Env
    -   Customised .env file with Servd and Mailgun included
-   Building
    -   HMR
    -   CSS and JS minified and purged
    -   Favicon is generated and auto-inserted into the template
    -   Images compressed
    -   Sourcemaps generated
-   Servd
    -   Setup to be used with Servd hosting platform
    -   Enabled for using static caching
-   Craft Cloud
    -   Setup to be used with Craft Cloud hosting provider
    -   Enabled for using artifacts with Vite JS and Imager X
-   Caching
    -   Uses Blitz to handle server caching and warming
-   Device Testing
    -   Test on phones and tablets via Tailscale Share or Funnel
    -   Vite dev server assets served through the tunnel
-   Branch Switching
    -   Switch branches with isolated DDEV projects per branch
    -   Automatic snapshots before switching
    -   Auto pulls database from Servd when the new branch is empty

## Plugins

### Craft CMS

-   Blitz
-   CKEditor
-   Formie
-   Imager X
-   LLM Ready
-   Mailgun
-   Matrix Block Anchor
-   Minify
-   Retcon
-   SEOMatic
-   Servd Assets and Helpers
-   Craft Cloud Extension
-   Imager X Craft Cloud Transformer
-   Sprig
-   Vite

## Install

Create an empty folder and `cd` to it in your terminal (if you plan to use Option 1 or 2).

### 1a. Option 1: Composer

If you have Composer installed locally, open your terminal and run:

```shell
composer create-project madebyshape/craft-cms
```

### 1b. Option 2: Git

You can clone the repo from GitHub using the Git CLI:

```shell
git clone git@github.com:madebyshape/craft-cms.git
```

### 1c. Option 3: Manual

Download a copy of this repo to your computer using the `Code` button above, and choosing `Download ZIP`. Move these files to your empty folder.

### 2. Start DDEV, Install Craft CMS and dependencies

Firstly, edit `.ddev/config.yaml` and change the `name` to your project name.

Then, there are a few CLI commands ([See more](#cli-commands)) we've created that allow starting DDEV, installing Craft CMS and installing dependencies (Node particularly). The one to get you started:

```shell
make install
```

As part of the install, Craft CMS and plugins are updated to their latest minor/patch versions (e.g. Formie `4.3.0` may become `4.10.0`, but never `5.x`). If the project has no Craft licence key yet, you'll be asked for an email address to request one. Commit the updated `composer.json`, `composer.lock` and `config/project/project.yaml` with your new project.

### 3. Starting Vite

Once step 2 has successfully completed, start Vite for front-end tooling:

```shell
make dev
```

### Static files (images, fonts, favicons)

Put files that aren't imported by CSS or JS (logos, fonts, PDFs) in `src/public/`. `make prod` copies them to `web/dist/`, and so does `make dev`: on start, it copies everything across, then copies files across as you add or change them. Deleted files are removed from `web/dist/` on the next `make prod`.

Link to them in Twig with `craft.vite.asset()` and `true` as the second argument, without the `src/public/` prefix:

```twig
<img src="{{ craft.vite.asset('images/logo.svg', true) }}" alt="">
```

This gives the Vite dev server URL while `make dev` is running, and `/dist/images/logo.svg` (or the Craft Cloud artifact URL) otherwise. Avoid hard-coding `/dist/...`, as it breaks on Craft Cloud.

## Production

When you're ready to go live, make sure you have `npm` installed on the server, then run the production command to minify, compress and build the front-end assets:

```shell
npm run build
# or
make prod
```

## CLI commands

We've created a few commands to make development easier. All commands are run in your terminal:

### Setup

| Command | Description |
| --- | --- |
| `make help` | List all commands |
| `make install` | Full install (DDEV, Craft CMS, npm) |
| `make keys` | Generate Craft security keys |
| `make npm-install` | Install npm packages |
| `make setup` | Pull latest + install dependencies |

### Development

| Command | Description |
| --- | --- |
| `make cms` | Open the CMS in browser |
| `make dev` | Start Vite dev server |
| `make kill-vite` | Kill Vite processes |
| `make l` / `make launch` | Open site in browser |
| `make logs` | Follow today's Craft logs (web, console, queue) |
| `make mp` / `make mailpit` | Open Mailpit |
| `make prod` | Build front-end assets for production |
| `make start` | Start DDEV + Vite |
| `make switch-branch <name>` | Switch branch with isolated DDEV project |
| `make urls` | List all URLs (site, CMS, Vite, Mailpit, database) |

### Craft

| Command | Description |
| --- | --- |
| `make up` | Apply project config + migrations |
| `make update` | Update Craft CMS + plugins (minor/patch only, no major versions) |
| `make update-major` | Update Craft CMS + plugins, including major versions |
| `make update-search-index` | Rebuild search index |

### Database

| Command | Description |
| --- | --- |
| `make export-db file=...` | Export the database to backups/ (file optional) |
| `make import-db file=...` | Import a SQL dump |
| `make pull-db` | Pull remote database (Servd) |
| `make restore name=...` | Restore a snapshot (latest if no name) |
| `make snapshot name=...` | Take a DDEV database snapshot (name optional) |
| `make snapshots` | List DDEV database snapshots |
| `make tp` / `make tableplus` | Open TablePlus |

### Sharing

| Command | Description |
| --- | --- |
| `make funnel` | Share site via Tailscale Funnel (public) |
| `make share` | Share site via Tailscale (private) |

### Maintenance

| Command | Description |
| --- | --- |
| `make clean` | Reset vendor + node_modules |
| `make clean-logs` | Clear log files |

### Extra commands

Any `make/*.mk` file is included by the `Makefile`, so a project can add its own commands without editing it. Tag each command with `## [Group] Description` to list it in `make help`, and add a new group with `GROUPS += Name`:

```makefile
GROUPS += Project

hello: ## [Project] Say hello
	@echo "Hello"
```

## Fields

Fields included in the project config, ready to add to entry types.

### Page building

| Field | Handle | Type | Notes |
| --- | --- | --- | --- |
| Blocks | `blocks` | Matrix | Page builder used by the Page Blocks entry type |
| Block Anchor | `blockAnchor` | Matrix Block Anchor | Name a block so it can be linked to with `#name` |
| Padding | `padding` | Dropdown | Top & Bottom, Top, Bottom or None |
| Content Order | `contentOrder` | Button Group | Image → Text (`imageText`, default) or Text → Image (`textImage`) |

### Text

| Field | Handle | Type | Notes |
| --- | --- | --- | --- |
| Heading | `heading` | CKEditor | |
| Text | `text` | Plain Text | Single line |
| Text - Multiline | `textMultiline` | Plain Text | Multiple lines |
| Code | `code` | Plain Text | Monospaced, for embed codes and snippets |
| Rich Text - Simple | `richTextSimple` | CKEditor | Headings, bold, italic and links |
| Rich Text - Full | `richTextFull` | CKEditor | Simple plus underline and lists |
| Rich Text - Longform | `richTextLongform` | CKEditor | Full plus tables, embedded entries and source editing |

### Media

| Field | Handle | Type | Notes |
| --- | --- | --- | --- |
| Image | `image` | Assets | One image, from the Images volume |
| Images - 2 Max | `imagesMaxOf2` | Assets | Up to two images, from the Images volume |
| Images - Unlimited | `images` | Assets | Any number of images, from the Images volume |
| File | `file` | Assets | One file, from the Files volume |
| Aspect Ratio | `aspectRatio` | Dropdown | Values match the named transforms in `config/imager-x-transforms.php` |
| Video | `video` | Content Block | Video - Source, Video - File or Video - URL, Video Thumbnail and Aspect Ratio |
| Video - Source | `videoSource` | Button Group | File or URL. Shows Video - File or Video - URL to match |
| Video - File | `videoFile` | Assets | One MP4 under 10MB, from the Videos volume |
| Video - URL | `videoUrl` | Link | YouTube or Vimeo URL |

### Links

| Field | Handle | Type | Notes |
| --- | --- | --- | --- |
| Link / Button | `linkButton` | Link | Entry, URL, asset, category, email or phone, with a label |
| Link / Button - No Label | `linkButtonNoLabel` | Link | Entry or URL, without a label |
| Email | `email` | Link | Email address |
| Phone | `phone` | Link | Phone number |
| Buttons | `buttons` | Matrix | Any number of Button entries, each with a Link / Button |
| Social Links | `socialLinks` | Matrix | Any number of Social Link entries, each with a Social Platform and a URL (Link / Button - No Label) |
| Social Platform | `socialPlatform` | Dropdown | Apple Podcasts, Behance, Bluesky, Discord, Dribbble, Facebook, GitHub, Instagram, LinkedIn, Mastodon, Pinterest, Reddit, Snapchat, Spotify, Threads, TikTok, Twitch, Vimeo, WhatsApp, X or YouTube. Used in Social Links |

### Other

| Field | Handle | Type | Notes |
| --- | --- | --- | --- |
| Date | `date` | Date | |
| Number | `number` | Number | Whole number, 0 or more |
| Form | `form` | Formie Forms | Pick a Formie form |
| Lightswitch - On | `lightswitchOn` | Lightswitch | On by default |
| Lightswitch - Off | `lightswitchOff` | Lightswitch | Off by default |
| Use Global Settings | `useGlobalSettings` | Lightswitch | On (Global) by default. Off (Custom) to set the content on the entry instead |
| SEO | `seo` | SEOmatic | Per-entry SEO settings |

## Nice to know

### Switching branches

When you need to work on a different branch without disturbing your current DDEV database, use:

```shell
make switch-branch <branch>
```

This snapshots the current branch's database, stops the project, checks out the target branch, and spins up an isolated DDEV project named `<project>-<branch>` (using `.ddev/config.local.yaml`). If the new branch's database is empty, it's automatically pulled from Servd. Switching back to `master` or `main` removes the local config and returns to the default project.

### Device Testing with Tailscale

You can test your local site on other devices (phones, tablets) using [Tailscale](https://tailscale.com). This gives you a real HTTPS URL that works on any device.

- [Tailscale](https://tailscale.com/download) installed and running on your Mac (the standalone or Homebrew version, **not** the Mac App Store version)
- Funnel requires HTTPS certificates and the `funnel` node attribute enabled in your [Tailscale admin console](https://login.tailscale.com/admin/acls)

The Tailscale commands (see [CLI commands](#cli-commands)) automatically register the Tailscale hostname with DDEV's router and expose the Vite dev server so CSS/JS assets load correctly on remote devices. You'll need two terminals: one for the Tailscale tunnel and one for Vite.

### File system type

The file system type is set in the `.env` file. It can be set to either `local`, `servd` or `craftCloud` depending on where you are hosting your project. `local` is good for local and also production if the files are hosted on the same server.

```shell
FILESYSTEM_TYPE=local
```

### Database

To access the database inside the DDEV environment, you can use TablePlus. You can use the following command to open TablePlus to export/import:

```shell
ddev tableplus
# or
make tp
```

### Email

Locally, all outgoing mail is caught by [Mailpit](https://mailpit.axllent.org) instead of being delivered, so password resets, Formie notifications and the like are safe to test. This is set in the `dev` block of `config/app.php`, which overrides Craft's `mailer` to send over SMTP to Mailpit (`MAILPIT_SMTP_HOSTNAME` / `MAILPIT_SMTP_PORT` in `.env`); edit that block to change or disable it. View caught mail with `ddev mailpit` (or `make mp`).

> **Note:** The CP **Settings → Email → Test** button bypasses this override and uses your real (Mailgun) settings, so it errors locally. To send a test through Mailpit, run `ddev craft mailer/test` instead.

### HTTPS recommended

There are a few issues getting Vite, DDEV and Craft CMS running nicely together over HTTP, so always make sure you are using HTTPS. For DDEV just run:

```shell
ddev stop --all
mkcert -install
ddev start
ddev launch
```

### License keys

Plugin license keys live in `.env`, which isn't committed. Project config only references them:

| Plugin | Variable |
| --- | --- |
| Blitz | `BLITZ_LICENSE_KEY` |
| Formie | `FORMIE_LICENSE_KEY` |
| Imager X | `IMAGER_X_LICENSE_KEY` |
| SEOmatic | `SEOMATIC_LICENSE_KEY` |

Keep the variables in `.env` even when they're empty, so Craft saves new keys there instead of in project config. Set the same variables on staging and production. For another paid plugin, add a variable to `.env` and enter its name (e.g. `$MY_PLUGIN_LICENSE_KEY`) as the license key in **Settings → Plugins**.

As a safety net, a pre-commit hook (`.githooks/pre-commit`) replaces any `licenseKey` in `config/project/*.yaml` with `null`, both in the commit and in the YAML file itself. Environment variable references (e.g. `$BLITZ_LICENSE_KEY`) are kept.

This only happens when the repo's `origin` remote is named `craft-cms` or `craft-cms-*`, e.g. `craft-cms-studio` (set in `FRAMEWORK_REPOS` in the hook). In projects built from it, the hook leaves license keys alone, so check that none have been saved in project config before you commit. If you cloned the framework to start a project, point `origin` at the project's own repo:

```shell
git remote set-url origin git@github.com:madebyshape/<project>.git
```

The same hook also raises the Craft CMS edition (`system.edition`) from Solo to **Team**, so a fresh local install never gets committed as Solo. Projects upgraded to Pro or Enterprise are never downgraded, and plugin editions are left alone.

The hook is enabled automatically by `composer install`. To enable it manually, run:

```shell
git config core.hooksPath .githooks
```
