# PingAnt for Claude Desktop on macOS

[简体中文](README.md)

Stepped away while Claude was working? PingAnt checks whether your Mac can reach claude.ai. After two consecutive connection failures, it alerts you and can optionally quit Claude Desktop. Check the menu bar history when you return.

<img src="assets/Connected.png" width="45%" alt="Connected with automatic quit enabled"> <img src="assets/Offline.png" width="45%" alt="Simulated outage after Claude Desktop closed">

*Simulated states. The app currently uses Chinese labels.*

## Try it

Open [the demo file](PingAnt-Demo.html), download it, then open it in a browser. Click **开启保护** (start), enable **网络异常时退出 Claude** (auto-quit), then click **模拟断网** (simulate an outage). The demo runs offline and never closes real apps.

## Build from source

Alpha release for macOS 13 or newer. Built on Apple Silicon. The interface is in Chinese. Install Xcode Command Line Tools and run these commands in the source folder.

```sh
bash build.sh
open .build/PingAnt.app
```

Click the ant in the menu bar and select **开启保护** to start. Allow notifications. After the first successful check, switch on **网络异常时退出 Claude** if you want automatic quit. Save your work first. PingAnt may force quit Claude two seconds after asking it to close. You must opt in again each time PingAnt starts.

PingAnt checks roughly every 15 seconds and retries after a failure. It reports recovery after 30 seconds of successful checks. It never relaunches Claude. The last 50 events stay on your Mac.

If the switch is disabled, check that Claude.app is in /Applications or ~/Applications and wait for **claude.ai 可达**. Leave the optional Shadowrocket check off unless it handles the default IPv4 route. With that check enabled, a missing route triggers an immediate alert on detection.

## Limits

Any HTTP response counts as reachable. Requests carry no login cookies, but claude.ai can see the request IP. PingAnt cannot block traffic, verify Claude’s route, explain an account suspension or prevent one. Brief outages and network changes that leave the site reachable may go unnoticed. Quitting can fail or leave remote tasks running.

The local build is ad hoc signed and not notarized. Independent project, unaffiliated with Anthropic. [Apache 2.0](LICENSE).
