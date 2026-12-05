zsh-notify
===

Desktop notifications for long-running commands in ZSH, plus a CLI and hooks
for sending them from scripts.

This is a personal fork of [marzocchi/zsh-notify][upstream] and is not intended
to be merged back upstream. See [Differences from upstream](#differences-from-upstream)
for what changed.

Requirements
---

- macOS: [terminal-notifier][terminal-notifier], and Terminal.app,
  [iTerm2][iterm2], [Ghostty][ghostty] or [WezTerm][wezterm].
- Linux (and possibly other systems): `notify-send` (from [libnotify][libnotify]),
  `xdotool` and `wmctrl`. Any terminal should work, as `xdotool` and `wmctrl`
  query the window state.
- Optional: [fzf][fzf] for `zsh-notify-list-sounds`, and tmux for the bell
  flag.

Installation
---

With [sheldon][sheldon]:

```toml
[plugins.zsh-notify]
github = "suda-3156/zsh-notify"
```

Or clone the repository and source `notify.plugin.zsh` in your `~/.zshrc`.
Other plugin managers work the same way with `suda-3156/zsh-notify`, for
example `antigen bundle suda-3156/zsh-notify` or `zgen load suda-3156/zsh-notify`.
For Oh-My-Zsh, clone into `${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/notify`
(the directory must be named `notify`) and add `notify` to `plugins=(...)`.

Loading the plugin also adds the `zsh-notify` CLI to `PATH`.

Configuration
---

Set options with `zstyle` **after** loading the plugin:

```zsh
zstyle ':notify:*' command-complete-timeout 15
zstyle ':notify:*' success-title "Done in #{time_elapsed}!"
```

| Option | Default | Description |
| --- | --- | --- |
| `command-complete-timeout` | `10` | Minimum run time in seconds before a command notifies. |
| `success-title` / `error-title` | `Command succeeded (in #{time_elapsed})` / `Command failed (in #{time_elapsed})` | Notification titles. `#{time_elapsed}` becomes the run time, formatted as `2s`, `01:23` or `01:02:03`. |
| `success-sound` / `error-sound` | `Submarine` / `Basso` | Path to an audio file, or a macOS alert sound name. Empty for no sound. |
| `success-icon` / `error-icon` | empty | Path to an image, or a URL on macOS. |
| `always-notify-on-failure` | `no` | Notify on failure even when the command finishes before `command-complete-timeout`. |
| `blacklist-regex` | empty | Commands matching this extended regex never notify. See also [Skipping commands](#skipping-commands). |
| `enable-on-ssh` | `yes` | Notify when connected over SSH. |
| `check-focus` | `yes` | Skip the notification while the terminal (and tmux pane) is focused. |
| `always-check-active-window` | `no` | Check the `WINDOWID` variable on every command. |
| `activate-terminal` | `no` | Bring the terminal to the front when notifying. |
| `disable-urgent` | `no` | Do not set the window urgency hint (Linux only). |
| `app-name` | empty | Application name passed to `notify-send` (Linux only). |
| `expire-time` | `1000` | Expiration in milliseconds passed to `notify-send` (Linux only). |
| `tmux-bell` | `yes` | Ring the bell in the pane when notifying inside tmux. See [tmux](#tmux). |
| `show-config-validation` | `yes` | Warn at load time about options the current terminal or platform does not support. |
| `error-log` | `/dev/stderr` | Where to write errors, e.g. `/dev/null`. |
| `notifier` | `notifier-zsh-notify` | Command that sends notifications. It receives the type (`success` or `error`), the elapsed seconds and the exit status as arguments, and the command line on stdin. |

### Skipping commands

`ZSH_NOTIFY_SKIP_NOTIFY_COMMANDS` lists commands that never notify. A command
matches when it starts with an entry after alias expansion. The default list
holds interactive commands such as `git`, `nvim`, `ssh` and `man`.

```zsh
# Add a command
ZSH_NOTIFY_SKIP_NOTIFY_COMMANDS+=("htop")

# Or clear the default list
ZSH_NOTIFY_SKIP_NOTIFY_COMMANDS=()
```

### tmux

Inside tmux, the terminal is the one attached to the session, as tmux reports
it in `client_termtype`, so the focus check and the app a notification opens
follow the terminal you attach from. When tmux has no client or cannot report
the terminal, as with Terminal.app, the environment decides.

When a notification is sent inside tmux, the bell rings in the command's pane,
so a background window gets `window_bell_flag`. With tmux's default
`window-status-bell-style` the window is highlighted in the status line; to
show a marker instead:

```tmux
set -g window-status-format '#I:#W#{?window_bell_flag, !,}'
set -g window-status-bell-style none
```

The bell is written to the pane's TTY, so it also rings when the caller
captures stdout, as Claude Code hooks do.

CLI
---

`zsh-notify` sends a notification from scripts and hooks:

```bash
# Basic notification
zsh-notify "Build completed"

# Success notification with custom title and sound
zsh-notify -t success -T "Tests passed" -s Glass "All 42 tests passed"

# Error notification with elapsed time
zsh-notify -t error -e 120 "Build failed: syntax error"

# From stdin (useful in pipes)
echo "Deployment complete" | zsh-notify -t success -e 300

# With custom icon
zsh-notify -i /path/to/icon.png "Download complete"
```

| Option | Description |
| --- | --- |
| `-t, --type TYPE` | Notification type: `success` or `error` (default: `success`). |
| `-T, --title TITLE` | Notification title. |
| `-e, --elapsed SECONDS` | Time elapsed in seconds (default: `0`). |
| `-s, --sound SOUND` | Sound to play (file path or macOS sound name). |
| `-i, --icon ICON` | Icon to display (file path, or URL on macOS). |
| `-a, --activate` | Activate the terminal after notifying (macOS only). |
| `-u, --urgent` | Set the urgency hint (Linux only). |
| `-m, --message MESSAGE` | Message text (alternative to the positional argument). |
| `-h, --help` | Show help. |

The CLI runs non-interactively and does not read `~/.zshrc`, so zstyles and
hooks set there do not apply. Use the options above instead.

Hooks
---

Functions registered as hooks run after every notification the plugin sends,
for example to log notifications or forward them elsewhere. They receive:

1. `$1`: notification type, `success` or `error`
2. `$2`: time elapsed in seconds
3. `$3`: formatted time, e.g. `2s` or `01:23`
4. `$4`: notification title
5. `$5`: command that was executed
6. `$6`: exit status of the command

```zsh
my-notification-logger() {
    local type=$1 formatted_time=$3 command=$5 exit_status=$6
    echo "$(date '+%Y-%m-%d %H:%M:%S') [$type] $command (${formatted_time}, exit: $exit_status)" >> ~/.zsh-notify.log
}

zsh-notify-register-hook my-notification-logger
```

Manage hooks with `zsh-notify-register-hook`, `zsh-notify-unregister-hook`,
`zsh-notify-list-hooks` and `zsh-notify-clear-hooks`.

Utilities
---

- `zsh-notify-list-sounds` picks a macOS system sound with fzf, previewing
  each one, and prints the zstyle that sets it.
- `zsh-notify-list-supported-features` prints which options the current
  terminal and platform support.

Differences from upstream
---

The fork branches from upstream `master` at `9c1dac8` (2023-04-30), which is
still upstream's latest commit. The [full diff][compare] is on GitHub.

Behavior:

- **Ghostty and WezTerm support** on macOS.
- **Command skip list** (`ZSH_NOTIFY_SKIP_NOTIFY_COMMANDS`), checked before
  `blacklist-regex`. The idea comes from
  [this post](https://eiji.page/blog/zsh-long-command-notify/).
- **Changed defaults**: `command-complete-timeout` is 10 instead of 30,
  `expire-time` is 1000 instead of 0, the titles read "Command succeeded" and
  "Command failed", the sounds are `Submarine` and `Basso`, `enable-on-ssh` is
  on and `always-notify-on-failure` is off.
- **Configuration validation** at load time (`show-config-validation`).
- **tmux bell** (`tmux-bell`).
- **The notifier function is renamed** from `zsh-notify` to
  `notifier-zsh-notify`, and custom notifiers receive the exit status as a
  third argument. A configuration that sets `notifier` to `zsh-notify` must be
  updated.

Additions:

- The `zsh-notify` CLI.
- Notification hooks.
- `zsh-notify-list-sounds` and `zsh-notify-list-supported-features`.

Development:

- The shell scripts are formatted with 4-space indentation, and zsh-only
  syntax was replaced with common syntax where it was not needed.
- **No tests were added for the fork's changes.** `tests/` is upstream's and
  covers only upstream behavior.

License
---

MIT. See [LICENSE.md](LICENSE.md).

[upstream]: https://github.com/marzocchi/zsh-notify
[compare]: https://github.com/marzocchi/zsh-notify/compare/master...suda-3156:zsh-notify:master
[terminal-notifier]: https://github.com/julienXX/terminal-notifier
[libnotify]: https://github.com/GNOME/libnotify
[iterm2]: https://iterm2.com/
[ghostty]: https://ghostty.org/
[wezterm]: https://wezterm.org/
[fzf]: https://github.com/junegunn/fzf
[sheldon]: https://github.com/rossmacarthur/sheldon
