# nix-starter

A minimal, modular [nix-darwin](https://github.com/LnL7/nix-darwin) + [Home Manager](https://github.com/nix-community/home-manager)
flake for a macOS machine. Clone it, change two names, rebuild.

The layout is modeled after [RGBCube's ncc](https://github.com/RGBCube/ncc):
`flake.nix` auto-discovers hosts, `lib/` holds the system builder, `modules/` holds
reusable pieces, `users/` holds per-user Home Manager config.

---

## 1. Prerequisites

### Determinate Nix (required as shipped)

```sh
curl -fsSL https://install.determinate.systems/nix | sh -s -- install
```

**This matters.** `modules/darwin/nix.nix` sets `nix.enable = false`, which hands
`/etc/nix/nix.conf` to Determinate Nix and makes nix-darwin's own `nix.settings.*`
options **silent no-ops**. Extra caches go in `/etc/nix/nix.custom.conf` instead, which
Determinate's `nix.conf` pulls in via `!include nix.custom.conf`.

If you'd rather use the **stock** Nix installer, edit `modules/darwin/nix.nix`:
delete `nix.enable = false;`, delete the `environment.etc."nix/nix.custom.conf"` block,
and put the settings back the normal way:

```nix
nix.settings = {
  extra-substituters = [ "https://nix-community.cachix.org" ];
  extra-trusted-public-keys = [
    "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
  ];
  auto-optimise-store = true;
};
```

### Xcode command line tools

```sh
xcode-select --install
```

---

## 2. Make it yours

Pick a hostname. Everything below uses `mymac` as the example - substitute freely.

**a. Rename the host directory** (its name *is* the flake attribute):

```sh
mv hosts/example-mac hosts/mymac
```

**b. Set the hostname to match**, in `hosts/mymac/configuration.nix`:

```nix
networking.hostName = "mymac";
```

And on the machine itself:

```sh
sudo scutil --set LocalHostName mymac
```

**c. Set your username** - also in `hosts/mymac/configuration.nix`. Replace both
occurrences of `CHANGE_ME` with the output of `whoami`:

```nix
my.darwinUser = {
  name = "alice";
  # gitSigningKey = "YOUR_GPG_KEY_ID";   # uncomment to sign commits
};

home-manager.users.alice.imports = [
  ../../modules/home/programs/claude-skills.nix
];
```

**d. Set your Git identity** in `users/darwin/programs/git.nix` (marked `# CHANGE ME`).

**e. Intel Mac?** Two changes, not one. `nixpkgs` here tracks `nixos-unstable`, and
**nixpkgs 26.11 has dropped x86_64-darwin support**, so flipping the platform alone fails
to evaluate. You also need to pin nixpkgs to the last branch that supports it:

```nix
# flake.nix
nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
```

```nix
# modules/darwin/nix.nix
nixpkgs.hostPlatform = "x86_64-darwin";
```

Then `nix flake update nixpkgs`. Note that 26.05 only receives security fixes until the
end of 2026. On Apple Silicon, ignore all of this - the defaults are correct.

---

## 3. Build it

First time (nix-darwin isn't installed yet, so run it from the flake):

```sh
nix run nix-darwin -- switch --flake .#mymac
```

Every time after that:

```sh
sudo darwin-rebuild switch --flake .#mymac
```

Useful while editing:

```sh
nix flake check                                    # evaluate without building
darwin-rebuild build --flake .#mymac               # build, don't activate
```

---

## 4. Layout

```
flake.nix                     inputs + host auto-discovery
lib/system.nix                darwinSystem' - the builder every host calls
hosts/<name>/default.nix      entrypoint; calls lib.darwinSystem'
hosts/<name>/configuration.nix machine facts: hostname, user  <- you edit this
modules/darwin/               reusable system modules (nix, overlays, user, ...)
modules/home/programs/        reusable Home Manager modules
users/darwin/home.nix         the Home Manager root for the managed user
users/darwin/packages.nix     user packages
users/darwin/programs/        per-program Home Manager config
```

**Adding a second machine** is just a new directory:

```sh
cp -r hosts/mymac hosts/laptop
# edit hostName + user, then:
darwin-rebuild switch --flake .#laptop
```

`flake.nix` picks it up automatically - no wiring to update.

**Custom options** live under the `my.*` namespace (`my.darwinUser`,
`my.programs.taskwarrior`). See `modules/darwin/user.nix` for the pattern: declare
`options.my.*`, guard the `config` block with `lib.mkIf`.

---

## 5. What's in the box

- **Shell tooling:** starship, carapace, zellij, ripgrep, fd, fzf, direnv, devenv
- **Git:** difftastic as the external differ, mergiraf as the merge driver, `git dlog`/
  `git ds`-style aliases, optional GPG signing
- **Editors:** neovim, helix
- **JS:** node 22, pnpm, deno
- **AI CLIs:** claude-code, codex
- **Ghostty:** config only. Ghostty itself is expected to be installed as a normal macOS
  app (`package = null` means Home Manager writes the config and nothing else). Install it
  from [ghostty.org](https://ghostty.org) or skip it by removing the import from
  `users/darwin/home.nix`.
- **Taskwarrior:** enabled via `my.programs.taskwarrior.enable`

Don't want something? Delete it from `users/darwin/packages.nix` or drop the import from
`users/darwin/home.nix`.

### The overlays

`modules/darwin/overlays.nix` disables test suites for a few packages that fail to build
on darwin, and builds `starship` without its `notify` feature (notify-rust /
mac-notification-sys crashes the darwin linker). Leave these alone unless you hit a
different build failure - the comments explain why each one is there.

---

## 6. Updating pinned sources

Flake inputs update with `nix flake update` (or `nix flake update <input>` for one).

Some modules pin an external repo with `pkgs.fetchFromGitHub` (rev + hash baked in)
rather than a flake input - `modules/home/programs/claude-skills.nix` is the example.
To bump one:

1. Prefetch the commit you want to get its hash:

   ```sh
   nix flake prefetch github:<owner>/<repo>/<rev>
   ```

2. Update `rev` and `hash` in the module with the values it prints.
3. Rebuild.

---

## 7. Deliberately left out

This is a starter, not a full config. Not included:

- Nushell config (the `programs/nushell.nix` module + `config.nu`/`env.nu`)
- A Neovim config tree. The trick worth knowing: symlink it *out of store* with
  `config.lib.file.mkOutOfStoreSymlink` so the files stay writable and live-editable -
  a `./nvim` path literal would copy into the nix store and die on GC.
- NixOS hosts (this flake is darwin-only; `lib/system.nix` would need a `nixosSystem'`)
- Stylix theming, and any window-manager / desktop config

Ask Shaun if you want any of those - they exist in the full dotfiles repo this was
carved out of.
