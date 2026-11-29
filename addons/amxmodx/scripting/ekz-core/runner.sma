/**
 * runner.sma
 *
 * Runner/GoCheck functionality.
 */

#include <amxmodx>
#include <fakemeta>

#include <ekz-api/globals>
#include <ekz-api/hud>
#include <ekz-api/player>

enum _:RunnerData
{
    Float:RUNNER_FEET[3],
    Float:RUNNER_ANGLES[3],
    RUNNER_CHECKPOINTS,
    RUNNER_GOCHECKS,
};

new g_RunnerData[MAXPLAYERS][RunnerData];

stock SavePosition(id)
{
    if (!is_user_alive(id))
        return PLUGIN_HANDLED;

    if (!ekz_player_onground(id)) {
        ekz_hud_warning(id, "Cannot checkpoint in air!");
        return PLUGIN_HANDLED;
    }

    new Float:origin[3];
    pev(id, pev_origin, origin);

    new Float:mins[3];
    pev(id, pev_mins, mins);

    // Store the bottom of the hitbox, not the player's origin
    g_RunnerData[id][RUNNER_FEET][0] = origin[0];
    g_RunnerData[id][RUNNER_FEET][1] = origin[1];
    g_RunnerData[id][RUNNER_FEET][2] = origin[2] + mins[2];

    pev(id, pev_v_angle, g_RunnerData[id][RUNNER_ANGLES]);

    g_RunnerData[id][RUNNER_CHECKPOINTS]++;

    return PLUGIN_HANDLED;
}

stock GotoPosition(id)
{
    if (!is_user_alive(id))
        return PLUGIN_HANDLED;

    if (g_RunnerData[id][RUNNER_CHECKPOINTS] == 0) {
        ekz_hud_warning(id, "You don't have any Checkpoints!");
        return PLUGIN_HANDLED;
    }

    new Float:mins[3];
    pev(id, pev_mins, mins);

    new Float:origin[3];
    origin[0] = g_RunnerData[id][RUNNER_FEET][0];
    origin[1] = g_RunnerData[id][RUNNER_FEET][1];
    origin[2] = g_RunnerData[id][RUNNER_FEET][2] - mins[2];

    new Float:zero[3];

    set_pev(id, pev_punchangle, zero);
    set_pev(id, pev_fuser2, 0.0); // 0 is default stamina.
    set_pev(id, pev_velocity, zero);

    engfunc(EngFunc_SetOrigin, id, origin);

    set_pev(id, pev_v_angle, zero);
    set_pev(id, pev_angles, g_RunnerData[id][RUNNER_ANGLES]);
    set_pev(id, pev_fixangle, 1);

    g_RunnerData[id][RUNNER_GOCHECKS]++;

    return PLUGIN_HANDLED;
}

stock Runner_ResetPlayerStats(id)
{
    g_RunnerData[id][RUNNER_CHECKPOINTS] = 0;
    g_RunnerData[id][RUNNER_GOCHECKS] = 0;

    g_RunnerData[id][RUNNER_FEET][0] = 0.0;
    g_RunnerData[id][RUNNER_FEET][1] = 0.0;
    g_RunnerData[id][RUNNER_FEET][2] = 0.0;

    g_RunnerData[id][RUNNER_ANGLES][0] = 0.0;
    g_RunnerData[id][RUNNER_ANGLES][1] = 0.0;
    g_RunnerData[id][RUNNER_ANGLES][2] = 0.0;

    return;
}
