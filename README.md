# ClickGuardLite

**打字时防止误点，指针仍可自由移动。** A small macOS menu bar utility that suppresses accidental clicks while typing.

[English guide](README.en.md) · [版本记录](CHANGELOG.md) · [下载源码](https://github.com/hoilbo/ClickGuardLite/archive/refs/heads/main.zip)

把妙控键盘和妙控板放进 3D 打印底座，能得到类似 MacBook 的布局。打字时手掌却可能碰到妙控板，让插入点跳到上一段。ClickGuardLite 会在按键后短暂拦截新点击，让你继续在原处输入。

**适用范围**　过滤当前登录会话中的左右键，外接鼠标、内置触控板和外接妙控板都会受到影响。程序无法识别手掌或区分设备。需要经常边按键边点击时，建议缩短时长或退出。

## 安装

源码预览版 2.2。需要 Mac、桌面登录会话和 Apple 命令行工具。界面为中文。当前提供本机编译脚本，未提供 Apple 公证的二进制包。完整 macOS 版本和芯片兼容性尚未验证。

1. 下载并解压源码，退出其他 ClickGuard 版本。先阅读 [安装脚本](Install.command)。
2. 打开终端，输入 `bash` 和一个空格，把解压目录中的 `Install.command` 拖入终端，回车。无需 sudo。若提示安装 Apple 命令行工具，完成后再运行一次。
3. 脚本先跑测试，再构建、本机临时签名并打开 `~/Applications/ClickGuardLite.app`。在访达按 Command + Shift + G，输入 `~/Applications` 即可找到。
4. 在系统设置的隐私与安全性中允许 **ClickGuardLite** 使用辅助功能。若系统另行请求输入监控，核实应用名后再决定是否允许。未授权时无法正常工作。系统要求重开时请重开。

已安装同名应用时，脚本会打开现有版本。要升级，请先退出，备份并移走原 App，再运行新版安装脚本。公开版标识为 `io.github.hoilbo.ClickGuardLite`，早期本地版的授权和偏好可能需要重新设置。

## 使用和验证

带勾盾牌表示键盘监听与点击过滤均已启用。点开图标查看状态、调整时长或关闭退出。警告三角表示至少一项未就绪。没有常驻数字、倒计时或按键明细。

| 菜单选项 | 时长 |
| --- | ---: |
| 最短 | 150 ms |
| 较短 | 200 ms |
| 适中 | 300 ms |
| 稍长 | 400 ms |
| 较长（默认） | 500 ms |
| 最长 | 1000 ms |

在备忘录写两行字，将插入点放在末尾。边连续输入边轻点第一行。指针应能移动，文字应继续追加在末尾。停止输入超过所选时长，再点第一行应能正常定位。若有意点击也被拦截，可先试“适中”。

## 快捷指令一键开关

在 Mac 快捷指令中新建指令，添加 **Run Shell Script（运行 Shell 脚本）**，选择 /bin/zsh，复制 [Toggle.sh](Toggle.sh) 全文。Text 动作只会显示代码。若系统提示，请在快捷指令的设置中检查脚本权限。无需管理员权限。每次运行会在启动与退出间切换。也可直接打开应用，无需配置快捷指令。

## 故障排查

| 现象 | 处理 |
| --- | --- |
| 等待授权 | 点“申请权限并定位应用”，确认授权的是当前文件。系统记录更新后应用会复查。 |
| 键盘监听或点击过滤未启用 | 检查系统授权，点“重新检测”。在普通文本窗口测试，密码框等安全输入环境可能限制监听。 |
| 找不到盾牌 | 检查菜单栏是否被遮挡。运行下方第一条命令检查进程，进程存在本身无法证明过滤有效。 |
| 仍会滚动或移动 | 程序只拦截新左右键点击，未过滤滚动、普通移动或多指手势。 |
| 无法点击 | 停止输入超过一秒，必要时在终端用下方第二条命令退出。 |

按需单独执行，以此检查进程、退出或启动。

```sh
pgrep -fl HBGuardLite
pkill -TERM -U "$(id -u)" -x HBGuardLite
open "$HOME/Applications/ClickGuardLite.app"
```

## 工作方式与隐私

[主程序](ClickGuardLite.m) 使用两个会话级事件监听器。键盘监听为只读，按下、重复和松开会刷新截止时间。仅按修饰键通常不会触发。按住不重复的键超过保护时长时，松键前可能有空档。[点击过滤](Filter.h) 会配对处理按下与释放，保留已经开始的正常拖动。[权限状态](Access.h) 控制何时创建监听器。

辅助功能和输入监控属于敏感权限。代码只使用按键事件类型和时间，不读取键码或输入文本。计数和截止时间只保留在内存，偏好设置保存时长及是否已请求过授权。应用没有联网、分析上报、开机启动项或后台守护服务。安装 Apple 开发工具时系统可能联网。

## 卸载

退出后将个人应用程序目录中的 ClickGuardLite 移到废纸篓，移除相应系统权限及自行创建的快捷指令。可选执行 `defaults delete io.github.hoilbo.ClickGuardLite` 清理公开版偏好。

## 测试与反馈

在项目根目录运行以下命令测试计时边界、连续输入、按键与点击配对、拖动及授权状态转换。测试不覆盖系统权限弹窗、菜单栏和真实设备输入。

```sh
cc -std=c11 -Wall -Wextra -Werror test.c -o /tmp/clickguardlite-test && /tmp/clickguardlite-test
```

[报告问题](https://github.com/hoilbo/ClickGuardLite/issues)时，请说明 macOS 版本、芯片、设备类型、菜单状态、时长、复现步骤及预期结果。请遮挡账号和私人文本。

## 致谢与许可

防误触思路参考 [TouchGuard](https://github.com/thesyntaxinator/TouchGuard) 和 [amanagr 的启动配置](https://github.com/amanagr/TouchGuard)。本项目使用自己的菜单栏、授权流程与事件处理实现，不包含上述项目的可执行文件。当前未指定开源许可证。
