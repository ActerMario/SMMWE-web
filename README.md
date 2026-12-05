# SMMWE Web

**Super Mario Maker: World Engine** en el navegador. Es una versión web (HTML5) basada en
[OpenWE](https://github.com/Sicraftails/SMM-WE-OpenWE), adaptada para verse y funcionar como
SMM:WE 3.5.1, con su propio servidor online.

> Esto es un *fangame* hecho por fans y para fans: no está respaldado por Nintendo. Todas las imágenes,
> músicas y recursos de Mario son propiedad de Nintendo. El proyecto es gratuito y siempre lo será.

## Qué tiene

- **Editor de niveles** con los cuatro estilos (SMB, SMB3, SMW y NSMBU) y los temas del juego, incluida
  la fusión del champiñón con la flor de fuego.
- **Guardabot** para guardar, jugar y editar tus niveles en el navegador, e **importar** archivos `.swe`
  (también los de SMM:WE 3.5.1).
- **Niveles Mundiales** online:
  - Prometedores, Populares, Novedades y búsqueda con filtros (estilo, tema, dificultad, tiempo,
    historial, reacción, idioma y prometedores).
  - Votos ¡Genial! / ¡Así no!, reportes, descargas y clasificaciones.
- **Desafío de Mario Sin Fin** en cuatro dificultades:
  - Las vidas y la partida se guardan, y después de un Game Over empiezas por otro nivel.
  - Hay récords por dificultad.
- **Cuentas** con usuario y contraseña. Tras 5 intentos fallidos de inicio de sesión hay que esperar
  5 minutos.
- **Panel de administración** en `/admin`, con el mismo estilo pixelado del juego:
  - Resumen del online.
  - Gestión de niveles, con la estrella de Prometedor y la opción de borrarlos.
  - Reportes y usuarios, con bloqueo y administradores.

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

Para que una cuenta pueda entrar en el panel `/admin`, márcala como administradora una vez desde la base
de datos. Después, desde el propio panel, ya puedes hacer administradoras a otras cuentas.

```bash
npx wrangler d1 execute smmwe --remote --command "UPDATE users SET is_admin = 1 WHERE username = 'TU_USUARIO'"
```

Para regenerar los sprites y la fuente del panel a partir de los del juego, usa
`python tools/gen_admin_assets.py` (desde `online-server/`).

## Créditos

- **Super Mario Maker: World Engine**: Franyer Farías y todo su equipo (sonido, música y sprites); los
  créditos completos están dentro del juego.
- **OpenWE**: la base de código abierto de este proyecto.
- **Versión web**: ActerMario.

## Licencia

[GNU Affero General Public License 3.0](LICENSE), la misma que OpenWE. Si publicas una versión modificada
para que otros la jueguen por internet, tienes que ofrecer su código fuente.
