![EasyKreedz Logo](res/placeholder_800x200.png)
(need a logo)

---

> ### WARNING
>
> As of currently, this project is under **heavy development**. It is _not_
> suggested to use it until it has both been approved for demo recording and
> releases a **v1.0.0**.

EasyKreedz is a suite of [AMX Mod X](https://www.amxmodx.org/) plugins designed
to be modular and intuitive to all users. You can tailor your experience to
what you want by easily excluding plugins.

# Table of Contents

- [Requirements](#requirements)
- [Installation](#installation)
- [Building](#building)
- [FAQ](#faq)
- [Translation](#translation)
- [Credits](#credits)

## Requirements

To use this you need at least:

- [CS 1.6](https://store.steampowered.com/app/10/CounterStrike/) (duh)
- [AMX Mod X](https://www.amxmodx.org/downloads.php) 1.10.0+
- [MetaMod](https://www.amxmodx.org/downloads.php) 1.21.1+

## Installation

*This will be made much more thorough at some point.*

> ### READ THIS
>
> If you already have KZ-Rush lan pack installed, you should already have
> AMX Mod X and MetaMod. You can skip to **step 2**.

1. Follow this guide to install AMX Mod X and MetaMod
  [manually](https://wiki.alliedmods.net/Installing_AMX_Mod_X_Manually) or use the
  [full-installer](https://www.amxmodx.org/downloads.php) if you're on Windows
  (no idea if Wine works).
1. Download the lastest EasyKreedz release zip from
  [here](https://github.com/komidan/easykreedz/releases/latest) and extract it
  somewhere.
1. Navigate to your `cstrike` folder:
    - Windows: `C:/Program Files/Steam/steamapps/common/Half-Life/cstrike`
    - Linux: `$HOME/.local/share/Steam/steamapps/common/Half-Life/cstrike`
1. Merge the contents of the zip into the `cstrike` folder.
1. Launch the game and hope it works first try.

## Building

*This will be made much more thorough at some point.*

To begin, you can read the `build.sh` file or run `--help` on it to see
some basic usage information. The only requirement is to link it to your
`Half-Life/cstrike/addons/scripting/include` folder to use AMX Mod X's
built-ins. If you **forget**, lord knows what'll happen.

## FAQ

TO-BE-ADDED

## Translation

At the moment, this is only a planned feature. The repository does not contain
any code for translation or translation files.

## Credits

- **[CromChat](https://github.com/OciXCrom/CromChat) by OciXCrom** _Used to give users fancy messages in chat._
  - [messages.inc](addons/amxmodx/scripting/include/ekz-api/messages.inc)
