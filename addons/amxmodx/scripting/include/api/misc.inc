/**
 * misc.inc
 *
 * Contains miscellaneous functions or definitions.
 */

#if defined __EKZ_API_MISC_INCLUDED__
  #endinput
#endif
#define __EKZ_API_MISC_INCLUDED__

#include <api/chat>

#pragma semicolon 1

public cmd_ChatNothing(id)
{
  ekz_send_chat(id, "Sorry, this command is disabled.");
  return PLUGIN_HANDLED;
}

public cmd_ConsoleNothing(id)
{
  ekz_send_consol(id, "Sorry, this command is disabled.");
  return PLUGIN_HANDLED;
}
