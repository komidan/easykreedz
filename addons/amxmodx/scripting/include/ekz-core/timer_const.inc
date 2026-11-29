/**
 * timer_const.inc
 *
 * Contains the constant values used in the timer natives and module.
 */

#if defined __EKZ_CORE_TIMER_CONST_INCLUDED__
    #endinput
#endif
#define __EKZ_CORE_TIMER_CONST_INCLUDED__

#pragma semicolon 1

#define TIMER_FLAG_100AA  0
#define TIMER_FLAG_CVARS  (1 << 0) // A setting is wrong (server & client)
#define TIMER_FLAG_DIED   (1 << 1)
#define TIMER_FLAG_HOOK   (1 << 2)
#define TIMER_FLAG_NOCLIP (1 << 3)
#define TIMER_FLAG_NONE   (1 << 4)
#define TIMER_FLAG_PAUSE  (1 << 5)

#define TIMER_ILLEGAL_FLAGS ( \
    TIMER_FLAG_100AA        | \
    TIMER_FLAG_CVARS        | \
    TIMER_FLAG_HOOK         | \
    TIMER_FLAG_NOCLIP         \
)
