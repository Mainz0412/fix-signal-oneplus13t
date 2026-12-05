# v17.0.3

国行一加 13T 的 OxygenOS 17 信号修复模块。请下载 `Fixes_for_OnePlus_13T-v17.0.3-release.zip`，在 Magisk 中从本地安装并重启。

- 内置国行 ColorOS 17.0.1.201 的 NVBK 镜像，启动时重定向活动槽。镜像可读部分显示新增 NV Item、移除部分 CDMA 配置，载波聚合配置保持原样。
- 移除 OTA 后的 DTBO 修复及其 Action 按钮。修正 PATH 被覆盖的问题，按实际镜像大小进行检查，并加入重复执行保护。
- 已在国行一加 13T 的 OxygenOS 17.0.1.201 上验证。实测范围和防回滚熔断警告见[中文说明](https://github.com/Mainz0412/fix-signal-oneplus13t/blob/v17.0.3/README_zh-CN.md)。

Signal fix for the Chinese-market OnePlus 13T on OxygenOS 17. Download `Fixes_for_OnePlus_13T-v17.0.3-release.zip`, install it from storage in Magisk, and reboot.

- Bundles the Chinese ColorOS 17.0.1.201 NVBK image and redirects the active slot at boot. The readable parts show added NV items, removal of some CDMA configuration, and unchanged carrier aggregation configuration.
- Removes the OTA DTBO repair and its Action button. Preserves PATH, checks the actual image size, and guards against duplicate runs.
- Verified on a Chinese-market OnePlus 13T running OxygenOS 17.0.1.201. See the [English README](https://github.com/Mainz0412/fix-signal-oneplus13t/blob/v17.0.3/README.md) for verification details and the anti-rollback warning.
