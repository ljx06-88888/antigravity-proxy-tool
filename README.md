<div align="center">

# Antigravity 免 TUN 代理配置工具 (Antigravity Proxy Tool)

**让 Google Antigravity 只需开启「系统代理」即可正常联网，无需开启 TUN 模式（虚拟网卡）**

*One-click Windows proxy configuration tool for Google Antigravity without enabling TUN mode.*

![Platform](https://img.shields.io/badge/Platform-Windows%2010%2F11-0078D6?logo=windows&logoColor=white)
![Shell](https://img.shields.io/badge/Script-PowerShell%20%2F%20Batch-5391FE?logo=powershell&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green.svg)
![GitHub stars](https://img.shields.io/github/stars/ljx06-88888/antigravity-proxy-tool?style=social)

[快速下载 (Releases)](https://github.com/ljx06-88888/antigravity-proxy-tool/releases) · [使用教程](#-快速开始) · [原理解析](#-为什么需要这个工具) · [常见问题](#-常见问题-faq)

</div>

---

## 💡 为什么需要这个工具？

很多 Windows 用户在使用 **Google Antigravity** 时会遇到一个常见痛点：
- 明明已经打开了代理软件（如 **Clash Verge / Clash / v2rayN / Mihomo / FlClash**）并开启了「系统代理」，但 Antigravity 仍然无法连接服务器、一直转圈或报错；
- 只有打开代理软件的 **TUN 模式（虚拟网卡）** 才能正常使用，但开 TUN 会导致国内软件/游戏/局域网异常，或者需要管理员权限。

**原因**：Antigravity 的界面会自动读取 Windows 系统代理，但它在后台与服务器通信的进程默认只读取环境变量（`HTTP_PROXY` / `HTTPS_PROXY` / `ALL_PROXY`）。

本工具可以**一键自动检测你当前的系统代理端口并写入用户环境变量**，让你彻底告别 TUN 模式！

---

## ✨ 核心特性

- **🔍 自动识别代理端口**：自动读取 Windows 当前系统代理（兼容 Clash `7890/7897`、v2rayN `10808/10809`、`3067` 等任意端口），也支持手动输入自定义地址。
- **✅ 自动连通性检测**：写入前自动测试代理端口是否畅通，避免配错端口。
- **🛡️ 无需管理员权限**：仅配置当前用户的环境变量，不修改系统核心文件或注册表深层设置。
- **🔄 一键彻底还原**：附带还原脚本，随时一键清除所有配置，不留残留。
- **📦 开箱即用**：纯原生 Windows Batch + PowerShell 实现，零第三方依赖，源码公开透明。

---

## 🚀 快速开始

### 1. 下载工具
- **方式 A（推荐小白）**：点击右侧 [**Releases**](https://github.com/ljx06-88888/antigravity-proxy-tool/releases)，下载 `Antigravity-Proxy-Tool-v1.0.0.zip` 并解压。
- **方式 B**：点击右上角绿色 **`Code`** → **`Download ZIP`** 下载并解压。

### 2. 一键配置
1. 打开你的代理软件，**关闭 TUN 模式**，只开启 **系统代理**。
2. 双击运行 **`一键配置免TUN代理.bat`**。
3. 工具会自动识别你的系统代理地址（例如 `http://127.0.0.1:7890`），直接按 **回车** 确认即可。
4. **完全退出 Antigravity**（注意右下角系统托盘图标也要右键退出），然后重新打开即可正常使用！

---

## 📁 文件说明

| 文件 | 用途 |
| :--- | :--- |
| `一键配置免TUN代理.bat` | 自动识别系统代理、测试连通性并写入用户环境变量 |
| `查看当前代理状态.bat` | 一键检查系统代理与环境变量配置，并测试连通性 |
| `一键还原代理配置.bat` | 清除本工具写入的代理环境变量，恢复系统默认状态 |
| `scripts/proxy_helper.ps1` | 核心 PowerShell 脚本（请保持目录结构，勿删除） |
| `使用说明.txt` | 离线中文说明文档 |

---

## ❓ 常见问题 (FAQ)

<details>
<summary><b>1. 更换了代理软件或修改了端口号怎么办？</b></summary>

重新双击运行一次 `一键配置免TUN代理.bat`，工具会自动检测新端口并覆盖更新，然后重启 Antigravity 即可。
</details>

<details>
<summary><b>2. 会影响其他软件吗？</b></summary>

不会影响微信、浏览器、游戏等普通桌面软件。仅对读取代理环境变量的命令行工具（如 `git`、`npm`、`pip`、`curl`）生效——开着代理时它们访问 GitHub 通常更快；如果关闭代理软件后命令行连不上网，打开代理软件或运行 `一键还原代理配置.bat` 即可恢复。
</details>

<details>
<summary><b>3. 提示“连通性测试未通过”怎么办？</b></summary>

请检查：
1. 代理软件是否已启动并开启了「系统代理」；
2. 当前所选代理节点是否可用；
3. 手动核对代理软件里的 HTTP 代理端口号是否一致。
</details>

---

## 🤝 支持与反馈

如果这个小工具帮你省去了开 TUN 模式的麻烦，欢迎点个右上角的 **⭐ Star** 支持一下，让更多遇到同样问题的朋友看到它！

遇到问题或有改进建议，欢迎提交 [Issues](https://github.com/ljx06-88888/antigravity-proxy-tool/issues)。

## 📄 License

本项目基于 [MIT License](LICENSE) 开源。
