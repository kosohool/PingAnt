# PingAnt for Claude Desktop on macOS

**[Download for Mac (ZIP)](https://github.com/kosohool/PingAnt/releases/download/v0.2.0-alpha.2/PingAnt-0.2.0-alpha.2-universal.zip)** · macOS 13+ · Apple silicon and Intel · [简体中文](README.md)

**Your VPN dropped. Claude didn't stop.**

You step away while Claude is working. Your VPN disconnects, but your Mac stays online. If Claude keeps sending requests over your regular connection, the service may see your network’s public IP address.

**PingAnt can alert you or try to quit Claude Desktop when it detects a problem.**

- **Mac can’t reach claude.ai?** PingAnt alerts you after two consecutive connection failures.
- **VPN down but still online?** The default check can miss this. If Shadowrocket handles your default IPv4 route, enable the optional route check to get an alert when PingAnt detects that route is missing.

Auto-quit is opt-in for both cases. Detection and shutdown take time. PingAnt cannot block traffic, guarantee IP privacy or prevent account suspensions.

<img src="assets/Connected.png" width="45%" alt="Connected with automatic quit enabled"> <img src="assets/Offline.png" width="45%" alt="Simulated outage after Claude Desktop closed">

*Simulated states. The app currently uses Chinese labels.*

## Try it

Open [the demo file](PingAnt-Demo.html), download it, then open it in a browser. Click **开启保护** (start), enable **网络异常时退出 Claude** (auto-quit), then click **模拟断网** (simulate an outage). The demo runs offline and never closes real apps.

## Install

Unzip the download, drag PingAnt.app into Applications and open it from there. Look for the ant in the menu bar. This alpha has a local signature only. macOS may block it because it is not notarized.

## Build from source

Alpha release for macOS 13 or newer. Built on Apple Silicon. The interface is in Chinese. Install Xcode Command Line Tools and run these commands in the source folder.

```sh
bash build.sh
open .build/PingAnt.app
```

## First run

Click the ant in the menu bar and select **开启保护** to start. Allow notifications. After the first successful check, switch on **网络异常时退出 Claude** if you want automatic quit. Save your work first. PingAnt may force quit Claude two seconds after asking it to close. You must opt in again each time PingAnt starts.

PingAnt checks roughly every 15 seconds and retries after a failure. It reports recovery after 30 seconds of successful checks. It never relaunches Claude. The last 50 events stay on your Mac.

If the switch is disabled, check that Claude.app is in /Applications or ~/Applications and wait for **claude.ai 可达**. Leave the optional Shadowrocket check off unless it handles the default IPv4 route. With that check enabled, a missing route triggers an immediate alert on detection.

## Limits

Any HTTP response counts as reachable. Requests carry no login cookies, but claude.ai can see the request IP. PingAnt cannot block traffic, verify Claude’s route, explain an account suspension or prevent one. Brief outages and network changes that leave the site reachable may go unnoticed. Quitting can fail or leave remote tasks running.

The local build is ad hoc signed and not notarized. Independent project, unaffiliated with Anthropic. [Apache 2.0](LICENSE).
