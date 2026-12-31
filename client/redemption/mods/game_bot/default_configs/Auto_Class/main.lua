-- main tab
setDefaultTab("Main")

UI.Separator()
VERSION = "1.0"
UI.Label("Perfil: Auto_Class v" .. VERSION)
UI.Label("Detecta classe, super classe e level")
UI.Label("Ajusta spells, cura, pots e luta")
UI.Separator()

UI.Button("Discord", function()
  g_platform.openUrl("https://discord.gg/yhqBE4A")
end)

UI.Button("Forum", function()
  g_platform.openUrl("http://otclient.net/")
end)
