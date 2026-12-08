// En red: al cambiar de sala (entrar al nivel o reiniciarlo) todos usan la misma semilla, para que
// lo aleatorio salga igual en todos los navegadores
if (global.mp_red) random_set_seed(global.mp_semilla)
