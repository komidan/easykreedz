/**
 * timer.sma
 *
 * Timing Functionality
 */

enum TimerState
{
  TIMER_STATE_INACTIVE,
  TIMER_STATE_ACTIVE,
  TIMER_STATE_PAUSED
};

enum TimerType
{
  TIMER_TYPE_NONE,
  TIMER_TYPE_START,
  TIMER_TYPE_END
};

// Meta-Flags, data about a run. Can invalidate a run to some.
#define TIMER_FLAG_DIED    (1 << 0) // Player died during run.
#define TIMER_FLAG_PAUSED  (1 << 1) // Run used pause.
#define TIMER_FLAG_100AA   (1 << 2) // Run used 100aa.
#define TIMER_FLAG_GODMODE (1 << 3) // Run used godmode.
#define TIMER_FLAG_NONPRO  (1 << 4) // Run used checkpoints.
#define TIMER_FLAG_WEAPON  (1 << 5) // Run used something other than 250u/s.

// Illegal Flags, these flags prevent local times from counting.
#define TIMER_FLAG_NOCLIP  (1 << 6)
#define TIMER_FLAG_HOOK    (1 << 7)

#define TIMER_FLAGS_INVALID \
  (TIMER_FLAG_NOCLIP | TIMER_FLAG_HOOK)

new const g_szTimerTargetsStart[][] = {
  "counter_start_button",
  "counter_start"
};

new const g_szTimerTargetsEnd[][] = {
  "counter_",
  "counter_off"
};

new Float:g_fStartTime[MAXPLAYERS];
new TimerState:g_eTimerState[MAXPLAYERS];

// Entity IDs of the start/end timer.
new g_iEntityStartTimerId;
new g_iEntityEndTimerId;

// Contains run flags.
new g_iTimerFlags[MAXPLAYERS];

// ========================================================================== //
// Setup
// ========================================================================== //

stock PluginInit_Timer()
{
  register_clcmd("say /stop", "cmd_TimerStop");
  // TODO: Add /pause

  RegisterHam(Ham_Use, "func_button", "ham_OnButtonUse", 0);

  TimerInitEntities();
}

stock ClientPutInServer_Timer(id)
{
  g_eTimerState[id] = TIMER_STATE_INACTIVE;
}

public ClientDisconnected_Timer(id)
{
  g_eTimerState[id] = TIMER_STATE_INACTIVE;
}

// ========================================================================== //
// Commands
// ========================================================================== //

public cmd_TimerStop(id)
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  TimerStop(id);

  return PLUGIN_HANDLED;
}

// ========================================================================== //
// Functions
// ========================================================================== //

stock TimerType:TimerTypeGetName(const name[])
{
  for (new i = 0; i < sizeof(g_szTimerTargetsStart); i++) {
    if (equal(name, g_szTimerTargetsStart[i])) {
      return TIMER_TYPE_START;
    }
  }

  for (new i = 0; i < sizeof(g_szTimerTargetsEnd); i++) {
    if (equal(name, g_szTimerTargetsEnd[i])) {
      return TIMER_TYPE_END;
    }
  }

  return TIMER_TYPE_NONE;
}

stock TimerType:TimerTypeGetEntity(ent)
{
  new name[64];
  entity_get_string(ent, EV_SZ_targetname, name, charsmax(name));

  new TimerType:type = TimerTypeGetName(name);
  if (type != TIMER_TYPE_NONE)
    return type;

  entity_get_string(ent, EV_SZ_target, name, charsmax(name));
  return TimerTypeGetName(name);
}

stock TimerInitEntities()
{
  new ent = -1;

  while ((ent = find_ent_by_class(ent, "func_button")) > 0) {
    switch (TimerTypeGetEntity(ent)) {
      case TIMER_TYPE_START: g_iEntityStartTimerId = ent;
      case TIMER_TYPE_END:   g_iEntityEndTimerId = ent;
    }
#if defined DEBUG
    new target[64];
    entity_get_string(ent, EV_SZ_target, target, charsmax(target));
    log_amx("Possible button entity: (%d) %s", ent, target);
#endif
  }

  if (!g_iEntityStartTimerId || !g_iEntityEndTimerId)
    log_amx("Missing start or end button.");
}

stock TimerStart(id)
{
  g_eTimerState[id] = TIMER_STATE_ACTIVE;
  g_fStartTime[id] = get_gametime();

  ekz_chat_send(id, "Timer Started");

  // Reset Player's Timer Data
  // Show the Runner Menu?
}

stock TimerStop(id)
{
  g_eTimerState[id] = TIMER_STATE_INACTIVE;
  ekz_chat_send(id, "Timer Stopped");
  // Reset Player's Timer Data
}

stock TimerEnd(id)
{
  if (!ekz_player_is_indexed(id))
    return;

  if (g_eTimerState[id] == TIMER_STATE_INACTIVE) {
    // TODO: Make a HUD warning?
    ekz_chat_send(id, "Timer not started");
    return;
  }
  g_eTimerState[id] = TIMER_STATE_INACTIVE;

  new name[32], map[32], time_formatted[32];
  get_user_name(id, name, charsmax(name));
  get_mapname(map, charsmax(map));
  new Float:time = TimerGetElapsed(id);

  ekz_format_gametime(time, time_formatted, charsmax(time_formatted));

  ekz_chat_send_all(
    "Player ^4%s ^1finished ^4%s ^1in ^5%s^1 (%b)",
    name, map, time_formatted, g_iTimerFlags[id]
  );

  // Store time locally...
}

// ========================================================================== //
// Events
// ========================================================================== //

public ham_OnButtonUse(ent, caller, activator, use_type, Float:value)
{
  if (!is_user_alive(activator) && ekz_player_is_indexed(activator))
    return HAM_IGNORED;

  if (ent == g_iEntityStartTimerId) {
    TimerStart(activator);
  } else if (ent == g_iEntityEndTimerId) {
    TimerEnd(activator);
  }

  return HAM_IGNORED;
}

// ========================================================================== //
// Helpers
// ========================================================================== //

stock TimerFlags(id, flags)
{
  if (!ekz_player_is_indexed(id))
    return;

  g_iTimerFlags[id] |= flags;
}

stock bool:TimerIsInvalid(id)
{
  if (!ekz_player_is_indexed(id))
    return false;

  return (g_iTimerFlags[id] & TIMER_FLAGS_INVALID) != 0;
}

stock bool:TimerIsRunning(id)
{
  if (!ekz_player_is_indexed(id))
    return false;

  return (g_eTimerState[id] == TIMER_STATE_ACTIVE);
}

stock Float:TimerGetElapsed(id)
{
  return get_gametime() - g_fStartTime[id];
}
