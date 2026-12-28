// Lejos de la cámara el juego duerme lo macizo: los suyos, despiertos mientras se mueve
if (estado == 1 || estado == 2)
    for (var i = 0; i < array_length(bloq); i++) instance_activate_object(bloq[i])
