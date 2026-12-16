#if defined __EKZ_CORE_TELEPORTS_INCLUDED__
  #endinput
#endif
#define __EKZ_CORE_TELEPORTS_INCLUDED__

#define MAX_CHECKPOINT_HISTORY 8

enum _:ST_Checkpoint
{
  Float:CHECKPOINT_FEET[3],
  Float:CHECKPOINT_ANGLES[3],
};

enum _:ST_RunState
{
  RUN_CP_COUNT,    // How many are in list (0 - MAX_CHECKPOINT_HISTORY)
  RUN_CP_SELECTED, // Index of selected checkpoint (0 = oldest)
  RUN_CP_TOTAL,    // Total checkpoint count
  RUN_GC_TOTAL     // Total gocheck count
};

enum _:ST_StartPosition
{
  Float:START_ORIGIN[3],
  Float:START_ANGLES[3]
};
