/**
 * EasyKreedz
 *
 * The plugin with features to run maps, long-jump, and create maps.
 *
 * Copyright (C) 2026-2027 komidan
 */

#include <amxmisc>
#include <amxmodx>
#include <fakemeta>
#include <fun>
#include <hamsandwich>
#include <engine>
#include <xs>

#include <api/globals>
#include <api/chat>
#include <api/hud>
#include <api/player>
#include <api/datetime>
#include <api/math>

#include <core/hook>
#include <core/menus>
#include <core/teleports>

#include "core/buttons.sma"
#include "core/commands.sma"
#include "core/config.sma"
#include "core/damage.sma"
#include "core/forwards.sma"
#include "core/hook.sma"
#include "core/menus.sma"
#include "core/teleports.sma"
#include "core/timer.sma"

#pragma semicolon 1

#define PLUGIN_NAME    "EasyKreedz"
#define PLUGIN_VERSION "0.1.0-dev"
#define PLUGIN_AUTHOR  "komidan"

// ========================================================================== //
// Setup
// ========================================================================== //

public plugin_precache()
{
  PluginPrecache_Hook();
}

public plugin_init()
{
  register_plugin(PLUGIN_NAME, PLUGIN_VERSION, PLUGIN_AUTHOR);
  log_amx("Server Running %s version %s", PLUGIN_NAME, PLUGIN_VERSION);

  ekz_init_chat();

  PluginInit_Config();
  PluginInit_Damage();
  PluginInit_Hook();
  PluginInit_Buttons();

  RegisterCommands();
}

public client_putinserver(id)
{
  ClientPutInServer_Timer(id);
}

public client_disconnected(id)
{
  ClientDisconnected_Damage(id);
  ClientDisconnected_Hook(id);
  ClientDisconnected_Timer(id);
  ClientDisconnected_Menu(id);
}
