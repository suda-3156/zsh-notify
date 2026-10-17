## About this fork

This is a personal fork of [zsh-notify](https://github.com/marzocchi/zsh-notify).
It is not intended to be merged back upstream. It branches from upstream
`master` at `9c1dac8` (2023-04-30), which is still upstream's latest commit.
The usage sections right below the introduction describe the fork's features;
everything after the horizontal rule is upstream's. Its install instructions
point to upstream, which does not include the changes below, so install
`suda-3156/zsh-notify` instead.

### Changes from upstream

Behavior:

- **Ghostty and WezTerm support** on macOS, alongside Terminal.app and iTerm2.
- **Command skip list**: `ZSH_NOTIFY_SKIP_NOTIFY_COMMANDS` holds commands
  that never notify, matched by prefix after alias expansion and checked
  before `blacklist-regex`. It ships with a default list (`git`, `nvim`,
  `ssh` and others). The idea comes from
  [this post](https://eiji.page/blog/zsh-long-command-notify/).
- **Changed defaults**: `command-complete-timeout` is 10 instead of 30,
  `expire-time` is 1000 instead of 0, the titles read "Command succeeded" and
  "Command failed", the sounds are `Submarine` and `Basso`, `enable-on-ssh` is
  on and `always-notify-on-failure` is off.
- **Configuration validation**: loading the plugin warns about zstyles the
  current terminal or platform does not support (toggle with
  `show-config-validation`). `zsh-notify-list-supported-features` prints the
  support matrix.
- **tmux bell**: notifying inside tmux rings the bell in the command's pane,
  so a background window gets `window_bell_flag` and the status line can mark
  it (toggle with `tmux-bell`). The bell is written to the pane's TTY, so it
  also works when the caller captures stdout, as Claude Code hooks do.
- **`zsh-notify-list-sounds`** picks a macOS system sound with fzf, previewing
  each one, and prints the zstyle to set it.
- **The notifier function is renamed** from `zsh-notify` to
  `notifier-zsh-notify`, and the `notifier` zstyle default follows. A
  configuration that sets `notifier` to `zsh-notify` must be updated.

Additions:

- **`zsh-notify` CLI** (`bin/zsh-notify`, added to `PATH` by the plugin)
  sends a notification from scripts and hooks. It runs non-interactively, so
  it uses its own defaults and options rather than the zstyles in `.zshrc`.
- **Notification hooks**: functions registered with
  `zsh-notify-register-hook` run after every notification the plugin sends.
  Registration lives in the shell, so hooks registered in `.zshrc` do not run
  for the CLI.

Development:

- The shell scripts are formatted with 4-space indentation, and zsh-only
  syntax was replaced with common syntax where it was not needed.
- **No tests were added for the fork's changes.** `tests/` is upstream's and
  covers only upstream behavior.

zsh-notify
===

Desktop notifications for long-running commands in ZSH.

Fork usage
---

### Custom configuration

```zsh
# In your .zshrc, after loading this plugin

# Minimum time (seconds) before notification triggers
zstyle ':notify:' command-complete-timeout 15 # default: 10

# Custom notification titles (use #{time_elapsed} for elapsed time,
# formatted as e.g. "2s", "01:23" or "01:02:03")
zstyle ':notify:*' success-title "Done in #{time_elapsed}!"
zstyle ':notify:*' error-title "Failed (#{time_elapsed})"

# Sounds (file path or macOS sound name)
zstyle ':notify:*' success-sound "Glass"
zstyle ':notify:*' error-sound "Basso"

# Extra features of this fork
# Suppress unsupported features
zstyle ':notify:*' show-config-validation yes

# Disable tmux's bell flag support (default: yes)
zstyle ':notify:*' tmux-bell no

# Black list commands
zstyle ':notify:*' blacklist-regex 'find|git|docker'

# And you can clear the default black list by initializing the array
ZSH_NOTIFY_SKIP_NOTIFY_COMMANDS=()
```

### CLI Usage

In addition to automatic notifications for long-running commands, you can send notifications programmatically using the `zsh-notify` CLI:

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

**Available options:**
- `-t, --type TYPE` - Notification type: `success` or `error` (default: success)
- `-T, --title TITLE` - Custom notification title
- `-e, --elapsed SECONDS` - Time elapsed in seconds (default: 0)
- `-s, --sound SOUND` - Sound to play (file path or macOS sound name)
- `-i, --icon ICON` - Icon to display (file path or URL on macOS)
- `-a, --activate` - Activate terminal after notification (macOS only)
- `-u, --urgent` - Set urgent flag (Linux only)
- `-m, --message MESSAGE` - Message text (alternative to positional arg)
- `-h, --help` - Show help message

### Notification Hooks

You can register custom functions to be called whenever a notification is sent. This allows you to extend zsh-notify with custom behavior like logging, sending notifications to other systems, or triggering additional actions.

**Hook Function Signature:**

Your hook function will receive the following arguments:
1. `$1` - Notification type: `"success"` or `"error"`
2. `$2` - Time elapsed in seconds (raw number)
3. `$3` - Formatted time string (e.g., `"2m 30s"`, `"1:45:30"`)
4. `$4` - Notification title
5. `$5` - Command that was executed
6. `$6` - Exit status of the command

**Example: Logging to a file**

```zsh
# Define a hook function
my-notification-logger() {
    local type=$1
    local elapsed=$2
    local formatted_time=$3
    local title=$4
    local command=$5
    local exit_status=$6

    echo "$(date '+%Y-%m-%d %H:%M:%S') [$type] $command (${formatted_time}, exit: $exit_status)" >> ~/.zsh-notify.log
}

# Register the hook
zsh-notify-register-hook my-notification-logger
```

**Hook Management Commands:**

```zsh
# Register a hook
zsh-notify-register-hook function_name

# Unregister a hook
zsh-notify-unregister-hook function_name

# List all registered hooks
zsh-notify-list-hooks

# Clear all hooks
zsh-notify-clear-hooks
```

---

Supported terminals
---

- On macOS: Terminal.app or [iTerm2][iterm2];
- On Linux (and possibly other systems): any terminal application should be
  supported as `xdotool` and `wmctrl` are used to query and modify windows
  state.

Setup and usage
---

### Prerequisites

#### macOS
Install [terminal-notifier.app][terminal-notifier] (default*)

_When using `tmux` on Yosemite:_

`reattach-to-user-namespace` is required to prevent `terminal-notifier` from hanging
(see [julienXX/terminal-notifier#115][issue115] for details).



#### Linux/Other

Install `notify-send` (default*) -- available in [libnotify][libnotify], `xdotool` and `wmctrl`

---

\* _usage of custom notifiers is described in [Configuration](#configuration)_

### Installation

Just clone this repository and source `notify.plugin.zsh` in your `~/.zshrc`,
or see below for instructions on installing with some popular package managers.

Configuration
---

The behavior of zsh-notify can be modified by using `zstyle` **after**
sourcing `notify.plugin.zsh`.

- Set a custom title for error and success notifications, when using the
  built-in notifier.

        zstyle ':notify:*' error-title "Command failed"
        zstyle ':notify:*' success-title "Command finished"

    The string `#{time_elapsed}` will be replaced with the command run time,
    formatted as `2s`, `01:23` or `01:02:03` depending on its length.

        zstyle ':notify:*' error-title "Command failed (in #{time_elapsed})"
        zstyle ':notify:*' success-title "Command finished (in #{time_elapsed})"

- Change the notifications icons for failure or success. Provide the path to an
  image, or an URL if you are on macOS.

        zstyle ':notify:*' error-icon "/path/to/error-icon.png"
        zstyle ':notify:*' success-icon "/path/to/success-icon.png"

    [Try this][dogefy.sh]. Wow.

- Play sounds with error and success notifications when using the built-in
  notifier. Provide the path to an audio file, or the name of an "alert" sound
  if you are on macOS.

        zstyle ':notify:*' error-sound "Glass"
        zstyle ':notify:*' success-sound "default"

- Have the terminal come back to front when the notification is posted.

        zstyle ':notify:*' activate-terminal yes

- Disable setting the urgency hint for the terminal when the notification is
  posted (Linux only).

        zstyle ':notify:*' disable-urgent yes

- Set a different timeout for notifications for successful commands
  (notifications for failed commands are always posted).

        zstyle ':notify:*' command-complete-timeout 15

   The default value is 30 seconds.

- Set application name in notification if set.
  If this value is not set it will strip the name from message.
  (only notify-send).

        zstyle ':notify:*' app-name sh

   The default value is ''.

- Set a expire time in notifications
  (only notify-send).

        zstyle ':notify:*' expire-time 2500

   The default value is undefined milliseconds (disabled).

- Replace the built-in notifier with a custom one at `~/bin/my-notifier`. The
  custom notifier will receive the notification type (`error` or `success`) as
  the first argument, the time elapsed as the second argument, and the
  command line as standard input.

        zstyle ':notify:*' notifier ~/bin/my-notifier

- Use the time elapsed even when the command fails (by default, notifications
  for command failures are not conditional on the elapsed time).

        zstyle ':notify:*' always-notify-on-failure no

- Set a blacklist of commands that should never trigger notifications, using a
  regex support by grep's extended regular expression syntax:

        zstyle ':notify:*' blacklist-regex 'find|git'

- Enable when connected over SSH, which is disabled by default.

        zstyle ':notify:*' enable-on-ssh yes

- Disable error reporting (or send it somewhere else)

        zstyle ':notify:*' error-log /dev/null

- Force checking of the `WINDOWID` variable on every command:

        zstyle ':notify:*' always-check-active-window yes

- Ignore checking if the terminal is focused at all:

        zstyle ':notify:*' check-focus no

[terminal-notifier]: https://github.com/alloy/terminal-notifier
[libnotify]: https://github.com/GNOME/libnotify
[iterm2]: http://www.iterm2.com/
[dogefy.sh]: https://gist.github.com/marzocchi/14c47a49643389029a2026b4d4fec7ae
[issue115]: https://github.com/julienXX/terminal-notifier/issues/115

## Installation with package managers

### [Antigen](https://github.com/zsh-users/antigen)

Add `antigen bundle marzocchi/zsh-notify` to your `.zshrc` with your other
bundle commands.

Antigen will handle cloning the plugin for you automatically the next time you
start zsh. You can also add the plugin to a running zsh with `antigen bundle
marzocchi/zsh-notify` for testing before adding it to your `.zshrc`.

### [Fig](https://fig.io)

Fig adds apps, shortcuts, and autocomplete to your existing terminal.

Install `zsh-notify` in just one click.

<a href="https://fig.io/plugins/other/zsh-notify_marzocchi" target="_blank"><img src="https://fig.io/badges/install-with-fig.svg" /></a>


### [Oh-My-Zsh](http://ohmyz.sh/)

1. `git clone git@github.com:marzocchi/zsh-notify.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/notify`
2. Add zsh-notify to your plugin list - edit `~/.zshrc` and change `plugins=(...)` to `plugins=(... notify)`

**Note:** when cloning, specify the target directory as `notify` since
Oh-My-Zsh expects the plugin's initialization file to have the same name as
it's directory.

### [Zgen](https://github.com/tarjoilija/zgen)

Add `zgen load marzocchi/zsh-notify` to your .zshrc file in the same function
you're doing your other `zgen load` calls in.
