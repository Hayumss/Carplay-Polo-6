<p align="right"><a href="../installation.md"><img src="https://img.shields.io/badge/Lire%20en%20fran%C3%A7ais-1F6FEB?style=for-the-badge" alt="Lire en français"></a></p>

# Installing RQL

[Back to the home page](../../README.en.md)

> [!IMPORTANT]
> **Your car must have the original Volkswagen navigation.** Without the factory sat nav on the centre screen, RQL cannot show anything on the Virtual Cockpit. CarPlay or Android Auto alone is not enough.

- [Find your version](#find-your-version)
- [Prepare the SD card](#prepare-the-sd-card)
- [First installation](#first-installation)
- [Update](#update)
- [Change the language](#change-the-language)
- [Change the phone](#change-the-phone)
- [Uninstall](#uninstall)

## Find your version

1. Turn the ignition and the radio on.
2. Hold **MENU** for 10 to 20 seconds, until a new menu opens.
3. Open **Software versions** (the name can change a little with the car's language).
4. Look at the end of the line starting with `MST2_`, for example `MST2_EU_VW_ZR_P0478T`.

RQL works with **`P0478T`** and **`P0480T`**. You have another version? Do not install, and send it on **[Discord](https://discord.gg/gAr964KJsX)**.

## Prepare the SD card

1. Use a card of **32 GB or less**. Above that, Windows does not offer FAT32.
2. Format it as **FAT32**: right-click the card, **Format**, **FAT32**, **Start**.
   This erases everything on it.
3. Download **`RQL-SD-card-2.0-EN.zip`** from **[Releases](../../../../releases/latest)**.
4. Unzip it **to the root** of the card. You must see the `metainfo2.txt` file as soon as you open the card, without entering a folder.

## First installation

The Green Menu must already be turned on with VCDS.

1. Turn the ignition on and put the card in the **SD1** slot.
2. Hold **MENU** for 10 seconds, then **Testmode** → **Software update** → SD card → **MIBStd2_Online_Approval**.
   The radio restarts by itself.
3. Open the **Green Menu** → **MIB STD2 Toolbox** → **Customization** → **GreenMenu** → **Copy custom Green Engineering Menu screens and scripts to unit**.
4. Close and reopen the Green Menu.
5. Carry on with **[Update](#update)**, from step 2.

### On video

The videos are in French. The menu has changed since, but the beginning is the same.

[Step 1](https://youtube.com/shorts/q8aKespAlyg) · [Step 2](https://youtu.be/oHZrEU40D3k) · [Step 3](https://youtu.be/bUIkfIEyZKI) · [Step 4](https://youtube.com/shorts/qKgQxyIqov4)

## Update

Nothing to uninstall first. Your settings and records are kept.

1. [Prepare the SD card](#prepare-the-sd-card) with the new version, then put it in **SD1**, ignition on.
2. Start the update:
   - **first time**: Green Menu → MIB STD2 Toolbox → Customization → **RQL_menu** → **UPDATE from the SD card**;
   - **RQL already installed, but no RQL menu on the screen yet**: same place, the button may be in French: **MISE A JOUR depuis la carte SD**;
   - **you already have the RQL menu on the screen**: RQL menu → **System** → **Update** (**Système** → **Mise à jour** in French).
3. Press **Restart the radio** (**Redemarrer l'autoradio**). This start is a **trial**.
4. Plug in the phone and check that everything works.
5. Wait **1 minute**, then press **Make permanent**.

Something wrong at step 4? Restart without making it permanent: the radio goes back to stock.

> Once RQL is installed, the RQL menu opens in place of the Green Menu.
> To get the old one back: **System** → down arrow → **Green menu**.

> **It works? Congratulations!** RQL is free and made by one person. If you like it, **[a small donation](https://www.paypal.me/callmehayums)** really helps me keep going.

## Change the language

RQL menu → **Cockpit** → down arrow → **Langue / Language**. The menu and the cockpit change right away.

## Change the phone

RQL menu → **Phone** → first line, to choose CarPlay or Android Auto. Then restart the radio.

The phone you did not choose works as before, with the original cockpit.

## Uninstall

Run **Uninstall everything**, at the end of the System page of the RQL menu (or in RQL_avance), then restart the radio.
