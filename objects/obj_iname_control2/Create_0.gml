/// @description Ventana "INICIAR SESIÓN" (como en SMM:WE 3.5.1), conectada al servidor online propio
image_speed = 0
image_index = 0
size_x = 10
size_y = 12
index = 0
texto = scr_language(18)
c_color = make_color_rgb(16, 175, 244)
var sx = obj_persistent.s
back = background_create_from_surface(application_surface, 0, 0, (global.gw * sx), (global.gh * sx), false, false)
instance_deactivate_all(true)
instance_activate_object(obj_persistent)
instance_activate_object(obj_cursor)
// Posiciones medidas sobre la versión 3.5.1 (ventana en x = 112, y = 12)
instance_create((x + 14), (y + 103), obj_lun)
instance_create((x + 14), (y + 128), obj_lp)
instance_create_depth((x + 122), (y + 128), -23, obj_bl)
instance_create((x + 138), (y + 15), obj_iname_close)
// Datos recordados del último inicio de sesión
var _rec = online_remembered_login()
guardar_clave = (_rec[1] != "")
if (_rec[0] != "")
    obj_lun.new_texto = _rec[0]
if (_rec[1] != "")
    obj_lp.new_texto = _rec[1]
req = -1
mensaje = ""
es = (global.idioma == 0)
txt_guardar = es ? "Guardar contraseña" : "Remember me"
txt_crear = scr_language(188)
txt_terminos = es ? "Términos" : "Terms"
