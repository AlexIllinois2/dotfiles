---
name: xime-ime-customization
description: 定制与修复用户安卓手机上的 xime 输入法（GitHub ximeiorg/Xime，Rime 引擎）— 通过 Termux SSH + adb 访问设备、写 xime.custom.yaml 覆盖键盘布局与符号上屏行为。Use when the user mentions xime 输入法, xime 键盘/符号/面板, 手机输入法修改, or reports xime input issues. Do not use for other IMEs or iOS devices.
---

# xime 输入法定制与修复

## 设备接入（先解决通道）

- 手机 Termux SSH：`ssh -p 8022 <手机IP>`。IP 会漂移（见过 .26/.27/.72 主机是电脑），找不到时用 `nmap -p 8022 --open -T4 192.168.1.0/24` 扫描。
- 手机有 root（magisk）：`ssh -p 8022 <ip> 'su -c "<cmd>"'`。
- adb 无线调试端口会轮换且 IP 变化后 adb 掉线。可靠做法是用 root 固定开 tcpip：
  `ssh ... 'su -c "setprop service.adb.tcp.port 5555; stop adbd; start adbd"'`，然后 `adb connect <ip>:5555`。
- 截图：`adb exec-out screencap -p > /tmp/xime/xx.png`（先 `mkdir -p /tmp/xime`）。用 Read 工具看图。
- 拉配置/写配置全部走 `ssh ... 'su -c ...'`，不要依赖 adb pull（/data/data 对 adb shell 不可读）。

## xime 关键事实

- 源码：GitHub `ximeiorg/Xime`（Kotlin + Compose + Rime）。分析布局/解析逻辑时浅克隆参考，重点文件 `app/src/main/java/com/kingzcheung/xime/settings/KeysConfigHelper.kt`（覆盖合并语义都在这）。
- 包名 `com.kingzcheung.xime`，手机上是 release 版（`run-as` 不可用）。
- 内置键盘布局在仓库 assets 的 `xime.yaml`；**用户覆盖文件**（官方支持、升级不丢）：
  `/data/data/com.kingzcheung.xime/files/rime/xime.custom.yaml`
- 同目录 `files/rime/` 下是 rime 方案配置（雾凇拼音 rime_ice）；punctuator 的 `half_shape` 在 `default.yaml`。
- 屏幕分辨率 1080x2340；短信输入框坐标约 (533,1983)。

## 覆盖合并语义（写配置前必读）

- `keyboard.<section>.layout.rows / left / right`：字段级合并 — custom 写了 `rows` 就**整段替换**行列表，没写的字段保留内置。
- `keyboard.<section>.keys.<id>`：键级合并；只写外观字段（cornerRadius/background）不会丢原有手势。
- 面板段名：`common_symbols`（123 常用符号面板）、`number`（数字面板）；平板变体 `<section>_tablet` 整段替换（手机不生效）。
- 功能键 id（不当作值键）：`back, back_right, number, open_symbols, space_key, space_bar, delete, enter, emoji, mode_change` 等；行内其余 id 一律按值键渲染，键面文字 = `tap.value` 或 id 本身。
- 值键点击默认走引擎（`processKey`）；`tap: { action: commit, value: "X" }` **显式**写法 = 直接上屏、不经引擎；`send_rime` = 走引擎。

## 核心坑：中文模式下符号被转全角

两层原因，缺一不可地修：
1. 内置 `common_symbols`/`number` 布局本身用全角字符（＃＄＆＿－＋（）／＊“”！？），只有 `@ , .` 半角；
2. 半角 ASCII 符号键默认走引擎，被 rime punctuator `half_shape` 转全角（`!` → `！`、`-` → `－` 等；`@` 与反引号除外）。

修复模式：custom 里把布局行写成半角字符，**同时**给每个符号键配显式 `action: commit`，否则只改键面、输出仍会被转全角。

已落地配置（2026-12-01，手机上已生效并实测）：`common_symbols` 全部符号半角、`number` 面板左列 `+ - * /` 与 `.` 半角，均带显式 commit；数字键保留走引擎。直接读取手机上的 `xime.custom.yaml` 作为模板。

## 修改与验证流程

1. 读取现状：`ssh ... 'su -c "cat .../xime.custom.yaml"'`（没有则新建）。
2. 写入用 heredoc：`ssh ... 'su -c "cat > <file>"' <<'EOF' ... EOF`。
3. **写完必须修属主**：`chown u0_a388:u0_a388` + `chmod 600`（uid 随重装可能变，先 `ls -la files/rime/` 对照现有文件）。
4. 重载配置：`su -c "killall com.kingzcheung.xime"`（配置有 mtime+size 缓存戳，重启进程最稳）。
5. 实测：`adb shell am start -a android.intent.action.SENDTO -d smsto:<号码>` 打开短信，tap 输入框弹键盘，逐键 `input tap` 后 screencap 截图核对键面与输入框输出字形。
6. 坐标换算：截图预览约 470x1024，×2.298 / ×2.285 折算回 1080x2340。**必须点键面中心** — 行间隙的点击会被 TolerantClick 吸附到最近按键，曾导致误触 `"` 键。
7. 测试文本用 `adb shell input keyevent 67`（退格）逐字清理，避免把垃圾留在用户输入框。
