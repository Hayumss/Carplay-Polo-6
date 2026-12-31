<p align="right"><a href="README.md">Français</a> · <b>English</b></p>

<h1 align="center">CarPlay and Android Auto navigation<br>on the VW Polo Virtual Cockpit</h1>

<p align="center"><b>Waze, Google Maps and Apple Maps right on the instrument cluster</b><br>Live engine data, power, 0-100 timers, Track mode, parking sensors and a touch menu</p>

<p align="center">
  <a href="https://hayumss.github.io/VW-Polo-CarPlay-Navigation-Cluster-Virtual-Cockpit/essai/?en"><img src="images/en/try-it.gif" alt="Try RQL in your browser: tap the menu, the Virtual Cockpit changes" width="100%"></a>
</p>

<p align="center">
  <a href="https://hayumss.github.io/VW-Polo-CarPlay-Navigation-Cluster-Virtual-Cockpit/essai/?en"><img src="images/en/try.png" alt="Try the cockpit live" width="520"></a>
  <br><br>
  <a href="https://www.paypal.me/callmehayums"><img src="images/en/support.png" alt="Support the project with PayPal" width="520"></a>
  <br><br>
  <a href="https://discord.gg/gAr964KJsX"><img src="images/en/discord.png" alt="A question or a problem? Come to Discord" width="520"></a>
</p>

<p align="center">
  <a href="../../releases/latest"><img src="https://img.shields.io/badge/Download%20RQL%202.0-30363D?style=for-the-badge" alt="Download RQL 2.0"></a>
</p>

RQL shows your phone's map (**Waze, Apple Maps, Google Maps**) on the Virtual Cockpit of the **VW Polo AW**, with engine info, timers and a touch menu. It is **free**.

> [!IMPORTANT]
> **Your car must have the original Volkswagen navigation.** Without the factory sat nav on the centre screen, RQL cannot show anything on the Virtual Cockpit. CarPlay or Android Auto alone is not enough.

**[Compatibility](#compatibility)** · **[Features](#what-rql-does)** · **[Installation](docs/en/installation.md)** · **[Update](docs/en/installation.md#update)** · **[Troubleshooting](docs/en/troubleshooting.md)**

<p align="center"><sub>Pictures made on a PC with RQL's real display code. The map and the figures are made up.</sub></p>

## Support the project

There is no company behind RQL. **Just one enthusiast and a Polo.**

I test on my own car, and I am the one who got the black screens. I could sell RQL. I would rather give it to everyone: **no ads, no subscription, nothing locked.**

I ask for nothing in return. But if RQL runs in your car and makes you smile, a small donation really touches me and helps me keep going. **Every donation counts.**

<p align="center">
  <a href="https://www.paypal.me/callmehayums"><img src="images/en/support.png" alt="Support the project with PayPal" width="400"></a>
</p>

## A question, a problem?

**Come to Discord.** That's where I answer and help. Tell me your car, your radio version and what you see, with a photo if you can.

<p align="center">
  <a href="https://discord.gg/gAr964KJsX"><img src="images/en/discord.png" alt="A question or a problem? Come to Discord" width="400"></a>
</p>

## Compatibility

| | You need |
|---|---|
| **Car** | VW Polo 6 (AW) with Virtual Cockpit, roughly 2018 to 2021 |
| **Navigation** | **Original Volkswagen navigation, required** |
| **Radio** | MIB2 Standard, version `P0478T` or `P0480T` ([where to find it](docs/en/installation.md#find-your-version)) |
| **Phone** | iPhone (CarPlay) or Android (Android Auto) |
| **Connection** | USB cable, straight into the car's port |
| **SD card** | 32 GB at most, FAT32, empty |
| **First time only** | VCDS, its cable and a PC, to turn on the Green Menu |

> **No wireless dongle.** The small adapters sold on Amazon and elsewhere to get wireless CarPlay or Android Auto are not compatible. Unplug the dongle and connect your phone with a cable.

**MIB3** is not compatible. Not sure about your version? RQL checks it before installing and refuses any other without changing anything.

## What RQL does

Tap a title to open or close it.

<details open>
<summary><b>Every day: map, engine and music</b></summary>
<br>

The map in the middle, the rev counter on top, temperatures on the left, music on the right.

<img src="images/en/daily.png" alt="Map, engine info and music" width="100%">

</details>

<details open>
<summary><b>Run: power and timers</b></summary>
<br>

Power, torque, boost, G and timers. After each run, the power curve shows up. In P, you get the report.

<img src="images/en/run-animated.gif" alt="Run mode during a 0 to 100" width="100%">

<img src="images/en/curve.png" alt="Power curve" width="100%">

<img src="images/en/report.png" alt="Sport report" width="100%">

</details>

<details open>
<summary><b>Track: full screen, no map</b></summary>
<br>

Gear, speed, revs, temperatures and **0-100**, **80-120** and **100-200** timers (km/h), with your records.

<img src="images/en/track.png" alt="Track mode" width="100%">

</details>

<details>
<summary><b>Direction arrows</b></summary>
<br>

Before a turn, the arrow takes the place of the music. It works in CarPlay with Apple Maps and Google Maps. Waze does not send this information to the car.

<img src="images/en/arrows.png" alt="Arrow before a turn" width="100%">

</details>

<details>
<summary><b>Front and rear parking sensors</b></summary>
<br>

Turn them on in the menu.

<img src="images/en/sensors.png" alt="Parking sensors" width="100%">

</details>

<details>
<summary><b>Trip summary and records</b></summary>
<br>

It shows up when you shift to P.

<img src="images/en/summary.png" alt="Trip summary and records" width="100%">

</details>

<details>
<summary><b>Gearbox (DQ200) and turbo alerts</b></summary>
<br>

To spare the gearbox when stopped and the turbo before switching off.

<img src="images/en/alert-gearbox.png" alt="Gearbox hot alert" width="100%">

<img src="images/en/alert-turbo.png" alt="Turbo hot alert" width="100%">

</details>

<details>
<summary><b>The RQL touch menu</b></summary>
<br>

Everything is set on the centre screen: profiles, colour, displays, alerts, update.

<img src="images/en/menu-profiles.png" alt="Menu, Profiles page" width="100%">

<img src="images/en/menu-cockpit.png" alt="Menu, Cockpit page" width="100%">

</details>

## Installation

1. Download **`RQL-SD-card-2.0-EN.zip`** from **[Releases](../../releases/latest)**.
2. Unzip it to the root of an empty SD card.
3. Put the card in the car and follow the **[installation guide](docs/en/installation.md)**.

The first start is always a **trial**: if something is wrong, restart and the radio goes back to stock.

You already have RQL? Go straight to **[Update](docs/en/installation.md#update)**.

## New in 2.0

- The whole cockpit rewritten
- RQL touch menu, in place of the Green Menu once installed
- **English or French**, for the menu and the cockpit
- Track mode
- Parking sensors on the cockpit (turn them on in the menu)
- Better diagnostics

Fixed:

- Music and arrows no longer showing with CarPlay
- Permanent mode being lost
- Damaged picture on the centre screen during long drives (to be confirmed in a car)

> **Good to know.** These three fixes and the English version are tested on a PC, not in a car yet. Android Auto has not been tried in a car with 2.0 yet. The short animation when CarPlay starts is still in French.

## Help and support

- **A question, a problem?** Read [troubleshooting](docs/en/troubleshooting.md), then come to **[Discord](https://discord.gg/gAr964KJsX)**.
- **A custom script for your Polo?** I make those too (paid). Ask on Discord.
- **RQL runs in your car?** It costs you nothing, but it takes a lot of my time. **[Make a small donation](https://www.paypal.me/callmehayums)**: it touches me every time.

[VW-Polo-CarPlay-Navigation-Cluster-Virtual-Cockpit](https://github.com/Hayumss/VW-Polo-CarPlay-Navigation-Cluster-Virtual-Cockpit) and [VW-Polo-Android-Auto-Navigation-Cluster-Virtual-Cockpit](https://github.com/Hayumss/VW-Polo-Android-Auto-Navigation-Cluster-Virtual-Cockpit) have the same content: take either one.

<sub>Not for sale. Independent project, not affiliated with Volkswagen, Apple or Google. You install it at your own risk. MIB STD2 Toolbox licence: <a href="carte-SD/licences">carte-SD/licences</a>.</sub>
