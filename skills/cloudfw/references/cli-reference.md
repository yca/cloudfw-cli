# `cloudfw` CLI Reference (for AI Agents & Automation)

All commands support global flags:
- `--url <url>` (env: `CLOUDFW_URL`)
- `--token <token>` (env: `CLOUDFW_TOKEN`)
- `--email <email>` (env: `CLOUDFW_EMAIL`)
- `--json` (emit JSON to `stdout`, suppress update banners)

## Commands

| Command | Purpose | Key Flags |
| :--- | :--- | :--- |
| `cloudfw version` | Show CLI version, commit, OS/arch | `--json` |
| `cloudfw update` | Self-update from `yca/cloudfw-cli` with SHA-256 check | `--check`, `--version <ver>` |
| `cloudfw config set` | Persist `--url`, `--token`, `--email` | `--url`, `--token`, `--email` |
| `cloudfw config show` | Show active config (token masked) | `--json` |
| `cloudfw artifact list` | List private artifacts | `--product`, `--mcu` |
| `cloudfw artifact push` | Upload firmware binary or `.tar.gz` analysis bundle (`.tar.gz`/`.tgz` auto-detected as `tar_gz` and unpacked by `binary-analyzer`) | `--file`, `--product`, `--mcu`, `--version`, `--notes` |
| `cloudfw artifact get <id>` | Get artifact metadata JSON | — |
| `cloudfw artifact fetch <id>` | Download & verify SHA-256 | `--out <path>` |
| `cloudfw artifact delete <id>` | Delete artifact | — |
| `cloudfw builtin list` | List platform builtin boards | `--vendor`, `--category`, `--mcu` |
| `cloudfw builtin get <slug>` | Show board specs & Markdown docs | `--json` |
| `cloudfw builtin file <slug> <file>` | Read extra file from board folder | — |
| `cloudfw device list` | List private devices | `--location local\|remote` |
| `cloudfw device add` | Register device | `--builtin <slug>`, `--name`, `--mcu`, `--address`, `--location` |
| `cloudfw device discover` | Refresh device status | `--json` |
| `cloudfw device ping\|info\|reset <id>` | Basic device ops | `--json` |
| `cloudfw device flash <id>` | Flash artifact onto device | `--artifact <id>`, `--version <ver>` |
| `cloudfw device op <id> <action>` | Run any op (`ping`, `info`, `reset`, `flash`, `ota_update`, `debug_attach`, `logs`, `serial_monitor`, `display_test`) | `--artifact <id>` |
| `cloudfw device delete <id>` | Delete device | — |
| `cloudfw telemetry init` | Generate starter `devices.yaml` | `--out <path>`, `--json` |
| `cloudfw telemetry probe` | One-shot `eboards.telemetry` TCP probe | `--address <ip:port>`, `--device-id`, `--query`, `--json` |
| `cloudfw telemetry collect` | Foreground collector with offline spool | `--config`, `--cache-dir`, `--once`, `--json` |
| `cloudfw telemetry flush` | Flush offline spooled telemetry to cloud | `--cache-dir`, `--json` |
| `cloudfw telemetry service <action>` | Manage `cloudfw-agent.service` (`install\|status\|start\|stop\|restart\|uninstall`) | `--config`, `--no-ws`, `--no-telemetry`, `--no-start`, `--system`, `--json` |
| `cloudfw agent` | Run foreground daemon (telemetry + WSS) | `--config`, `--cache-dir`, `--agent-id`, `--no-ws`, `--no-telemetry` |
| `cloudfw agent status` | Inspect local daemon lock & managed devices | `--json` |
| `cloudfw service <action>` | Manage Linux systemd `cloudfw-agent.service` (alias of `telemetry service`) | `--config`, `--cache-dir`, `--agent-id`, `--no-ws`, `--no-telemetry`, `--no-start`, `--system`, `--user`, `--auth-config`, `--json` |
| `cloudfw schema list` | List public Protobuf schemas | `--json` |
| `cloudfw schema status` | Check local schemas vs remote manifest | `--dir <path>` |
| `cloudfw schema pull` | Download/update public `.proto` files | `--dir <path>`, `--force` |
| `cloudfw feedback submit` | File bug, UX issue, or feature request | `--type`, `--title`, `--description`, `--priority`, `--component`, `--reporter`, `--context` |
| `cloudfw feature-request` | Shortcut for `feedback submit --type feature_request` | same as above |
| `cloudfw feedback list` | List submitted items | `--type`, `--status` |
| `cloudfw feedback get <id>` | Inspect item status & resolution note | `--json` |
