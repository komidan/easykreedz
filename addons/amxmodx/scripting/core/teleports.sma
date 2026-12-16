/**
 * teleports.sma
 */

new g_Checkpoints[MAXPLAYERS][MAX_CHECKPOINT_HISTORY][ST_Checkpoint];
new g_RunState[MAXPLAYERS][ST_RunState];
new g_StartPosition[MAXPLAYERS][ST_StartPosition];

// ========================================================================== //
// Functions
// ========================================================================== //

stock SaveCheckpoint(id)
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  if (!ekz_player_onground(id)) {
    ekz_hud_warning(id, "Cannot checkpoint in air!");
    return PLUGIN_HANDLED;
  }

  if (g_RunState[id][RUN_CP_COUNT] == MAX_CHECKPOINT_HISTORY) {
    for (new i = 1; i < MAX_CHECKPOINT_HISTORY; i++)
      g_Checkpoints[id][i - 1] = g_Checkpoints[id][i];

    g_RunState[id][RUN_CP_COUNT]--;
  }

  new slot = g_RunState[id][RUN_CP_COUNT];

  new Float:origin[3];
  pev(id, pev_origin, origin);

  new Float:mins[3];
  pev(id, pev_mins, mins);

  // Store bottom of hitbox, not player's origin
  g_Checkpoints[id][slot][CHECKPOINT_FEET][0] = origin[0];
  g_Checkpoints[id][slot][CHECKPOINT_FEET][1] = origin[1];
  g_Checkpoints[id][slot][CHECKPOINT_FEET][2] = origin[2] + mins[2];

  pev(id, pev_v_angle, g_Checkpoints[id][slot][CHECKPOINT_ANGLES]);

  g_RunState[id][RUN_CP_COUNT]++;
  g_RunState[id][RUN_CP_SELECTED] = slot;
  g_RunState[id][RUN_CP_TOTAL]++;

  return PLUGIN_HANDLED;
}

stock LoadCheckpoint(id)
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  if (g_RunState[id][RUN_CP_COUNT] == 0) {
    ekz_hud_warning(id, "You don't have any checkpoints!");
    return PLUGIN_HANDLED;
  }

  new slot = g_RunState[id][RUN_CP_SELECTED];

  new Float:mins[3];
  pev(id, pev_mins, mins);

  new Float:origin[3];
  origin[0] = g_Checkpoints[id][slot][CHECKPOINT_FEET][0];
  origin[1] = g_Checkpoints[id][slot][CHECKPOINT_FEET][1];
  origin[2] = g_Checkpoints[id][slot][CHECKPOINT_FEET][2] - mins[2];

  new Float:zero[3];

  set_pev(id, pev_punchangle, zero);
  set_pev(id, pev_velocity, zero);
  set_pev(id, pev_fuser2, 0.0);

  engfunc(EngFunc_SetOrigin, id, origin);
  // set_pev(id, pev_origin, origin);

  set_pev(id, pev_v_angle, zero);
  set_pev(id, pev_angles, g_Checkpoints[id][slot][CHECKPOINT_ANGLES]);
  set_pev(id, pev_fixangle, 1);

  g_RunState[id][RUN_GC_TOTAL]++;

  return PLUGIN_HANDLED;
}

stock LoadPrevious(id)
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  if (g_RunState[id][RUN_CP_SELECTED] > 0)
    g_RunState[id][RUN_CP_SELECTED]--;

  return LoadCheckpoint(id);
}

stock LoadNext(id)
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  if (g_RunState[id][RUN_CP_SELECTED] < g_RunState[id][RUN_CP_COUNT] - 1)
    g_RunState[id][RUN_CP_SELECTED]++;

  return LoadCheckpoint(id);
}

stock SaveStart(id)
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  if (!ekz_player_onground(id)) {
    ekz_hud_warning(id, "Cannot set start in air!");
    return PLUGIN_HANDLED;
  }

  new Float:origin[3];
  pev(id, pev_origin, origin);

  new Float:mins[3];
  pev(id, pev_mins, mins);

  // Store bottom of hitbox, not player's origin
  g_StartPosition[id][START_ORIGIN][0] = origin[0];
  g_StartPosition[id][START_ORIGIN][1] = origin[1];
  g_StartPosition[id][START_ORIGIN][2] = origin[2] + mins[2];

  pev(id, pev_v_angle, g_StartPosition[id][START_ANGLES]);

  return PLUGIN_HANDLED;
}

stock LoadStart(id)
{
  if (!is_user_alive(id))
    return PLUGIN_HANDLED;

  if (!ekz_player_onground(id)) {
    ekz_hud_warning(id, "Cannot set start in air!");
    return PLUGIN_HANDLED;
  }

  if (ekz_is_vector_zero_float(g_StartPosition[id][START_ORIGIN]))
    return PLUGIN_HANDLED;

  new Float:mins[3];
  pev(id, pev_mins, mins);

  new Float:origin[3];
  origin[0] = g_StartPosition[id][START_ORIGIN][0];
  origin[1] = g_StartPosition[id][START_ORIGIN][1];
  origin[2] = g_StartPosition[id][START_ORIGIN][2] - mins[2];

  engfunc(EngFunc_SetOrigin, id, origin);

  new Float:zero[3];

  set_pev(id, pev_v_angle, zero);
  set_pev(id, pev_angles, g_StartPosition[id][START_ANGLES]);
  set_pev(id, pev_fixangle, 1);

  set_pev(id, pev_velocity, zero);

  return PLUGIN_HANDLED;
}


// ========================================================================== //
// Helpers
// ========================================================================== //

stock GetCheckpointTotal(id)
{
  return g_RunState[id][RUN_CP_TOTAL];
}

stock GetGocheckTotal(id)
{
  return g_RunState[id][RUN_GC_TOTAL];
}

stock ResetRunner(id)
{
  arrayset(g_RunState[id], 0, ST_RunState);
}
