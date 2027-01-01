# End-to-End Agent Workflows

## 1. Build, Publish (`.tar.gz` Bundle for Static Analysis), Flash & Verify Logs
```bash
# 1. Check board flashing & memory constraints
cloudfw --json builtin get waveshare-esp32-s3-touch-lcd-2.1

# 2. Package ESP-IDF build outputs into a .tar.gz bundle for full Static Binary Analysis
#    (flat or nested paths work; bootloader/partition_table dirs are skipped automatically;
#     include any *.su / *.callgraph files for worst-case stack usage WCSU)
tar -czf ./touch-ui-0.4.0.tar.gz \
  build/touch-ui.elf build/touch-ui.map build/touch-ui.bin \
  sdkconfig partitions.csv

# 3. Publish bundle (format is auto-inferred as "tar_gz"; triggers background binary-analyzer)
ART_ID=$(cloudfw --json artifact push \
  --file ./touch-ui-0.4.0.tar.gz \
  --product touch-ui \
  --mcu esp32s3 \
  --version 0.4.0 \
  --notes "Full ESP-IDF build bundle" | jq -r '.id')

# 4. Flash target device and extract boot logs
cloudfw --json device flash --artifact "$ART_ID" "$DEVICE_ID"
cloudfw --json device op "$DEVICE_ID" logs
```

## 2. Keep Local Protobuf Schemas Synced
```bash
STATUS=$(cloudfw --json schema status --dir ./schemas/cloudfw)
if [ "$(echo "$STATUS" | jq -r '.up_to_date')" != "true" ]; then
  cloudfw --json schema pull --dir ./schemas/cloudfw
fi
```

## 3. Report a Missing Feature & Track Its Progress
```bash
FB_ID=$(cloudfw --json feature-request \
  --reporter ai_agent \
  --priority medium \
  --component cli \
  --title "Add J-Link RTT log streaming" \
  --description "Need live RTT log streaming for nRF52840-DK targets." | jq -r '.id')

# Check later whether it is planned or shipped
cloudfw --json feedback get "$FB_ID"
```

## 4. Background Telemetry Service (Linux `systemd`)
```bash
# 1. Configure ~/.config/cloudfw/devices.yaml and verify board reachability
cloudfw --json telemetry init
cloudfw --json telemetry probe --address 192.168.1.103:5555 --query all

# 2. Install & start user systemd unit (~/.config/systemd/user/cloudfw-agent.service)
#    Use --no-ws for telemetry-only mode without the outbound WebSocket channel
cloudfw --json telemetry service install --no-ws

# 3. Verify service & daemon status (or inspect via systemctl / journalctl)
cloudfw --json telemetry service status
cloudfw --json agent status
systemctl --user status cloudfw-agent.service
journalctl --user -u cloudfw-agent.service -n 50 --no-pager

# 4. Flush any offline-cached batches manually if needed
cloudfw --json telemetry flush
```
