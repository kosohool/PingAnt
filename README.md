<img src="assets/Preview.png" width="72" alt="PingAnt">

# PingAnt ｜ Claude Desktop 网络监控工具（macOS）

**Claude 在跑任务，你离开了电脑。突然断网，谁来帮你关掉 Claude？**<br>

PingAnt 在 Mac 菜单栏里检查能否连上 claude.ai。连续两次连接失败，它会提醒你。你也可以让它自动退出 Claude Desktop。

[English](README.en.md) · [下载离线演示](PingAnt-Demo.html) · [安装](#安装) · [常见问题](#常见问题)

## 担心 Claude 账号被封？

遇到过封号的人，可能每次网络一抖就想立刻关掉 Claude。可等你回到电脑前，网络往往已经恢复了。

PingAnt 会记下**什么时候断了、什么时候恢复、有没有成功退出**。你不用一直盯着菜单栏，也能回头查看发生了什么。

它无法判断封号原因，也不能保证防封。即使网络切换了，只要 claude.ai 仍能连上，默认检查就可能发现不了。

<p>
<img src="assets/Connected.png" width="45%" alt="连接正常，Claude Desktop 正在运行，已开启自动退出">
<img src="assets/Offline.png" width="45%" alt="检测到网络离线，Claude Desktop 已停止运行，记录一次异常">
</p>

*界面示例，模拟了正常连接和断网后退出两种状态。*

## 先试一下

下载 [PingAnt-Demo.html](PingAnt-Demo.html)，用浏览器打开。点击「开启保护」，打开「网络异常时退出 Claude」，再点「模拟断网」。演示不会联网，也不会关掉你的应用。

## 安装

当前为 **Alpha 测试版**，需要 macOS 13 或更高版本，已在 Apple 芯片 Mac 上编译。界面为中文，尚未经过 Apple 公证。

安装 Xcode 命令行工具后，在终端运行以下命令。也可以从 GitHub 下载源码，解压后在项目目录执行最后两行。

```sh
git clone https://github.com/kosohool/PingAnt.git
cd PingAnt
bash build.sh
open .build/PingAnt.app
```

1. 点击菜单栏的蚂蚁，选择「开启保护」，允许通知。默认只提醒。
2. 等看到「claude.ai 可达」，再决定是否开启自动退出。**先保存工作**，Claude 在收到退出请求 2 秒后仍未关闭，PingAnt 会尝试强制退出。
3. 回来后打开「Claude 保护记录」。连接稳定 30 秒后会收到恢复提醒，Claude 不会自动重启。

每次重启 PingAnt 都要重新开启自动退出。需要登录时启动，请先将编译出的 PingAnt.app 放进「应用程序」，打开该副本后在设置里开启。

## 常见问题

**断网后两秒就会退出吗？**<br>
两秒从发出退出请求开始算。平时约每 15 秒检查一次，失败后会复查。短暂断网可能被漏掉，退出也可能失败。关闭桌面端不一定会停止远端任务。

**自动退出开关为什么是灰色的？**<br>
确认 Claude.app 在系统或个人的「应用程序」文件夹里，且首次检查已通过。检测到旧版 ClaudeGuard 启动项时，PingAnt 只允许提醒。[查看提示图](assets/Panel.png)

**能防止 IP 或 DNS 泄漏吗？**<br>
不能。PingAnt 不拦截流量，也无法确认 Claude 的实际出口。仅当你确定 Shadowrocket 接管了默认 IPv4 路由时，才建议打开额外的路由检查，否则可能误报。

**会读取我的聊天吗？**<br>
不会。检查请求不带登录信息，claude.ai 可以看到请求 IP。收到任何 HTTP 响应都算可达，包括错误页面。最近 50 条记录保存在本机。

[反馈问题](https://github.com/kosohool/PingAnt/issues) · [Apache 2.0](LICENSE) · 独立开源项目，与 Anthropic 无隶属关系。
