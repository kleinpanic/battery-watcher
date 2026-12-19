# Battery Watcher

[![Build](https://github.com/kleinpanic/battery-watcher/actions/workflows/build.yml/badge.svg)](https://github.com/kleinpanic/battery-watcher/actions/workflows/build.yml)

Lightweight C daemon that monitors battery level and sends notifications at critical thresholds.

## Features

- **Event-driven + polling hybrid**: Uses ACPI events for instant AC plug detection
- **Low resource usage**: Polls only when discharging, sleeps otherwise
- **Smart notifications**: Each threshold fires once per discharge cycle
- **No log spam**: Uses syslog/journal, respects LOG_NOTICE level
- Thresholds: 25%, 15%, 10%, 5%

## Build

```bash
make
```

## Install

```bash
sudo make install
```

Creates:
- `/usr/local/bin/battery-watcher`
- `/etc/systemd/system/battery-watcher.service`
- `/etc/battery-watcher.conf.example`

### User install (no sudo)

```bash
make install-user
```

Installs to `~/.local/bin/battery-watcher` and a user unit at
`~/.config/systemd/user/battery-watcher.service` (run with
`systemctl --user enable --now battery-watcher`).

## Configuration

Copy the example env file:

```bash
sudo cp .env.example /etc/battery-watcher.conf
```

Edit `/etc/battery-watcher.conf`:

```
# For ntfy.sh via kc-notify (with profile):
BATTERY_NOTIFY_CMD=/path/to/kc-notify alert

# Or desktop notifications:
BATTERY_NOTIFY_CMD=/usr/bin/notify-send "Battery Alert"
```

The message ("Battery at X%") is appended automatically.

## Usage

```
battery-watcher [-i INTERVAL] [-d] [-h]

  -i SECONDS    Poll interval when discharging (default: 60)
  -d            Daemonize
  -h            Help
```

### Systemd

```bash
sudo systemctl enable --now battery-watcher
```

### Logs

```bash
journalctl -u battery-watcher -f
```

Logs are written to syslog (LOG_DAEMON facility). Important events use LOG_NOTICE, debug info uses LOG_DEBUG (hidden by default in journal).

To see debug logs:
```bash
journalctl -u battery-watcher -p debug -f
```

## How It Works

1. Connects to acpid socket for AC adapter events
2. When charging: sleeps, no polling
3. When unplugged: polls battery every 60s
4. On threshold crossing: sends notification once
5. Resets when plugged in

## Notifications

Default command is `/usr/bin/notify-send` (`DEFAULT_NOTIFY_CMD` in `include/config.h`), so no extra setup is needed on a desktop.

Set `BATTERY_NOTIFY_CMD` to use another command, for example the `kc-notify` (ntfy.sh) wrapper configured in `~/.openclaw/data/ntfy-profiles.yml`.

## License

MIT
