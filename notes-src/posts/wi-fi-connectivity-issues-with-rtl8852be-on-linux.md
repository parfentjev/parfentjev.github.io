---
title: "Wi-Fi connectivity issues with RTL8852BE on Linux"
date: "2025-08-09T05:35:20.773Z"
description: "I recently bought a laptop that came with an RTL8852BE network controller. After installing Debian, I faced an issue with the wireless connection: it wouldn't disconnect or show any errors, but traffic would stop moving. So I went online to look for a solution.\n\n![Smart home wireless network router device](https://fakeplastictrees.ee/media/ed5a3410-2478-4581-af56-842134b6cbc7)\n\n_[Photo by Jakub Zerdzicki](https://www.pexels.com/photo/smart-home-wireless-network-router-device-28348054/)_"
tags: ["Hardware", "Linux", "Networking"]
---

I recently bought a laptop that came with an RTL8852BE network controller. After installing Debian, I faced an issue with the wireless connection: it wouldn't disconnect or show any errors, but traffic would stop moving. So I went online to look for a solution.

![Smart home wireless network router device](https://fakeplastictrees.ee/media/ed5a3410-2478-4581-af56-842134b6cbc7)

_[Photo by Jakub Zerdzicki](https://www.pexels.com/photo/smart-home-wireless-network-router-device-28348054/)_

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

The driver documentation attributes the problem to "their BIOS that does not handle the PCIe interface correctly", so perhaps a BIOS update now or in the future might fix the issue. But I've yet to test that because Lenovo only offers a Windows executable file for BIOS updates, and their chatbot has the working memory of a cadaver.

![Screenshot of Lenovo's "Lena" virtual assistant chat showing a conversation about updating the BIOS on a Linux system. The assistant gives detailed steps involving downloading an ISO image, but the user replies that there is no ISO file for the product. The assistant then asks the user to rephrase their question, seemingly forgetting its own earlier instructions relied on an ISO file.](https://fakeplastictrees.ee/media/d0a473cb-46dd-41d1-b8b0-c6174346854d)

And here's more!


> **Me:** Can I talk to a human via email?

> **Lena:** It seems you would like to speak with an agent. To assist you more effectively, could you please provide additional details about your issue?

> **Me:** I cannot update the BIOS on an IdeaPad Slim 5 15ARP10. The update file is only for Windows, there is no iso file to flash a USB drive and install it manually via the BIOS itself.

> **Lena:** To update the BIOS on your IdeaPad Slim 5 15ARP10, follow these steps:

> Deactivate Antivirus Software: Ensure any running antivirus or security software is disabled to prevent interference during the update process.

> Download the BIOS Update: Download the BIOS update file from the Lenovo support website.

> Extract and Run the Update: Extract the downloaded file and run the executable file. Detailed instructions should be available in the read-me file included with the update.

> Restart Your Computer: After running the update, restart your computer to complete the BIOS update process.

> Unfortunately, there isn't an ISO file available for manual flashing via USB for this model. The recommended method is to update the BIOS from within Windows.

> For further assistance, you can visit the Lenovo support page here.

> **Me:** Give me an email to contact a real human.

> **Lena:** It looks like you want to speak with an agent. To help you more effectively, could you please provide more details about your issue?

![Freaked out cat meme](https://fakeplastictrees.ee/media/545cd405-f5ab-404e-9424-4d73c4dec898)

Oh well. At least I don't have to manually reconnect every 15 minutes anymore.
