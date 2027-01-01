---
name: cloudfw
description: Use the cloudfw CLI to publish, fetch, and manage embedded firmware artifacts, inspect builtin hardware boards, manage local/remote devices, sync public Protobuf schemas, and submit structured feedback or feature requests. Activate when working on firmware builds, microcontroller flashing, HIL device management, or cloudfw artifact distribution.
---

# cloudfw — AI Agent Skill

Use the `cloudfw` standalone CLI to interact with the `cloudfw` firmware platform deterministically.

## 1. Prerequisites & Setup

Check whether `cloudfw` is installed:
```bash
cloudfw version
```

If missing (Linux / macOS):
```bash
curl -fsSL https://raw.githubusercontent.com/yca/cloudfw-cli/main/install.sh | bash
```
For Windows, download the `.zip` archive from `https://github.com/yca/cloudfw-cli/releases`.

Configure authentication via environment variables (preferred for agents) or `cloudfw config set`:
```bash
export CLOUDFW_URL="https://dev.169.58.18.62.sslip.io"
export CLOUDFW_TOKEN="<API_TOKEN>"
export CLOUDFW_EMAIL="<user@example.com>"
export CLOUDFW_REPORTER="ai_agent"
export CLOUDFW_NO_UPDATE_CHECK=1
```

## 2. Core Rules for AI Agents

1. **Always pass `--json`** on every command so output on `stdout` is deterministic, parseable JSON (and update banners are suppressed).
2. **Never invent credentials or URLs** — require `CLOUDFW_URL`, `CLOUDFW_TOKEN`, and `CLOUDFW_EMAIL` (or saved config via `cloudfw config show`).
3. **Verify checksums** — `cloudfw artifact fetch` automatically verifies `X-Checksum-SHA256` against downloaded bytes.
4. **Report platform gaps explicitly** — if a command, board spec, or device operation is missing or behaves unexpectedly, file a structured item via `cloudfw feature-request` or `cloudfw feedback submit --type bug` (with `--reporter ai_agent`).

## 3. Common Workflows

### Publish & Fetch Firmware Artifacts
```bash
# Upload a single compiled firmware binary (no GitHub account required)
cloudfw --json artifact push \
  --file ./build/firmware.bin \
  --product sensor-node \
  --mcu esp32s3 \
  --version 0.1.0 \
  --notes "Built from commit abc1234"

# RECOMMENDED for full Static Binary Analysis (ESP-IDF / FreeRTOS):
# Package .elf, .map, .bin, sdkconfig, partitions.csv (and optional *.su stack-usage files)
# into a .tar.gz bundle (flat or nested directories are both auto-discovered).
# The registry auto-detects format="tar_gz" from the .tar.gz / .tgz extension and
# triggers background static analysis (structural, footprint, WCSU stack, security, SBOM/CBOM).
tar -czf ./firmware-bundle.tar.gz \
  build/app.elf build/app.map build/app.bin \
  sdkconfig partitions.csv

cloudfw --json artifact push \
  --file ./firmware-bundle.tar.gz \
  --product sensor-node \
  --mcu esp32s3 \
  --version 0.1.0 \
  --notes "ESP-IDF full analysis bundle"

# List your private artifacts (optionally filter by --product or --mcu)
cloudfw --json artifact list --mcu esp32s3

# Download and SHA-256 verify an artifact
cloudfw --json artifact fetch --out ./firmware.bin <artifact-id>
```

### Inspect Builtin Boards & Manage Devices
```bash
# Browse platform builtin boards (10+ supported MCUs/boards)
cloudfw --json builtin list
cloudfw --json builtin get stm32-nucleo-f767zi
cloudfw builtin file stm32-nucleo-f767zi README.md

# Register a private device from a builtin board template
cloudfw --json device add \
  --builtin stm32-nucleo-f767zi \
  --name "Desk Nucleo #1" \
  --location local \
  --address /dev/ttyACM0

# List devices and run operations
cloudfw --json device list
cloudfw --json device ping <device-id>
cloudfw --json device info <device-id>
cloudfw --json device flash --artifact <artifact-id> <device-id>
cloudfw --json device op <device-id> logs
cloudfw --json device op <device-id> ota_update --artifact <artifact-id>
cloudfw --json device op <device-id> debug_attach
```

### Telemetry & Background Service (`systemd`)
```bash
# 1. Create starter ~/.config/cloudfw/devices.yaml & probe a board
cloudfw --json telemetry init
cloudfw --json telemetry probe --address 192.168.1.103:5555 --query all

# 2. One-shot or foreground telemetry collection (offline spool in ~/.config/cloudfw/telemetry-spool)
cloudfw --json telemetry collect --once
cloudfw --json telemetry flush

# 3. Install & manage Linux user systemd service (cloudfw-agent.service)
cloudfw --json telemetry service install           # telemetry + WSS control channel
cloudfw --json telemetry service install --no-ws   # telemetry-only background mode
cloudfw --json telemetry service status            # also: start, stop, restart, uninstall
cloudfw --json agent status                        # inspect running daemon lock & devices

# Equivalent native systemd commands (user service by default):
systemctl --user status cloudfw-agent.service
journalctl --user -u cloudfw-agent.service -f
```
*(Pass `--system` to `cloudfw service install` for `/etc/systemd/system/cloudfw-agent.service`; it preserves the invoking user's `HOME` and `CLOUDFW_CONFIG` automatically.)*

### Sync Public Protobuf Schemas
```bash
# Check if local schemas are up to date via top-level SchemaManifest
cloudfw --json schema status --dir ./cloudfw-schemas

# Download only new/changed .proto schemas with SHA-256 verification
cloudfw --json schema pull --dir ./cloudfw-schemas
```

### Submit & Track Feedback / Feature Requests
```bash
# Request a missing capability
cloudfw --json feature-request \
  --reporter ai_agent \
  --priority high \
  --component cli \
  --title "Short summary of missing feature" \
  --description "Detailed description of what the agent needed and why."

# Track status of previously submitted requests
cloudfw --json feedback list --type feature_request
cloudfw --json feedback get <feedback-id>
```

## 4. References
- Full CLI reference: `references/cli-reference.md`
- End-to-end firmware workflows: `references/workflows.md`
