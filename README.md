# BaseNvim

A bare-bones Neovim config with terminal setup included for Linux and macOS.
BaseNvim is deliberately a pure “super text editor”: optimized Vim workflows
and modern text tooling, without LSPs, completion, autocorrect, or AI.

Day to day it comes down to three things: moving between panes, finding
files and text, and reviewing Git changes. Those come first; setup and
everything else is reference material further down.

Leader is `<Space>`. The tmux prefix is `Ctrl+S`: press and release it, then
press the next key.

## Moving between panes

Neovim windows and tmux panes behave as one grid. The same keys cross from an
editor window into a terminal pane and back.

| Key | Action |
|---|---|
| `Ctrl+H/J/K/L` | Move left / down / up / right |
| `Ctrl+S`, then `h/j/k/l` | Resize in that direction; keep pressing to keep resizing |
| `<Space>\` / `<Space>-` | Split the Neovim window left/right or top/bottom |
| `<Space>w` | Close the Neovim window |
| `Ctrl+S`, `%` / `"` | Split the tmux pane left/right or top/bottom |
| `Ctrl+S`, `z` | Zoom the tmux pane to full screen, and back |
| `Ctrl+S`, `x` | Kill the tmux pane |

## Finding things

| Key | Action |
|---|---|
| `<Space>ff` | Find a file by name |
| `<Space>fw` | Search for text across the project |

## Reviewing Git changes

Five keys open everything, all under `<Space>g`:

| Key | Shows |
|---|---|
| `<Space>gd` | Everything uncommitted |
| `<Space>gm` | Everything this branch changed since it forked from main/master, uncommitted edits included |
| `<Space>gh` | The commits that touched the current file |
| `<Space>gh` after selecting lines | Only the commits that changed those lines |
| `<Space>gH` | The commit log for the whole repository |

Each one opens Diffview in its own tab. Your normal editor tab stays exactly
as you left it underneath, and `q` brings you back to it.

### Inside a diff (`<Space>gd`, `<Space>gm`)

```
┌ changed files ┬ before ───────────┬ after ────────────┐
│ M init.lua    │ old version,      │ new version,      │
│ M git.lua     │ removals in red   │ additions in green│
│ A notes.md    │                   │                   │
└───────────────┴───────────────────┴───────────────────┘
```

The cursor starts in the file list on the left and the first file is already
showing. The after side is the real file on disk, so you can edit it right
there. Unchanged stretches of code are folded away so only the changes show.

| Key | Action |
|---|---|
| `<Tab>` / `<S-Tab>` | Next / previous file |
| `]c` / `[c` | Next / previous change in the file |
| `j` / `k`, then `Enter` | Pick a specific file from the list |
| `Ctrl+H` / `Ctrl+L` | Move between the file list, the before side, and the after side |
| `zo` / `zR` | Unfold the hidden code under the cursor / all of it |
| `s` (in the file list) | Stage or unstage the file |
| `<Space>b` | Hide or show the file list for more room |
| `gf` | Leave the diff and open this file in the normal editor |
| `q` | Close the diff |
| `g?` | List every available key |

`<Tab>` and `]c` work from any of the three panes, so a full review is just:
`<Space>gm`, then `]c` until the file runs out, `<Tab>` for the next file,
and `q` when done.

### Inside a history (`<Space>gh`, `<Space>gH`)

```
┌ before this commit ───────┬ after this commit ────────┐
│                           │                           │
├ commits, newest first ────┴───────────────────────────┤
│ a1b2c3d  Fix the parser            Ethan   2 days ago │
│ 9f8e7d6  Add the parser            Ethan   3 weeks ago│
└───────────────────────────────────────────────────────┘
```

The cursor starts in the commit list at the bottom, with the newest commit's
change showing above it.

| Key | Action |
|---|---|
| `<Tab>` / `<S-Tab>` | Next (older) / previous (newer) commit |
| `j` / `k`, then `Enter` | Pick a specific commit from the list |
| `]c` / `[c` | Next / previous change within the commit |
| `L` (in the commit list) | Show the full commit message |
| `y` (in the commit list) | Copy the commit hash |
| `Ctrl+K` / `Ctrl+J` | Move between the diff and the commit list |
| `q` | Close the history |
| `g?` | List every available key |

To follow one piece of code through time, select it first (`V` for a line,
`vip` for a block), press `<Space>gh`, then keep pressing `<Tab>` to walk back
through each commit that changed it. In the whole-repository log (`<Space>gH`)
a commit can hold several files, and `<Tab>` steps through each of them in
turn.

### While editing

Changed lines are marked in the left margin as you type.

| Key | Action |
|---|---|
| `]c` / `[c` | Next / previous changed block in this file |
| `<Space>gp` | Preview what the block looked like before |
| `<Space>gs` | Stage the block; press again to unstage |
| `<Space>gr` | Reset the block to the committed version |
| `<Space>gb` | Blame the file: `s` shows the commit for the current line, `r` re-blames from before it |

Use the regular `git` CLI in a neighboring tmux pane for commits, branches,
rebases, and remote operations.

## Everything else

Press `<Space>` and wait to see every binding via which-key.

| Key | Action |
|---|---|
| `<Space>e` | Toggle file explorer |
| `<Space>E` / `<Space>C` | Add another root to the same explorer / clear added roots |
| `<Space>fc` (normal/visual) | Find word under cursor / selected text across the codebase |
| `<Space>fr` | Find and replace across codebase |
| `<Tab>` / `<S-Tab>` | Next / previous buffer |
| `<Space>x` | Close buffer |
| `<Space><Space>` | Find open buffers |
| `<Space>q` | Toggle the quickfix list (`>` / `<` expands / collapses context) |
| `ih` (operator/visual) | Select the current Git hunk |
| `<Space>uu` | Browse the current buffer's visual undo tree |
| `<Space>ut` | Toggle sticky Treesitter scope context |
| `<Space>um` | Toggle rendered Markdown in the current buffer |
| `<Space>ui` | Preview the image link under the cursor |

The explorer deliberately shows hidden files, gitignored files, build output,
and submodule contents. fzf-lua file and grep searches include hidden and
gitignored content but exclude `.git`, `build*`, and `node_modules` directories.

Trailing whitespace is trimmed when saving ordinary editable files. The config
skips whitespace-sensitive Markdown, diff, mail, and commit buffers, while a
project's explicit EditorConfig policy always takes precedence.

`<Space>uu` displays Neovim's native branching undo history with a diff preview;
move through states with `j`/`k` and press `Enter` to restore one. `<Space>ut`
toggles the sticky function/class/scope context, deliberately limited to two
lines.

### Formulas

LaTeX formulas in Markdown (`$...$` and `$$...$$`) render as Unicode text, so
they work in any terminal. This needs `utftex` on `PATH`; without it formulas
stay as raw LaTeX. Homebrew has it. On Linux, build it from
[libtexprintf](https://github.com/bartp5/libtexprintf). The line under the
cursor always shows its source.

### Images

Snacks renders an image opened with `Enter`/`l` inside Neovim and renders image
links inline in supported documents. `<Space>ui` previews the image link under
the cursor; Explorer's `o` always opens the file in the system image viewer.

Inline display requires a terminal with the Kitty graphics protocol. On Linux,
use Kitty or Ghostty with tmux 3.3+; the tracked tmux config enables graphics
passthrough. GNOME Terminal does not support the protocol, so use Explorer's
`o` there. The same limitation applies to macOS Terminal.app. WezTerm can show
image buffers but Snacks does not support inline document images in WezTerm.
ImageMagick converts non-PNG formats. See the
[Snacks.image documentation](https://github.com/folke/snacks.nvim/blob/main/docs/image.md)
for supported formats and terminals.

### Plugin updates

Plugins are managed by Neovim's native `vim.pack`. The committed
`nvim-pack-lock.json` records exact working revisions. Run `:PackUpdate`, review
the changes, use `:write` to accept or `:quit` to discard, then run `:restart`.

### Configuration check

Run `./scripts/check-nvim.sh` after structural config changes to verify a clean
headless startup without writing logs, cache files, or state into the repository.
Run it from the installed/symlinked config so native packages use its lockfile.

## tmux reference

| Key | Action |
|---|---|
| `Ctrl+S`, `c` | New tmux window |
| `Ctrl+S`, `n` / `p` | Next / previous tmux window |
| `Ctrl+S`, `C` | Kill current tmux window |
| `Ctrl+S`, `d` | Detach from tmux |
| `Ctrl+S`, `i` | Show the current session, window, and pane |
| `Ctrl+S`, `s` / `w` | Browse sessions / windows |
| `Ctrl+S`, `$` | Rename the current session |
| `Ctrl+S`, `S` / `R` | Save / restore tmux sessions and pane layouts |
| `Ctrl+S`, `r` | Reload `~/.tmux.conf` |

Useful session commands:

```bash
tmux                         # create a session
tmux new -s project          # create a named session
tmux attach                  # attach to the most recent session
tmux attach -t project       # attach to a named session
tmux ls                      # list sessions
```

Use one named session per project. tmux-resurrect preserves session names,
windows, pane layouts, working directories, and its conservative program list
across tmux or machine restarts. Save with `Ctrl+S`, `S` and restore with
`Ctrl+S`, `R`. It relaunches Neovim but deliberately does not add a second
Neovim session manager or attempt to reconstruct unsaved editor state.

TPM manages the resurrect plugin. After adding or changing tmux plugins, use
`Ctrl+S`, `I` to install and `Ctrl+S`, `U` to update them. The persistent status
bar remains disabled, so automatic tmux-continuum snapshots are intentionally
not enabled.

### Copy mode

Press `Ctrl+S`, then `[` to enter vi copy mode. Move with vi keys, press `v` to
start a selection, and `y` to copy it to the system clipboard. Rectangle select
is `Ctrl+V`. Mouse selections also copy on release. The config uses macOS's
`pbcopy`, Wayland's `wl-copy`, or X11's `xclip` rather than requiring OSC 52
support from the terminal.

## Setup

Native vim.pack · fzf-lua · Snacks Explorer · Diffview · gitsigns · Quicker · mini.icons · OneDark Warmer · heirline

Requires Neovim 0.12+, tmux 3.3+, fzf 0.36+, tree-sitter-cli 0.26.1+,
ImageMagick, and the tmux plugin manager (TPM).

### macOS

Use the built-in Terminal.app. The tracked setup script installs the Nerd Font
when needed, imports a matching OneDark Warmer profile, and makes it the default.

```bash
# 1. Dependencies
brew install neovim tmux git ripgrep fd make node fzf tree-sitter-cli imagemagick utftex

# 2. Clone this repo, then run the rest from inside it
git clone <this-repo-url> BaseNvim && cd BaseNvim

# 3. Terminal font and colors (opens Terminal once to import the profile)
./scripts/setup-macos-terminal.sh

# 4. tmux config (back up a regular file, then symlink the tracked config)
if [ -e ~/.tmux.conf ] || [ -L ~/.tmux.conf ]; then mv ~/.tmux.conf ~/.tmux.conf.bak; fi
ln -s "$(pwd)/tmux/tmux.conf" ~/.tmux.conf
if [ ! -d ~/.tmux/plugins/tpm/.git ]; then git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm; fi
~/.tmux/plugins/tpm/bin/install_plugins

# 5. Shell config (prepends vi mode + fzf to the existing zshrc)
{ cat ./shell/zshrc; cat ~/.zshrc 2>/dev/null; } > ~/.zshrc.new && mv ~/.zshrc.new ~/.zshrc && source ~/.zshrc

# 6. Neovim config
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null
ln -s "$(pwd)" ~/.config/nvim

# 7. Open a new Terminal window, start tmux, then launch Neovim.
tmux
nvim
```

### Linux

The automated terminal profile targets GNOME Terminal, the Ubuntu desktop
default. The package examples also target Ubuntu; adjust them for another
distribution.

```bash
# 1. Dependencies
sudo apt update
sudo apt install -y tmux openssh-client git ripgrep fd-find build-essential clang libclang-dev curl fzf unzip wl-clipboard xclip imagemagick fontconfig python3

# Ubuntu's cargo/rustc packages can be too old for tree-sitter-cli, so install
# the current stable Rust toolchain with rustup instead.
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal
. "$HOME/.cargo/env"
rustc --version

# nvim-treesitter main requires tree-sitter-cli >= 0.26.1 (do not install it with npm).
cargo install tree-sitter-cli --locked

# Install latest Neovim (this config requires v0.12+)
sudo add-apt-repository ppa:neovim-ppa/unstable -y
sudo apt update
sudo apt install -y neovim

# Install nvm and Node.js 22 (do not use apt's nodejs/npm)
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
nvm install 22
nvm alias default 22

# 2. Clone this repo, then run the rest from inside it
cd ~
git clone <this-repo-url> BaseNvim && cd BaseNvim

# 3. GNOME Terminal font and colors
./scripts/setup-linux-terminal.sh

# 4. tmux config
if [ -e ~/.tmux.conf ] || [ -L ~/.tmux.conf ]; then mv ~/.tmux.conf ~/.tmux.conf.bak; fi
ln -s "$(pwd)/tmux/tmux.conf" ~/.tmux.conf
if [ ! -d ~/.tmux/plugins/tpm/.git ]; then git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm; fi
~/.tmux/plugins/tpm/bin/install_plugins

# 5. Shell config (prepends vi mode + fzf to the existing bashrc)
{ cat ./shell/bashrc; cat ~/.bashrc 2>/dev/null; } > ~/.bashrc.new && mv ~/.bashrc.new ~/.bashrc && source ~/.bashrc

# 6. Neovim config
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null
ln -s "$(pwd)" ~/.config/nvim

# 7. Open a new terminal window, start tmux, then launch Neovim.
tmux
nvim
```
