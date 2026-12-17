#if defined __EKZ_CORE_MENUS_INCLUDED__
  #endinput
#endif
#define __EKZ_CORE_MENUS_INCLUDED__

#define EKZ_MENU_TAG "\d[\rEKZ\d]\y"
#define MENU_STACK_SIZE 8

enum MenuID
{
  MENU_ID_NONE = -1,
  MENU_ID_MAIN = 0,
  MENU_ID_RUNNER,
  MENU_ID_WEAPONS
};
