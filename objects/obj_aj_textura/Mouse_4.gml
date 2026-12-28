if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (instance_exists(obj_ventana_verificar)) exit
snd3dw_stop(snd_aceptar)
snd3dw_play(snd_aceptar, 0, false)
if (!IS_WEB)
    scr_toast(1, tr("Las texturas solo se cambian en la versión web", "Textures can only be changed in the web version", "As texturas só mudam na versão web", "Le texture si cambiano solo nella versione web", "材质仅限网页版更换"))
else if (tipo == 0)
    web_texturas_elegir()   // .zip o PNG "spr_nombre_StripN.png"; el aviso sale desde obj_persistent
else
{
    // Como en 3.5.1: pide confirmación antes de borrar las texturas
    var _v = instance_create_depth(0, 0, -100, obj_ventana_verificar)
    _v.texto = tr("Esto eliminará las texturas personalizadas\ncargadas recientemente. ¿Desea continuar?",
                  "This will delete the recently loaded\ncustom textures. Do you want to continue?",
                  "Isto eliminará as texturas personalizadas\ncarregadas recentemente. Deseja continuar?",
                  "Questo eliminerà le texture personalizzate\ncaricate di recente. Vuoi continuare?",
                  "这将删除最近加载的自定义材质。\n要继续吗？")
    _v.accion = function() {
        if (web_texturas_borrar() == 0)
            scr_toast(0, tr("No hay texturas personalizadas", "There are no custom textures", "Não há texturas personalizadas", "Non ci sono texture personalizzate", "没有自定义材质"))
        else
            web_recargar()   // los sprites originales vuelven al recargar la página
    }
}
