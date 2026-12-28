# Marktplaats and Pepper patches

Patches for personal use, in one bundle for [Universal Patch Manager](https://github.com/Jman-Github/universal-patch-manager) (UPM) with its Morphe plugin, or [Morphe](https://morphe.software).

## Patches

**Marktplaats 16.23.0** (`nl.marktplaats.android`)

| Patch | On by default | What it does |
| --- | --- | --- |
| Hide Topadvertenties | yes | Hides top ads and their unlabelled copies |
| Hide Dagtoppers | yes | Hides listings paid to the top for a day |
| Hide business ads | yes | Hides Admarkt listings, except on the business's own page |
| Hide listings with opvalstickers | yes | Hides listings with a paid sticker or "Moet nu weg" |
| Hide banners | yes | Removes banners and sponsored blocks |
| Sort newest first | yes | Newest first, unless you pick another order |
| Fix notifications | yes | Push notifications in the patched app |
| Show maps with MicroG-RE | yes | Maps through [Morphe's MicroG](https://github.com/MorpheApp/morphe-microg/releases) 7 or newer. Does nothing without it |
| Use your own Google Maps key | no | The alternative for maps. Turn off the MicroG-RE patch for this |
| Hide reserved listings | no | Hides "Gereserveerd" |
| Block words and sellers | no | Hides listings by word or seller name |

**Pepper.com 7.09.02** (`com.tippingcanoe.peppernl`)

| Patch | On by default | What it does |
| --- | --- | --- |
| Disable update prompt | yes | No update prompt at startup |

## Install

1. Add the address of this repository as a patch source in UPM, or import the `.mpp` file of a release.
2. Patch the original app, never one that is already patched.

UPM opens the repository without logging in, so as a source it only works if the repository is public. It uses the first `.mpp` file of the newest release.

Changing the code: see [AGENT.md](AGENT.md).

## Credits

- The hiding rules follow [Cleanplaats](https://github.com/Aron220/Cleanplaats).
- The MicroG-RE maps patch follows [andrewliang25/morphe-patches](https://github.com/andrewliang25/morphe-patches).
- Built with the [Morphe patcher](https://github.com/MorpheApp/morphe-patcher).

License: GPL-3.0. Not affiliated with Marktplaats or Pepper.
