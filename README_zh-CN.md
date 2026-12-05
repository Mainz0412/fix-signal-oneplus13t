# 一加 13T 信号修复模块

[English](README.md)

这是面向运行 OxygenOS 17 的国行一加 13T（PKX110，项目编号 `24821`）的 Magisk 模块。开机时，模块通过 loop 设备把活动槽的 NVBK 链接重定向到内置镜像的工作副本，保留非活动槽和物理分区原状。

> [!WARNING]
> **防回滚熔断警告。** 一加从 **16.0.3.50x** 固件起启用防回滚保护。设备处于 **16.0.3.50x 或更新版本** 时，请保留当前固件版本或升级。降级到该门槛以下会导致硬砖，恢复需要官方或授权的 EDL 权限。设备仍处于 root 或已修改状态时，请保持 bootloader 解锁。

## v17.0.3 更新内容

- 内置的 `oplusstanvbk.img` 来自国行 ColorOS **17.0.1.201**。从镜像可读部分可以看到，新增了 NV Item，移除了部分 CDMA 制式配置，载波聚合配置保持原样。对实际射频性能的影响仍未知。
- 单独更新 NVBK 不会让国内运营商的 5GA 标识自动显示。如需显示该标识，可以搭配使用 [一加 13T 5GA 修复模块](https://github.com/Mainz0412/oneplus13t-5ga-fix)。
- 本版已移除 OTA 后的 DTBO 修复及其 Action 按钮。该修复原本面向 OxygenOS 15，一加 13T 无需此修复，OxygenOS 16 起也已无需此修复。
- 启动脚本保留命令搜索路径，检查镜像的扇区对齐和副本长度，并根据实际镜像大小核对 loop 设备的后端文件和容量。脚本会防止并发执行，并保留已验证的重定向。

## 实机验证

维护者已在运行 **OxygenOS 17.0.1.201** 的国行一加 13T 上测试 v17.0.3。

| 检查项 | 实测结果 |
| --- | --- |
| 模块与启动日志 | 显示版本 `v17.0.3`，无 Action 按钮，启动日志记录 `SUCCESS` |
| NVBK 槽位 | 活动槽正确重定向，非活动槽未被修改 |
| 驻网与通话 | 5G SA 驻网、VoLTE 和 VoNR 通话正常 |
| 5GA 与载波聚合 | 搭配 5GA 模块时正常显示 5GA 标识。中国电信双 100 MHz 载波聚合正常。 |
| 启动与重新驻网 | 重启后及开关飞行模式后均正常。开机期间未观察到非预期的掉基带或掉网。 |

## 安装与卸载

1. 从 [v17.0.3 Release](https://github.com/Mainz0412/fix-signal-oneplus13t/releases/tag/v17.0.3) 下载 `Fixes_for_OnePlus_13T-v17.0.3-release.zip`。
2. 在 Magisk 中打开 **模块 → 从本地安装**，选择 ZIP 后重启。
3. 如需还原，在 Magisk 中停用或卸载模块后重启。模块目录下的 `post-fs-data.log` 为本次启动日志，如有上一份日志，则保存在 `post-fs-data.log.prev`。

## 鸣谢与许可

感谢 [muink 与原项目](https://github.com/muink/fix-signal-oneplus13t)、[@koaaN](https://xdaforums.com/m/koaan.3433581/)、[@docnok63](https://xdaforums.com/m/docnok63.4967345/) 和 [rapperskull](https://github.com/rapperskull) 对原模块和 NVBK 重定向的贡献。许可详见仓库 [LICENSE](LICENSE)、启动脚本头部声明和[固件声明](nvbk/README.txt)。
