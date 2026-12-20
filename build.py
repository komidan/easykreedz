#!/usr/bin/env python3

import argparse
import os
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

# --------------------------------------------------------------------------- #
# CONFIGURATION
# --------------------------------------------------------------------------- #

PLUGIN = "easykreedz"

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "addons/amxmodx/scripting" / f"{PLUGIN}.sma"
AMXX = ROOT / f"addons/amxmodx/plugins/{PLUGIN}.amxx"

SYSTEM = sys.platform.lower()
if SYSTEM == "windows":
  # untested Windows compatibility
  STEAM_DIR = Path("C:/Program Files (x86)/Steam")
  COMPILER = ROOT / "compiler/amxxpc.exe"
elif SYSTEM == "linux":
  STEAM_DIR = Path.home() / ".local/share/Steam"
  COMPILER = ROOT / "compiler/amxxpc"
else:
  sys.exit(f"Unsupported or unknown operating system: {SYSTEM}")

GAME_DIR = STEAM_DIR / Path("steamapps/common/Half-Life/cstrike")

FILES_TO_ZIP = [
  "addons/amxmodx/configs/plugins-easykreedz.ini",
  "addons/amxmodx/plugins/easykreedz.amxx",
  "liblist.gam"
]

# --------------------------------------------------------------------------- #
# ARGPARSE
# --------------------------------------------------------------------------- #

parser = argparse.ArgumentParser()
parser.add_argument("-i","--install",action="store_true")
parser.add_argument("-z","--zip",nargs="?",const="dev",metavar="VERSION")
parser.add_argument("-d","--define",action="append",default=[],metavar="X[=Y]")
args = parser.parse_args()

# --------------------------------------------------------------------------- #
# COMPILE
# --------------------------------------------------------------------------- #

# amxxpc (linux) wants amxxpc32.so (does not affect windows)
os.environ["LD_LIBRARY_PATH"] = str(COMPILER.parent)

defines = [d if "=" in d else f"{d}=1" for d in args.define]
flags = [
  "-;+", "-E",
  f"-i{ROOT / 'addons/amxmodx/scripting/include'}",
  f"-i{GAME_DIR / 'addons/amxmodx/scripting/include'}",
  *defines
]

# make sure the plugins folder exists
AMXX.parent.mkdir(parents=True, exist_ok=True)
AMXX.unlink(missing_ok=True)

result = subprocess.run(
  [
    COMPILER,
    ROOT / f"addons/amxmodx/scripting/{PLUGIN}.sma",
    f"-o{AMXX}",
    *flags
  ],
  cwd=ROOT / "addons/amxmodx/scripting",
  capture_output=True,
  text=True,
  check=False
)
output = result.stdout + result.stderr

issues = "\n".join(line for line in output.splitlines() if ") : " in line)

if not AMXX.exists() or ") : error" in output or ") : fatal error" in output:
  AMXX.unlink(missing_ok=True)
  sys.exit(issues or output)

print(issues or "[LOG] Compiled")

if args.zip:
  releases_dir = Path(ROOT / "releases")
  releases_dir.mkdir(exist_ok=True)
  zip_path = releases_dir / f"{PLUGIN}-{args.zip}.zip"

  with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as z:
    for entry in FILES_TO_ZIP:
      path = ROOT / entry
      for file in [path, *path.rglob("*")]:
        if file.is_file() and file.name != ".gitkeep":
          z.write(file, file.relative_to(ROOT))
  print("[LOG] Zipped")

if args.install:
  shutil.copy(AMXX, GAME_DIR / "addons/amxmodx/plugins/")
  if Path(GAME_DIR / f"addons/amxmodx/plugins/{PLUGIN}.amxx").is_file():
    print("[LOG] Installed")
