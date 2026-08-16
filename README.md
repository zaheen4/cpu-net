# Network Speed (`cpu-net`)

A `bar-widget` plugin for the Omarchy Quattro shell (Quickshell). Shows live
network download/upload speed in the bar as a compact, jump-free meter.

This is a **net-only** fork of [`jcnecio/cpu-net`](https://github.com/jcnecio/cpu-net):

- The details panel and CPU/GPU/RAM polling (`system_info.py`) are removed —
  use btop for system details. The widget only runs `net_speed.sh`, which reads
  `/proc/net/dev` deltas.
- No `ping` every poll: latency is dropped, so the meter does no network traffic.
- Fixed-width parts keep the bar slot from resizing when a rate changes length
  (`340K` → `1.2M`).
- Bar text uses the bar's foreground color, matching the surrounding icons.
- Any click forces an immediate refresh; hovering shows a rate tooltip.

## Install

```sh
# From this repository
mkdir -p ~/.config/omarchy/plugins
cp -r cpu-net ~/.config/omarchy/plugins/
omarchy-shell shell rescanPlugins
omarchy plugin enable cpu-net
omarchy bar move cpu-net --section right
```

## Usage

- **Hover** shows `↓ download/s  ↑ upload/s`.
- **Any click** forces an immediate refresh.

## Configure

Polling interval (ms) is tunable per-widget in `~/.config/omarchy/shell.json`
(default is 2500):

```json
{ "id": "cpu-net", "interval": 3500 }
```

## Data sources

- `net_speed.sh` — default-route interface from `/proc/net/route`,
  `/proc/net/dev` deltas for download/upload. No `bc`, no network traffic.

## Remove

```sh
omarchy plugin remove cpu-net
```

## License

MIT — see [LICENSE](LICENSE).
