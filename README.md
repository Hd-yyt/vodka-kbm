# VODKA-KBM

Unofficial keyboard and mouse companion for [VODKA](https://github.com/skuza-oss/vodka) on Windows x64. It provides a process-scoped IME option for Shift gameplay and an installer that merges keyboard bindings into the player's active profile.

VODKA 的 Windows x64 键鼠插件。它通过 VODKA 的原生模组接口加载，使用 Windows IME 接口处理游戏进程中的输入法。安装脚本会补齐缺少的键鼠和载具绑定，并把自动提示切换为键鼠提示。已有动作键、自定义提示模式和鼠标灵敏度会保留。

## 安装与使用

从 [Releases](../../releases/latest) 下载 Windows x64 压缩包并解压。退出游戏和启动器，在解压目录打开 PowerShell，把示例路径改为包含 `launcher-config.json` 的启动器目录。

```powershell
$vodka = 'C:\Path\To\VODKA'
.\Manage-VODKA-KBM.ps1 Install -LauncherDirectory $vodka
.\Manage-VODKA-KBM.ps1 Status -LauncherDirectory $vodka
```

- 下次启动时，`VODKA-KBM: process IME disabled` 表示 Windows 接受了该游戏进程的 IME 设置。需要在游戏内输入中文时，把 `mods\VODKA-KBM.ini` 的 `DisableIme` 改为 `0`，再重启游戏。
- Esc 暂停菜单沿用 VODKA 内置的 `MenuMouse` 行为。本项目依赖现有的原生模组加载和键鼠配置接口，在 VODKA 0.8.1 上做过隔离启动测试。
- 安装前的键位备份保存在解压目录。恢复会停用插件并回退仍与安装记录一致的键位改动，安装后自行修改的项目会保留。

```powershell
.\Manage-VODKA-KBM.ps1 Restore -LauncherDirectory $vodka
```

如需按转身距离调灵敏度，可以填写鼠标实际 DPI 和目标厘米数。下面的数值是示例。

```powershell
.\Manage-VODKA-KBM.ps1 Calibrate -LauncherDirectory $vodka -MouseDpi 800 -CentimetersPerTurn 44.13
```

## 键位说明

[当前键鼠操作表](KEYBINDS.md)列出了实际加载的键位、载具按键、小游戏和 VODKA 快捷键。游戏内可用 **F10 → 键位绑定** 查看自己的配置。

## 让 Agent 安装并验证模组

把下面这段发给能访问你这台 Windows 电脑和 PowerShell 的 Codex 或其他 Agent。Agent 负责安装和核对，游戏启动时由 VODKA 加载插件 DLL。

> 请把 [VODKA-KBM](https://github.com/Hd-yyt/vodka-kbm) 安装到我正在使用的 VODKA 上。先通过我平时用的启动器或快捷方式找到实际的 `launcher-config.json`，核对里面的 `paths.larpExe` 和 `paths.bindings`。从同一个 GitHub Release 下载 Windows x64 ZIP 和 `SHA256SUMS.txt`，核对 SHA-256 后再解压。请保留现有动作键、灵敏度、画质、帧生成和存档。安装后告诉我插件位置、键位备份位置，以及哪些项目已经验证。

1. 游戏和启动器退出后，在解压目录运行 `Manage-VODKA-KBM.ps1 Install -LauncherDirectory <实际的启动器目录>`。如果配置关闭了原生模组，先说明这个状态，由用户决定是否启用。
2. 用相同的 `-LauncherDirectory` 运行 `Status`。`ModInstalled` 显示安装状态。若用户也请你启动游戏验证，就在这次启动日志中查找 `Mod VODKA-KBM loaded`。当 `DisableIme=1` 时，再找 `VODKA-KBM: process IME disabled`，确认 Windows 接受了游戏进程的输入法设置。
3. 有问题时，退出游戏和启动器，再用相同路径运行 `Restore`。脚本会停用插件，并回退仍与安装记录一致的绑定改动。

## 从源码构建

在 Visual Studio 或 Build Tools 的 **x64 Native Tools Command Prompt** 中运行 `build.cmd`。脚本使用 MSVC 和 Windows SDK，在仓库根目录生成 `VODKA-KBM.dll`。生成后可使用上面的安装命令。

本项目采用 [MIT 许可证](LICENSE)。
