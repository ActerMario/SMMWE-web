/// @description "Para poder publicar el nivel, debes comprobar que puedes superarlo" (como en 3.5.1)
espera = 2           // el clic que la abre no debe pulsar también "Sí"
hover = -2            // -1 cerrar, 1 botón Sí
hover_antes = -2
anim = 0
texto = tr("Para poder publicar el nivel, debes comprobar\nque puedes superarlo. ¿Quieres intentarlo ahora?",
           "To upload the course, you must prove\nthat you can clear it. Do you want to try now?",
           "Para publicar o nível, você deve provar\nque consegue superá-lo. Quer tentar agora?",
           "Per pubblicare il livello devi dimostrare\ndi poterlo superare. Vuoi provarci ora?",
           "要发布关卡，你必须先证明\n自己能通关。现在要试试吗？")
txt_si = tr("Sí", "Yes", "Sim", "Sì", "是")
// Si quien la crea pone aquí una función, "Sí" la ejecuta en vez de empezar a comprobar el nivel
accion = undefined
orienta = false   // true = elegir la orientación de la zona 2 (scr_zonas)
// Mientras está abierta, el Guardabot de detrás no responde
if instance_exists(obj_guardabot)
    obj_guardabot.active = 0
