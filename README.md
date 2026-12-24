<img src="assets/Preview.png" width="72" alt="PingAnt">

# PingAnt ｜ macOS 上的 Claude Desktop 网络监控工具

**VPN 断了，Claude 还在跑？**

你离开电脑时，Claude 正在跑任务。VPN 突然断开，Mac 却还能上网。如果 Claude 改用本地网络继续发送请求，服务端就可能看到你本地网络的公网 IP。

**PingAnt 可以在检测到异常时提醒你，或按你的设置退出 Claude Desktop。**

**[下载 Mac 测试版（ZIP）](https://github.com/kosohool/PingAnt/releases/download/v0.2.0-alpha.2/PingAnt-0.2.0-alpha.2-universal.zip)** · macOS 13+ · Apple 芯片与 Intel · 未经 Apple 公证

[English](README.en.md) · [离线演示](#先试一下) · [安装](#安装) · [常见问题](#常见问题)

- **连不上 claude.ai**　默认连续两次连接失败后触发提醒。
- **VPN 断了，网络还通**　默认检查可能发现不了。如果你用 Shadowrocket 接管默认 IPv4 路由，可以额外开启路由检查。检测到这条路由消失时，PingAnt 就会触发提醒。

两种情况下，只有开启「网络异常时退出 Claude」才会尝试退出。检测和退出都需要时间，PingAnt 无法直接切断流量，也不能保证防止 IP 泄漏或账号被封。

<p>
<img src="assets/Connected.png" width="45%" alt="连接正常，Claude Desktop 正在运行，已开启自动退出">
<img src="assets/Offline.png" width="45%" alt="检测到网络离线，Claude Desktop 已停止运行，记录一次异常">
</p>

*界面示例，模拟了正常连接和断网后退出两种状态。*

## 先试一下

打开 [PingAnt-Demo.html](PingAnt-Demo.html)，点击文件右上角的下载按钮，用浏览器打开下载的文件。演示全程离线，不会关闭真实应用。

点击「开启保护」，等检查通过后打开「网络异常时退出 Claude」，再点「模拟断网」。想看看只提醒的效果？重新体验时保持开关关闭即可。

## 安装

1. [下载 PingAnt 测试版](https://github.com/kosohool/PingAnt/releases/download/v0.2.0-alpha.2/PingAnt-0.2.0-alpha.2-universal.zip)，双击 ZIP 解压。
2. 把 PingAnt.app 拖进「应用程序」，双击打开。菜单栏会出现蚂蚁图标。
3. 此版本只有本地签名，未经 Apple 公证，macOS 可能阻止打开。如有疑虑，请从源码构建。

## 从源码构建（可选）

安装 Xcode 命令行工具后，在终端运行以下命令。也可以从 GitHub 下载源码，解压后在项目目录执行最后两行。

```sh
git clone https://github.com/kosohool/PingAnt.git
cd PingAnt
bash build.sh
open .build/PingAnt.app
```

## 第一次使用

1. 点击菜单栏的蚂蚁，选择「开启保护」，允许通知。默认只提醒。
2. 看到「claude.ai 可达」后，如果希望断网时退出应用，打开「网络异常时退出 Claude」。**强制退出可能丢失未保存的内容，请先保存工作。**
3. 连接恢复并持续稳定 30 秒后，PingAnt 会提醒你。由你决定何时重新打开 Claude。

每次启动 PingAnt 都要重新允许自动退出。如需开机登录后启动，请将 PingAnt.app 放入「应用程序」，从那里打开，再到设置中开启「登录时启动 PingAnt」。

## 常见问题

**断网多久后会退出？**

默认约每 15 秒检查一次。连续两次连接失败后才会提醒。如果你开启了自动退出，PingAnt 会先请求 Claude 退出，等 2 秒仍未关闭才尝试强制退出。短暂断网可能被漏掉，退出也可能失败。关闭桌面端不一定会停止远端任务。

**为什么自动退出开关是灰色的？**

请确认 Claude.app 位于系统或个人的「应用程序」文件夹中。点击「开启保护」，等到界面显示「claude.ai 可达」再试。

**切换网络会触发提醒吗？**

如果仍能连上 claude.ai，默认检查可能察觉不到变化。即使网站返回错误页面，也算连接成功。PingAnt 不会拦截流量，无法验证 Claude 的实际出口或防止 IP、DNS 泄漏。

如果你用 Shadowrocket 接管默认 IPv4 路由，可以在停止保护后开启额外检查。检测到该路由消失时会立即判定异常。不确定时请保持关闭，以免误报。

**会读取我的聊天吗？**

不会。PingAnt 向 claude.ai 发送不带登录信息的连接请求，对方能看到请求 IP。最近 50 条记录保存在你的 Mac 上。

[反馈问题](https://github.com/kosohool/PingAnt/issues) · [Apache 2.0](LICENSE) · 独立开源项目，与 Anthropic 无隶属关系。
