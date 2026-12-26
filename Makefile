DOTFILES_DIR := $(shell pwd)
-include .env

HOST ?=
AQUA_CONFIG_FILE := $(DOTFILES_DIR)/config/.config/aquaproj-aqua/aqua.yaml
NODE_TOOLS_DIR := $(DOTFILES_DIR)/config/.config/node-tools
AQUA_BIN := $(if $(AQUA_ROOT_DIR),$(AQUA_ROOT_DIR),$(if $(XDG_DATA_HOME),$(XDG_DATA_HOME),$(HOME)/.local/share)/aquaproj-aqua)/bin
TOOL_ENV = env AQUA_GLOBAL_CONFIG="$(AQUA_CONFIG_FILE)" PATH="$(AQUA_BIN):/run/current-system/sw/bin:$$PATH"
NVIM_CONFIG_PROFILE ?= $(if $(XDG_STATE_HOME),$(XDG_STATE_HOME),$(HOME)/.local/state)/nvim-config/profile
NVIM_CONFIG_FLAKE := $(DOTFILES_DIR)/config/nix/nix-darwin\#packages.aarch64-darwin.nvim-config
NIX_AUTH = ghtkn exec -- sh -eu -c 'export NIX_CONFIG="$$(printf "%s\naccess-tokens = github.com=%s\n" "$${NIX_CONFIG:-}" "$$GITHUB_TOKEN")"; exec "$$@"' --

.PHONY: help ghtkn-auth rebuild tools-install nvim-build nvim-apply nvim-rollback update update-claude update-codex env clean

help:
	@echo "========================================="
	@echo "  dotfiles (nix-darwin / nh)"
	@echo "========================================="
	@echo ""
	@echo "  ./install.sh work        - 初回セットアップ"
	@echo "  ./install.sh personal    - 初回セットアップ"
	@echo "  make rebuild             - nh darwin switch"
	@echo "  make nvim-build          - Neovim設定だけをビルド"
	@echo "  make nvim-apply          - Neovim設定を適用"
	@echo "  make nvim-rollback       - Neovim設定を前世代へ戻す"
	@echo "  make tools-install       - aquaリンクとnpm系CLIをセットアップ"
	@echo "  make update              - aqua/pnpm/flake update + build + commit&push"
	@echo ""
	@echo "  HOST: work (koshiishi) | personal (itsuki54)"
	@echo ""

ghtkn-auth:
	@ghtkn exec -- true || { ghtkn auth -p && ghtkn exec -- true; }

rebuild: ghtkn-auth
	@test -n "$(HOST)" || (echo "HOSTが未設定。./install.sh work を先に実行してください。" >&2; exit 1)
	@$(NIX_AUTH) sudo --preserve-env=NIX_CONFIG darwin-rebuild switch --flake ~/src/github.com/nurazon59/dotfiles/config/nix/nix-darwin#$(HOST)
	@$(MAKE) tools-install

tools-install:
	@$(TOOL_ENV) aqua -c "$(AQUA_CONFIG_FILE)" install -l
	@$(TOOL_ENV) pnpm --dir "$(NODE_TOOLS_DIR)" install --frozen-lockfile

nvim-build: ghtkn-auth
	@$(NIX_AUTH) nix build --no-link --no-update-lock-file "$(NVIM_CONFIG_FLAKE)"

nvim-apply: ghtkn-auth
	@mkdir -p "$(dir $(NVIM_CONFIG_PROFILE))"
	@$(NIX_AUTH) nix build --no-link --no-update-lock-file --profile "$(NVIM_CONFIG_PROFILE)" "$(NVIM_CONFIG_FLAKE)"

nvim-rollback:
	@nix-env --profile "$(NVIM_CONFIG_PROFILE)" --rollback

update: ghtkn-auth
	@test -n "$(HOST)" || (echo "HOSTが未設定。./install.sh work を先に実行してください。" >&2; exit 1)
	@$(TOOL_ENV) ghtkn exec -e GITHUB_TOKEN -- aqua -c "$(AQUA_CONFIG_FILE)" update
	@$(TOOL_ENV) aqua -c "$(AQUA_CONFIG_FILE)" install -l
	@$(TOOL_ENV) pnpm --dir "$(NODE_TOOLS_DIR)" update --latest
	@cd $(DOTFILES_DIR)/config/nix/nix-darwin && $(NIX_AUTH) nix flake update
	@$(NIX_AUTH) nix build --no-link --no-update-lock-file "$(DOTFILES_DIR)/config/nix/nix-darwin#darwinConfigurations.$(HOST).system"
	@cd $(DOTFILES_DIR) && git add config/nix/nix-darwin/flake.lock config/.config/aquaproj-aqua/aqua.yaml config/.config/node-tools/package.json config/.config/node-tools/pnpm-lock.yaml && \
		git commit -m "chore(deps): update dependency" && git push
update-claude: ghtkn-auth
	@$(NIX_AUTH) nix flake update nix-claude-code --flake ~/src/github.com/nurazon59/dotfiles/config/nix/nix-darwin/
	@cd $(DOTFILES_DIR) && git add config/nix/nix-darwin/flake.lock && \
		git commit -m "chore(claude): update dependency" && git push
update-codex: ghtkn-auth
	@$(NIX_AUTH) nix flake update codex-cli-nix --flake ~/src/github.com/nurazon59/dotfiles/config/nix/nix-darwin/
	@cd $(DOTFILES_DIR) && git add config/nix/nix-darwin/flake.lock && \
		git commit -m "chore(codex): update dependency" && git push
env:
	@echo "HOST=$(HOST)" > $(DOTFILES_DIR)/.env
	@echo "  -> .env created (HOST=$(HOST))"
