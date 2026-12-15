#!/usr/bin/env bash
#
# Smoke tests for the starter. Runs inside the DDEV web container:
#
#   make test
#
# Checks composer.json, builds the front-end with Vite, then boots Craft to
# check templates and real page responses (tests/smoke.php). Used by CI too.

set -uo pipefail

cd "$(dirname "$0")/.."

failed=0

step() {
	local name=$1
	shift
	echo -e "\n\033[1m${name}\033[0m"
	if "$@"; then
		echo -e "  \033[32m✓\033[0m ${name}"
	else
		echo -e "  \033[31m✗\033[0m ${name}"
		failed=$((failed + 1))
	fi
}

check_manifest() {
	local manifest=web/dist/manifest.json
	[ -f "$manifest" ] || { echo "  $manifest wasn't created"; return 1; }
	node -e '
		const m = require(process.argv[1]);
		const entry = m["src/index.js"];
		if (!entry) { console.log("  manifest has no src/index.js entry"); process.exit(1); }
		if (!(entry.css || []).length) { console.log("  src/index.js built no CSS"); process.exit(1); }
	' "$PWD/$manifest"
}

step "composer.json is valid and the lock file is up to date" \
	composer validate --no-check-publish --no-interaction --quiet

step "Front-end builds with Vite" \
	bash -c 'npm run build --silent > /tmp/vite-build.log 2>&1 || { tail -n 40 /tmp/vite-build.log; exit 1; }'

step "Vite manifest has the JS and CSS entry" check_manifest

echo -e "\n\033[1mCraft\033[0m"
php tests/smoke.php || failed=$((failed + 1))

if [ "$failed" -gt 0 ]; then
	echo -e "\033[31mTests failed\033[0m"
	exit 1
fi

echo -e "\033[32mAll tests passed\033[0m"
