---
name: cloudfw-testing
description: Author, validate, publish, and execute automated firmware verification & HIL test cases on cloudfw using the public cloudfw/v1/qa.proto schema, qa-tracker API, and cloudfw qa CLI.
---

# cloudfw Testing & HIL Verification Skill

Use this skill when writing new firmware verification tests, publishing test cases to the `cloudfw` platform, running automated CLI or Hardware-in-the-Loop (HIL) tests against a local or remote DUT, or auditing verification results.

## 1. Sync the Authoritative Test Schema First

Every test case and run report conforms strictly to the public Protobuf schema `cloudfw/v1/qa.proto`:

```bash
cloudfw schema status
cloudfw schema pull
```

Inspect `cloudfw/v1/qa.proto` for the exact fields of `TestCase`, `HardwareRequirements`, `GoldenImageRequirement`, `TestStep`, `RunReport`, and `CaseResult`.

## 2. Choose the Right Verification Tier (`type`)

| `type` | Purpose | Needs Physical Board? |
| :--- | :--- | :---: |
| `cli_e2e` | Automated CLI/cloud API workflows under `qa-bot@cloudfw.local` | No |
| `daemon_local` | Host daemon, exclusive `flock` guard, and offline spool tests | No |
| `hil_automated` | Physical DUT tests (golden wipe/flash, TCP telemetry, OTA, UART) | Yes |
| `web_e2e` | Headless browser UI verification | No |
| `manual_operator` | Interactive human-in-the-loop runbooks | Usually |

## 3. Author a Schema-Valid Test Case JSON

Rules enforced by `POST /api/studio/v1/qa/cases`:
* `id`: 2–96 chars matching `^[a-zA-Z0-9][a-zA-Z0-9._-]{1,95}$`
* `title`: non-empty string
* `type`: one of the 5 tiers above
* Automated tiers MUST define at least one entry in `steps` (`name` and `run` required).
* Always put cleanup in `teardown` so `qa-bot@cloudfw.local` stays clean even on failure.

### Available Template Placeholders
* Cloud/Run: `{{RUN_ID}}`, `{{CASE_ID}}`, `{{CASE_DIR}}`, `{{CLOUDFW_BIN}}`, `{{CLOUDFW_URL}}`, `{{CLOUDFW_EMAIL}}`
* DUT (from `~/.config/cloudfw/devices.yaml`): `{{DEVICE_ID}}`, `{{BOARD_SLUG}}`, `{{ADDRESS}}` / `{{BOARD_TCP}}`, `{{SERIAL_PORT}}` / `{{BOARD_SERIAL}}`
* Golden Image (when `requires.golden_image` is set): `{{GOLDEN_BIN}}`, `{{GOLDEN_DIR}}`, `{{FLASH_OFFSET}}`, `{{FLASH_ARGS}}`

### DUT Matching (`board_slug` & `capabilities`)
* `requires.board_slug` matches the DUT's `template_slug` (run `cloudfw builtin list` for valid slugs; omit for board-agnostic tests).
* `requires.capabilities` uses case-insensitive subset matching against the DUT's `capabilities` in `~/.config/cloudfw/devices.yaml`—every listed capability must be present or the test records `SKIP`.
* Standard capabilities: `serial_uart`, `flash`, `eboards_tcp`, `ota_http`, `jtag_swd`, `display_touch`, `power_cycle`.
* Register DUT capabilities via `cloudfw local add --capabilities ota_http,display_touch ...` (auto-adds `eboards_tcp` for `--address` and `serial_uart,flash` for USB serial).

### Example HIL Test Case (`my-esp32s3-ota-check.json`)

```json
{
  "id": "my-esp32s3-ota-check",
  "title": "ESP32-S3 HTTP Push OTA Status & Telemetry Check",
  "type": "hil_automated",
  "tags": ["hil", "esp32s3", "ota"],
  "timeout_sec": 180,
  "requires": {
    "board_slug": "waveshare-esp32-s3-touch-lcd-3.49",
    "capabilities": ["eboards_tcp", "serial_uart"],
    "exclusive_hardware": true,
    "golden_image": {
      "product": "qa-golden-telemetry",
      "version": "1.0.0",
      "target_mcu": "esp32s3",
      "wipe_before_flash": true,
      "flash_offset": "0x0",
      "ready_wait_sec": 8
    }
  },
  "steps": [
    {
      "name": "probe-telemetry",
      "run": "\"{{CLOUDFW_BIN}}\" --json telemetry probe --address \"{{ADDRESS}}\" --query summary",
      "assert_json": {
        "uptime_ms": "*"
      }
    }
  ]
}
```

## 4. Manage Test Cases via CLI or API

```bash
# Publish a single test case or an entire directory to qa-tracker
cloudfw qa case push ./my-esp32s3-ota-check.json
cloudfw qa case push ./my-test-suite/

# List, inspect, or delete cloud-managed test cases
cloudfw qa case list --type hil_automated --tag ota
cloudfw qa case get my-esp32s3-ota-check
cloudfw qa case delete my-esp32s3-ota-check
```

Direct REST API endpoints (Bearer token + `X-User-Email`):
* `POST /api/studio/v1/qa/cases` — upsert & schema-validate a `TestCase`
* `GET /api/studio/v1/qa/cases?type=&tag=&board=` — list test cases
* `GET /api/studio/v1/qa/cases/{caseId}` — get test case JSON
* `DELETE /api/studio/v1/qa/cases/{caseId}` — delete test case

## 5. Execute Tests & Upload Results

```bash
# Discover & register local USB DUT into ~/.config/cloudfw/devices.yaml
cloudfw local scan --probe
cloudfw local add --address 192.168.1.103:5555 --builtin waveshare-esp32-s3-touch-lcd-3.49

# Run cloud-managed test cases against that DUT and upload results to Test Verification UI
cloudfw qa run --source cloud --type hil_automated --dut dev-28848592c60c --upload --release-tag v1.0.0
```

To allow remote cloud-triggered execution from Embedded Studio (**Test Verification -> Run Tests on Agent**), keep `cloudfw agent` running on the HIL host.
