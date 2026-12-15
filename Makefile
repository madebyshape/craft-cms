.PHONY: help prod dev install update update-major setup clean npm-install share funnel switch-branch import-on-empty l launch tp tableplus mp mailpit urls cms export-db snapshot restore snapshots logs

BRANCH := $(shell git rev-parse --abbrev-ref HEAD)
PROJECT_BASE := $(shell grep -h '^name:' .ddev/config.yaml | awk '{print $$2}')

# Vite 8 + some plugins have peerDependency ranges that still conflict on clean installs.
# Use the same flags we verified work inside DDEV.
NPM_INSTALL_FLAGS ?= --include=optional --legacy-peer-deps

# Control panel path, matching config/general.php (CP_TRIGGER in .env, defaulting to admin)
CP_TRIGGER := $(or $(shell grep -E '^CP_TRIGGER=' .env 2>/dev/null | tail -1 | cut -d= -f2- | tr -d '"'),admin)

GROUPS := Setup Development Craft Database Sharing Maintenance

help: ## [Setup] List all commands
	@awk -v groups="$(GROUPS)" 'BEGIN {FS = ":.*## "; n = split(groups, g, " "); for (i = 1; i <= n; i++) order[g[i]] = i} \
		/^[a-zA-Z_ -]+:.*## \[/ { \
			cmd = $$1; gsub(/ /, ", ", cmd); desc = $$2; grp = desc; sub(/^\[/, "", grp); sub(/\].*/, "", grp); sub(/^\[[^]]*\] /, "", desc); \
			if (split(desc, p, " \\| ") == 2) { cmd = cmd " " p[1]; desc = p[2] } \
			printf "%02d\t%s\t%s\t%s\n", order[grp], grp, cmd, desc }' $(MAKEFILE_LIST) \
	| sort -t "$$(printf '\t')" -k1,1 -k3,3 \
	| awk -F '\t' 'BEGIN {printf "\nUsage: make <command>\n"} $$2 != last {printf "\n\033[1m%s\033[0m\n", $$2; last = $$2} {printf "  \033[36m%-26s\033[0m %s\n", $$3, $$4} END {print ""}'

prod: ## [Development] Build front-end assets for production
	ddev exec npm run build

dev: ## [Development] Start Vite dev server
	ddev exec npm run dev

start: ## [Development] Start DDEV + Vite
	ddev start
	ddev exec npm run dev

install: ## [Setup] Full install (DDEV, Craft CMS, npm)
	ddev start
	ddev exec -- npm install $(NPM_INSTALL_FLAGS)
	ddev composer install
	@if [ ! -f .env ]; then \
		if [ -f .env.example.dev ]; then \
			cp .env.example.dev .env; \
			echo ".env file created from .env.example.dev"; \
		else \
			echo "Error: .env.example.dev file not found"; \
			exit 1; \
		fi \
	fi
	ddev exec mkdir -p web/assets web/transforms web/cpresources
	ddev exec php craft install
	@if [ -z "$(CRAFT_SITE_NAME)" ]; then \
		printf 'Site Name: '; read -r site_name; \
		if sed -i.bak "s/^CRAFT_SITE_NAME=.*/CRAFT_SITE_NAME=\"$$site_name\"/" .env; then \
			rm -f .env.bak; \
		else \
			echo "CRAFT_SITE_NAME=\"$$site_name\"" >> .env; \
		fi; \
	fi; \
	if [ -z "$(CRAFT_SYSTEM_EMAIL)" ]; then \
		printf 'System Email: '; read -r system_email; \
		if sed -i.bak "s/^CRAFT_SYSTEM_EMAIL=.*/CRAFT_SYSTEM_EMAIL=\"$$system_email\"/" .env; then \
			rm -f .env.bak; \
		else \
			echo "CRAFT_SYSTEM_EMAIL=\"$$system_email\"" >> .env; \
		fi; \
		if sed -i.bak "s/^CRAFT_TEST_TO_EMAIL_ADDRESS=.*/CRAFT_TEST_TO_EMAIL_ADDRESS=\"$$system_email\"/" .env; then \
			rm -f .env.bak; \
		else \
			echo "CRAFT_TEST_TO_EMAIL_ADDRESS=\"$$system_email\"" >> .env; \
		fi; \
	fi; \
	ddev exec php craft up --interactive=0
	ddev exec php craft update all --minor-only --interactive=0
	ddev launch; \
	echo "Install complete 🎉"

setup: ## [Setup] Pull latest + install dependencies
	ddev start
	git pull
	ddev exec -- npm install $(NPM_INSTALL_FLAGS)
	ddev composer install
	ddev exec php craft setup/keys
	ddev exec php craft up --interactive=0
	ddev exec npm run dev

clean: ## [Maintenance] Reset vendor + node_modules
	rm -rf vendor/
	rm -rf node_modules/
	ddev composer clear-cache
	ddev exec npm cache clean --force
	ddev composer install
	ddev exec -- npm install $(NPM_INSTALL_FLAGS)

clean-logs: ## [Maintenance] Clear log files
	rm -rf storage/logs/*.log

update: ## [Craft] Update Craft CMS + plugins (minor/patch only)
	ddev exec php craft update all --minor-only

update-major: ## [Craft] Update Craft CMS + plugins, including major versions
	ddev exec php craft update all

pull-db: ## [Database] Pull remote database (Servd)
	ddev exec php craft servd-asset-storage/local/pull-database --emptyDatabase

import-db: ## [Database] file=... | Import a SQL dump
ifndef file
	$(error "file" is not set. Usage: make import-db file=path/to/dump.sql.gz)
endif
	ddev import-db --file=$(file)

export-db: ## [Database] file=... | Export the database to backups/ (file optional)
	@mkdir -p backups
	ddev export-db --file=$(or $(file),backups/$(PROJECT_BASE)-$(subst /,-,$(BRANCH))-$(shell date +%Y-%m-%d-%H%M).sql.gz)

snapshot: ## [Database] name=... | Take a DDEV database snapshot (name optional)
	ddev snapshot --name=$(or $(name),$(subst /,-,$(BRANCH))-$(shell date +%Y-%m-%d-%H%M))

restore: ## [Database] name=... | Restore a snapshot (latest if no name)
	ddev snapshot restore $(if $(name),$(name),--latest)

snapshots: ## [Database] List DDEV database snapshots
	ddev snapshot --list

logs: ## [Development] Follow today's Craft logs (web, console, queue)
	@echo "Following Craft logs for $$(date +%Y-%m-%d) (Ctrl+C to stop)..."
	@tail -n 30 -F $(addprefix storage/logs/,$(addsuffix -$(shell date +%Y-%m-%d).log,web console queue)) 2>/dev/null

up: ## [Craft] Apply project config + migrations
	ddev exec php craft up --interactive=0

tp tableplus: ## [Database] Open TablePlus
	ddev tableplus

l launch: ## [Development] Open site in browser
	ddev launch

keys: ## [Setup] Generate Craft security keys
	ddev exec php craft setup/keys

update-search-index: ## [Craft] Rebuild search index
	ddev exec php craft resave/entries --update-search-index

mp mailpit: ## [Development] Open Mailpit
	ddev mailpit

kill-vite: ## [Development] Kill Vite processes
	@ddev exec bash -c "pkill -9 -f 'node.*vite'" 2>/dev/null || true
	@echo "Vite processes killed"

npm-install: ## [Setup] Install npm packages
	@ddev start
	@ddev exec -- npm install $(NPM_INSTALL_FLAGS)

share: ## [Sharing] Share site via Tailscale (private)
	ddev tailscale-share

funnel: ## [Sharing] Share site via Tailscale Funnel (public)
	ddev tailscale-funnel

urls: ## [Development] List all URLs (site, CMS, Vite, Mailpit, database)
	@ddev urls

cms: ## [Development] Open the CMS in browser
	@ddev launch /$(CP_TRIGGER)

switch-branch: ## [Development] <name> | Switch branch with isolated DDEV project
	@$(eval TARGET := $(filter-out switch-branch,$(MAKECMDGOALS)))
	@if [ -z "$(TARGET)" ]; then echo "Usage: make switch-branch <branch>"; exit 1; fi
	@ddev describe -j 2>/dev/null | grep -q '"status":"running"' \
		&& ddev snapshot --name=$(BRANCH) \
		|| echo "Project not running — skipping snapshot"
	@CURRENT=$$(grep -h '^name:' .ddev/config.local.yaml .ddev/config.yaml 2>/dev/null | head -1 | awk '{print $$2}'); \
	ORIGINAL=$$(grep -h '^name:' .ddev/config.yaml | awk '{print $$2}'); \
	ddev stop --unlist $$CURRENT 2>/dev/null || true; \
	[ "$$CURRENT" != "$$ORIGINAL" ] && ddev stop --unlist $$ORIGINAL 2>/dev/null || true
	git checkout $(TARGET)
	git pull
	@NEW_BRANCH=$$(git rev-parse --abbrev-ref HEAD); \
	if [ "$$NEW_BRANCH" = "master" ] || [ "$$NEW_BRANCH" = "main" ]; then \
		rm -f .ddev/config.local.yaml; \
	else \
		echo "name: $(PROJECT_BASE)-$$NEW_BRANCH" > .ddev/config.local.yaml; \
	fi
	ddev start
	@$(MAKE) clean
	@$(MAKE) import-on-empty

%:
	@:

import-on-empty:
	@TABLES=$$(ddev mysql -N -e "SHOW TABLES" 2>/dev/null | wc -l | tr -d ' '); \
	if [ "$$TABLES" = "0" ]; then \
		echo "Database is empty — pulling from Servd..."; \
		ddev exec php craft servd-asset-storage/local/pull-database; \
		ddev exec php craft up --interactive=0; \
	else \
		echo "Database has $$TABLES tables — skipping import."; \
	fi

# Extra commands
# Every make/*.mk file is included, so a project can add its own commands
# without editing this Makefile. Tag them `## [Group] Description` to list them
# in `make help`, and add a new group with `GROUPS += Name`.

-include make/*.mk
