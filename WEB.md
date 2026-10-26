# Versión web (HTML5)

## Compilar

1. Instala **GameMaker IDE 2023.11.1.129** (la versión con la que está guardado el proyecto).
2. Abre `SMM_WE.yyp`.
3. En el selector de target elige **HTML5** → *Default* y descarga el runtime si lo pide.
4. **Run** para probar en el navegador, o **Create Executable** → *Package as Zip* para obtener la carpeta `html5game` + `index.html`.
5. Sube el contenido a cualquier hosting estático (GitHub Pages, itch.io, Netlify…). Tiene que servirse por HTTP; abrir `index.html` con doble clic no funciona.

## Qué cambia respecto a la versión de escritorio

- `IS_WEB` (en `scripts/scr_web`) detecta que se ejecuta en navegador.
- Los niveles y ajustes se guardan en el `localStorage` del navegador (carpeta virtual `Niveles/`).
- Como `file_find_*` no existe en HTML5, Guardabot lista los niveles a partir de un índice (`levels_index.txt`) que se actualiza al guardar y borrar.
- Discord Rich Presence (NekoPresence), los permisos de Android y `network_resolve` se desactivan en web.

## Limitaciones conocidas

- Los niveles viven en el navegador: borrar los datos del sitio los elimina y no se pueden importar ni exportar `.swe` todavía.
- Rendimiento: el runner HTML5 es más lento que el de escritorio; si va justo, prueba el target **GX.games** (WebAssembly).
