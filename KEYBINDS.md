# VODKA-KBM 键鼠操作表

这份键位来自 VODKA 0.8.1 实际加载的 `bindings.ini`，适用于记录时的键鼠配置。安装脚本会保留玩家已有的绑定。要核对自己的键位，在游戏里打开 **F10 → 键位绑定**，或查看启动日志中 `mouse and keyboard: on` 后的 `file=` 路径。

游戏会按当前场景复用按键。下表列出了步行、驾驶和菜单里对应的功能。**Shift 负责手动跑步和冲刺，独立的自动冲刺键已解绑（`Sprint = none`）。** 游戏本身的奔跑方式跟随手柄布局和游戏内冲刺设置。

## 步行、战斗和菜单

| 按键 | 功能 | 配置项 |
| --- | --- | --- |
| **W / S / A / D** | 前进 / 后退 / 左移 / 右移 | `MoveUp` / `MoveDown` / `MoveLeft` / `MoveRight` |
| **Shift / Enter** | Shift 手动跑步或冲刺，Enter 确认菜单。两键都发送手柄 A | `A` |
| **Space / X** | 跳跃或攀爬。瞄准时用 X 换肩 | `X` / `SwitchShoulder` |
| **Ctrl** | 蹲下。游泳时下潜 | `LS` / `Dive` |
| **F** | 上车或下车 | `Y` |
| **E / →** | 按提示互动，例如打开同伴菜单 | `DpadRight` |
| **鼠标移动** | 转视角或瞄准。暂停菜单支持鼠标 | `NativeAim` / `MenuMouse` |
| **鼠标左键** | 开火或攻击 | `RT` |
| **鼠标右键** | 瞄准 | `LT` |
| **R / Backspace** | R 换弹，在近战情境下触发近战。Backspace 在菜单里返回，两键都发送手柄 B | `B` |
| **G** | 瞄准时快速投出已选投掷物，或引爆可引爆的装置 | `QuickThrow` |
| **Q / 鼠标侧键 5** | 贴掩体，或按载具情境从车上开火 | `RB` |
| **Caps Lock / 鼠标侧键 4** | 聚焦 / 特殊能力（可用时的子弹时间）。发送手柄 LS + RS | `Focus` |
| **C / 鼠标中键** | 回头看 | `RS` |
| **按住 Tab** | 打开武器轮盘，用鼠标选择或用滚轮切换项目 | `LB` / `WheelWeaponSwitch` |
| **Esc** | 暂停菜单。在 VODKA 的改键界面取消当前改键 | `Menu` |
| **V** | 打开地图（手柄 View） | `View` |
| **↑** | 打开手机，或向上导航 | `DpadUp` |
| **↓** | 向下导航。按住打开快捷导航，按住再按 Space 可切换镜头 | `DpadDown` |
| **←** | 左侧情境动作或电台 | `DpadLeft` |

## 驾车、船和飞行器

| 按键 | 功能 | 配置项 |
| --- | --- | --- |
| **W / S、A / D** | 地面载具加速 / 刹车、左转 / 右转。飞行器 W / S 加 / 减油门 | `MoveUp` / `MoveDown` / `MoveLeft` / `MoveRight` |
| **Space** | 驾车时手刹，在船上沿用跳跃动作 | `Handbrake` / `X` |
| **H** | 开关车灯 | `Headlights` |
| **N** | 鸣笛 | `Horn` |
| **Shift / Ctrl** | 驾驶时按情境倾身。飞行时 Shift 压低机头，Ctrl 抬高机头 | `AircraftPitchForward` / `AircraftPitchBack` |
| **Q / E** | 飞行时机头向左 / 右偏航 | `AircraftYawLeft` / `AircraftYawRight` |
| **G** | 飞行时收放起落架 | `AircraftGear` |
| **鼠标右键** | 在汽车或船上瞄准，避免同时触发刹车或武器轮盘 | `VehicleAim` |
| **Q / 鼠标侧键 5** | 按载具情境从车上开火，飞行时 Q 优先处理偏航 | `RB` / `AircraftYawLeft` |

## 小游戏和 VODKA 快捷键

| 按键 | 功能 |
| --- | --- |
| **I / K / J / L** | 模拟右摇杆上 / 下 / 左 / 右（`LookUp` / `LookDown` / `LookLeft` / `LookRight`） |
| **按住 Alt 并移动鼠标** | 小游戏里用鼠标模拟右摇杆（`RightStickMouse`） |
| **按住 U，再按 7 / 8** | 模拟 LT 从 50% 开始，7 降低、8 增加力度 |
| **按住 O，再按 9 / 0** | 模拟 RT 从 50% 开始，9 降低、0 增加力度 |
| **F5** | 临时切换步行输入模式。开启时停用载具和飞机的专用按键逻辑 |
| **F6** | 锁定或释放鼠标光标 |
| **F7** | 切换第一人称视角（游戏版本 1.0.2.1 支持） |
| **F8** | 在载具自动回正功能可用时循环切换模式 |
| **F9** | 循环切换简版性能面板、详细面板和关闭 |
| **F10** | 打开 VODKA 设置。用鼠标或 Tab 和方向键操作。在改键界面可用 Delete 清除当前绑定 |
| **F11** | 按 VODKA 的性能告警模式关闭当前告警或切换常驻告警条 |
| **[ / ]** | 降低 / 提高瞄准灵敏度 |
| **Alt + Enter** | 切换无边框全屏 |

扳机力度使用主键区数字键。松开数字键保留当前力度，松开 U 或 O 释放扳机。游戏没识别到该小游戏、出现单扳机提示或需要单独操作载具时，同时按住 **Alt**。已有键位优先。

键位与生效路径取自启动日志和配置文件。场景动作及内置快捷键参照 [VODKA 0.8.1 键鼠说明](https://github.com/skuza-oss/vodka/blob/v0.8.1/README.md#mouse-and-keyboard) 和 [启动器动作说明](https://github.com/skuza-oss/vodka/blob/v0.8.1/launcher/src/controls.ts)。
