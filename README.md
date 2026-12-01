Forked from [Caarlos0 dotfiles](https://github.com/caarlos0/dotfiles.fish)

## Installation

### Install

On a fresh Mac, run these in order. `bootstrap.fish` needs `fish`, and the
OpenCode step needs `bun`; both come from the Brewfile, so it has to be
installed first.

1. Install Homebrew (it also installs the Xcode Command Line Tools, which
   provide `git`; if that fails, run `xcode-select --install`):

   ```console
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```

2. Clone the repo and install the Brewfile (`fish`, `starship`, `bun`, `nvm`,
   apps):

   ```console
   git clone https://github.com/stvmachine/dotfiles_v3 ~/.dotfiles
   brew bundle --file ~/.dotfiles/macos/Brewfile
   ```

3. Run the bootstrap:

   ```console
   cd ~/.dotfiles
   ./script/bootstrap.fish
   ```

What bootstrap does with existing files:

- Files it replaces with symlinks (`*.symlink` → `~/.<name>`, fish plugins,
  ssh config) and an existing `~/.gitconfig` are moved to `<name>.backup`.
- Files in `~/.config/fish/conf.d/` with the same name as one of the repo's
  `*/conf.d/*.fish` are **overwritten without a backup**.
- An existing `~/.config/opencode` that isn't the opencode-config clone is
  moved to `~/.config/opencode.backup-<timestamp>`.

#### Update

To update, pull and run the bootstrap script again:

```console
cd ~/.dotfiles
git pull origin main
./script/bootstrap.fish
```

## Revert

Reverting is not totally automated, but it pretty much consists in removing
the fish config and dotfiles folder, as well as moving back some config files.

```console
rm -rf ~/.dotfiles $__fish_config_dir
rm -rf ~/.config/opencode ~/.config/ocx
bun remove --global ocx
```

The bootstrap script would have created a bunch of symlinks that will now be broken.
You will have to investigate those manually.
Where a file already existed, bootstrap moved it to `<name>.backup` (see the
list above); move those back. Overwritten `conf.d` files can't be restored.

## SSH keys / GitHub

GitHub access uses one SSH key per identity, selected via SSH host aliases
(`github-personal`, `github-work`) declared in `ssh/config.dotfiles`. Private
keys live in `~/.ssh/` and are **never committed** — only the host config is
version-controlled here.

`ssh/install.fish` (run by `bootstrap.fish`) makes `~/.ssh` private, pins
`config.dotfiles` to `0600` (ssh rejects group/world-writable configs), and
pre-seeds github.com host keys so the first `ssh -T git@github-*` doesn't stall
on host verification.

### Add a key (first time, or on a new machine)

```console
add-github-profile personal "Your Name" "you@example.com"
# or: add-github-profile work "Your Name" "you@work.example.com"
```

This generates the key (`~/.ssh/id_ed25519` for personal,
`~/.ssh/id_work_ed25519` for work), loads it into the macOS keychain, persists
the `GIT_PERSONAL_*` / `GIT_WORK_*` identity, and appends the matching `Host`
block to `ssh/config.dotfiles` if it isn't already there.

Copy the public key and upload it to GitHub
(**Settings → SSH and GPG keys → New SSH key**):

```console
pbcopy < ~/.ssh/id_ed25519.pub      # or: ~/.ssh/id_work_ed25519.pub
```

> The bundled `pubkey` helper runs `ssh-add -L | pbcopy`, which copies every
> key in the agent. On a fresh machine that's fine, but `pbcopy < <key>.pub`
> is unambiguous when multiple keys are loaded.

Then verify:

```console
ssh -T git@github-work        # or: git@github-personal
```

Run `add-github-profile` once per identity per machine. Re-running is safe —
it skips keys and hosts that already exist.

## Git profiles

Per-repo work/personal identities. `git-profile-work` sets local `user.name`/`user.email` and rewrites remotes to `git@github-work:...`; `git-profile-personal` does the same for the personal account with `git@github-personal:...`. Identities come from `GIT_WORK_*` / `GIT_PERSONAL_*` env vars (or a prompt when unset); nothing is hardcoded.

Prerequisites: run `./script/bootstrap.fish` (puts `bin/` on PATH), and set up the `github-work` / `github-personal` SSH keys — see [SSH keys / GitHub](#ssh-keys--github) (`add-github-profile work|personal` does keys plus hosts).

```console
cd <repo>
git-profile-work  # or: gwork
git config user.name
git remote -v
```

Fresh clones need the profile applied once after cloning, since remotes default to `github.com`/HTTPS.
`git-profile-work` also converts `github-personal` remotes to work; `git-profile-personal` does not convert `github-work` remotes back.

## Terminals

Warp and Rio are configured to behave the same: `warp/settings.toml` and
`rio/config.toml` are symlinked into place by bootstrap. Both show the same
Starship prompt (from `starship/config.toml`), and both send Alt from left
Option so herdr's shortcuts work. See `AGENTS.md` for how they're kept in sync.

### Zed

`zed/settings.json`, `zed/keymap.json` and `zed/tasks.json` are symlinked into
`~/.config/zed/` by bootstrap. The keymap swaps a few built-ins for terminal
tools (all installed from the Brewfile):

| Key         | Opens                                         |
| ----------- | --------------------------------------------- |
| `cmd-g`     | [`lazygit`](https://github.com/jesseduffield/lazygit) |
| `cmd-alt-y` | [`yazi`](https://github.com/sxyazi/yazi) file manager; opening a file sends it to Zed |
| `cmd-alt-g` | the current branch's PR on GitHub (`gh pr view --web`) |
| `cmd-p`     | `tv files` ([television](https://github.com/alexpasmantier/television)), opens the pick in Zed |
| `cmd-f`     | `tv text`, opens the matching file and line in Zed |
| `cmd-alt-c` | a new Claude Code agent thread                |

Zed installs the extensions listed under `auto_install_extensions` in
`settings.json` on its next start: Oxc (the oxlint/oxfmt language servers) and
the BlackFox theme. The Oxc extension downloads `oxlint` and `oxfmt` from npm
unless the project already has them in `package.json`, so they aren't in the
Brewfile.

### Yazi

`yazi/yazi.toml`, `yazi/keymap.toml`, `yazi/package.toml` and `yazi/init.lua`
are symlinked into `~/.config/yazi/` by bootstrap, which then runs
`ya pkg install` to fetch the plugins pinned in `package.toml` (`toggle-pane`,
`zoom`, `piper`, `faster-piper`, `bunny`). The plugins themselves aren't
committed. `'` opens [bunny](https://github.com/stelcodes/bunny.yazi)'s
bookmark menu; its hops are set in `init.lua`. Image zoom uses
ImageMagick from the Brewfile, and Yazi's built-in PDF preview renders pages
with `pdftoppm` from poppler.

Markdown previews run `bin/glow-mermaid`, which draws ```` ```mermaid ```` blocks
as text diagrams with
[mermaid-ascii](https://github.com/AlexanderGrooff/mermaid-ascii), then renders
the file with `glow`. Diagrams mermaid-ascii can't draw (pie charts, class
diagrams, ...) show as source. mermaid-ascii isn't in Homebrew, so
`yazi/install.fish` builds it with `go install` into `~/.local/bin`.

### Dash

Bootstrap installs the docsets listed at the top of `dash/install.fish` (main
docsets, cheat sheets and user-contributed ones) by sending
[Dash](https://kapeli.com/dash) its install URLs, skipping the ones already
installed. Dash shows the downloads in Settings > Downloads. Add a docset by
adding it to those lists and running `$DOTFILES/dash/install.fish`.

Dash has no Yazi docset, so `dash/yazi-docset` builds one from
<https://yazi-rs.github.io/docs> into `~/.local/share/dash/Yazi.docset` and
adds it to Dash. Search it with
`yazi:` (e.g. `yazi:mgr.quit`, `yazi:ya.notify`). Bootstrap builds it when
it's missing; refresh it after a Yazi release with:

```fish
$DOTFILES/dash/yazi-docset
```

## OpenCode

OpenCode configuration lives in a **separate repo** —
[`stvmachine/opencode-config`](https://github.com/stvmachine/opencode-config) —
because it changes far more often than the rest of these dotfiles. `opencode/install.fish`
clones (or pulls) that repo directly into `~/.config/opencode` during bootstrap, then
rebuilds the generated preset config.

That repo holds `opencode.jsonc`, the OCX 3 profiles (`ocx/`),
`oh-my-opencode-slim` presets, and vendored skills. See its
README and `docs/PROFILES.md` for the profile → preset mapping and setup details.

Besides cloning, `opencode/install.fish` sets up `~/.config/ocx` from the
repo's `ocx/`, rebuilds the presets, and installs `ocx@next` with bun.
`opencode/conf.d/ocx.fish` puts `~/.bun/bin` on PATH so `ocx` resolves.

### Install

```console
cd ~/.dotfiles
./script/bootstrap.fish   # clones/updates ~/.config/opencode from opencode-config
```

> First-time setup needs the `github-personal` SSH key, since the clone is over
> SSH: run `add-github-profile personal "<name>" "<email>"` (see
> [SSH keys / GitHub](#ssh-keys--github)), then re-run bootstrap.


## Mac Setup

### macOS defaults

You use it by running:

```console
~/.dotfiles/macos/set-defaults.sh
```
