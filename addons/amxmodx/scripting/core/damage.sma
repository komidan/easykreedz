/**
 * damage.sma
 *
 * Recovering HP, Instant Respawn, and Godmode
 */

#define TASK_PLAYER_RECOVER   2000
#define TASK_PLAYER_DEATH_MSG 2100

// ========================================================================== //
// Setup
// ========================================================================== //

stock PluginInit_Damage()
{
  register_forward(FM_ClientKill, "OnClientKill");

  register_clcmd("say /kill", "cmd_Kill");
  register_clcmd("say /god", "cmd_God");

  register_event("ResetHUD", "damage_ClientSpawn", "be");

  RegisterHam(Ham_TakeDamage, "player", "ham_TakeDamage");
}

stock ClientDisconnected_Damage(id)
{
  remove_task(id + TASK_PLAYER_RECOVER);
  remove_task(id + TASK_PLAYER_DEATH_MSG);
}

// ========================================================================== //
// Commands
// ========================================================================== //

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

// ========================================================================== //
// Events
// ========================================================================== //

public damage_ClientSpawn(id)
{
  if (!ekz_player_is_indexed(id))
    return;

  if (get_cvar_num("ekz_default_godmode"))
    set_user_godmode(id, 1);
}

// Ham_TakeDamage
// https://www.amxmodx.org/api/ham_const
public ham_TakeDamage(victim, inflictor, attacker, Float:damage, damagebits)
{
  if (!is_user_alive(victim) || get_user_godmode(victim))
    return HAM_IGNORED;

  new Float:health;
  pev(victim, pev_health, health);

  // armor is ignored, only use raw damage
  if (damage >= health) {
    PlayerKill(victim);
    return HAM_SUPERCEDE;
  }

  remove_task(victim + TASK_PLAYER_RECOVER);
  set_task(2.0, "task_PlayerRecover", victim + TASK_PLAYER_RECOVER);

  return HAM_IGNORED;
}

// ========================================================================== //
// Functions
// ========================================================================== //

stock PlayerKill(id)
{
  if (!is_user_alive(id))
    return;

  remove_task(id + TASK_PLAYER_RECOVER);
  remove_task(id + TASK_PLAYER_DEATH_MSG);

  set_task(0.1, "task_PlayerDeathMessage", id + TASK_PLAYER_DEATH_MSG);

#if defined DEBUG
  new name[64];
  get_user_name(id, name, charsmax(name));
  log_message("Player (%n) '%s' died or was killed.", id, name);
#endif

  ExecuteHamB(Ham_Spawn, id);
}

stock ToggleGod(id)
{
  new bool:e = !get_user_godmode(id);
  set_user_godmode(id, e);

  if (get_cvar_float("ekz_allowed_godmode") == 0.0 && e) {
    // TODO: Change to API chat methods.
    ekz_chat_send(id, "Godmode is not allowed, times are ignored.");
  }

  ekz_chat_send(id, "Godmode %s", e ? "^4Enabled^1" : "^7Disabled^1");
}

public task_PlayerRecover(taskid)
{
  new id = taskid - TASK_PLAYER_RECOVER;

  if (!is_user_alive(id) && !is_user_connected(id))
    return;

#if defined DEBUG
  new name[64];
  get_user_name(id, name, charsmax(name));
  log_message("Player (%n) '%s' was recovered.", id, name);
#endif

  set_user_health(id, 100);
}

public task_PlayerDeathMessage(taskid)
{
  new id = taskid - TASK_PLAYER_DEATH_MSG;

  if (!is_user_alive(id) && !is_user_connected(id))
    return PLUGIN_HANDLED;

  ekz_hud_warning(id, "You died!");

  return PLUGIN_HANDLED;
}

// Disables the console `kill` command.
public OnClientKill(id)
{
  console_print(id, "Sorry, this command is disabled.");
  return FMRES_SUPERCEDE;
}

