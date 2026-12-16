/**
 * buttons.sma
 *
 * Finding the start/end buttons.
 */

enum TimerType
{
  TIMER_TYPE_NONE,
  TIMER_TYPE_START,
  TIMER_TYPE_END
};

new const g_szTimerTargetsStart[][] = {
  "counter_start_button",
  "counter_start"
};

new const g_szTimerTargetsEnd[][] = {
  "counter_stop_button",
  "counter_off"
};

// Entity IDs of the start/end timer. This might need to be changed if bonus
// sections are a thing in 1.6 Kreedz. Later!
new g_iEntityStartTimerId;
new g_iEntityEndTimerId;

// ========================================================================== //
// Setup
// ========================================================================== //

public PluginInit_Buttons()
{
  RegisterHam(Ham_Use, "func_button", "ham_OnButtonUse", 0);
  TimerInitEntities();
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

// ========================================================================== //
// Events
// ========================================================================== //

public ham_OnButtonUse(ent, caller, activator, use_type, Float:value)
{
  if (!is_user_alive(activator) && ekz_player_is_indexed(activator))
    return HAM_IGNORED;

  if (ent == g_iEntityStartTimerId) {
    StartTimer(activator);
    SaveStart(activator);
  } else if (ent == g_iEntityEndTimerId) {
    EndTimer(activator);
  }

  return HAM_IGNORED;
}

