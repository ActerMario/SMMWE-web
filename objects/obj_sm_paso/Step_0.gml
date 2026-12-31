t++
if (t <= (entra ? 25 : 20)) exit
with (obj_online_mundo) { visible = true; capa_hub = 0; if (!other.entra) pantalla = "hub" }
with (obj_supermundo)
{
	if (other.entra) { visible = true; visto = true; lista_t = 15 }
	else instance_destroy()
}
instance_destroy()
