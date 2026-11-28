# 官方 dsh-go（Flutter）搬到 iPhone —— 完整交接

最后更新：2026-11-29 06:55（Asia/Shanghai）

## 目标

在越狱 iPhone（iOS 26.0.1，iPhone12,1，Dopamine rootless，jbroot=/var/jb）上运行**官方 dsh-go 的原生界面**，并连上本机 DSH 引擎正常对话。

## 100% 已完成的部分

1. **官方源码编译成 iOS 版**：`github.com/ccch1mneyyy/dsh-Go`（Flutter monorepo，自带 `app/ios`），在 GitHub Actions macOS runner 上 `flutter build ios --release --no-codesign`，产物 `DshGoFlow.ipa`（约 50 MB）。
2. **7 处源码补丁**（在 `.github/workflows/build-dshgo-flow.yml` 里用 python 注入，每次构建自动应用）：
   - 顶栏「+」直达添主机表单
   - `ssh_host_form.dart` 8 项预填（名称/主机/用户名/密码/令牌/端口 3081/attachOnly/……）
   - 表单底栏 `bottom + 44`（离开 Home 指示条手势区）
   - 列表底部留白 `+120`
   - 去掉 `RelayCredit` 页脚（它的热区会吞掉主机行的点击）
   - `ssh_transport.dart` 把真实 socket 错误拼进提示
   - 版本号自增（覆盖安装需要）
3. **官方 UI 在 iPhone 上完整可跑**：引导页 → 远程主机页 → 添主机表单 → 保存 → 主机列表 → 指纹确认 → **进入主聊天界面**（新对话/建议卡片/抽屉全部正常）。

## 卡住的最后一步

**引擎连接**。当前状态：SSH 已通、指纹已信任、App 已进主界面，但报「请填写有效的远端 DSH 端口和登录令牌」。

原因链：
- 表单里「令牌」是**存进钥匙串**的（flutter_secure_storage），不在共享 prefs 里；
- 我手工改 prefs 写不进钥匙串，所以 attachOnly 模式校验不过；
- 正确做法：**让表单自己保存一次**（表单已全预填，打开→点保存即可把令牌写进钥匙串），或改用「托管启动」模式。

## 关键发现（血泪，务必先看）

| 发现 | 说明 |
|---|---|
| **iOS 沙箱禁止 App 连 1024 以下端口** | 连 `127.0.0.1:22` 一定 `Operation not permitted`；换 **2222** 立刻通（已起常驻 sshd） |
| 手工替换二进制安装 ≠ 正常安装 | 但**小白签 PRO 签名安装**可以，UI 完全正常 |
| TrollStore Lite 装任何 IPA 都报 `Parse Error 301` | 安装器自身坏了；AppSync 118.1 在 iOS 26 也接管不了（`-3/-4` NSOSStatusError） |
| 引擎手动重启会丢 API Key | 必须 `. /var/mobile/Library/dsh/env.sh` 后再启动，否则模型调用报 `MISSING_CREDENTIAL` |
| 合成触摸打不进该 App 的列表行/底栏按钮 | 无障碍 `tap_element` 返回 tapped 但不触发；这类点击**必须真人手指** |
| iOS 偏好被 cfprefsd 缓存 | 改 plist 后要 `killall Runner; killall cfprefsd` 再启动 |

## 设备与服务端现状

| 项 | 值 |
|---|---|
| iPhone | `192.168.10.229`，`mobile` / `518111`（sudo 同密码） |
| SSH | 22（LAN 用，Android 侧走它）+ **2222**（App 专用，`/var/jb/usr/sbin/sshd -p 2222`） |
| 引擎 | `127.0.0.1:3080`，token 在 `/var/mobile/Library/dsh/.web-url` |
| 免 token 代理 | `127.0.0.1:3081`（`mcp/auth-proxy.mjs`：自动换 cookie、覆盖 `?token=`、剥 `Authorization`/`x-*-token`） |
| tweak MCP | `8090`（Android 侧用 `node /tmp/mcp2.mjs <tool> '<json>'` 调） |
| `dsh` 命令 | `/var/jb/usr/bin/dsh`（包装脚本，自动 source env.sh、默认 `--port 3082 --host 127.0.0.1 --no-open`） |
| 已装的 App | `com.dsh.go.shell`（我写的 SwiftUI 客户端 0.2.2，日常可用）、`io.github.ccch1mneyyy.dshgo`（官方 Flutter，小白签装的） |

## 下一步（二选一，都在 App 内完成）

### 路线 A：让「只连接」模式通过（推荐，30 秒）

1. App → 远程主机 → 红色卡片右下 `主机设置`
2. 表单已预填（含令牌），**直接点「保存」** → 令牌写入钥匙串
3. 返回点「本机」

### 路线 B：改「托管启动」模式

主机设置里把「实例管理」切到「托管启动」，保存后 App 会通过 SSH 执行 `dsh web`：
- `/var/jb/usr/bin/dsh` 会在 3082 起一个带 API Key 的引擎
- App 读它输出的 URL 连接

## 代码位置

| 东西 | 路径 |
|---|---|
| 构建 workflow（含全部补丁） | `.github/workflows/build-dshgo-flow.yml` |
| 产物下载器（403 自动续传） | `deploy/dl-flow-artifact.mjs` |
| 部署到手机（解包→替换→签名→修权限） | `deploy/device/deploy-runner-app.sh` |
| 引擎重启（带 API Key） | `deploy/device/restart-engine-with-key.sh` |
| sshd 监听 2222 | `deploy/device/sshd-2222.sh` |
| `dsh` 包装脚本 | `deploy/device/dsh-wrapper.sh` |
| 免 token 代理 | `mcp/auth-proxy.mjs` |
