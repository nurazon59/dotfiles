# dotfiles

macOS dev environment managed with nix-darwin + home-manager.

## Setup

After installation, configure your GitHub App with `ghtkn init`. Make targets that need a token run `ghtkn auth` when authentication is required.

```bash
curl -fsSL https://raw.githubusercontent.com/nurazon59/dotfiles/main/install.sh | sh -s -- work
# or
curl -fsSL https://raw.githubusercontent.com/nurazon59/dotfiles/main/install.sh | sh -s -- personal

cd ~/src/github.com/nurazon59/dotfiles
make rebuild           # after config changes
```

## CLI tools

System packages are managed by Nix, CLI tools and runtimes by `config/.config/aquaproj-aqua/aqua.yaml`, and npm-based CLI tools by `config/.config/node-tools/package.json` and its lockfile. Only the three explicitly listed CLI wrappers in `node-tools/bin` are on PATH.

`make rebuild` sets up the CLI tools. To restore them separately, run `make tools-install`. Use project-local environments for Python and Rust.

## Neovim config

After the first `make rebuild` connects `~/.config/nvim` to the standalone profile, Lua changes can be built and applied without rebuilding nix-darwin:

```bash
make nvim-build
make nvim-apply
make nvim-rollback     # return to the previous applied generation
```

`make nvim-apply` updates the profile at `${XDG_STATE_HOME:-~/.local/state}/nvim-config/profile`. The profile keeps generations and their store paths available for rollback and garbage collection.
