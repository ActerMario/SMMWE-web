/// @description Ventana "INICIAR SESIÓN" (como en SMM:WE 3.5.1), conectada al servidor online propio
image_speed = 0
image_index = 0
size_x = 10
size_y = 12
index = 0
texto = scr_language(18)
c_color = make_color_rgb(16, 175, 244)
var sx = obj_persistent.s
back = background_create_from_surface(application_surface, 0, 0, (global.gw * 2), (global.gh * 2), false, false)
instance_deactivate_all(true)
instance_activate_object(obj_persistent)
instance_activate_object(obj_cursor)
// Posiciones medidas sobre la versión 3.5.1 (ventana en x = 112, y = 12)
campo_user = instance_create((x + 14), (y + 95), obj_lun)
campo_clave = instance_create((x + 14), (y + 120), obj_lp)
campo_repetir = noone       // tercer recuadro ("repite la contraseña"), solo en modo crear cuenta
flecha = instance_create_depth((x + 122), (y + 120), -23, obj_bl)
modo_registro = 0
instance_create((x + 138), (y + 7), obj_iname_close)
// Datos recordados del último inicio de sesión
var _rec = online_remembered_login()
// La casilla "Guardar contraseña" recuerda su estado aunque cierres la ventana sin entrar
guardar_clave = online_recordar_casilla(_rec[1] != "")
if (_rec[0] != "")
    campo_user.new_texto = _rec[0]
if (_rec[1] != "")
    campo_clave.new_texto = _rec[1]
req = -1
tv_zonas = []   // zonas para el mando de la tele (Draw)
mensaje = ""
es = (global.idioma == 0)
txt_guardar = tr(global.hd ? "¿Guardar contraseña?" : "Guardar contraseña", "Remember me", "Lembrar senha", "Ricorda password", "记住密码")
txt_crear = scr_language(188)
txt_iniciar = tr("Iniciar sesión", "Log in", "Iniciar sessão", "Accedi", "登录")
txt_titulo = tr("INICIAR SESIóN", "LOG IN", "INICIAR SESSÃO", "ACCEDI", "登录")   // como en 3.5.1 (la fuente usa la ó minúscula)
txt_titulo_registro = tr("Crear cuenta", "Create account", "Criar conta", "Crea account", "创建账号")
txt_terminos = tr("Términos", "Terms", "Termos", "Termini", "条款")
