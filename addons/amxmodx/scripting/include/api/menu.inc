/**
 * menu.inc
 *
 * Not much at the moment...
 */

#if defined __EKZ_API_MENU_INCLUDED__
  #endinput
#endif
#define __EKZ_API_MENU_INCLUDED__

#pragma semicolon 1

#define EKZ_MENU_TAG "\d[\rEKZ\d] \y"

// TODO: Add a confirmation menu with custom message.
// NOTE: Creating a menu "stack" to push/pop menus as you go deeper could be
//       interesting, and nice for a confirmation menu or sub-menus in general.
