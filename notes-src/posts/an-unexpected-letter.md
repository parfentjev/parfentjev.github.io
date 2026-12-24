---
title: "An unexpected letter"
date: "2025-05-07T11:12:36.41Z"
tags: ["Hosting", "Personal", "Security"]
---

Today I received a scary-looking letter from _abuse_@hetzner.de, the abuse address for my German hosting provider. The text started as follows:

> We have received a notification from the German Federal Office for Information Security...

Knowing how notorious German laws are when it comes to intellectual property, I immediately thought, "What did I do?" and "How big is the fine?" To the best of my knowledge, my blog doesn't violate any rules, yet I would only expect a message from a [federal office](https://en.wikipedia.org/wiki/Federal_Office_for_Information_Security) if I had done something wrong.

It turned out they had scanned my server and found that my database was exposed to the outside world. When I migrated from one VPS instance to another, I forgot to reapply the firewall rules, so anyone could access the database and some other internal services. That's what they wanted me to know. "Hey, mister, you forgot to set up a firewall." Can you imagine that there's a federal agency in Germany that scans German servers for such things!? That's surprising! I don't know the scope of their work. Maybe this is part of Hetzner's certification process or a partnership. Either way, I'm glad they do it.

In the media, we hear politicians talking about the importance of cybersecurity. While government infrastructure is an obvious target, regular services and businesses can also be used to gather information and facilitate attacks. Do other countries do something similar?
