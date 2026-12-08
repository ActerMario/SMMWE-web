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
- **Distorsión de los fondos NSMBU** (agua, castillo, desierto y volcán): en la 3.5.1 es la capa de efectos `lfx` con `_filter_distort`. En web la hace el shader `sh_lfx` con la textura `ef_warp`: dos capas creadas por código (`scr_lfx_capas`) dibujan los fondos en una superficie y la pintan distorsionada. Solo con el efecto de estrella activado, como en la 3.5.1.
- **Sonidos** (`tools/fix_audio_stream.py`): los sonidos cortos se guardan descodificados en caché, y si un sonido se para mientras aún se descarga, ya no se mete en el canal de otro ni lo corta al acabar.
- **Enlaces** externos se abren en otra pestaña.
- Desactivado en web: Discord Rich Presence (NekoPresence), permisos de Android y `network_resolve`.
- **Ajustes, página 2** (flecha de la cabecera, como en 3.5.1): texturas personalizadas (ver abajo), IP de la API (Auto./Manual, se guarda en `api.ini`) y Unlock FPS.
- **Servidor compatible con el SMM:WE 3.5.1 original:** el worker de `online-server/` también entiende el protocolo del juego original (`online/user/login`, `stages/detailed_search`, `stage/upload`, `stage/<id>/...`). En el 3.5.1 de escritorio: Ajustes > página 2 > API IP Address > Manual > Set, y se pone `https://smmwe-online.smmwe-online.workers.dev/`. Las cuentas y los niveles son los mismos que en la web.
- **Servidores hechos para el 3.5.1 desde la web:** en Ajustes > página 2 > Manual > Set se pone la dirección de ese servidor (y, si lo pide, un token que pone el propio jugador; la web no trae ninguno). Como esos servidores no tienen CORS, la web habla con el worker con la cabecera `X-Servidor` y el worker traduce cada petición al protocolo del 3.5.1 (`online-server/src/puente.js`). Al cambiar de servidor se cierra la sesión.
- Menú de inicio: botón **Borrar datos** (papelera junto a las redes sociales) con confirmación; borra ajustes, progreso y niveles y reinicia.

## Multijugador (1.2.0, no existe en la 3.5.1)

En Niveles Mundiales > Multijugador (`scripts/scr_multijugador`, `obj_mj_control`):

- **Local:** hasta 4 jugadores en el mismo navegador, cada uno con su mando o con el teclado. Hay un `obj_mario` por jugador: `web_mj_instalar()` (`extensions/WebImport/web_import.js`) cambia cada `obj_mario.algo` por el Mario que toca, y los controles del juego se leen con `mj_k`/`mj_kp`/`mj_kr`. Si alguien se sale de la pantalla, se divide en dos.
- **En red:** salas con código o partida rápida en el Durable Object de `online-server/src/salas.js`. Funciona por *lockstep*: cada navegador simula el nivel entero y solo se mandan los botones de cada fotograma (por WebRTC directo y, si no se puede, por el servidor). Todo lo que afecta a la partida tiene que ser igual en todos los navegadores: misma semilla, el reloj cuenta fotogramas y la cámara de la lógica es la misma para todos. Solo se mueve la cámara con la que se dibuja (Pre-Draw/Post-Draw), para que cada uno vea a su personaje. A los demás se les ve con un indicador en el borde.
- Al empezar, hay cuenta atrás con una barrera que no se puede pasar. Si uno se va, su Mario desaparece en el mismo fotograma en todos los navegadores. La pausa en red no congela el juego (los demás siguen jugando) y mientras está abierta tus botones no cuentan.

## Limitaciones conocidas

- Los niveles viven en el navegador: borrar los datos del sitio los elimina (se pueden importar `.swe` desde Guardabot).
- El online (Niveles Mundiales, Desafío de Mario Sin Fin y cuentas) está en `online-server/`.
- Textos en chino: solo están los caracteres que ya usa el juego.

## Texturas personalizadas

En Ajustes, página 2, se elige un `.zip` (o varios `.png`/`.ogg`/`.ini`) con el mismo formato que la 3.5.1: `spr_nombre_StripN.png`, `bg_nombre_stripN.png` y `snd_nombre.ogg`. Se guardan en el navegador y se cargan al abrir el juego.

Por defecto, si la imagen del pack mide lo mismo que la original, el sprite conserva su hitbox original. Si mide distinto, en botones y demás interfaz la zona de clic sigue al dibujo de cada fotograma (un fotograma vacío no se pulsa), y en el resto se usa la caja de la imagen nueva. Si dos imágenes van al mismo sprite (`_Strip4` y `_Strip5`), se usa la de más fotogramas. El pack puede cambiarlo en `texture_config.ini`:

```ini
[Texts]
SettingsMenuColor="89,15,16"   ; colores de texto (también OnlineLevelsColor, PanelCircleColor, MainMenuColorDeselected, MainMenuColorSelected)

[Hitbox]
spr_we=imagen                  ; la caja de la imagen nueva (también: original, dibujo)
spr_social=0,0,15,15           ; hitbox a mano: izquierda,arriba,derecha,abajo (píxeles del sprite)

[obj_settings_button]          ; cualquier objeto, por su nombre
x=20                           ; posición fija en la pantalla
y=40
dx=10                          ; o mover desde donde aparece
dy=-5
visible=0                      ; ocultar (deja de pulsarse, salvo click=1)
click=0                        ; que no se pueda pulsar
caja=-5,-5,30,30               ; zona de clic respecto al origen del objeto
```
