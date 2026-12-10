/**
 * menus.sma
 */

#define EKZ_MENU_TAG "\d[\rEKZ\d]\y"

#define MENU_STACK_SIZE 8

enum MenuID
{
  MENU_ID_NONE = -1,
  MENU_ID_MAIN = 0,
  MENU_ID_RUNNER
};

#define MENU_ID_MAIN 0

new g_MenuStack[MAXPLAYERS][MENU_STACK_SIZE];
new g_MenuStackTop[MAXPLAYERS];

// ========================================================================== //
// Functions
// ========================================================================== //

stock ClientDisconnected_Menu(id)
{
  MenuStackClear(id);
}

// ========================================================================== //
// Functions
// ========================================================================== //

stock ShowMainMenu(id)
{
  new name[32];
  FormatMenuName("Main", name, charsmax(name));

  new menu = menu_create(name, "handler_MainMenu");

  SetMenuExitString(id, menu);

  menu_additem(menu, "Runner");

  menu_display(id, menu);
}

stock ShowRunnerMenu(id)
{
  new name[32];
  FormatMenuName("Runner", name, charsmax(name));

  new menu = menu_create(name, "handler_RunnerMenu");

  SetMenuExitString(id, menu);

  new cptext[32];
  formatex(cptext, charsmax(cptext), "CP #%d", -1);

  new gctext[32];
  formatex(gctext, charsmax(gctext), "GC #%d", -1);

  menu_additem(menu, cptext);
  menu_additem(menu, gctext);

  menu_display(id, menu);
}

/* ===== [ Menu Stack ] ===== */

stock MenuStackClear(id)
{
  g_MenuStackTop[id] = 0;
}

stock bool:MenuStackPush(id, MenuID:menu_id)
{
  if (g_MenuStackTop[id] >= MENU_STACK_SIZE)
    return false;

  g_MenuStack[id][g_MenuStackTop[id]++] = _:menu_id;
  return true;
}

stock MenuID:MenuStackPop(id)
{
  if (g_MenuStackTop[id] <= 0)
    return MENU_ID_NONE;

  return MenuID:g_MenuStack[id][--g_MenuStackTop[id]];
}

stock MenuID:MenuStackPeek(id)
{
  if (g_MenuStackTop[id] <= 0)
    return MENU_ID_NONE;

  return MenuID:g_MenuStack[id][g_MenuStackTop[id] - 1];
}

stock MenuOpen(id, MenuID:menu_id)
{
  if (!MenuStackPush(id, menu_id))
    return;

  MenuShow(id, menu_id);
}

stock MenuShow(id, MenuID:menu_id)
{
  switch (menu_id) {
    case MENU_ID_MAIN: ShowMainMenu(id);
    case MENU_ID_RUNNER: ShowRunnerMenu(id);
  }
}

stock MenuBack(id)
{
  MenuStackPop(id);

  new MenuID:previous = MenuStackPeek(id);

  if (previous == MENU_ID_NONE)
    return;

  MenuShow(id, previous);
}

stock ShowRootMenu(id)
{
  MenuStackClear(id);
  MenuOpen(id, MenuID:MENU_ID_MAIN);
}

stock SetMenuExitString(id, menu)
{
  if (g_MenuStackTop[id] >  1)
    menu_setprop(menu, MPROP_EXITNAME, "Back");
  else
    menu_setprop(menu, MPROP_EXITNAME, "Exit");
}

// ========================================================================== //
// Handlers
// ========================================================================== //

public handler_MainMenu(id, menu, item)
{
  if (item == MENU_EXIT) {
    menu_destroy(menu);
    MenuBack(id);
    return PLUGIN_HANDLED;
  }

  switch (item) {
    case 0: // Runner Menu
      MenuOpen(id, MENU_ID_RUNNER);
  }

  menu_destroy(menu);
  return PLUGIN_HANDLED;
}

public handler_RunnerMenu(id, menu, item)
{
  if (item == MENU_EXIT) {
    menu_destroy(menu);
    MenuBack(id);
    return PLUGIN_HANDLED;
  }

  switch (item) {
    case 0: { // TODO: Checkpoints
      // SaveCheckpoint(id)
      MenuShow(id, MENU_ID_RUNNER);
    }
    case 1: { // TODO: Gocheck
      // LoadCheckpoint(id)
      MenuShow(id, MENU_ID_RUNNER);
    }
  }

  menu_destroy(menu);
  return PLUGIN_HANDLED;
}

// ========================================================================== //
// Helpers
// ========================================================================== //

stock FormatMenuName(const name[], output[], len)
{
  formatex(output, len, "%s %s", EKZ_MENU_TAG, name);
}
