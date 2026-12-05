# Fixes for OnePlus 13T

[简体中文](README_zh-CN.md)

A Magisk module for the Chinese-market OnePlus 13T (PKX110, project ID `24821`) running OxygenOS 17. At boot, it uses a loop device to redirect the active slot's NVBK link to a working copy of the bundled image. It leaves the inactive slot and physical partitions untouched.

> [!WARNING]
> **Anti-rollback protection.** OnePlus introduced anti-rollback protection starting with firmware **16.0.3.50x**. If your phone is on **16.0.3.50x or later**, keep it on that firmware or newer. Downgrading below the threshold hard-bricks the device. Recovery requires official or authorized EDL access. Keep the bootloader unlocked while the device is rooted or modified.

## Changes in v17.0.3

- The bundled `oplusstanvbk.img` comes from Chinese ColorOS **17.0.1.201**. The readable parts of the image show added NV items, removal of some CDMA configuration, and unchanged carrier aggregation configuration. The impact on radio performance is unknown.
- Updating NVBK alone does not enable the 5GA indicator for Chinese carriers. Use the companion module if you need the indicator. [OnePlus 13T 5GA Fix](https://github.com/Mainz0412/oneplus13t-5ga-fix)
- This version removes the OTA DTBO repair and its Action button. That repair targeted OxygenOS 15, was unnecessary on the 13T, and is no longer required as of OxygenOS 16.
- The boot script preserves the command search path, checks the image's sector alignment and copy length, and verifies the loop device's backing file and capacity against the actual image size. It guards against concurrent runs and preserves an already verified redirect.

## Device verification

The maintainer tested v17.0.3 on a Chinese-market OnePlus 13T running **OxygenOS 17.0.1.201**.

| Check | Observed result |
| --- | --- |
| Module and boot log | Version `v17.0.3` displayed, Action button absent, and `SUCCESS` recorded |
| NVBK slots | Active slot redirected correctly and inactive slot unchanged |
| Network and calls | 5G SA registration and VoLTE/VoNR calls worked |
| 5GA and carrier aggregation | 5GA indicator appeared with the companion module. China Telecom dual 100 MHz carrier aggregation worked. |
| Boot and reconnection | Service worked after reboot and after toggling airplane mode. No unexpected baseband or network loss was observed during boot. |

## Install or remove

1. Download `Fixes_for_OnePlus_13T-v17.0.3-release.zip` from the [v17.0.3 release](https://github.com/Mainz0412/fix-signal-oneplus13t/releases/tag/v17.0.3).
2. In Magisk, open **Modules → Install from storage**, select the ZIP, and reboot.
3. To undo the change, disable or remove the module in Magisk and reboot. The module directory contains the current boot log, `post-fs-data.log`, and the previous boot log, `post-fs-data.log.prev`, when available.

## Credits and licensing

Thanks to [muink and the original project](https://github.com/muink/fix-signal-oneplus13t), [@koaaN](https://xdaforums.com/m/koaan.3433581/), [@docnok63](https://xdaforums.com/m/docnok63.4967345/), and [rapperskull](https://github.com/rapperskull) for the original module and NVBK redirect. See the repository [license](LICENSE), the boot script's license header, and the [firmware notice](nvbk/README.txt).
