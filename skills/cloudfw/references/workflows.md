# End-to-End Agent Workflows

## 1. Build, Publish, Flash & Verify Logs
```bash
# 1. Check board flashing & memory constraints
cloudfw --json builtin get waveshare-esp32-s3-touch-lcd-2.1

# 2. Publish compiled binary and capture artifact ID
ART_ID=$(cloudfw --json artifact push \
  --file ./build/app.bin \
  --product touch-ui \
  --mcu esp32s3 \
  --version 0.4.0 | jq -r '.id')

# 3. Flash target device and extract boot logs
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
