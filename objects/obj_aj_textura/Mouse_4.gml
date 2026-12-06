if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (instance_exists(obj_ventana_verificar)) exit
audio_stop_sound(snd_aceptar)
audio_play_sound(snd_aceptar, 0, false)
if (tipo == 0)
    scr_toast(1, tr("Las texturas personalizadas aún no van en la web", "Custom textures don't work on the web yet", "As texturas personalizadas ainda não funcionam na web", "Le texture personalizzate non funzionano ancora sul web", "自定义材质暂不支持网页版"))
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
        scr_toast(0, tr("No hay texturas personalizadas", "There are no custom textures", "Não há texturas personalizadas", "Non ci sono texture personalizzate", "没有自定义材质"))
    }
}
