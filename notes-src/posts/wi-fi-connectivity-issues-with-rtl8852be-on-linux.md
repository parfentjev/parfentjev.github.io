---
title: "Wi-Fi connectivity issues with RTL8852BE on Linux"
date: "2025-08-09T05:35:20.773Z"
tags: ["Hardware", "Linux", "Networking"]
---

I recently bought a laptop that came with an RTL8852BE network controller. After installing Debian, I faced an issue with the wireless connection: it wouldn't disconnect or show any errors, but traffic would stop moving. So I went online to look for a solution.

## Fix

The results were a little confusing, as people mentioned:

- A missing driver in older kernels
- Driver crashes

The kernel in Trixie is new enough, and `dmesg` didn't reveal any crashes. Nevertheless, the driver's page [mentions](https://github.com/lwfinger/rtw89?tab=readme-ov-file#option-configuration) some issues with HP and Lenovo laptops, so I followed [this](https://github.com/lwfinger/rtw89/issues/275#issuecomment-1784155449) suggestion and added these options for the driver:

```text
options rtw89_pci disable_aspm_l1=y disable_aspm_l1ss=y
options rtw89pci disable_aspm_l1=y disable_aspm_l1ss=y
options rtw89_core disable_ps_mode=y
options rtw89core disable_ps_mode=y
```

Now the connection is stable.

## Lenovo support

The driver documentation attributes the problem to "their BIOS that does not handle the PCIe interface correctly", so perhaps a BIOS update now or in the future might fix the issue. Sadly, Lenovo only offers a Windows executable file for BIOS updates 😭
