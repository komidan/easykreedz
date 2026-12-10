/**
 * damage.sma
 *
 * Recovering HP, Instant Respawn, and Godmode
 */

#define TASK_DAMAGE_RECOVER 1000
#define TASK_DAMAGE_MESSAGE 1100
#define TASK_DAMAGE_GODMODE 1200

new bool:g_bDefaultGodModeApplied[MAXPLAYERS];

// ========================================================================== //
// Setup
// ========================================================================== //

stock ClientPutInServer_Damage()
{
  g_bDefaultGodModeApplied[id] = false;
}

stock PluginInit_Damage()
{
  register_forward(FM_ClientKill, "OnClientKill");

  register_clcmd("say /kill", "cmd_Kill");
  register_clcmd("say /god", "cmd_God");

  RegisterHam(Ham_Spawn, "player", "ham_Spawn", 1);
  RegisterHam(Ham_TakeDamage, "player", "ham_TakeDamage", 0);
}

stock ClientDisconnected_Damage(id)
{
  g_bDefaultGodModeApplied[id] = false;

  remove_task(id + TASK_DAMAGE_RECOVER);
  remove_task(id + TASK_DAMAGE_MESSAGE);
  remove_task(id + TASK_DAMAGE_GODMODE);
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

public ham_Spawn(id)
{
  if (!is_user_alive(id) || !ekz_player_is_indexed(id))
    return HAM_IGNORED;

  if (g_bDefaultGodModeApplied[id])
    return HAM_IGNORED;

  g_bDefaultGodModeApplied[id] = true;

  if (get_cvar_num("ekz_default_godmode"))
    set_task(0.5, "task_GodMode", id + TASK_DAMAGE_GODMODE);

  return HAM_HANDLED;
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

  remove_task(victim + TASK_DAMAGE_RECOVER);
  set_task(2.0, "task_DamageRecover", victim + TASK_DAMAGE_RECOVER);

  return HAM_HANDLED;
}

// ========================================================================== //
// Functions
// ========================================================================== //

stock PlayerKill(id)
{
  if (!is_user_alive(id))
    return;

  remove_task(id + TASK_DAMAGE_RECOVER);
  remove_task(id + TASK_DAMAGE_MESSAGE);

  set_task(0.1, "task_DeathMessage", id + TASK_DAMAGE_MESSAGE);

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

  if (get_cvar_float("ekz_allowed_godmode") == 0.0 && e)
    ekz_send_chat(id, "Godmode is not allowed, times are ignored.");

  ekz_send_chat(id, "Godmode %s", e ? "^4Enabled^1" : "^7Disabled^1");
}

// Disables the console `kill` command.
public OnClientKill(id)
{
  console_print(id, "Sorry, this command is disabled.");
  return FMRES_SUPERCEDE;
}

// ========================================================================== //
// Tasks
// ========================================================================== //

public task_DamageRecover(taskid)
{
  new id = taskid - TASK_DAMAGE_RECOVER;

  if (!is_user_alive(id) && !is_user_connected(id))
    return;

#if defined DEBUG
  new name[64];
  get_user_name(id, name, charsmax(name));
  log_message("Player (%n) '%s' was recovered.", id, name);
#endif

  set_user_health(id, 100);
}

public task_DeathMessage(taskid)
{
  new id = taskid - TASK_DAMAGE_MESSAGE;

  if (!is_user_alive(id) && !is_user_connected(id))
    return PLUGIN_HANDLED;

  ekz_hud_warning(id, "You died!");

  return PLUGIN_HANDLED;
}

public task_GodMode(taskid)
{
  new id = taskid - TASK_DAMAGE_GODMODE;

  if (!is_user_alive(id) && !is_user_connected(id))
    return PLUGIN_HANDLED;

  if (get_cvar_num("ekz_default_godmode"))
    set_user_godmode(id, 1);

  return PLUGIN_HANDLED;
}
