/**
 * commands.sma
 */

// ========================================================================== //
// Setup
// ========================================================================== //

stock RegisterCommands()
{
  // damage.sma
  register_clcmd("say /kill", "cmd_Kill");
  register_clcmd("say /god", "cmd_God");

  // hook.sma
  register_concmd("ekz_hookcolor", "cmd_HookColor");
  register_concmd("ekz_hookspeed", "cmd_HookSpeed");
  register_clcmd("+hook", "cmd_HookPlus");
  register_clcmd("-hook", "cmd_HookMinus");

  // menus
  register_clcmd("say /ekz", "cmd_ShowRootMenu");
  register_clcmd("say /runner", "cmd_ShowRunnerMenu");
  register_clcmd("chooseteam", "cmd_ShowRootMenu");
  register_clcmd("buyammo1", "cmd_ShowRunnerMenu");
}

// ========================================================================== //
// Commands
// ========================================================================== //

/* ===== [ damage.sma ] ===== */

public cmd_Kill(id)
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  PlayerKill(id);

  return PLUGIN_HANDLED;
}

public cmd_God(id)
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  ToggleGod(id);

  return PLUGIN_HANDLED;
}

/* ===== [ hook.sma ] ===== */

public cmd_HookColor(id)
{
  if (read_argc() != 4) {
    ekz_send_console(id, "Usage: ekz_hookcolor <0-255> <0-255> <0-255>");
    return PLUGIN_HANDLED;
  }

  new arg[4];
  new r, g, b;

  read_argv(1, arg, charsmax(arg));
  r = str_to_num(arg);
  read_argv(2, arg, charsmax(arg));
  g = str_to_num(arg);
  read_argv(3, arg, charsmax(arg));
  b = str_to_num(arg);

  SetHookColor(id, r, g, b);

  return PLUGIN_HANDLED;
}

public cmd_HookSpeed(id)
{
  if (read_argc() != 2) {
    ekz_send_console(id, "Usage: ekz_hookspeed <1-%.1f>", HOOK_MAX_SPEED);
    return PLUGIN_HANDLED;
  }

  SetHookSpeed(id, read_argv_float(1));

  return PLUGIN_HANDLED;
}

public cmd_HookPlus(id)
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  StartHook(id);

  return PLUGIN_HANDLED;
}

public cmd_HookMinus(id)
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  StopHook(id);

  return PLUGIN_HANDLED;
}

/* ===== [ menus.sma ] ===== */

public cmd_ShowRootMenu(id)
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  ShowRootMenu(id);

  return PLUGIN_HANDLED;
}

public cmd_ShowRunnerMenu(id)
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  MenuStackClear(id);
  MenuOpen(id, MENU_ID_RUNNER);

  return PLUGIN_HANDLED;
}
