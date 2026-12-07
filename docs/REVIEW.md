# Review backlog

Findings from a review of the repository on 2026-12-07. No changes were made at
the time. At review time, all 17 regression tests passed and
`./install.sh --check` reported 0 errors. ShellCheck was not installed, so it
was not run.

Tick items off or delete them as they are resolved.

## Decisions needed

- [ ] **Waybar: enable or remove.** `exec waybar` is commented out in
      `stow/.config/sway/config`, so the default `bar {}` (swaybar) block runs.
  - The Waybar config only loads `modules-background.json`, so `modules.json`
    is unused.
  - Both module files point to missing tools and scripts: rofi,
    `~/.config/rofi/powermenu/powermenu.sh`, `scripts/swap.sh`,
    `scripts/Cava.sh` and `scripts/keyhint.sh`.
  - `custom/updates` is not in any module list, so
    `waybar/scripts/check_updates.sh` never runs.
  - Either enable Waybar and remove the `bar {}` block, or delete the Waybar
    files and remove `waybar` from `scripts/packages.sh` and `scripts/check.sh`.
- [ ] **Node manager: nvm or fnm.** `install_node` installs nvm, but this
      machine has no nvm and uses fnm instead.
  - The fnm block in `stow/.zshrc` hardcodes `/home/crs/.local/share/fnm`
    instead of using `$HOME`.
  - fnm is added to `PATH` after nvm, so fnm wins when both exist.
  - Use one manager consistently in the installer, `.profile`, `.zshrc` and
    `scripts/tests/test_tools.py`.

## Installer and agent configuration

- [ ] Add `jq` and `libnotify-bin` (which provides `notify-send`) to
      `scripts/packages.sh` and the tool list in `scripts/check.sh`. The Claude
      notification hook in `stow/.claude/settings.json` needs both. Because the
      hook ends in `|| true`, it fails silently without them.
- [ ] Pin the ccstatusline version in `stow/.claude/settings.json`.
      `npx ccstatusline@latest` can download whatever release is newest at
      startup.
- [ ] Stop piping the nvm installer straight into `bash` in `install_node`
      (`scripts/packages.sh`). Download it to a temporary file first, as
      `scripts/agents.sh` does.
- [ ] Back up `~/.profile` (for example, to `~/.profile.pre-dotfiles`) in
      `stow_dotfiles` instead of deleting it. Update the README warning to
      match.
- [ ] Add `rg`, `jq`, `notify-send`, `snap` and `swaybg` to the tool list in
      `scripts/check.sh`. Consider building its source-file list automatically
      instead of maintaining it by hand.
- [ ] Move `install_system_config` from `install.sh` into `scripts/`, where the
      other installation steps live.
- [ ] Make `install_keymapp` skip installing the udev rule and reloading udev
      when the rule is unchanged, as the other system-file installers do.

## Neovim

- [ ] `lua/plugins/gitsigns.lua`: replace the deprecated `next_hunk`,
      `prev_hunk` and `undo_stage_hunk` calls. Use `nav_hunk("next")` and
      `nav_hunk("prev")`. In diff mode, keep Neovim's own `]c` and `[c` by
      checking `vim.wo.diff` first.
- [ ] `lua/plugins/conform.lua`: replace `lsp_fallback = true` with
      `lsp_format = "fallback"`.
- [ ] `lua/plugins/go.lua`:
  - Remove `event = "CmdlineEnter"`, which loads go.nvim on every `:`. Loading
    by `ft` is enough.
  - The `build` step installs go.nvim's own copies of `gopls`, `goimports`
    and `gofumpt`, which Mason already provides. Consider removing it.
- [ ] `lua/config/options.lua`:
  - Remove the custom `vim.o.statusline`; lualine overrides it.
  - Fix the comment on `showmode = true`, which says the opposite of what the
    setting does.
  - Remove the manual undo-directory creation and the `encoding` setting;
    Neovim handles both.
- [ ] `lua/config/autocmds.lua`: put the `LspAttach` autocmd in the `Dotfiles`
      augroup. Its `K` and `<leader>rn` mappings duplicate Neovim's built-in
      `K` and `grn`.
- [ ] Reconsider `update_in_insert = true` in
      `lua/plugins/tiny-inline-diagnostic.lua`. It shows diagnostics while you
      type.

## Shell

- [ ] Load nvm only once in login shells. `.zprofile` sources `.profile`, which
      loads nvm, and `.zshrc` loads it again. Lazy-loading nvm would also
      speed up shell startup. This depends on the Node manager decision above.
- [ ] Load the Cargo environment only once. Both `.zshenv` and `.profile`
      source it.
- [ ] Avoid starting `go env GOPATH` on every shell startup in `.zshrc`.

## Desktop and applications

- [ ] Use or remove `stow/.config/kitty/tab_bar.py`. It only runs with
      `tab_bar_style custom`, but `kitty.conf` uses `separator`.
- [ ] Add Sway key bindings for screenshots with `grim` and `slurp`, which are
      already installed.
- [ ] Sway config cleanup:
  - Remove the stock example comments.
  - Remove trailing whitespace on the `thunar` and `firefox` bindings.
  - The swaybar clock updates every second but only shows minutes.
- [ ] Remove the `modelSettings` entries for old models from
      `stow/.claude/settings.json`.
