# nix-config

NixOS and nix-darwin flake for Charlie's machines, with home-manager and
live-linked dotfiles.

## Hosts

| Host     | System              | Notes                                                              |
| -------- | ------------------- | ------------------------------------------------------------------ |
| lovelace | NixOS, x86_64       | Desktop. NVIDIA, open kernel module.                               |
| pascal   | NixOS, x86_64       | Desktop. GTX 1080 on the legacy_580 driver; iGPU and TPM disabled. |
| m5       | nix-darwin, aarch64 | Mac. GUI apps mostly come from Homebrew casks.                     |

Claude runs on either desktop, so check `hostname`. The desktops can only build
x86_64-linux, so m5 can be evaluated there but not built.

## Layout

- `flake.nix`: inputs and hosts. `nixpkgs` is nixos-26.11.
- `hosts/<host>/`: per-machine settings. nixos-generate-config writes
  `hardware.nix`, so don't edit it. Override it from `default.nix` (e.g. with
  `lib.mkForce`).
- `profiles/{nixos,darwin}/`: the module bundles hosts import.
- `modules/{common,nixos,darwin}/`: one concern per file; `common` works on
  both platforms.
- `home/`: home-manager for user `charlie`.
- `dots/`: raw app configs, linked rather than generated (see below).

## dots/ is live

`home/dots.nix` links each `dots/<dir>` to `~/.config/<dir>`, and loose files in
`dots/` to `~`. The links are out-of-store symlinks into `~/.dotfiles/dots`, so:

- Edits in the main checkout take effect with no rebuild. niri reloads on save.
  Doom reloads its config on `SPC h r r`.
- Edits in a worktree take effect only once merged into `~/.dotfiles`.
- Adding or removing a top-level entry in `dots/` needs a rebuild.
  Platform-specific dirs go in `linuxOnly` / `darwinOnly`.
- Apps that write state into their config dir go in `linkEntries`, which links
  the dir's entries one by one.
- Dux Shell writes `dots/niri/dms/`, which is gitignored. The shell was called
  DankMaterialShell, hence `dms`.

## Applying changes

Charlie runs the rebuilds, because they need sudo:

- NixOS: `nrs` (`sudo nixos-rebuild switch --flake ~/.dotfiles`)
- macOS: `drs` (`sudo darwin-rebuild switch --flake ~/.dotfiles`)
- After changing `dots/doom/packages.el`: `doom sync`, then restart the Emacs
  daemon.

## Checking a change

- Evaluate a host: `nix build --dry-run .#nixosConfigurations.<host>.config.system.build.toplevel`
  (m5: `.#darwinConfigurations.m5.system`). In a worktree session the isolation
  guard may refuse `nix eval`, but `nix build --dry-run` and
  `nix derivation show` still work.
- Build the current host with `nix build .#nixosConfigurations.<host>.config.system.build.toplevel -o <path>`,
  then run `nix store diff-closures /run/current-system <path>` to see which
  packages change.
- `nix flake check` checks formatting and evaluates every host. `nix fmt`
  fixes formatting. Both skip the generated `hardware.nix` files.
- niri: `niri validate -c <file>`. The config includes a file from `dms/`, so
  copy `~/.config/niri/dms` next to the file first.
- Lua (nvim, Hammerspoon) has no interpreter on PATH:
  `nix run --inputs-from . nixpkgs#lua -- -e 'assert(loadfile("<file>"))'`.
- GitHub: prefer `gh` to scraping raw URLs. Its login is per machine, so check
  `gh auth status`.

## Gotchas

- Nix builds ghostel's native module in `modules/common/doom-emacs.nix` from
  the `:pin` in `dots/doom/packages.el`. To bump it, change the `:pin` and
  build. Nix fails on the src hash, then on the `zigDeps` hash, and reports
  each new value to copy in.
- m5's Homebrew uses `onActivation.cleanup = "uninstall"`, which uninstalls
  any cask missing from `modules/darwin/homebrew.nix`.
- `allowInsecurePredicate` in `modules/nixos/desktop/packages.nix` makes
  nixpkgs ignore `permittedInsecurePackages`. To allow another insecure package,
  extend the predicate.
- Never change `system.stateVersion` or `home.stateVersion`.

## Conventions

- Format Nix with alejandra.
- Comments say why, briefly. Leave out debugging stories, version history and
  text copied from templates or READMEs. A workaround says what would let it be
  removed.
- Commit messages are short and lowercase, optionally `area: summary`
  (e.g. `mpv: fetch larger pieces`).
- Commit without asking, and merge tested changes into `main`. Ask before
  pushing.
