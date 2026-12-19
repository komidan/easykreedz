<div align="center">

![logo](res/placeholder_800x200.png)

[![AI-Read](https://img.shields.io/badge/AI-READ-grey?style=for-the-badge&logoSize=auto&color=fff)](https://0rwx.com/)
![Last Commit](https://img.shields.io/github/last-commit/komidan/easykreedz?style=for-the-badge)
[![Discord](https://img.shields.io/badge/Discord-5864F2?logo=discord&logoColor=white&style=for-the-badge)](https://discord.gg/invite/aGmFB2HRPC)

</div>

---

> ### WARNING
>
> This is under **heavy development**, do not use it to record/submit demos
> until it has been given the green-light from admins and has a stable release.

> ### IMPORTANT
>
> Currently, LAN application is the main focus, however code is already being
> written to be used in a server environment, feel free to test it and report
> issues.

EasyKreedz is a free and open-source plugin utilizing [AMX Mod
X](https://www.amxmodx.org "AMX Mod X") that works in both the LAN and server
environment. It features a large list of tools that runners, map makers, and
jumpstatters can enjoy including:

- Coming Soon™

# Table of Contents

- [Installation](#installation)
  - [Requirements](#requirements)
  - [Building](#building)
- [Configuration](#configuration)
- [Credits](#credits)

# Installation

## Requirements

The downloads listed below are all found on
https://www.amxmodx.org/downloads.php

- AMD Mod X v1.10+
  - [Direct Download
    (Linux)](https://github.com/alliedmodders/amxmodx/releases/download/1.10.0.5491/amxmodx-1.10.0-git5491-base-linux.tar.gz)
  - [Direct Download
    (Windows)](https://github.com/alliedmodders/amxmodx/releases/download/1.10.0.5491/amxmodx-1.10.0-git5491-base-windows.zip)
- MetaMod v1.21+
  - [Direct Download](https://www.amxmodx.org/release/metamod-1.21.1-am.zip)

## Building

> ### IMPORTANT
>
> The build script is untested on Windows!

The [build.py](./build.py) script has three arguments:

| Argument | Description                                                                    |
| :------: | ------------------------------------------------------------------------------ |
|    -i    | Compile and move the compiled `.amxx` file to `addons/amxmodx/plugins` folder. |
|    -d    | Used to provide preprocessor directives. For example: `-d DEBUG`, `-d SERVER`. |
|    -z    | Compresses all the necessary files into a zip folder for release.              |

# Configuration

The plugin creates a configuration file `easykreedz.cfg` under `configs/plugins`
that contains all options. The plugin provides two commands:
`ekz_config_generate` and `ekz_config_reload`. Some options require restarting
the server completely and others can be applied just by using the reload
command; refer to the options' description.

You can regenerate the config using `ekz_config_generate force` in console. This
will regenerate the file with new options keeping your configured (changed)
values the same.

# Credits

- **[CromChat](https://github.com/OciXCrom/CromChat)** _Used to give users fancy messages in chat._
