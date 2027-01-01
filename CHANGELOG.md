# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## Unreleased

### Added
- Images - 2 Max (`imagesMaxOf2`) field, for up to two images from the Images volume.
- Content Order (`contentOrder`) button group field, to choose Image → Text (`imageText`) or Text → Image (`textImage`).
- Number (`number`) field, for a whole number of 0 or more.
- Buttons (`buttons`) Matrix field, with a Button entry type holding a Link / Button.
- Social Links (`socialLinks`) Matrix field, with a Social Link entry type holding a Social Platform (`socialPlatform`) dropdown and a URL.
- Use Global Settings (`useGlobalSettings`) lightswitch field, to switch content between the Globals and a custom value on the entry.
- `make update-major` command, to update Craft CMS and plugins including major versions.
- `make/*.mk` files are included by the `Makefile`, so projects can add their own commands without editing it. They're listed in `make help` like the built-in commands.
- `VITE_DEV_SERVER_PUBLIC` support in `config/vite.php`, so remote/VM environments (e.g. dev servers behind a reverse proxy) can point browsers at the correct public Vite URL. `make share`/`make funnel` (`TAILSCALE_HOST`) and plain local DDEV are unaffected.

### Fixed
- Link / Button and Link / Button - No Label now have the URL Suffix option, which the Block Anchor instructions tell editors to use to link to a block.
- Link / Button now lists sections and entries the editor doesn't have permission to view, as Link / Button - No Label already did, so they can still be linked to.
- Video - File now enforces its 10MB limit. Previously it was only mentioned in the instructions, and larger files could be uploaded or selected.
- `make share` and `make funnel` now stop any existing Tailscale share on ports 443 and 8443 (e.g. from another project) before starting, instead of failing with `listener already exists for port 443`.
- Images in CSS (e.g. `url("/images/bg.png")`) not loading during `make dev`, because Vite prefixed them with `http://localhost:3000`, which the browser can't reach in DDEV. Vite's `server.origin` now uses the same dev server URL as `devServerPublic` in `config/vite.php`.
- Stopping `make share` or `make funnel` now removes `.ddev/config.tailscale.yaml` and restarts DDEV, so `TAILSCALE_HOST` no longer stays set and points Vite and Craft at a Tailscale URL that has stopped.
- `make dev` now copies `src/public/` to `web/dist/` on start, and copies new and changed files while it runs (using `rollup-plugin-copy`). Previously Vite only served them from memory, so `/dist/...` paths and `craft.vite.inline('@webroot/dist/...')` were missing or stale until `make prod`.
- Fonts in `_components/fonts.twig` use `craft.vite.asset(path, true)` instead of hard-coded `/dist/fonts/` paths, so they load from the Vite dev server in dev and from the artifact URL on Craft Cloud.
- Create `web/assets`, `web/transforms` and `web/cpresources` inside the DDEV container before `craft install`, so they exist on Linux too (Mutagen disabled), where Seomatic's install migration otherwise fails.

### Changed
- Blitz, Formie, Imager X and SEOmatic license keys are read from `.env` (e.g. `$BLITZ_LICENSE_KEY`), so they're never saved in project config.
- Turned on custom anchors in Matrix Block Anchor. Previously, anchor names typed by editors were ignored.
- Removed `disabledFields` from `config/formie.php`. Formie 4 ignores it once a field palette is saved in project config, so choose which fields are available in Formie's field palette settings instead. Turned off the Users field there, as the old list intended.
- The pre-commit hook only strips plugin license keys in the framework repos, `craft-cms` and `craft-cms-*` such as `craft-cms-studio` (checked against the `origin` remote's repo name). Projects built from it now keep their keys. The Solo-to-Team edition fix still runs everywhere.
- Renamed the Images field to Images - Unlimited. Its handle is still `images`.
- Renamed the Text - Code field to Code, and its handle from `textCode` to `code`.
- Updated Craft CMS to 5.12.5, Blitz to 5.16.1, CKEditor to 5.11.0, Formie to 4.3.0 and LLM Ready to 1.16.3.
- Allowed the `php-http/discovery` Composer plugin (required by Craft's new `mcp/sdk` dependency), so non-interactive `composer install` runs (e.g. Craft Cloud builds) don't fail.
- Ignore DDEV-generated build artifacts (`.ddev/.ddev-docker-compose-*.yaml`, `.ddev/.dbimageBuild/`, `.ddev/.webimageBuild/`) and per-developer local overrides (`.ddev/config.local.yaml`, `.ddev/docker-compose.*.local.yaml`, `.ddev/.env.*.local`) in `.gitignore`, so a clone stays clean without a locally generated `.ddev/.gitignore`.
- Made `make install` portable across macOS and Linux: use `sed -i.bak` (with `.bak` cleanup) instead of the macOS-only `sed -i ''`, and POSIX `printf`/`read -r` prompts so they display under `dash` as well as macOS bash.
- `make install` and `make update` now run `craft update all --minor-only`, so Craft CMS and plugins update to their latest minor/patch versions but never jump a major version (e.g. Formie 4.x stays on 4.x).

## 5.3.0 - 2026-11-30

### Added
- Retcon 3.2 and Matrix Block Anchor 3.5 plugins.
- Pre-commit hook (`.githooks/pre-commit`) that strips plugin license keys from `config/project/*.yaml`, enabled automatically by `composer install`.

### Changed
- Upgraded PHP from 8.3 to 8.4 (DDEV, Craft Cloud and Composer platform).
- Upgraded Formie from 3.1 to 4.2.
- Updated Craft CMS to 5.12 and plugins: Blitz 5.16, CKEditor 5.10, Craft Cloud 3.13, Imager X 6.3, LLM Ready 1.15, Mailgun 3.2, SEOmatic 5.1.25, Servd Asset Storage 4.2.11, Sprig 3.7.3 and Vite 5.0.2.
- Synced project config with the new plugin schema versions.

## 5.2.7 - 2026-06-10

### Changed
- Removed license keys from project config.

## 5.2.6 - 2026-06-09

### Added
- Security headers, gzip compression, far-future asset caching, and disabled directory listings in `web/.htaccess` as safe defaults for Apache-hosted deployments.

## 5.2.5 - 2026-06-09

### Changed
- Upgraded PHP from 8.2 to 8.3 (DDEV config and Composer platform) for improved runtime performance.
- Updated Craft CMS to 5.10 and plugins: CKEditor 5.5, Blitz 5.12.9, Servd Asset Storage 4.2.6, Imager-X 6.0, Imager-X Craft Cloud Transformer 1.0.2, and Formie 3.1.28.
- Synced project config changes resulting from the CKEditor/rich text field updates.

### Fixed
- Modernised the `_components/fonts.twig` partial: woff2-only with `preload` and `font-display: swap`, dropping the obsolete eot/woff/ttf/svg formats and fixing an invalid quoted `font-style` value.

## 5.2.4 - 2026-06-09

### Changed
- Added `cpresources` to `upload_dirs` to exclude ~111MB of auto-generated control-panel assets from the Mutagen sync, reducing sync size and improving performance.

### Fixed
- Corrected `upload_dirs` paths in DDEV config to be relative to the docroot, and excluded `node_modules` from the Mutagen sync. ([#91](https://github.com/madebyshape/craft-cms/issues/91))

## 5.2.3 - 2026-05-21

### Added
- `make switch-branch <branch>` command for working on multiple branches with isolated DDEV projects, snapshots, and auto database import from Servd when empty.

## 5.2.2 - 2026-04-08

### Added
- Tailscale device testing with `make share` and `make funnel` commands.
- `TAILSCALE_HOST` env var support in Craft Vite plugin for remote asset loading.
- Mac App Store detection in Tailscale scripts with helpful error message.
- Docker Compose port fix for DDEV router. ([#66](https://github.com/madebyshape/craft-cms/issues/66))
- CHANGELOG.

### Changed
- Updated README with Tailscale docs, spelling fixes, and grammar improvements.

### Security
- Updated psy/psysh to v0.12.22. (CVE-2026-25129)
- Updated picomatch to 4.0.4, minimatch to 3.1.5, symfony/process to 6.4.33.

## 5.2.1 - 2026-04-08

### Added
- Tailscale for local device testing.

### Fixed
- README spelling mistakes.
- Production command in README.

## 5.2.0 - 2026-04-07

### Added
- Default `pageBlocksContent` field.

### Changed
- Updated Vite to 8.0.5, picomatch to 4.0.4, minimatch to 3.1.5.
- Updated symfony/process to 6.4.33.

### Security
- Updated psy/psysh to v0.12.22. (CVE-2026-25129)

## 5.1.15 - 2026-04-07

### Fixed
- Docker Compose port configuration issue. ([#66](https://github.com/madebyshape/craft-cms/issues/66))
- Removed exposed license keys.

## 5.1.14 - 2026-04-07

### Changed
- Upgraded to Vite 8.
- Updated Craft CMS and plugins.

## 5.1.13 - 2026-02-03

### Added
- `make import-db` command.
- Mailpit for local email testing.

### Changed
- Updated Craft CMS and plugins.

### Fixed
- Fallback image.
- License keys.

## 5.1.12 - 2026-01-05

### Changed
- Disabled query string caching by default.

### Fixed
- Removed license keys.

## 5.1.11 - 2025-11-18

### Added
- Imager X Craft Cloud plugin.

### Changed
- Updated README with filesystem documentation.

## 5.1.10 - 2025-11-18

### Added
- Craft Cloud filesystem.
- Extra default fields.

### Changed
- Plugin updates.
- Rebuilt project config.
- Simplified `make install` — removed plugin install commands as Composer handles it.

## 5.1.9 - 2025-11-18

### Added
- Craft Cloud support.
- `make update-search-index` command.

### Changed
- Updated Formie version.

### Fixed
- Update search index command.

## 5.1.8 - 2025-10-07

### Added
- `make keys` command.

### Removed
- Dev-specific env var options.

## 5.1.7 - 2025-05-20

### Added
- Transforms directory to `.gitignore`.

### Fixed
- Fonts array issue.

## 5.1.6 - 2025-04-04

### Changed
- Updated Tailwind CSS to 4.1.

## 5.1.5 - 2025-04-02

### Changed
- Updated plugin versions.

## 5.1.4 - 2025-04-02

### Added
- `--emptyDatabase` flag to `make pull-db` command.
- Label to link field.

## 5.1.3 - 2025-03-03

### Added
- `make clean-logs` command.

### Changed
- Added `libvips-dev` to DDEV config to fix Sharp package errors on `make prod`. ([#62](https://github.com/madebyshape/craft-cms/pull/62))

## 5.1.2 - 2025-02-20

### Changed
- Dev and Start make commands.

## 5.1.1 - 2025-02-17

### Removed
- Aspect ratio plugin from README.
- Debug mode from Vite.

## 5.1.0 - 2025-02-14

### Added
- Tailwind CSS 4 support.
- Install commands to `make clean`.

### Changed
- Updated plugins.

### Fixed
- Tailwind 4 source issues.

## 5.0.9 - 2025-02-13

### Fixed
- Spelling mistake on `FILESYSTEM_FOLDER`.

### Removed
- Extra email step.

## 5.0.8 - 2025-02-06

### Added
- Button component.
- Local filesystems and Imager X config options.
- Servd settings.
- Default test base fields and more default fields.
- Fallback image.
- TablePlus and Launch make commands.

### Changed
- Smoothed out install process and added update command on install.

### Fixed
- SEOmatic config.
- Filesystem type on images filesystem.
- Mutagen warning.
- Makefile to overwrite env vars.

### Removed
- Hyper plugin.
- `servd-asset-storage.php`.

## 5.0.7 - 2025-01-28

### Fixed
- License issue.

## 5.0.6 - 2025-01-20

### Added
- `ddev start` to make commands.
- Name to Composer for Packagist.

## 5.0.5 - 2025-01-15

### Added
- `make pull-db` command.
- `make up` command.

### Fixed
- DDEV not started on `make setup`.
- Servd config issues.
- Setup make command with git pull error.

## 5.0.4 - 2025-01-10

### Fixed
- Vite reload issue.
- Server adding multiple ports.

### Changed
- Package name.

## 5.0.3 - 2024-12-20

### Fixed
- Double extension on Vite DDEV YAML.

## 5.0.2 - 2024-12-15

### Changed
- Updated README.

## 5.0.1 - 2024-12-10

### Added
- Vite restart plugin to fix template issues.

### Changed
- Added shell type to commands in README.
- Disabled Critical CSS.

### Fixed
- Setup not running dev command.

## 5.0.0 - 2024-12-01

### Added
- Craft CMS 5 framework.
- DDEV local development environment.
- Vite JS build tool with HMR.
- Tailwind CSS with default utility classes.
- Makefile with install, setup, dev, prod, clean, and update commands.
- CKEditor, Imager X, Mailgun, Servd, and Vite plugins.
- Layout, page, exception, and email templates.
- Favicon generation and image compression.
- Fonts partial and CSS/JS components.
- Custom config files for all plugins.
