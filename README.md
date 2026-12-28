# SMMWE Web

**Super Mario Maker: World Engine** en el navegador. Es una versión web (HTML5) basada en
[OpenWE](https://github.com/Sicraftails/SMM-WE-OpenWE), adaptada para verse y funcionar como
SMM:WE 3.6.0 V2, con su propio servidor online.

> Esto es un *fangame* hecho por fans y para fans: no está respaldado por Nintendo. Todas las imágenes,
> músicas y recursos de Mario son propiedad de Nintendo. El proyecto es gratuito y siempre lo será.

## Qué tiene

- **Editor de niveles** con los cuatro estilos (SMB, SMB3, SMW y NSMBU) y los temas del juego, incluida
  la fusión del champiñón con la flor de fuego.
- **Guardabot** para guardar, jugar y editar tus niveles en el navegador, e **importar** archivos `.swe`
  (también los de SMM:WE 3.5.1 y 3.6.0 V2).
- **Niveles Mundiales** online:
  - Prometedores, Populares, Novedades y búsqueda con filtros (estilo, tema, dificultad, tiempo,
    historial, reacción, idioma y prometedores).
  - Votos ¡Genial! / ¡Así no!, reportes, descargas y clasificaciones.
- **Desafío de Mario Sin Fin** en cuatro dificultades:
  - Las vidas y la partida se guardan, y después de un Game Over empiezas por otro nivel.
  - Hay récords por dificultad.
- **Cuentas** con usuario y contraseña. Tras 5 intentos fallidos de inicio de sesión hay que esperar
  5 minutos.

## Jugar online desde el SMM:WE 3.5.1 original

El servidor de la web también funciona con el **SMM:WE 3.5.1 de escritorio**. Las cuentas y los niveles
son los mismos que en la web. Para conectarte:

1. En el juego, ve a **Ajustes** y pasa a la **página 2** con la flecha de arriba.
2. En **API IP Address**, pulsa **Manual** y luego **Set**.
3. Escribe esta dirección y acepta:

   ```
   https://smmwe-online.smmwe-online.workers.dev/
   ```

La web también se puede conectar a servidores hechos para la 3.5.1, desde **Ajustes > página 2 > Manual >
Set**. Si ese servidor pide un token, ponlo en la segunda ventana.

## Estructura

| Carpeta | Contenido |
|---|---|
| `SMM_WE.yyp`, `objects/`, `scripts/`, `sprites/`… | Proyecto de GameMaker (el juego) |
| `online-server/` | Servidor online: Cloudflare Worker + base de datos D1 |
| `extensions/WebImport/` | JavaScript de la web: importar `.swe` y la pantalla de carga |
| `tools/` | Script de compilación y parches que se aplican después |
| `WEB.md` | Detalles técnicos de la versión web y de lo que cambia respecto a escritorio |

## Compilar el juego

Necesitas **GameMaker LTS 2026** (runtime 2026.0.0.23) con el módulo HTML5, y **Python 3** para los parches
que se aplican después de compilar.

- **Desde GameMaker:** abre `SMM_WE.yyp`, elige el destino **HTML5** y pulsa **Run** o
  **Create Executable**.
- **Desde la línea de comandos**, en Git Bash:

  ```bash
  bash tools/build.sh
  ```

  Compila con Igor en `build/html5/` y aplica dos parches:
  - Pone una versión en las texturas y extensiones, para que el navegador no use copias viejas.
  - Corrige el redondeo de `image_index`.

  Las rutas de GameMaker están al principio del script; cámbialas si tu instalación es distinta.

El juego tiene que servirse por HTTP: abrir `index.html` con doble clic no funciona. Para probarlo en local
usa un servidor que aguante archivos grandes, por ejemplo el de Java:

```bash
jwebserver -p 8765 -b 127.0.0.1 -d build/html5
```

## El servidor online

Está en `online-server/` y funciona en el plan gratuito de Cloudflare.

1. Instala las dependencias:

   ```bash
   cd online-server
   npm install
   ```

2. Inicia sesión en Cloudflare:

   ```bash
   npx wrangler login
   ```

3. Crea la base de datos:

   ```bash
   npx wrangler d1 create smmwe
   ```

   Pon el `database_id` que te dé en `wrangler.toml`.

4. Crea las tablas:

   ```bash
   npx wrangler d1 execute smmwe --remote --file=schema.sql
   ```

5. Publica el servidor:

   ```bash
   npx wrangler deploy
   ```

La dirección del servidor que usa el juego está en `scripts/scr_online/scr_online.gml` (`ONLINE_URL`).

## Créditos

- **Super Mario Maker: World Engine**: Franyer Farías y todo su equipo (sonido, música y sprites); los
  créditos completos están dentro del juego.
- **OpenWE**: la base de código abierto de este proyecto.
- **Versión web**: ActerMario.

## Licencia

[GNU Affero General Public License 3.0](LICENSE), la misma que OpenWE. Si publicas una versión modificada
para que otros la jueguen por internet, tienes que ofrecer su código fuente.
