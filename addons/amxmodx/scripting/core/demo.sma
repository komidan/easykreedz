/**
 * demo.sma
 *
 * Handles recording and saving demo files for runs.
 *
 * As of currently, this file does *NOT* get compiled if `-d SERVER` is supplied
 * during compilation. At some point I want to change this and have an option to
 * record for servers, the problem is that a lot of functionality will be
 * limited as servers cannot affect any files on the client's system.
 */

new g_DemoName[64];

stock StartDemo(id)
{
  FormatDemoName(id, g_DemoName, charsmax(g_DemoName));

  client_cmd(id, "record %s", g_DemoName);

  ekz_send_chat(id, "Recording Demo");
}

stock StopDemo(id)
{
  ShowConfirmationMenu(
    id, "Save the demo?",
    "cb_ConfirmDemo",
    "cb_DeclineDemo"
  );
}

// ========================================================================== //
// Callbacks
// ========================================================================== //

public cb_ConfirmDemo(id)
{
  client_cmd(id, "stop");

  ekz_send_chat(id, "Saved Demo", g_DemoName);
}

public cb_DeclineDemo(id)
{
  client_cmd(id, "stop");

  new file[128];
  formatex(file, charsmax(file), "%s.dem", g_DemoName);

  delete_file(file, true, "GAMECONFIG");

  ekz_send_chat(id, "Deleted Demo", g_DemoName);
}

// ========================================================================== //
// Helpers
// ========================================================================== //

stock FormatDemoName(id, buffer[], len)
{
  new map[32], name[32];
  get_mapname(map, charsmax(map));
  get_user_name(id, name, charsmax(name));
  formatex(buffer, len, "#ekz_%s_%s", map, name);
}
