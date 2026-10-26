/// @description Flecha / Enter: iniciar sesión o, en modo crear cuenta, registrarse
if (modo_registro)
    event_user(1)
else
    online_send_credentials(id, "/api/login")
