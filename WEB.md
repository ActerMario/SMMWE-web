# Versión web (HTML5)

## Compilar

1. Instala **GameMaker LTS 2026** (el proyecto ya está convertido a su formato) e inicia sesión.
2. Abre `SMM_WE.yyp`, elige el destino **HTML5** y descarga el módulo si lo pide.
3. **Run** para probar, o **Create Executable** para obtener `index.html` + `html5game/`.
4. Súbelo a cualquier hosting estático (GitHub Pages, itch.io, Netlify…). Tiene que servirse por HTTP; abrir `index.html` con doble clic no funciona.

Para probar en local, usa un servidor que aguante archivos grandes (algunas texturas pesan ~6 MB). En Windows, el `python -m http.server` de serie corta las respuestas grandes; el de Java funciona bien:

```
jwebserver -p 8766 -b 127.0.0.1 -d build/html5
```

## Qué cambia respecto a la versión de escritorio

- `IS_WEB` (en `scripts/scr_web`) detecta que se ejecuta en navegador; el comportamiento de escritorio no cambia.
- **Fuentes:** `font_add()` con TTF no dibuja nada con WebGL en HTML5, así que en web se usan `fnt_web_main` y `fnt_web_legacy`, generadas a partir de `fontcjk.ttf` y `font_as.ttf` (latín + los caracteres chinos que usan los textos del juego).
- **Guardado:** niveles y ajustes van al `localStorage` del navegador (carpeta virtual `Niveles/`). Como `file_find_*` no existe en HTML5, Guardabot usa un índice (`levels_index.txt`).
- **Pantalla:** el lienzo se ajusta a la ventana manteniendo 16:9 (`web_fit_window`) y se oculta el cursor del sistema.
- **Fondos:** las capas `Compatibility_Background_*` se adelantan un paso sobre `Compatibility_Colour`, que en HTML5 las tapaba.
- **Enlaces** externos se abren en otra pestaña.
- Desactivado en web: Discord Rich Presence (NekoPresence), permisos de Android y `network_resolve`.
- **Ajustes, página 2** (flecha de la cabecera, como en 3.5.1): texturas personalizadas (aún no funcionan en web), IP de la API (Auto./Manual, se guarda en `api.ini`) y Unlock FPS.
- **Servidor compatible con el SMM:WE 3.5.1 original:** el worker de `online-server/` también entiende el protocolo del juego original (`online/user/login`, `stages/detailed_search`, `stage/upload`, `stage/<id>/...`). En el 3.5.1 de escritorio: Ajustes > página 2 > API IP Address > Manual > Set, y se pone `https://smmwe-online.smmwe-online.workers.dev/`. Las cuentas y los niveles son los mismos que en la web.
- **Servidores hechos para el 3.5.1 desde la web:** en Ajustes > página 2 > Manual > Set se pone la dirección de ese servidor (y, si lo pide, un token que pone el propio jugador; la web no trae ninguno). Como esos servidores no tienen CORS, la web habla con el worker con la cabecera `X-Servidor` y el worker traduce cada petición al protocolo del 3.5.1 (`online-server/src/puente.js`). Al cambiar de servidor se cierra la sesión.
- Menú de inicio: botón **Borrar datos** (papelera junto a las redes sociales) con confirmación; borra ajustes, progreso y niveles y reinicia.

## Limitaciones conocidas

- Los niveles viven en el navegador: borrar los datos del sitio los elimina (se pueden importar `.swe` desde Guardabot).
- El online (Niveles Mundiales, Desafío de Mario Sin Fin y cuentas) está en `online-server/`.
- Textos en chino: solo están los caracteres que ya usa el juego.
