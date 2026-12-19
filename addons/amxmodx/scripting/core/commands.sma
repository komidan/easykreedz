/**
 * commands.sma
 */

#define EKZ_CMD_NAME_LEN     32
#define EKZ_CMD_DESC_LEN     128
#define EKZ_CMD_ARGS_LEN     192

#define CMD_CONSOLE (1 << 0)
#define CMD_CHAT    (1 << 1)
#define CMD_BOTH    CMD_CONSOLE | CMD_CHAT

enum _:CmdData
{
  CMD_NAME[EKZ_CMD_NAME_LEN],
  CMD_CALLBACK[EKZ_CMD_NAME_LEN],
  CMD_TYPE,
  CMD_FLAGS,
  CMD_DESC[EKZ_CMD_DESC_LEN]
};

new const g_Commands[][CmdData] =
{
  // Config
  {
    "ekz_config_reload", "cmd_ConfigReload", CMD_CONSOLE, ADMIN_CFG,
    "Reloads the configuration stored on disk."
  },
  {
    "ekz_config_generate", "cmd_ConfigGenerate", CMD_CONSOLE, ADMIN_CFG,
    "Generates the configuration. Pass `force` to regenerate."
  },

  // Damage
  {
    "kill", "cmd_Kill", CMD_CHAT, 0,
    "Respawns the player."
  },
  {
    "god", "cmd_God", CMD_CHAT, 0,
    "Toggles godmode."
  },

  // Hook
  {
    "hookcolor", "cmd_HookColor", CMD_CHAT, 0,
    "Sets the color of the hook using RGB format."
  },
  {
    "hookspeed", "cmd_HookSpeed", CMD_CHAT, 0,
    "Sets the speed of the hook."
  },
  { "+hook", "cmd_HookPlus", CMD_CONSOLE, 0, "" },
  { "-hook", "cmd_HookMinus", CMD_CONSOLE, 0, "" },

  // Timer
  {
    "stop", "cmd_StopTimer", CMD_CHAT, 0,
    "Stops the timer."
  },

  // Menus
  {
    "ekz", "cmd_ShowRootMenu", CMD_CHAT, 0,
    "Shows the main menu."
  },
  {
    "runner", "cmd_ShowRunnerMenu", CMD_CHAT, 0,
    "Shows the runner menu."
  },
  {
    "weapons", "cmd_ShowWeaponMenu", CMD_CHAT, 0,
    "Shows the weapons menu."
  },
  {
    "chooseteam", "cmd_ShowRootMenu", CMD_CONSOLE, 0,
    "Shows the main menu."
  }
};

// ========================================================================== //
// Setup
// ========================================================================== //

stock RegisterCommands()
{
  for (new i = 0; i < sizeof(g_Commands); i++) {
    if (g_Commands[i][CMD_TYPE] & CMD_CONSOLE) {
      register_concmd(
        g_Commands[i][CMD_NAME],
        "OnCommandConsole",
        0,
        g_Commands[i][CMD_DESC]
      );
    }
  }

  register_clcmd("say", "OnCommandSay");
  register_clcmd("say_team", "OnCommandSay");
}

// ========================================================================== //
// Commands
// ========================================================================== //

/* ===== [ config.sma ] ===== */

public cmd_ConfigReload(id, const args[])
{
  ConfigReload();

  return PLUGIN_HANDLED;
}

public cmd_ConfigGenerate(id, const args[])
{
  new arg[16];
  GetCommandArg(args, 0, arg, charsmax(arg));

  new bool:force = bool:equali(arg, "force");

  ConfigGenerate(force);

  return PLUGIN_HANDLED;
}

/* ===== [ damage.sma ] ===== */

public cmd_Kill(id, const args[])
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  PlayerKill(id);

  return PLUGIN_HANDLED;
}

public cmd_God(id, const args[])
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  ToggleGod(id);

  return PLUGIN_HANDLED;
}

/* ===== [ hook.sma ] ===== */


public cmd_HookColor(id, const args[])
{
  if (GetCommandArgc(args) != 3) {
    ekz_send_chat(id, "Usage: ^4hookcolor ^5<0-255> <0-255> <0-255>^1");
    return PLUGIN_HANDLED;
  }

  new arg[16];
  new color[3];

  for (new i = 0; i < 3; i++) {
    if (!GetCommandArg(args, i, arg, charsmax(arg)) || !is_str_num(arg)) {
      ekz_send_chat(id, "Invalid color value. Expected integers between 0 and 255.");
      return PLUGIN_HANDLED;
    }

    color[i] = str_to_num(arg);

    if (color[i] < 0 || color[i] > 255) {
      ekz_send_chat(id, "Color values must be between 0 and 255.");
      return PLUGIN_HANDLED;
    }
  }

  SetHookColor(id, color[0], color[1], color[2]);

  return PLUGIN_HANDLED;
}

public cmd_HookSpeed(id, const args[])
{
  if (GetCommandArgc(args) != 1) {
    ekz_send_chat(id, "Usage: ^4hookspeed ^5<64.0-%.1f>", HOOK_MAX_SPEED);
    return PLUGIN_HANDLED;
  }

  new arg[16];
  new end_pos;

  GetCommandArg(args, 0, arg, charsmax(arg));

  new Float:speed = strtof(arg, end_pos);

  if (!end_pos || end_pos != strlen(arg)) {
    ekz_send_chat(id, "Invalid speed. Expected a numeric value.");
    return PLUGIN_HANDLED;
  }

  if (!(speed >= 64.0 && speed <= HOOK_MAX_SPEED)) {
    ekz_send_chat(id, "Speed must be between 64.0 and %.1f.", HOOK_MAX_SPEED);
    return PLUGIN_HANDLED;
  }

  SetHookSpeed(id, speed);

  return PLUGIN_HANDLED;
}

public cmd_HookPlus(id, const args[])
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  StartHook(id);

  return PLUGIN_HANDLED;
}

public cmd_HookMinus(id, const args[])
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  StopHook(id);

  return PLUGIN_HANDLED;
}

/* ===== [ menus.sma ] ===== */

public cmd_ShowRootMenu(id, const args[])
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  ShowRootMenu(id);

  return PLUGIN_HANDLED;
}

public cmd_ShowRunnerMenu(id, const args[])
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  MenuStackClear(id);
  MenuOpen(id, MENU_ID_RUNNER);

  return PLUGIN_HANDLED;
}

/* ===== [ timer.sma ] ===== */

public cmd_StopTimer(id, const args[])
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  StopTimer(id);

  return PLUGIN_HANDLED;
}

/* ===== [ weapons.sma ] ===== */

public cmd_ShowWeaponMenu(id, const args[])
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  MenuStackClear(id);
  MenuOpen(id, MENU_ID_WEAPONS);

  return PLUGIN_HANDLED;
}

// ========================================================================== //
// Functions
// ========================================================================== //

stock FindCommand(const name[], type)
{
  for (new i = 0; i < sizeof(g_Commands); i++) {
    if (equali(g_Commands[i][CMD_NAME], name) &&
      (g_Commands[i][CMD_TYPE] & type))
      return i;
  }

  return -1;
}

stock ExecuteCommand(id, index, const args[])
{
  if (id && g_Commands[index][CMD_FLAGS] &&
    !access(id, g_Commands[index][CMD_FLAGS])) {
    ekz_send_chat(id, "You don't have access to this command.");
    return PLUGIN_HANDLED;
  }

  new func_id = get_func_id(g_Commands[index][CMD_CALLBACK]);

  if (func_id == -1) {
    log_amx("Command callback not found: %s", g_Commands[index][CMD_CALLBACK]);
    return PLUGIN_HANDLED;
  }

  if (callfunc_begin_i(func_id) != 1) {
    log_amx("Failed to execute command callback: %s", g_Commands[index][CMD_CALLBACK]);
    return PLUGIN_HANDLED;
  }

  callfunc_push_int(id);
  callfunc_push_str(args);

  return callfunc_end();
}

stock GetCommandArgc(const args[])
{
  new count;
  new pos;
  new arg[EKZ_CMD_ARGS_LEN];

  while ((pos = argparse(args, pos, arg, charsmax(arg))) != -1)
    count++;

  return count;
}

stock GetCommandArg(const args[], index, output[], length)
{
  new pos;
  new arg[EKZ_CMD_ARGS_LEN];

  for (new i = 0; i <= index; i++) {
    pos = argparse(args, pos, arg, charsmax(arg));

    if (pos == -1)
      return 0;
  }

  copy(output, length, arg);

  return 1;
}

// ========================================================================== //
// Handlers
// ========================================================================== //

public OnCommandConsole(id)
{
  new command[EKZ_CMD_NAME_LEN];
  new args[EKZ_CMD_ARGS_LEN];

  read_argv(0, command, charsmax(command));
  read_args(args, charsmax(args));

  new index = FindCommand(command, CMD_CONSOLE);

  if (index == -1)
    return PLUGIN_CONTINUE;

  return ExecuteCommand(id, index, args);
}

public OnCommandSay(id)
{
  new message[EKZ_CMD_ARGS_LEN];
  new command[EKZ_CMD_NAME_LEN];
  new args[EKZ_CMD_ARGS_LEN];

  read_args(message, charsmax(message));
  remove_quotes(message);

  // This language doesn't have a char type! This is stupid.
  new prefix[2];
  get_cvar_string("ekz_command_prefix", prefix, charsmax(prefix));

  if (message[0] != prefix[0])
    return PLUGIN_CONTINUE;

  new pos = argparse(message, 1, command, charsmax(command));

  if (pos == -1)
    return PLUGIN_HANDLED;

  new index = FindCommand(command, CMD_CHAT);

  if (index == -1) {
    ekz_send_chat(id, "Unknown Command: ^5%s^1", command);
    return PLUGIN_HANDLED;
  }

  copy(args, charsmax(args), message[pos]);

  return ExecuteCommand(id, index, args);
}
