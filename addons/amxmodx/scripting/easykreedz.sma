/**
 * EasyKreedz
 *
 * Copyright (C) 2026-2027 komidan
 */

#include <amxmisc>
#include <amxmodx>
#include <fakemeta>
#include <fun>
#include <hamsandwich>

#include <api/globals>
#include <api/chat>
#include <api/hud>

#include "core/config.sma"
#include "core/damage.sma"

#pragma semicolon 1

#define PLUGIN_NAME    "EasyKreedz"
#define PLUGIN_VERSION "0.1.0-alpha"
#define PLUGIN_AUTHOR  "komidan"

/**
 * Plugin Initialization
 */
public plugin_init()
{
  register_plugin(PLUGIN_NAME, PLUGIN_VERSION, PLUGIN_AUTHOR);
  log_amx("Server Running %s version %s", PLUGIN_NAME, PLUGIN_VERSION);

  ekz_init_chat();

  PluginInit_Config();
  PluginInit_Damage();
}

public client_disconnected(id)
{
  ClientDisconnected_Damage(id);
}
