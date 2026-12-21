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

// Meta-Flags, data about a run. Can invalidate a run to some.
#define TIMER_FLAG_DIED    (1 << 0)
#define TIMER_FLAG_PAUSED  (1 << 1)
#define TIMER_FLAG_100AA   (1 << 2)
#define TIMER_FLAG_GODMODE (1 << 3)
#define TIMER_FLAG_NONPRO  (1 << 4)
#define TIMER_FLAG_WEAPON  (1 << 5)

// Illegal Flags, these flags prevent local times from counting.
#define TIMER_FLAG_NOCLIP  (1 << 6)
#define TIMER_FLAG_HOOK    (1 << 7)

#define TIMER_FLAGS_INVALID \
  (TIMER_FLAG_NOCLIP | TIMER_FLAG_HOOK)

new Float:g_fStartTime[MAXPLAYERS];
new TimerState:g_eTimerState[MAXPLAYERS];
new g_iTimerFlags[MAXPLAYERS];

// ========================================================================== //
// Setup
// ========================================================================== //

stock ClientPutInServer_Timer(id)
{
  g_eTimerState[id] = TIMER_STATE_INACTIVE;
}

stock ClientDisconnected_Timer(id)
{
  g_eTimerState[id] = TIMER_STATE_INACTIVE;
}

// ========================================================================== //
// Functions
// ========================================================================== //

stock StartTimer(id)
{
  g_eTimerState[id] = TIMER_STATE_ACTIVE;
  g_fStartTime[id] = get_gametime();

  ekz_send_chat(id, "Timer Started");

#if !defined SERVER
  StartDemo(id);
#endif

  ResetRunner(id);

  MenuShow(id, MENU_ID_RUNNER);
}

stock StopTimer(id)
{
  if (g_eTimerState[id] == TIMER_STATE_INACTIVE)
    return;

#if !defined SERVER
  StopDemo(id);
#endif

  g_eTimerState[id] = TIMER_STATE_INACTIVE;
  ekz_send_chat(id, "Timer Stopped");

  ResetRunner(id);
}

stock EndTimer(id)
{
  if (!ekz_player_is_indexed(id))
    return;

  if (g_eTimerState[id] == TIMER_STATE_INACTIVE) {
    // NOTE: Make a HUD warning?
    ekz_send_chat(id, "Timer not started");
    return;
  }
  g_eTimerState[id] = TIMER_STATE_INACTIVE;

  new name[32], map[32], time_formatted[32];
  get_user_name(id, name, charsmax(name));
  get_mapname(map, charsmax(map));
  new Float:time = GetTimerElapsed(id);

#if !defined SERVER
  StopDemo(id);
#endif

  ekz_format_gametime(time, time_formatted, charsmax(time_formatted));

  new run_type_formatted[32];

  new cp = GetCheckpointTotal(id);
  new gc = GetGocheckTotal(id);

  if (gc == 0) {
    formatex(run_type_formatted, charsmax(run_type_formatted),
      "%s", "(PRO)"
    );
  } else {
    formatex(run_type_formatted, charsmax(run_type_formatted),
      "%s [%d/%d]", "(NUB)", cp, gc
    );
  }

  ekz_send_chat_all(
    "Player ^4%s ^1finished ^4%s ^1in ^5%s^1 %s (%b)",
    name, map, time_formatted, run_type_formatted, g_iTimerFlags[id]
  );

  ResetRunner(id);

  // Store time locally...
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

stock bool:IsTimerInvalid(id)
{
  if (!ekz_player_is_indexed(id))
    return false;

  return (g_iTimerFlags[id] & TIMER_FLAGS_INVALID) != 0;
}

stock bool:IsTimerRunning(id)
{
  if (!ekz_player_is_indexed(id))
    return false;

  return (g_eTimerState[id] == TIMER_STATE_ACTIVE);
}

stock Float:GetTimerElapsed(id)
{
  return get_gametime() - g_fStartTime[id];
}
