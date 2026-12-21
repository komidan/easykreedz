/**
 * menus.sma
 */

new g_MenuStack[MAXPLAYERS][MENU_STACK_SIZE];
new g_MenuStackTop[MAXPLAYERS];
new bool:g_bMenuReplacing[MAXPLAYERS];

// ========================================================================== //
// Setup
// ========================================================================== //

stock ClientDisconnected_Menu(id)
{
  MenuStackClear(id);
  g_bMenuReplacing[id] = false;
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
  menu_additem(menu, "Weapons");

  MenuDisplay(id, menu);
}

stock ShowRunnerMenu(id)
{
  new name[32];
  FormatMenuName("Runner", name, charsmax(name));

  new menu = menu_create(name, "handler_RunnerMenu");

  SetMenuExitString(id, menu);
  menu_setprop(menu, MPROP_PERPAGE, 0);
  menu_setprop(menu, MPROP_EXIT, MEXIT_FORCE);

  new cptext[32];
  formatex(cptext, charsmax(cptext), "Checkpoint \d#%d\w",
    GetCheckpointTotal(id)
  );

  new gctext[32];
  formatex(gctext, charsmax(gctext), "Gocheck \d#%d\w",
    GetGocheckTotal(id)
  );

  menu_additem(menu, cptext);
  menu_additem(menu, gctext);

  menu_addblank(menu, 0);

  menu_additem(menu, "Start");
  menu_additem(menu, "Previous");
  menu_additem(menu, "Next");

  for (new i = menu_items(menu); i < 9; i++)
      menu_addblank2(menu);

  MenuDisplay(id, menu);
}

stock ShowWeaponMenu(id)
{
  new name[32];
  FormatMenuName("Weapons", name, charsmax(name));

  new menu = menu_create(name, "handler_WeaponMenu");

  SetMenuExitString(id, menu);

  for (new i = 0; i < sizeof(g_Weapons); i++) {
    menu_additem(menu, g_Weapons[i][0]);
  }

  MenuDisplay(id, menu);
}

stock ShowConfirmationMenu(id, const message[], const cb_yes[], const cb_no[])
{
  new name[128];
  FormatMenuName(message, name, charsmax(name));

  new menu = menu_create(name, "handler_ConfirmationMenu");

  SetMenuExitString(id, menu);

  menu_additem(menu, "Yes", cb_yes);
  menu_additem(menu, "No", cb_no);

  menu_addblank(menu);

  g_bMenuReplacing[id] = true;
  MenuDisplay(id, menu);
  g_bMenuReplacing[id] = false;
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
    case MENU_ID_WEAPONS: ShowWeaponMenu(id);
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
    MenuExit(id, menu);
    return PLUGIN_HANDLED;
  }

  switch (item) {
    case 0: // Runner Menu
      MenuOpen(id, MENU_ID_RUNNER);
    case 1:
      MenuOpen(id, MENU_ID_WEAPONS);
  }

  menu_destroy(menu);
  return PLUGIN_HANDLED;
}

public handler_RunnerMenu(id, menu, item)
{
  if (item == MENU_EXIT) {
    MenuExit(id, menu);
    return PLUGIN_HANDLED;
  }

  switch (item) {
    case 0: {
      SaveCheckpoint(id);
      MenuShow(id, MENU_ID_RUNNER);
    }
    case 1: {
      LoadCheckpoint(id);
      MenuShow(id, MENU_ID_RUNNER);
    }
    case 2: {
      // TODO: Implement a confirmation menu method.
      StopTimer(id);
      LoadStart(id);

      MenuShow(id, MENU_ID_RUNNER);
    }
    case 3: {
      LoadPrevious(id);
      MenuShow(id, MENU_ID_RUNNER);
    }
    case 4: {
      LoadNext(id);
      MenuShow(id, MENU_ID_RUNNER);
    }
  }

  menu_destroy(menu);
  return PLUGIN_HANDLED;
}

public handler_WeaponMenu(id, menu, item)
{
  if (item == MENU_EXIT) {
    MenuExit(id, menu);
    return PLUGIN_HANDLED;
  }

  GiveWeapon(id, g_Weapons[item][0], true);

  menu_destroy(menu);
  return PLUGIN_HANDLED;
}

public handler_ConfirmationMenu(id, menu, item)
{
  new callback[32];
  new MenuID:prev = MenuStackPeek(id);
  log_amx("PREVIOUS MENU: %d", prev);

  if (item == MENU_EXIT)
    menu_item_getinfo(menu, 1, _, callback, charsmax(callback));
  else
    menu_item_getinfo(menu, item, _, callback, charsmax(callback));

  menu_destroy(menu);

  new func = get_func_id(callback);

  if (func != -1) {
    callfunc_begin_i(func);
    callfunc_push_int(id);
    callfunc_end();
  }

  if (prev != MENU_ID_NONE) {
    MenuShow(id, prev);
    log_amx("Called MenuShow(%d, %d)", id, prev);
  }

  return PLUGIN_HANDLED;
}

// ========================================================================== //
// Helpers
// ========================================================================== //

stock FormatMenuName(const name[], output[], len)
{
  formatex(output, len, "%s %s", EKZ_MENU_TAG, name);
}

stock MenuExit(id, menu)
{
  menu_destroy(menu);

  if (!g_bMenuReplacing[id])
    MenuBack(id);
}

stock MenuDisplay(id, menu)
{
  g_bMenuReplacing[id] = true;
  menu_display(id, menu);
  g_bMenuReplacing[id] = false;
}
