/**
 * timer.inc
 *
 * Contains the natives for the Timer of ekz-core.
 */

#if defined __EKZ_CORE_TIMER_INCLUDED__
    #endinput
#endif
#define __EKZ_CORE_TIMER_INCLUDED__

#include <ekz-core/timer_const>

#pragma semicolon 1

/**
 * Marks a player's run with flags to discern what occured during a run.
 *
 * @param id           Player ID
 * @param flags        TIMER_* bit flags to add
 *
 * @noreturn
 */
native bool:TimerFlags(id, flags = TIMER_FLAG_NONE);

/**
 * Returns if the player's FLAGS contain illegal ones like noclip, or hook.
 *
 * @param id           Player ID
 *
 * @return bool
 */
native bool:TimerIsVoid(id);

/**
 * Returns if the player's timer is running.
 *
 * @param id           Player ID
 *
 * @return bool
 */
native bool:TimerIsRunning(id);
