/// @description Ventana "Reportar nivel" (como en SMM:WE 3.5.1)
codigo = ""
motivo = -1
req = -1
hover = -2            // -1 cerrar, 0-3 motivos, 4 botón Reportar
hover_antes = -2
anim = 0
wx = 39; wy = 15; ww = 306; wh = 186   // posición y tamaño respecto a la vista
titulo = tr("Reportar nivel", "Report course", "Denunciar nível", "Segnala livello", "举报关卡")
aviso = [tr("Elige el motivo de reporte. ¡Escoge sabiamente!", "Choose a reason. Choose wisely!", "Escolha o motivo. Escolha com sabedoria!", "Scegli il motivo. Scegli con saggezza!", "请选择举报原因，请谨慎选择！"),
         tr("El mal uso de esta función es sancionable.", "Misusing this feature can be punished.", "O mau uso desta função pode ser punido.", "L'uso improprio di questa funzione è punibile.", "滥用此功能将受到处罚。")]
motivos = [tr("Insultos, discriminación y/o contenido sexual", "Insults, discrimination or sexual content", "Insultos, discriminação e/ou conteúdo sexual", "Insulti, discriminazione e/o contenuti sessuali", "辱骂、歧视或色情内容"),
           tr("Nivel imposible de completar", "Impossible to complete", "Nível impossível de completar", "Livello impossibile da completare", "关卡无法通关"),
           tr("El nivel abusa de un bug", "The course abuses a bug", "O nível abusa de um bug", "Il livello sfrutta un bug", "关卡利用了漏洞"),
           tr("Récord hackeado", "Hacked record", "Recorde hackeado", "Record hackerato", "记录作弊")]
txt_reportar = tr("Reportar", "Report", "Denunciar", "Segnala", "举报")
txt_gracias = tr("¡Gracias! Nivel reportado", "Thanks! Course reported", "Obrigado! Nível denunciado", "Grazie! Livello segnalato", "感谢！已举报该关卡")
txt_elige = tr("Elige un motivo", "Choose a reason", "Escolha um motivo", "Scegli un motivo", "请选择原因")
