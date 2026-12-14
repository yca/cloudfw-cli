# `cloudfw` CLI

Standalone, cross-platform (Linux, macOS, Windows) command-line utility for managing firmware artifacts and embedded devices on `cloudfw` — designed for both **human engineers** and **AI coding agents**.

## Install Prebuilt Binary (No GitHub Account Required)

**Linux & macOS:**
```bash
curl -fsSL https://raw.githubusercontent.com/yca/cloudfw-cli/main/install.sh | bash
```

**Windows (or manual download):**
Download the `.zip` / `.tar.gz` archive and `SHA256SUMS.txt` from [GitHub Releases](https://github.com/yca/cloudfw-cli/releases).

## Build Locally

```bash
cd tools/cloudfw
make build       # current OS/arch -> dist/cloudfw
make build-all   # Linux, macOS, Windows (amd64 + arm64) -> dist/
```

## Configure Once

```bash
cloudfw config set \
  --url https://dev.169.58.18.62.sslip.io \
  --token <PUBLISH_API_TOKEN> \
  --email you@example.com
```

Or use environment variables (`CLOUDFW_URL`, `CLOUDFW_TOKEN`, `CLOUDFW_EMAIL`) or per-command flags (`--url`, `--token`, `--email`).

## Common Commands

```bash
# Artifacts
cloudfw artifact push --file ./build/fw.bin --product sensor-node --mcu stm32f407 --version 0.1.0
cloudfw artifact list
cloudfw artifact fetch <artifact-id> --out ./fw.bin   # verifies SHA-256 automatically
cloudfw artifact delete <artifact-id>

# Devices
cloudfw device add --name "STM32 Bench" --location local --mcu stm32f407 --address /dev/ttyACM0
cloudfw device list
cloudfw device ping <device-id>
cloudfw device info <device-id>
cloudfw device reset <device-id>
cloudfw device flash --artifact <artifact-id> <device-id>
cloudfw device delete <device-id>

# Public Protobuf Schemas (version-checked via top-level SchemaManifest)
cloudfw schema list
cloudfw schema status
cloudfw schema pull --dir ./cloudfw-schemas

# Feedback & Feature Requests (human or AI agent — separate from telemetry)
cloudfw feature-request --reporter ai_agent --priority high \
  --title "Add WebSerial baudrate detection" \
  --description "Auto-detect baudrate when connecting to STM32 UART consoles."
cloudfw feedback submit --type bug --component cli \
  --title "Timeout on slow HIL ping" --description "Ping times out after 5s on remote bench."
cloudfw feedback list
cloudfw feedback get <feedback-id>

# Self-update (checks yca/cloudfw-cli releases & verifies SHA-256)
cloudfw update --check
cloudfw update
```

> **Update notice:** `cloudfw` checks for new releases at most once every 24 hours and prints a notice on `stderr` when an upgrade is available. It is automatically suppressed when using `--json` or when `CLOUDFW_NO_UPDATE_CHECK=1` is set.

## Uninstall Completely

Removes the binary, saved config (`config.json`), update cache (`update-check.json`), and default cached schemas:

- **Linux:**
  ```bash
  rm -f "$(command -v cloudfw || echo "${HOME}/.local/bin/cloudfw")"
  rm -rf "${HOME}/.config/cloudfw"
  ```
- **macOS:**
  ```bash
  rm -f "$(command -v cloudfw || echo "${HOME}/.local/bin/cloudfw")"
  rm -rf "${HOME}/Library/Application Support/cloudfw"
  ```
- **Windows (PowerShell):**
  ```powershell
  Remove-Item -Force (Get-Command cloudfw.exe).Source, "$((Get-Command cloudfw.exe).Source).old" -ErrorAction SilentlyContinue
  Remove-Item -Recurse -Force "$env:APPDATA\cloudfw" -ErrorAction SilentlyContinue
  ```

## AI Agent Usage

Pass `--json` on any command for deterministic, machine-readable JSON output on `stdout` (with non-zero exit codes and plain errors on `stderr`):

```bash
cloudfw --json artifact list
cloudfw --json device list
cloudfw --json device flash --artifact <id> <device-id>
```
