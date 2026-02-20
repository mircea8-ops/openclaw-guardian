# OPENCLAW INFRASTRUCTURE — COMPLETE COMMAND REFERENCE
**Last updated: 20 Feb 2026 | iMac M5 (192.168.0.141)**

---

## ✅ STATE VERIFICATION — RUN THESE FIRST

### Check everything is alive
```bash
openclaw status && \
launchctl list | grep openclaw && \
launchctl list | grep gatekeeper && \
bash ~/openclaw_guardian.sh
```

### Check gateway specifically
```bash
openclaw gateway probe
```

### Check Telegram bot is responding
```bash
echo "Send a message to @UrantiPedia_Agent_01_bot in Telegram and it should reply"
```

### Check Guardian last run
```bash
tail -5 ~/Library/Logs/openclaw_guardian.log
```

### Check Gatekeeper routing last 10 decisions
```bash
tail -10 ~/Library/Logs/openclaw_gatekeeper.log
```

---

## 🛡️ GUARDIAN v1.2 — WATCHDOG SYSTEM

### View Guardian script
```bash
cat ~/openclaw_guardian.sh | head -50
```

### Run Guardian manually (forces all modules)
```bash
bash ~/openclaw_guardian.sh
```

### Reload Guardian LaunchAgent after edits
```bash
launchctl unload ~/Library/LaunchAgents/io.johnmark.openclaw.guardian.plist
launchctl load ~/Library/LaunchAgents/io.johnmark.openclaw.guardian.plist
launchctl list | grep guardian
```

### Update Guardian script and push to GitHub
```bash
cd ~/openclaw-guardian && \
cp ~/openclaw_guardian.sh . && \
git add openclaw_guardian.sh && \
git commit -m "Guardian update $(date '+%Y-%m-%d %H:%M')" && \
git push
```

---

## 🚀 OPENCLAW — AI CORE

### Check OpenClaw version and status
```bash
openclaw --version && openclaw status
```

### Switch to cheaper model (Sonnet)
```bash
openclaw config set model.default claude-sonnet-4-5-20250929 && \
echo "Model switched to Sonnet - 80% cheaper"
```

### Switch back to Opus if needed
```bash
openclaw config set model.default claude-opus-4-5-20251101
```

### Update OpenClaw to latest
```bash
openclaw update && echo "OpenClaw updated" && openclaw --version
```

### Restart gateway if it hangs
```bash
openclaw gateway restart && sleep 5 && openclaw gateway probe
```

### Emergency: Kill and restart gateway hard
```bash
pkill -f "openclaw.*gateway" && sleep 2 && \
openclaw gateway start && sleep 8 && \
openclaw gateway probe
```

### Check Telegram token status
```bash
openclaw status | grep -i telegram
```

### Update Telegram token (if revoked)
```bash
open -a TextEdit ~/.openclaw/openclaw.json
# Find "botToken" line and replace the token value
# Save and restart: openclaw gateway restart
```

---

## 🔐 GATEKEEPER — ROUTING SYSTEM

### Run Gatekeeper routing test
```bash
bash ~/openclaw-gatekeeper/skill_gatekeeper.sh route "write a sermon on john 3"
```

### View last 20 routing audit log lines
```bash
tail -20 ~/Library/Logs/openclaw_gatekeeper.log
```

### Check Gatekeeper LaunchAgent is loaded
```bash
launchctl list | grep gatekeeper
```

### Reload Gatekeeper after changes
```bash
launchctl unload ~/Library/LaunchAgents/io.johnmark.openclaw.gatekeeper.heartbeat.plist
launchctl load ~/Library/LaunchAgents/io.johnmark.openclaw.gatekeeper.heartbeat.plist
```

---

## ⏰ CRON & AUTOMATION

### View all scheduled cron jobs
```bash
openclaw cron list --json
```

### Check daily SESSION BRIEF cron
```bash
openclaw cron list --json | grep daily_session_brief
```

### Manually trigger SESSION BRIEF now
```bash
openclaw cron trigger daily_session_brief
```

### Check daily SESSION BRIEF LaunchAgent
```bash
launchctl list | grep daily_session_brief
```

### View SESSION BRIEF content
```bash
cat ~/SESSION_BRIEF.txt
```

### Update SESSION BRIEF (edit in TextEdit, then Guardian auto-sends tomorrow)
```bash
open -a TextEdit ~/SESSION_BRIEF.txt
# Edit and save. Next morning at 8am AEDT, new version sends automatically
```

---

## 🔧 SYSTEM SETUP & CONFIG

### Enable auto-restart after power failure
```bash
sudo systemsetup -setrestartpowerfailure on && \
echo "Power failure auto-restart: ON"
```

### Check auto-restart is enabled
```bash
systemsetup -getrestartpowerfailure
```

### Enable auto-login (required for post-reboot recovery)
```bash
echo "Go to System Settings → Users & Groups → Automatic login"
# Select your user and confirm
```

### Set DHCP reservation in router (prevents IP drift)
```bash
echo "Go to router (192.168.0.1) → DHCP settings"
echo "Find iMac MAC address, assign permanent IP: 192.168.0.141"
```

### Verify iMac IP is stable
```bash
ipconfig getifaddr en0
# Should always return 192.168.0.141
```

### Check never-sleep setting
```bash
systemsetup -getcomputersleep
# Should say "Computer will not sleep"
```

### Ensure never-sleep is ON
```bash
sudo systemsetup -setcomputersleep Never && \
echo "Never sleep: ON"
```

---

## 📊 MONITORING & HEALTH

### Full health report (all 7 Guardian modules)
```bash
bash ~/openclaw_guardian.sh && echo "Report sent to Telegram"
```

### Check disk space
```bash
df -h / && echo "---" && du -sh ~/Library/Logs/OpenClaw
```

### Check Time Machine backup age
```bash
tmutil latestbackup && echo "---" && \
stat -f "%Sm" "$(tmutil latestbackup)" 2>/dev/null | xargs -I {} date -f "%Y-%m-%d %H:%M" -v-48H && echo "^ If backup is older than this, connect drive"
```

### Check Cloudflare tunnel status
```bash
pgrep -f cloudflared && echo "Tunnel running" || echo "Tunnel NOT running"
```

### Monitor live gateway logs
```bash
tail -f ~/.openclaw/logs/gateway.log
```

---

## 🔄 RECOVERY PROCEDURES

### If gateway won't start
```bash
# Step 1: Check JSON config is valid
python3 -c "import json; json.load(open('/Users/mircea8me.com/.openclaw/openclaw.json')); print('JSON OK')"

# Step 2: Restart gateway
openclaw gateway restart && sleep 8 && openclaw gateway probe

# Step 3: If still fails, reinstall LaunchAgent
openclaw gateway install && echo "LaunchAgent reinstalled"

# Step 4: If still fails, reboot iMac
sudo reboot
```

### If Telegram bot is silent
```bash
# Step 1: Check token
openclaw status | grep -i telegram

# Step 2: Check gateway is reachable
openclaw gateway probe

# Step 3: Check Guardian is running
launchctl list | grep guardian

# Step 4: Manual test
bash ~/openclaw_guardian.sh

# If still silent, token may be revoked — need new token from @BotFather
```

### If Guardian stops sending alerts
```bash
# Step 1: Check LaunchAgent is loaded
launchctl list | grep guardian

# Step 2: Force run
bash ~/openclaw_guardian.sh

# Step 3: Check logs
tail -20 ~/Library/Logs/openclaw_guardian.log

# Step 4: Reload
launchctl unload ~/Library/LaunchAgents/io.johnmark.openclaw.guardian.plist
launchctl load ~/Library/LaunchAgents/io.johnmark.openclaw.guardian.plist
```

### If nothing works — EMERGENCY RESTART
```bash
# This is the nuclear option. Use only if everything is broken.
sudo reboot

# After restart, immediately run:
openclaw gateway probe
bash ~/openclaw_guardian.sh
```

---

## 🧹 MAINTENANCE

### Update Homebrew and clean up
```bash
brew upgrade && brew cleanup && echo "Homebrew updated"
```

### List outdated Homebrew formulae
```bash
brew outdated
```

### Update OpenClaw
```bash
openclaw update && echo "OpenClaw updated to latest"
```

### Verify all LaunchAgents are loaded (after macOS update)
```bash
echo "=== Guardian ===" && \
launchctl list | grep guardian && \
echo "=== Gatekeeper ===" && \
launchctl list | grep gatekeeper && \
echo "=== Daily Brief ===" && \
launchctl list | grep daily_session_brief && \
echo "=== Gateway ===" && \
launchctl list | grep ai.openclaw.gateway
```

### Trim old logs to prevent disk fill
```bash
# Guardian log
tail -n 1000 ~/Library/Logs/openclaw_guardian.log > ~/Library/Logs/openclaw_guardian.log.tmp && \
mv ~/Library/Logs/openclaw_guardian.log.tmp ~/Library/Logs/openclaw_guardian.log

# Gatekeeper log
tail -n 1000 ~/Library/Logs/openclaw_gatekeeper.log > ~/Library/Logs/openclaw_gatekeeper.log.tmp && \
mv ~/Library/Logs/openclaw_gatekeeper.log.tmp ~/Library/Logs/openclaw_gatekeeper.log
```

---

## 📁 FILE LOCATIONS (for reference)
```
Guardian script:            ~/openclaw_guardian.sh
Guardian LaunchAgent:       ~/Library/LaunchAgents/io.johnmark.openclaw.guardian.plist
Guardian logs:              ~/Library/Logs/openclaw_guardian.log

Gatekeeper script:          ~/openclaw-gatekeeper/skill_gatekeeper.sh
Gatekeeper LaunchAgent:     ~/Library/LaunchAgents/io.johnmark.openclaw.gatekeeper.heartbeat.plist
Gatekeeper logs:            ~/Library/Logs/openclaw_gatekeeper.log

OpenClaw config:            ~/.openclaw/openclaw.json
OpenClaw logs:              ~/.openclaw/logs/gateway.log

SESSION BRIEF:              ~/SESSION_BRIEF.txt
SESSION BRIEF LaunchAgent:  ~/Library/LaunchAgents/io.johnmark.openclaw.daily_session_brief.plist

GitHub backup:              https://github.com/mircea8-ops/openclaw-guardian
Notion Master Log:          https://www.notion.so/30b8525ab5a0813ab298e5b99e7b8477
```

---

## 🎯 QUICK START BY TASK

### "I just woke up — is everything alive?"
```bash
openclaw gateway probe && bash ~/openclaw_guardian.sh
```

### "I want to update a script and push to GitHub"
```bash
cd ~/openclaw-guardian && \
git add . && \
git commit -m "Update $(date '+%Y-%m-%d')" && \
git push
```

### "Update SESSION BRIEF for tomorrow morning"
```bash
open -a TextEdit ~/SESSION_BRIEF.txt
# Edit, save, close. Next 8am AEDT it sends automatically.
```

### "Check if all automations survived the night"
```bash
launchctl list | grep -E "guardian|gatekeeper|daily_session|gateway"
```

### "Reduce costs immediately"
```bash
openclaw config set model.default claude-sonnet-4-5-20250929
```

### "Emergency — everything is broken"
```bash
sudo reboot
# After restart:
openclaw gateway probe
bash ~/openclaw_guardian.sh
```

---

## 📋 NEXT PRIORITIES

- [ ] Tailscale remote access setup
- [ ] Samsung T7 Shield 2TB purchase + Time Machine
- [ ] UptimeRobot external monitor
- [ ] UPS power supply purchase
- [ ] n8n automation pipeline (ChatGPT CSO)

