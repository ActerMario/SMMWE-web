// Solo una vez: obj_levelmanager lo lanza a mano al crearlo (ver su Room Start) por si el evento
// de inicio de sala no le llega al haberse creado durante ese mismo evento
if (cargado) exit
cargado = true
global.levelguardabot = global.last_level
event_user(0)

