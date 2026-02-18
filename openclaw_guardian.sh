#!/bin/bash
# OPENCLAW GUARDIAN v1.2 | Mircea / JohnMark.io / iMac M5
TELEGRAM_TOKEN="YOUR_NEW_TOKEN"
TELEGRAM_TOKEN="PASTE_TOKEN_HERE"
CHAT_ID="828807562"
GATEWAY_PORT=18789
GATEWAY_CMD="openclaw start"
TUNNEL_CMD="cloudflared tunnel run YOUR_TUNNEL_NAME"
MAX_LOG_MB=50
EXPECTED_IP="192.168.0.141"
HEARTBEAT_FILE="$HOME/openclaw_last_heartbeat.txt"

send_telegram() {
  curl -s -X POST "https://api.telegram.org/bot${TELEGRAM_TOKEN}/sendMessage" \
    -d chat_id="${CHAT_ID}" \
    -d text="$1" > /dev/null 2>&1
}

# MODULE 1: GATEWAY WATCHDOG
if ! curl -s --connect-timeout 3 http://localhost:${GATEWAY_PORT}/health > /dev/null 2>&1; then
  echo "$(date): Gateway down" >> "$HOME/Library/Logs/openclaw_guardian.log"
  eval "$GATEWAY_CMD" &
  sleep 10
  if curl -s --connect-timeout 3 http://localhost:${GATEWAY_PORT}/health > /dev/null 2>&1; then
    send_telegram "GUARDIAN: Gateway was down. Restarted OK."
  else
    send_telegram "GUARDIAN: Gateway restart FAILED. Check iMac manually."
  fi
fi

# MODULE 2: HEARTBEAT
NOW=$(date +%s)
LAST=0
[ -f "$HEARTBEAT_FILE" ] && LAST=$(cat "$HEARTBEAT_FILE")
DIFF=$((NOW - LAST))
if [ "$DIFF" -gt 21600 ]; then
  DISK_FREE=$(df -h / | awk 'NR==2 {print $4}')
  send_telegram "OPENCLAW ALIVE | Disk free: ${DISK_FREE} | $(date '+%d %b %H:%M')"
  echo "$NOW" > "$HEARTBEAT_FILE"
fi

# MODULE 3: DISK GUARD
for SCAN_PATH in "$HOME/Library/Logs/OpenClaw" "$HOME/Library/Caches/OpenClaw" "$HOME/.openclaw/logs"; do
  if [ -e "$SCAN_PATH" ]; then
    PATH_SIZE=$(du -sm "$SCAN_PATH" 2>/dev/null | awk '{print $1}')
    if [ -n "$PATH_SIZE" ] && [ "$PATH_SIZE" -gt "$MAX_LOG_MB" ]; then
      find "$SCAN_PATH" -name "*.log" -mtime +7 -delete 2>/dev/null
      send_telegram "DISK GUARD: Pruned $SCAN_PATH (was ${PATH_SIZE}MB)."
    fi
  fi
done
GLOG="$HOME/Library/Logs/openclaw_guardian.log"
if [ -f "$GLOG" ]; then
  GSIZE=$(du -sm "$GLOG" 2>/dev/null | awk '{print $1}')
  if [ -n "$GSIZE" ] && [ "$GSIZE" -gt "$MAX_LOG_MB" ]; then
    tail -n 1000 "$GLOG" > "${GLOG}.tmp" && mv "${GLOG}.tmp" "$GLOG"
    send_telegram "DISK GUARD: Guardian log trimmed."
  fi
fi

# MODULE 4: IP ANCHOR
CURRENT_IP=$(ipconfig getifaddr en0 2>/dev/null)
if [ -n "$CURRENT_IP" ] && [ "$CURRENT_IP" != "$EXPECTED_IP" ]; then
  send_telegram "IP CHANGE: was ${EXPECTED_IP}, now ${CURRENT_IP}. Fix router DHCP."
fi

# MODULE 5: TUNNEL WATCHDOG
if ! pgrep -f "cloudflared" > /dev/null 2>&1; then
  eval "$TUNNEL_CMD" &
  sleep 8
  if pgrep -f "cloudflared" > /dev/null 2>&1; then
    send_telegram "TUNNEL was down. Restarted OK."
  else
    send_telegram "TUNNEL restart FAILED. Check iMac manually."
  fi
fi

# MODULE 6: TOKEN HEALTH
CLAUDE_TEST=$(curl -s -o /dev/null -w "%{http_code}" \
  --connect-timeout 5 \
  -H "x-api-key: $(security find-generic-password -s 'openclaw_claude_token' -w 2>/dev/null)" \
  -H "anthropic-version: 2023-06-01" \
  https://api.anthropic.com/v1/models 2>/dev/null)
if [ "$CLAUDE_TEST" = "401" ] || [ "$CLAUDE_TEST" = "403" ]; then
  send_telegram "TOKEN ALERT: Claude API key invalid or expired. Check Keychain."
elif [ "$CLAUDE_TEST" = "000" ]; then
  send_telegram "TOKEN ALERT: Cannot reach Claude API. Network or key issue."
fi
TG_TEST=$(curl -s "https://api.telegram.org/bot${TELEGRAM_TOKEN}/getMe" | grep -c '"ok":true')
if [ "$TG_TEST" = "0" ]; then
  echo "$(date): Telegram token failure" >> "$HOME/Library/Logs/openclaw_guardian.log"
fi

# MODULE 7: BACKUP CURRENCY
LAST_BACKUP_PATH=$(tmutil latestbackup 2>/dev/null)
if [ -n "$LAST_BACKUP_PATH" ]; then
  LAST_TS=$(stat -f "%m" "$LAST_BACKUP_PATH" 2>/dev/null)
  NOW_TS=$(date +%s)
  if [ -n "$LAST_TS" ]; then
    AGE=$(( (NOW_TS - LAST_TS) / 3600 ))
    if [ "$AGE" -gt 48 ]; then
      send_telegram "BACKUP WARNING: Time Machine last ran ${AGE} hours ago. Connect backup drive."
    fi
  fi
else
  send_telegram "BACKUP WARNING: Time Machine not detected. Verify on iMac."
fi
for f in "$HOME/openclaw_guardian.sh" "$HOME/Library/LaunchAgents/io.johnmark.openclaw.guardian.plist"; do
  if [ ! -f "$f" ]; then
    send_telegram "INTEGRITY ALERT: Missing critical file: $f"
  fi
done
