<p align="right"><a href="../depannage.md"><img src="https://img.shields.io/badge/Lire%20en%20fran%C3%A7ais-1F6FEB?style=for-the-badge" alt="Lire en français"></a></p>

# Troubleshooting

[Back to the home page](../../README.en.md)

<p align="center">
  <a href="https://discord.gg/gAr964KJsX"><img src="../../images/en/discord.png" alt="A question or a problem? Come to Discord" width="400"></a>
</p>

Can't find your answer here? **Come to Discord**, I help there.

| Problem | What to do |
|---|---|
| **Installation refused: version not compatible** | RQL only accepts `P0478T` and `P0480T` ([find your version](installation.md#find-your-version)). Nothing was changed. |
| **Installation refused: "dual navigation"** | Green Menu → MIB STD2 Toolbox → Customization → Navigation → **Disable dual navigation**. Restart, then try again. |
| **Installation refused: damaged file** | Format the SD card, unzip the package again, then try again. |
| **No UPDATE button** | The card menu is not copied yet. Do steps 3 and 4 of the [first installation](installation.md#first-installation) again. |
| **RQL is gone after a restart** | The trial was not made permanent. Do the [update](installation.md#update) again. |
| **No map on the cockpit** | Check the phone chosen in the RQL menu → **Phone**, and that **Map in the cockpit** is on. |
| **No arrows with Waze** | This is normal: Waze does not send this information to the car. |
| **The bottom of the map is cut** | RQL menu → Phone → turn off **Sharp picture**. |

## Stop RQL without the menu

1. On an SD card, create an empty file named `rql-arret`, with no `.txt` at the end.
2. Put the card in the car: RQL stops.

If the card is there during a start, you need to do the update again to bring RQL back.

## Send diagnostics

1. Plug in the phone and wait for the problem to happen.
2. Insert an SD card, then RQL menu → **System** → **Diagnostics**.
3. Come to **[Discord](https://discord.gg/gAr964KJsX)** and describe what you see.

> **Do not post the diagnostics folder in public.** It may contain information about your car.
