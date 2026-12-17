# ClickGuardLite

**打字时防止误点，指针仍可自由移动。** A small macOS menu bar utility that suppresses accidental clicks while typing.

[English guide](README.en.md) · [版本记录](CHANGELOG.md) · [下载源码](https://github.com/hoilbo/ClickGuardLite/archive/refs/heads/main.zip)

## 关于

ClickGuardLite 是一款由 Codex 辅助开发的 macOS 菜单栏工具，已在搭载 M2 Pro 芯片的 MacBook Pro 上试用。

把妙控键盘（Magic Keyboard）和妙控板（Magic Trackpad）装进 3D 打印底座，就能获得类似 MacBook 的布局。打字时，手掌偶然碰到妙控板，可能让输入光标跳到另一行。

每次按下或松开按键，ClickGuardLite 都会短暂拦截新的左右键点击，同时保留指针移动和滚动功能。这样即使手掌碰到妙控板，你也能继续在原处输入。

## 安装

1. 下载并解压源码。
2. 打开终端，输入 `bash` 和一个空格，把解压目录中的 `Install.command` 拖入终端，回车。无需 sudo。若提示安装 Apple 命令行工具，完成后再运行一次。
3. 在系统设置的隐私与安全性中允许 **ClickGuardLite** 使用辅助功能。
4. 如需重启应用，在终端执行以下命令。

```sh
pkill -x HBGuardLite
sleep 1
open "$HOME/Applications/ClickGuardLite.app"
```

## 安装位置

为了遵循最小权限原则，安装脚本将 ClickGuardLite 放在当前用户的应用程序目录 `~/Applications`。其中 `~` 代表你的个人主目录。安装应用无需使用 `sudo`，首次运行时仍需单独授予辅助功能权限。

| 路径 | 用途 |
| --- | --- |
| `~/Applications` | 当前用户的应用程序目录，ClickGuardLite 安装在这里 |
| `/Applications` | 系统公共应用程序目录，通常从访达侧边栏的“应用程序”进入 |

### 如何找到已安装的应用

**通过访达（Finder）**

1. 打开访达，按下 **Command + Shift + G**，打开“前往文件夹”。
2. 输入 `~/Applications`（保留开头的 `~`），按回车。
3. 双击 **ClickGuardLite.app** 即可启动。访达隐藏扩展名时，应用显示为 **ClickGuardLite**。

**通过终端（Terminal）**

运行以下命令，访达会打开安装目录并选中应用。

```sh
open -R "$HOME/Applications/ClickGuardLite.app"
```

> 如果使用随附的快捷指令，请保留默认安装位置。移动应用后，需要同步更新 [Toggle.sh](Toggle.sh) 中的启动路径和快捷指令里的脚本。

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

## 快捷指令一键开关（可选）

在 Mac 快捷指令中新建指令，添加 **Run Shell Script（运行 Shell 脚本）**，选择 /bin/zsh，复制 [Toggle.sh](Toggle.sh) 全文。




## 工作方式与隐私

[主程序](ClickGuardLite.m) 使用两个会话级事件监听器。键盘监听为只读，按下、重复和松开会刷新截止时间。仅按修饰键通常不会触发。按住不重复的键超过保护时长时，松键前可能有空档。[点击过滤](Filter.h) 会配对处理按下与释放，保留已经开始的正常拖动。[权限状态](Access.h) 控制何时创建监听器。

辅助功能和输入监控属于敏感权限。代码只使用按键事件类型和时间，不读取键码或输入文本。计数和截止时间只保留在内存，偏好设置保存时长及是否已请求过授权。应用没有联网、分析上报、开机启动项或后台守护服务。安装 Apple 开发工具时系统可能联网。

## 卸载

退出后将个人应用程序目录中的 ClickGuardLite 移到废纸篓，移除相应系统权限及自行创建的快捷指令。可选执行 `defaults delete io.github.hoilbo.ClickGuardLite` 清理公开版偏好。


## 致谢与许可

防误触思路参考 [TouchGuard](https://github.com/thesyntaxinator/TouchGuard) 和 [amanagr 的启动配置](https://github.com/amanagr/TouchGuard)。本项目使用自己的菜单栏、授权流程与事件处理实现，不包含上述项目的可执行文件。当前未指定开源许可证。
