/// @description Parar la música al salir de la sala
snd3dw_stop(snd_super_experto)
snd3dw_stop(snd_mii_editar)
global.mj_sala = false
mii_guardar()
global.mii_tapado = false
