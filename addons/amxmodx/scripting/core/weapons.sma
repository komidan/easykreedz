/**
 * weapons.sma
 *
 * Used to give weapons to players.
 */

// ========================================================================== //
// Functions
// ========================================================================== //

stock bool:GiveWeapon(id, const name[], bool:clear = false)
{
  if (!is_user_connected(id))
    return false;

  new wpn_index = -1;

  for (new i = 0; i < sizeof(g_Weapons); i++) {
    if (equali(name, g_Weapons[i][0])) {
      wpn_index = i;
      break;
    }
  }

  if (wpn_index == -1)
    return false;

  if (clear)
    ResetWeapons(id);

  client_print(id, print_console, "WEAPON: %s %s", g_Weapons[wpn_index][0], g_Weapons[wpn_index][1]);

  return (give_item(id, g_Weapons[wpn_index][1]) > 0);
}

stock ClearWeapons(id)
{
  if (!is_user_connected(id))
    return;

  strip_user_weapons(id);
}

stock ResetWeapons(id)
{
  if (!is_user_connected(id))
    return;

  strip_user_weapons(id);
  give_item(id, "weapon_knife");
}
