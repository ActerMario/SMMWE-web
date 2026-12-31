// Página del panel /admin con el aspecto de Niveles Mundiales de SMM:WE (sprites y fuente del juego,
// pixelados). Los sprites y la fuente vienen de admin_assets.js (tools/gen_admin_assets.py).
import { ASSETS } from "./admin_assets.js";

export function adminPage() {
	return new Response(HTML, { headers: { "Content-Type": "text/html; charset=utf-8", "Cache-Control": "no-store" } });
}

const A = (n) => ASSETS[n].src;

const HTML = `<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex">
<title>Admin SMM:WE Online</title>
<link id="icono" rel="icon" type="image/png">
<style>
@font-face { font-family: "SMMWE"; src: url(${ASSETS.fuente}) format("truetype"); }
:root {
  --teal: #009784; --teal-claro: #90f0e5; --teal-oscuro: #006b5d; --navy: #00193a;
  --crema: #fefcee; --granate: #590f10; --amarillo: #f9c300; --gris: #aab0b8; --rojo: #e8202a; --blanco: #fff;
  --e: 2px; /* tamaño de un píxel del juego */
}
* { box-sizing: border-box; }
html, body { margin: 0; }
body {
  background: var(--teal) url(${A("bg_nivelesmundiales")}) repeat; background-size: 100px 80px;
  font-family: "SMMWE", monospace; font-size: 26px; line-height: 1.15; color: var(--granate);
  image-rendering: pixelated; -webkit-font-smoothing: none; font-smooth: never; min-height: 100vh;
}
img, .spr { image-rendering: pixelated; }
/* El cursor del juego (spr_cursor_* del personaje de la cuenta) en toda la página */
*, *::before, *::after { cursor: var(--cursor, auto) !important; }
.spr { display: inline-block; background-repeat: no-repeat; vertical-align: middle; flex: none; }
/* Recorte de esquinas de un píxel, como los botones y fichas del juego */
.px { clip-path: polygon(0 var(--e), var(--e) var(--e), var(--e) 0, calc(100% - var(--e)) 0, calc(100% - var(--e)) var(--e), 100% var(--e), 100% calc(100% - var(--e)), calc(100% - var(--e)) calc(100% - var(--e)), calc(100% - var(--e)) 100%, var(--e) 100%, var(--e) calc(100% - var(--e)), 0 calc(100% - var(--e))); }

header { position: relative; height: 96px; background: var(--navy) url(${A("spr_nm_bg")}) repeat-x; background-size: 768px 96px; overflow: hidden; display: flex; align-items: center; gap: 14px; padding: 0 16px; }
header .planeta { position: absolute; pointer-events: none; }
header h1 { margin: 0; font-weight: normal; font-size: 32px; color: var(--blanco); flex: 1; position: relative; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
#robot { position: absolute; left: 50%; top: 22px; width: 64px; height: 64px; animation: gira 4.5s linear infinite, flota 2.5s ease-in-out infinite; }
@keyframes gira { to { rotate: -360deg; } }
@keyframes flota { 50% { translate: 0 6px; } }
#quien { color: var(--blanco); position: relative; font-size: 22px; }

nav { display: flex; background: var(--teal-oscuro); box-shadow: 0 6px 0 rgba(0,0,0,.18); }
.tab { flex: 1; border: 0; margin: 0 2px; padding: 8px 4px 6px; font: inherit; font-size: 26px; cursor: pointer; background: var(--teal-claro); color: var(--teal); }
.tab.on { background: var(--teal); color: var(--blanco); }
.tab:hover:not(.on) { filter: brightness(1.06); }

main { max-width: 1100px; margin: 0 auto; padding: 22px 16px 40px; }
.caja { background: var(--crema); padding: 16px 18px; }
.titulo { color: var(--blanco); font-size: 26px; margin: 4px 0 10px; text-shadow: 0 var(--e) 0 rgba(0,0,0,.25); }

.btn { border: 0; font: inherit; font-size: 22px; padding: 6px 16px 4px; cursor: pointer; background: var(--amarillo); color: var(--granate); box-shadow: inset 0 calc(-1 * var(--e) * 2) 0 rgba(0,0,0,.12); }
.btn:hover { background: var(--granate); color: var(--blanco); }
.btn.malo { background: var(--granate); color: var(--blanco); }
.btn.malo:hover { background: var(--rojo); }
.btn.blanco { background: var(--blanco); }
.btn.blanco:hover { background: var(--granate); }
.sprbtn { border: 0; padding: 0; background-color: transparent; cursor: pointer; width: 42px; height: 42px; background-size: auto 42px; }
.sprbtn:hover { outline: var(--e) solid var(--amarillo); outline-offset: 2px; }
input, select { font: inherit; font-size: 22px; padding: 6px 10px 4px; border: 0; background: var(--blanco); color: #000; width: 100%; outline: none; }
input:focus, select:focus { box-shadow: inset 0 0 0 var(--e) var(--amarillo); }

#login { max-width: 420px; margin: 50px auto; display: grid; gap: 12px; text-align: center; }
#login .spr { margin: 0 auto; }
.nota { font-size: 18px; color: #8b5a5a; }
.err { color: var(--rojo); min-height: 1.1em; font-size: 20px; }

.stats { display: grid; grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); gap: 12px; }
.stat { background: var(--crema); padding: 12px 14px 10px; display: flex; gap: 12px; align-items: center; }
.stat b { font-weight: normal; font-size: 36px; display: block; line-height: 1; }
.stat span { font-size: 18px; }

.barra { display: flex; gap: 10px; margin-bottom: 14px; flex-wrap: wrap; }
.barra input { flex: 1; min-width: 180px; width: auto; }
.barra select { width: auto; }
/* Selector con flechas, como los filtros de la Búsqueda del juego (spr_sid_button_arrow + recuadro blanco) */
.selector { display: flex; align-items: center; gap: 2px; }
.selector span { background: var(--blanco); color: #000; min-width: 190px; text-align: center; padding: 6px 10px 4px; font-size: 22px; }
.flecha { border: 0; padding: 0; width: 32px; height: 36px; background-color: transparent; background-size: 64px 36px; background-position: -32px 0; }
.flecha:disabled { background-position: 0 0; }
.flecha.der { transform: scaleX(-1); }

.fichas { display: grid; gap: 12px; }
.ficha { background: var(--crema); display: grid; grid-template-columns: 148px 1fr auto; gap: 14px; padding: 4px; align-items: stretch; }
.mini { position: relative; width: 148px; height: 102px; }
.mini .img { position: absolute; left: 0; top: 26px; }
.mini .estilo { position: absolute; left: 0; top: 0; }
.mini .fecha { position: absolute; left: 0; right: 0; bottom: 0; background: rgba(40,40,110,.75); color: var(--blanco); font-size: 18px; padding: 1px 6px 0; }
.datos { display: grid; align-content: center; gap: 4px; min-width: 0; padding: 4px 0; }
.nombre { font-size: 26px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.fila { display: flex; gap: 16px; flex-wrap: wrap; align-items: center; font-size: 22px; }
.fila > span { display: inline-flex; gap: 6px; align-items: center; }
.code { color: #8b5a5a; font-size: 20px; }
.acciones { display: flex; gap: 8px; align-items: center; padding-right: 10px; }
.etiqueta { background: var(--granate); color: var(--blanco); padding: 1px 8px 0; font-size: 18px; }
.etiqueta.ok { background: var(--teal); } .etiqueta.am { background: var(--amarillo); color: var(--granate); } .etiqueta.gris { background: var(--gris); color: var(--blanco); }

.persona { background: var(--crema); display: flex; gap: 14px; align-items: center; padding: 8px 12px; flex-wrap: wrap; }
.persona .nombre { flex: 1; min-width: 140px; }

.paginas { display: flex; gap: 8px; align-items: center; justify-content: flex-end; margin-top: 14px; color: var(--blanco); font-size: 22px; }
.vacio { color: var(--blanco); font-size: 24px; text-align: center; padding: 30px; }
.cargando { width: 60px; height: 60px; margin: 30px auto; animation: gira 1s steps(8) infinite; }
.hidden { display: none !important; }
/* Ventana de confirmación como obj_ventana_verificar del juego: fondo oscurecido, ventana blanca con
   franja amarilla arriba, la X para cerrar y el botón amarillo */
#ventana { position: fixed; inset: 0; background: rgba(0,0,0,.5); display: flex; align-items: center; justify-content: center; z-index: 90; padding: 16px; }
#ventana .caja { position: relative; width: 560px; max-width: 100%; padding: 46px 28px 26px; text-align: center; border-top: 18px solid var(--amarillo); }
#ventana .texto { white-space: pre-line; font-size: 24px; margin-bottom: 24px; }
#ventana .botones { display: flex; gap: 14px; justify-content: center; }
#ventana .botones .btn { min-width: 160px; }
#ventana .cerrar { position: absolute; right: 12px; top: 10px; width: 30px; height: 30px; border: 0; background: #000; color: #fff; font: inherit; font-size: 22px; line-height: 30px; padding: 0; }
#ventana .cerrar:hover { background: #3c3c3c; }
#ventana .caja { animation: aparece .25s steps(4) both; }
#ficha { position: fixed; inset: 0; background: rgba(0,0,0,.5); display: flex; align-items: center; justify-content: center; z-index: 80; padding: 16px; }
#ficha .caja { position: relative; width: 760px; max-width: 100%; max-height: calc(100vh - 32px); overflow: auto; padding: 40px 26px 24px; border-top: 18px solid var(--amarillo); animation: aparece .25s steps(4) both; }
#ficha .cerrar { position: absolute; right: 12px; top: 10px; width: 30px; height: 30px; border: 0; background: #000; color: #fff; font: inherit; font-size: 22px; line-height: 30px; padding: 0; }
#ficha .cerrar:hover { background: #3c3c3c; }
#ficha h2 { font: inherit; font-size: 28px; margin: 0 0 10px; }
#ficha h3 { font: inherit; font-size: 22px; margin: 18px 0 8px; color: var(--granate); }
#ficha .arriba { display: flex; gap: 22px; align-items: flex-start; flex-wrap: wrap; }
#ficha .pjgrande { background: var(--crema); padding: 10px 16px; image-rendering: pixelated; }
#ficha .datos { flex: 1; min-width: 240px; display: grid; grid-template-columns: auto 1fr; gap: 4px 14px; font-size: 20px; }
#ficha .datos b { font-weight: normal; color: var(--granate); }
#ficha .amigos { display: grid; grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); gap: 8px; }
#ficha .amigo { background: var(--crema); display: flex; gap: 10px; align-items: center; padding: 6px 10px; cursor: inherit; border: 0; font: inherit; text-align: left; }
#ficha .amigo:hover { background: #fff3c4; }
#ficha .amigo small { display: block; font-size: 15px; color: #777; }
canvas.busto { background: #fff; image-rendering: pixelated; flex: none; }
#bloqueos { position: fixed; inset: 0; background: rgba(0,0,0,.5); display: flex; align-items: center; justify-content: center; z-index: 80; padding: 16px; }
#bloqueos .caja { position: relative; width: 620px; max-width: 100%; max-height: calc(100vh - 32px); overflow: auto; padding: 40px 26px 24px; border-top: 18px solid var(--amarillo); animation: aparece .25s steps(4) both; }
#bloqueos .cerrar { position: absolute; right: 12px; top: 10px; width: 30px; height: 30px; border: 0; background: #000; color: #fff; font: inherit; font-size: 22px; line-height: 30px; padding: 0; }
#bloqueos .cerrar:hover { background: #3c3c3c; }
#bloqueos h2 { font: inherit; font-size: 28px; margin: 0 0 4px; }
#bloqueos h3 { font: inherit; font-size: 22px; margin: 16px 0 6px; color: var(--granate); }
#bloqueos .botones { display: flex; gap: 14px; justify-content: center; margin-top: 18px; }
#bloqueos .botones .btn { min-width: 160px; }
.opcion { display: flex; align-items: center; gap: 12px; font-size: 21px; padding: 6px 10px 4px; margin-bottom: 6px; cursor: pointer; background: var(--blanco); }
.opcion input { width: 20px; height: 20px; margin: 0; accent-color: var(--granate); cursor: pointer; }
.opcion.on { background: var(--granate); color: var(--blanco); }
.punto { display: inline-block; width: 10px; height: 10px; background: #2ecc40; margin-right: 6px; animation: parpadeo 1.2s steps(2) infinite; }
@keyframes parpadeo { 50% { opacity: .35; } }
#uonline.on { background: var(--teal); color: var(--blanco); }

/* ===== Animaciones (como en Niveles Mundiales) ===== */
/* Fondo de cabezas de Guardabot desplazándose en diagonal, como bg_nivelesmundiales en el juego */
body { animation: fondo 1.75s linear infinite; }
@keyframes fondo { to { background-position: -100px -80px; } }
/* Estrellitas que parpadean en la cabecera */
.estrellita { position: absolute; width: 10px; height: 10px; background-size: 20px 10px; opacity: .55; animation: parpadeo var(--d, 1.4s) steps(1) infinite; pointer-events: none; }
@keyframes parpadeo { 50% { background-position: -10px 0; } 75% { opacity: .15; } }
header .planeta { animation: planeta 7s ease-in-out infinite; }
header .planeta:nth-child(2) { animation-duration: 9s; animation-direction: reverse; }
@keyframes planeta { 50% { translate: 6px 4px; } }
/* Esquinas animadas al pasar el ratón (spr_nm_buttons_hover, igual que scr_anim_hover) */
#esquinas { position: fixed; pointer-events: none; z-index: 50; display: none; }
#esquinas i { position: absolute; width: 20px; height: 20px; background-size: 200px 20px; animation: esquina .55s steps(10) infinite; }
#esquinas i:nth-child(1) { left: -10px; top: -10px; }
#esquinas i:nth-child(2) { right: -10px; top: -10px; rotate: 90deg; }
#esquinas i:nth-child(3) { right: -10px; bottom: -10px; rotate: 180deg; }
#esquinas i:nth-child(4) { left: -10px; bottom: -10px; rotate: 270deg; }
@keyframes esquina { to { background-position: -200px 0; } }
/* Fundido a negro al cambiar de pantalla, como obj_persistent */
#fundido { position: fixed; inset: 0; background: #000; opacity: 0; pointer-events: none; z-index: 100; transition: opacity .16s steps(4); }
#fundido.on { opacity: 1; }
/* Las fichas entran desde la derecha una detrás de otra y se ensanchan al pasar el ratón */
.entra { animation: entra .32s steps(6) both; animation-delay: calc(var(--i, 0) * 45ms); }
@keyframes entra { from { opacity: 0; translate: 60px 0; } }
.ficha, .stat, .persona { transition: transform .12s steps(3); transform-origin: left center; }
.ficha:hover, .persona:hover { transform: scaleX(1.015); }
.stat:hover { transform: translateY(-4px); }
.stat:hover .spr { animation: salta .4s steps(4); }
@keyframes salta { 50% { translate: 0 -8px; } }
.btn:active, .sprbtn:active, .tab:active { translate: 0 var(--e); }
.pop { animation: pop .3s steps(5); }
@keyframes pop { 40% { scale: 1.35; } }
.tiembla { animation: tiembla .3s steps(6); }
@keyframes tiembla { 25% { translate: -8px 0; } 75% { translate: 8px 0; } }
#login { animation: aparece .35s steps(5) both; }
@keyframes aparece { from { scale: .6; opacity: 0; } }
#login .spr { animation: flota 2.5s ease-in-out infinite; }
.tab.on { animation: pestana .25s steps(3); }
@keyframes pestana { from { translate: 0 6px; } }
@media (prefers-reduced-motion: reduce) { *, *::before, *::after { animation: none !important; transition: none !important; } }

@media (max-width: 700px) {
  body { font-size: 20px; }
  .tab { font-size: 20px; }
  header h1 { font-size: 24px; }
  #robot { display: none; }
  .ficha { grid-template-columns: 1fr; }
  .acciones { padding: 0 6px 6px; }
}
</style>
</head>
<body>
<header>
  <span class="spr planeta" style="left:22%;top:6px;width:${ASSETS.spr_nm_planet_3.w * 2}px;height:${ASSETS.spr_nm_planet_3.h * 2}px;background-image:url(${A("spr_nm_planet_3")});background-size:100% 100%"></span>
  <span class="spr planeta" style="right:20%;top:-20px;width:${ASSETS.spr_nm_planet_1.w * 2}px;height:${ASSETS.spr_nm_planet_1.h * 2}px;background-image:url(${A("spr_nm_planet_1")});background-size:100% 100%;opacity:.6"></span>
  <span id="perfil" class="spr" style="width:52px;height:52px;background:url(${A("spr_nm_player")}) 0 0/208px 52px no-repeat, url(${A("spr_nm_profile")}) 0 0/52px 52px;position:relative"></span>
  <span id="perfil-robot" class="spr" style="width:52px;height:52px;background:url(${A("spr_nm_robot")}) center/40px 40px no-repeat, url(${A("spr_nm_profile")}) 0 0/52px 52px;position:relative"></span>
  <span class="spr" style="width:34px;height:30px;background-image:url(${A("spr_nm_mode_icon")});background-size:102px 30px;position:relative"></span>
  <h1>Panel de admin</h1>
  <span id="robot" class="spr" style="background-image:url(${A("spr_nm_robot")});background-size:100% 100%"></span>
  <span id="quien"></span>
  <button id="salir" class="btn px hidden">Salir</button>
</header>
<nav id="tabs" class="hidden">
  <button class="tab px on" data-t="resumen">Resumen</button>
  <button class="tab px" data-t="niveles">Niveles</button>
  <button class="tab px" data-t="reportes">Reportes</button>
  <button class="tab px" data-t="usuarios">Usuarios</button>
</nav>
<div id="esquinas"><i></i><i></i><i></i><i></i></div>
<div id="fundido"></div>
<div id="ventana" class="hidden"><div class="caja px"><button class="cerrar" id="vcerrar" title="Cerrar">×</button><div class="texto" id="vtexto"></div><input id="ventrada" class="px hidden" maxlength="120" style="width:100%;box-sizing:border-box;margin:4px 0 12px"><div class="botones"><button class="btn px" id="vsi">Sí</button><button class="btn blanco px" id="vno">No</button></div></div></div>
<div id="ficha" class="hidden"><div class="caja px"><button class="cerrar" id="fcerrar" title="Cerrar">×</button><div id="fcont"></div></div></div>
<div id="bloqueos" class="hidden"><div class="caja px"><button class="cerrar" id="bcerrar" title="Cerrar">×</button>
  <h2 id="btitulo"></h2><div class="nota">Marca lo que esta cuenta no podrá hacer</div><div id="blista"></div>
  <div class="botones"><button class="btn px" id="bguardar">Guardar</button><button class="btn blanco px" id="bcancelar">Cancelar</button></div></div></div>
<main>
  <form id="login" class="caja px">
    <span class="spr" style="width:96px;height:96px;background-image:url(${A("spr_nm_robot")});background-size:100% 100%"></span>
    <div style="font-size:30px">Iniciar sesión</div>
    <div class="nota">Con tu cuenta del juego (tiene que ser administradora)</div>
    <input id="u" class="px" placeholder="Usuario" autocomplete="username" required>
    <input id="p" class="px" type="password" placeholder="Contraseña" autocomplete="current-password" required>
    <button class="btn px" type="submit">Entrar</button>
    <div id="lerr" class="err"></div>
  </form>

  <section id="resumen" class="hidden"><div class="titulo">Resumen del online</div><div class="stats" id="stats"></div></section>

  <section id="niveles" class="hidden">
    <div class="barra">
      <input id="nq" class="px" placeholder="Nombre, código o creador">
      <div class="selector"><button id="nfi" class="flecha" title="Anterior"></button><span id="nftxt" class="px">Todos</span><button id="nfd" class="flecha der" title="Siguiente"></button></div>
      <input type="hidden" id="nf" value="">
      <button id="nb" class="btn px">Buscar</button>
    </div>
    <div class="fichas" id="nt"></div>
    <div class="paginas"><button id="np" class="btn px">◀</button><span id="npg"></span><button id="nn" class="btn px">▶</button></div>
  </section>

  <section id="reportes" class="hidden"><div class="titulo">Reportes</div><div class="fichas" id="rt"></div></section>

  <section id="usuarios" class="hidden">
    <div class="barra"><input id="uq" class="px" placeholder="Usuario"><button id="uonline" class="btn blanco px">Jugando ahora</button><button id="ub" class="btn px">Buscar</button></div>
    <div class="fichas" id="ut"></div>
    <div class="paginas"><button id="up" class="btn px">◀</button><span id="upg"></span><button id="un" class="btn px">▶</button></div>
  </section>
</main>
<script>
const S = ${JSON.stringify(Object.fromEntries(Object.entries(ASSETS).filter(([k]) => k !== "fuente" && !k.startsWith("spr_nm_planet") && k !== "spr_nm_bg" && k !== "bg_nivelesmundiales")))};
const $ = (id) => document.getElementById(id);
// La sesión solo existe mientras la página está abierta (no se guarda): al cerrar o recargar hay que volver a entrar
let token = "";
try { sessionStorage.removeItem("admin_token"); } catch (e) {}
let nPage = 0, nPages = 1, uPage = 0, uPages = 1;
// Mi cuenta (con lo que tengo bloqueado en el panel)
let yo = { username: "", blocks: [] };
const puedo = (clave) => !(yo.blocks || []).includes(clave);
// Orden de las imágenes de spr_nm_card_image según el tema guardado (igual que online_theme_imagen del juego)
const TEMA_IMG = [0, 1, 3, 8, 9, 7, 6, 4, 5, 2, 10, 11, 12, 13, 14];
const ETIQUETAS = ["Tradicional", "Puzles", "Contrarreloj", "Autoavance", "Automatismos", "Corto pero intenso", "Competitivo", "Temático", "Música", "Artístico", "Habilidad", "Disparos", "Contra jefes", "En solitario", "Link"];

// Un fotograma de un sprite del juego, a escala _k
function spr(n, f = 0, k = 2, extra = "") {
  const s = S[n];
  return '<span class="spr" style="width:' + s.w * k + 'px;height:' + s.h * k + 'px;background-image:url(' + s.src + ');background-size:' + s.w * s.n * k + 'px ' + s.h * k + 'px;background-position:' + (-f * s.w * k) + 'px 0;' + extra + '"></span>';
}
const esc = (s) => String(s ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
const fecha = (t) => t ? new Date(t * 1000).toLocaleDateString("es-ES") : "—";
const fechaHora = (t) => t ? new Date(t * 1000).toLocaleString("es-ES", { dateStyle: "short", timeStyle: "short" }) : "—";
const cargando = '<div class="cargando spr" style="background-image:url(' + S.spr_load_image.src + ');background-size:' + S.spr_load_image.n * 60 + 'px 60px;background-position:-60px 0"></div>';

async function api(path, method = "GET", body) {
  const r = await fetch(path, { method, headers: { "Content-Type": "application/json", Authorization: "Bearer " + token }, body: body ? JSON.stringify(body) : undefined });
  const d = await r.json().catch(() => ({}));
  if (r.status === 401 || (r.status === 403 && (d.error === "no_eres_admin" || d.error === "cuenta_bloqueada"))) salir(d.error);
  if (!r.ok) throw new Error(String(d.error || "").startsWith("bloqueado_") ? "No tienes permiso para esto" : d.error || "error_" + r.status);
  return d;
}

function salir(motivo) {
  token = ""; ponerIcono(false); ponerCursor(0);
  ["tabs", "salir", "resumen", "niveles", "reportes", "usuarios"].forEach((i) => $(i).classList.add("hidden"));
  $("login").classList.remove("hidden"); $("quien").textContent = "";
  $("perfil").classList.add("hidden"); $("perfil-robot").classList.remove("hidden");
  if (motivo) $("lerr").textContent = motivo === "no_eres_admin" ? "Esa cuenta no es administradora" : motivo === "cuenta_bloqueada" ? "Esa cuenta está bloqueada" : "Sesión cerrada";
}

async function entrar() {
  try {
    const me = await api("/api/me");
    if (!me.is_admin) return salir("no_eres_admin");
    $("login").classList.add("hidden"); $("tabs").classList.remove("hidden"); $("salir").classList.remove("hidden");
    $("quien").textContent = me.username;
    yo = me;
    // Pestañas que me han bloqueado
    [["niveles", "admin_niveles"], ["reportes", "admin_reportes"], ["usuarios", "admin_usuarios"]].forEach(([t, k]) =>
      document.querySelector('.tab[data-t="' + t + '"]').classList.toggle("hidden", !puedo(k)));
    $("perfil").classList.remove("hidden"); $("perfil-robot").classList.add("hidden");
    personaje = -1; ponerPersonaje(me.character | 0);
    $("perfil").classList.remove("pop"); void $("perfil").offsetWidth; $("perfil").classList.add("pop");
    mostrar("resumen");
  } catch (e) { salir(); }
}

$("login").onsubmit = async (e) => {
  e.preventDefault(); $("lerr").textContent = "";
  try {
    const r = await fetch("/api/login", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ username: $("u").value, password: $("p").value }) });
    const d = await r.json();
    if (!r.ok) throw new Error(d.error === "demasiados_intentos" ? "espera:" + d.espera : d.error);
    token = d.token; $("p").value = ""; entrar();
  } catch (err) {
    $("lerr").textContent = err.message.startsWith("espera:") ? "Demasiados intentos. Espera " + Math.ceil(err.message.slice(7) / 60) + " min" : err.message === "credenciales_incorrectas" ? "Usuario o contraseña incorrectos" : err.message === "cuenta_bloqueada" ? "Esa cuenta está bloqueada" : "Error: " + err.message;
  }
};
$("salir").onclick = () => { api("/api/logout", "POST").catch(() => {}); salir(); };

let mostrar = function (t) {
  document.querySelectorAll(".tab").forEach((b) => b.classList.toggle("on", b.dataset.t === t));
  ["resumen", "niveles", "reportes", "usuarios"].forEach((i) => $(i).classList.toggle("hidden", i !== t));
  ({ resumen: cargarResumen, niveles: cargarNiveles, reportes: cargarReportes, usuarios: cargarUsuarios })[t]();
};
document.querySelectorAll(".tab").forEach((b) => b.onclick = () => mostrar(b.dataset.t));

async function cargarResumen() {
  $("stats").innerHTML = cargando;
  const s = await api("/api/admin/stats");
  // [dato, texto, icono de spr_nm_icons]
  const items = [["en_linea", "Jugando ahora", 4], ["usuarios", "Usuarios", 9], ["usuarios_semana", "Usuarios nuevos (7 días)", 9], ["sesiones_dia", "Inicios de sesión (24 h)", 4], ["bloqueados", "Cuentas bloqueadas", 10],
    ["niveles", "Niveles publicados", 5], ["niveles_semana", "Niveles nuevos (7 días)", 5], ["prometedores", "Prometedores", 8], ["jugadas", "Jugadores en total", 1],
    ["jugadas_dia", "Jugadas (24 h)", 1], ["niveles_reportados", "Niveles reportados", 2], ["reportes", "Reportes", 2]];
  $("stats").innerHTML = items.map(([k, t, i]) => '<div class="stat px">' + spr("spr_nm_icons", i, 4) + '<div><b>' + (s[k] ?? 0) + '</b><span>' + t + '</span></div></div>').join("");
}

function fichaNivel(l) {
  const etq = [l.tag1, l.tag2].filter((t) => t >= 0 && t < ETIQUETAS.length).map((t) => ETIQUETAS[t]).join(" · ") || "---";
  return '<div class="ficha px">' +
    '<div class="mini">' + spr("spr_nm_card_image", TEMA_IMG[Math.max(0, Math.min(14, l.theme))], 2, "position:absolute;left:0;top:26px") +
      spr("spr_carteles_small", Math.max(0, Math.min(5, l.style)), 2, "position:absolute;left:0;top:0") +
      '<div class="fecha">' + fecha(l.created_at) + '</div></div>' +
    '<div class="datos"><div class="nombre">' + (l.promising ? spr("spr_nm_icons", 8, 2, "margin-right:6px") : "") + (l.kaizo ? spr("spr_nm_icons", 12, 2, "margin-right:6px") : "") + esc(l.name) + '</div>' +
      '<div class="fila"><span>' + spr("spr_nm_icons", 0) + l.likes + '</span><span>' + spr("spr_nm_icons", 6) + l.boos + '</span><span>' + spr("spr_nm_icons", 1) + l.plays + '</span><span>' + spr("spr_nm_icons", 7) + l.clears + '</span>' +
      (l.reports ? '<span class="etiqueta">' + l.reports + ' reporte' + (l.reports > 1 ? 's' : '') + '</span>' : '') + '</div>' +
      '<div class="fila"><span>' + spr("spr_nm_icons", 3) + esc(etq) + '</span></div>' +
      '<div class="fila"><span class="code">' + esc(l.code) + '</span><span>por ' + esc(l.author) + '</span></div></div>' +
    '<div class="acciones">' + (!puedo("admin_prometedores") ? '' :
      '<button class="sprbtn" title="' + (l.promising ? 'Quitar de prometedores' : 'Añadir a prometedores') + '" data-star="' + esc(l.code) + '" data-v="' + (l.promising ? 0 : 1) + '" style="background-image:url(' + S.spr_nm_btn_star.src + ');background-size:84px 42px;background-position:' + (l.promising ? -42 : 0) + 'px 0"></button>' +
      '<button class="sprbtn" title="' + (l.kaizo ? 'Quitar de Kaizo' : 'Añadir a Kaizo') + '" data-kaizo="' + esc(l.code) + '" data-v="' + (l.kaizo ? 0 : 1) + '" style="background-image:url(' + S.spr_nm_btn_kaizo.src + ');background-size:84px 42px;background-position:' + (l.kaizo ? -42 : 0) + 'px 0"></button>') + (!puedo("admin_borrar") ? '' :
      '<button class="sprbtn" title="Borrar nivel" data-del="' + esc(l.code) + '" style="background-image:url(' + S.spr_nm_btn_delete.src + ');background-size:126px 42px"></button>') +
    '</div></div>';
}

async function cargarNiveles() {
  $("nt").innerHTML = cargando;
  const d = await api("/api/admin/levels?" + new URLSearchParams({ page: nPage, q: $("nq").value, filter: $("nf").value }));
  nPages = d.pages; $("npg").textContent = (d.page + 1) + " / " + d.pages + "  ·  " + d.total + " niveles";
  $("nt").innerHTML = d.levels.map(fichaNivel).join("") || '<div class="vacio">No se encontraron niveles</div>';
}
$("nb").onclick = () => { nPage = 0; cargarNiveles(); };
$("nq").onkeydown = (e) => { if (e.key === "Enter") $("nb").click(); };
// Ventana de confirmación del juego en vez de confirm()/alert() del navegador.
// Devuelve una promesa con true si se pulsa Sí; con soloAviso sale un único botón "Vale".
// Como confirmar, pero pidiendo un texto: devuelve lo escrito (o null si se cancela)
async function pedirTexto(texto, ayuda) {
  $("ventrada").value = ""; $("ventrada").placeholder = ayuda || ""; $("ventrada").classList.remove("hidden");
  setTimeout(() => $("ventrada").focus(), 0);
  const ok = await confirmar(texto, false, "Enviar");
  $("ventrada").classList.add("hidden");
  const t = $("ventrada").value.trim();
  return ok && t ? t : null;
}
// En qué menú del juego está (lo que manda el juego: "sala/pantalla")
const MENUS = { rm_title: "Título", rm_course_world: "Niveles mundiales", rm_editor: "Editor", rm_guardabot_play: "Jugando un nivel",
  rm_guardabot: "Guardabot", rm_credito: "Créditos", rm_gameover: "Game over", rm_intro: "Cargando", rm_logo: "Cargando" };
const SUBMENUS = { lista: "explorando niveles", busqueda: "buscando niveles", detalle: "viendo un nivel", clasif: "clasificaciones",
  sinfin: "Mario sin fin", multi: "multijugador", mj_local: "multijugador local", mj_niveles: "multijugador local",
  red: "multijugador en red", red_buscar: "buscando salas", red_busca: "partida rápida", red_sala: "en una sala",
  red_presenta: "empezando partida", mj: "multijugador local", prueba: "probando su nivel" };
function menuTxt(m) {
  if (!m) return "";
  const [sala, sub] = String(m).split("/");
  const a = MENUS[sala] || sala, b = sub ? (SUBMENUS[sub] || "") : "";
  return b ? a + " · " + b : a;
}
function confirmar(texto, soloAviso, textoSi) {
  return new Promise((resolver) => {
    $("vtexto").textContent = texto;
    $("vsi").textContent = textoSi || (soloAviso ? "Vale" : "Sí");
    $("vno").textContent = textoSi ? "Cancelar" : "No";
    $("vno").classList.toggle("hidden", !!soloAviso);
    $("ventana").classList.remove("hidden");
    const caja = $("ventana").querySelector(".caja");
    caja.style.animation = "none"; void caja.offsetWidth; caja.style.animation = "";
    const fin = (v) => { $("ventana").classList.add("hidden"); removeEventListener("keydown", tecla); resolver(v); };
    const tecla = (e) => { if (e.key === "Escape") fin(false); else if (e.key === "Enter") { e.preventDefault(); fin(true); } };
    addEventListener("keydown", tecla);
    $("vsi").onclick = () => fin(true);
    $("vno").onclick = $("vcerrar").onclick = () => fin(false);
    $("ventana").onclick = (e) => { if (e.target === $("ventana")) fin(false); };
    if ($("ventrada").classList.contains("hidden")) $("vsi").focus();
  });
}

// Filtro de niveles con flechas (Todos / Prometedores / Reportados); en los extremos la flecha se apaga
const FILTROS = [["", "Todos"], ["promising", "Prometedores"], ["kaizo", "Kaizo"], ["reported", "Reportados"]];
function ponerFiltro(i) {
  i = Math.max(0, Math.min(FILTROS.length - 1, i));
  $("nf").value = FILTROS[i][0]; $("nftxt").textContent = FILTROS[i][1];
  $("nfi").disabled = (i === 0); $("nfd").disabled = (i === FILTROS.length - 1);
}
["nfi", "nfd"].forEach((id) => $(id).style.backgroundImage = "url(" + S.spr_sid_button_arrow.src + ")");
ponerFiltro(0);
const cambiarFiltro = (d) => { ponerFiltro(FILTROS.findIndex((f) => f[0] === $("nf").value) + d); $("nb").click(); };
$("nfi").onclick = () => cambiarFiltro(-1);
$("nfd").onclick = () => cambiarFiltro(1);
$("np").onclick = () => { if (nPage > 0) { nPage--; cargarNiveles(); } };
$("nn").onclick = () => { if (nPage < nPages - 1) { nPage++; cargarNiveles(); } };

async function cargarReportes() {
  $("rt").innerHTML = cargando;
  const d = await api("/api/admin/reports");
  $("rt").innerHTML = d.reports.map((r) => '<div class="persona px">' + spr("spr_nm_icons", 2, 3) +
    '<div class="nombre">' + (r.name ? esc(r.name) : '<span class="code">(nivel borrado)</span>') + '<div class="fila"><span class="code">' + esc(r.code) + '</span>' + (r.author ? '<span>por ' + esc(r.author) + '</span>' : '') + '</div></div>' +
    '<span class="etiqueta">' + esc(r.motivo) + '</span><span style="font-size:18px">' + esc(r.reporter) + '<br>' + fechaHora(r.created_at) + '</span>' +
    '<button class="btn blanco px" data-clr="' + esc(r.code) + '">Descartar</button>' + (r.name && puedo("admin_borrar") ? '<button class="btn malo px" data-del="' + esc(r.code) + '">Borrar nivel</button>' : '') + '</div>').join("")
    || '<div class="vacio">No hay reportes de niveles</div>';
  // Comentarios reportados (sin la tabla nueva, no sale nada)
  const c = await api("/api/admin/comments").catch(() => null);
  if (!c || !c.comments.length) return;
  $("rt").innerHTML += c.comments.map((x) => '<div class="persona px">' + spr("spr_nm_icons", 2, 3) +
    '<div class="nombre">' + (x.type === 0 ? esc(x.body) : x.type === 1 ? '<canvas data-dib="' + esc(x.body) + '" width="320" height="180" style="width:160px;height:90px;background:#fff"></canvas>' : 'Sello ' + (Number(x.body) + 1)) +
    '<div class="fila"><span>Comentario de ' + esc(x.author) + ' en ' + esc(x.name || "") + '</span> <span class="code">' + esc(x.code) + '</span></div></div>' +
    '<span class="etiqueta">' + (x.reports | 0) + ' reporte' + (x.reports === 1 ? '' : 's') + '</span><span style="font-size:18px">' + fechaHora(x.created_at) + '</span>' +
    '<button class="btn blanco px" data-comok="' + (x.id | 0) + '">Descartar</button><button class="btn malo px" data-comdel="' + (x.id | 0) + '" data-code="' + esc(x.code) + '">Borrar</button></div>').join("");
  $("rt").querySelectorAll("canvas[data-dib]").forEach(pintarDibujo);
}
// Dibujo de un comentario: "!" + color + grosor + punto (4 letras) y después pasos de 2 letras (como com_dibujo_pinta en el juego)
const COM_COL = "#707070 #bebebe #e82020 #ff7820 #ffd000 #fff096 #90d820 #109038 #30d0c8 #50b8ff #1848d8 #8038c0 #ff80c0 #ffd0a8 #884818".split(" "), COM_GRO = [1.5, 3, 5.5, 10, 5, 10, 18];
function pintarDibujo(cv) {
  const g = cv.getContext("2d"), v = (t, i) => t.charCodeAt(i) - 35;
  g.lineCap = g.lineJoin = "round";
  cv.dataset.dib.split("!").slice(1).forEach((t) => {
    if (t.length < 6) return;
    let x = v(t, 2) * 92 + v(t, 3), y = v(t, 4) * 92 + v(t, 5);
    g.strokeStyle = COM_COL[v(t, 0)] || "#fff"; g.lineWidth = 2 * (COM_GRO[v(t, 1)] || 2);
    g.beginPath(); g.moveTo(x, y); g.lineTo(x + .1, y);
    for (let i = 6; i + 1 < t.length; i += 2) { x += t.charCodeAt(i) - 80; y += t.charCodeAt(i + 1) - 80; g.lineTo(x, y); }
    g.stroke();
  });
}

async function cargarUsuarios() {
  $("ut").innerHTML = cargando;
  const d = await api("/api/admin/users?" + new URLSearchParams({ page: uPage, q: $("uq").value, online: $("uonline").classList.contains("on") ? 1 : 0 }));
  uPages = d.pages; $("upg").textContent = (d.page + 1) + " / " + d.pages + "  ·  " + d.total + " usuarios";
  $("ut").innerHTML = d.users.map((u) => '<div class="persona px"><canvas class="busto" data-fic="' + esc(u.username) + '" data-pj="' + (u.character | 0) + '" data-ropa="' + esc(u.outfit || "") + '" width="40" height="38" title="Ver su perfil"></canvas>' +
    '<div class="nombre">' + esc(u.username) + ' ' + (u.banned ? '<span class="etiqueta">Bloqueado</span>' : u.is_admin ? '<span class="etiqueta am">Admin</span>' : '<span class="etiqueta ok">Activo</span>') +
      (u.en_linea ? ' <span class="etiqueta ok"><span class="punto"></span>Jugando</span>' + (u.menu ? ' <span class="etiqueta gris">' + esc(menuTxt(u.menu)) + '</span>' : '') : '') +
      (u.blocks && u.blocks.length ? ' <span class="etiqueta gris">' + u.blocks.length + ' bloqueo' + (u.blocks.length > 1 ? 's' : '') + '</span>' : '') +
      '<div class="fila" style="font-size:18px"><span>Alta: ' + fecha(u.created_at) + '</span><span>' + (u.en_linea ? 'Conectado ahora' : 'Visto por última vez: ' + fechaHora(u.last_seen || u.last_login)) + '</span></div></div>' +
    '<div class="fila"><span>' + spr("spr_nm_icons", 5) + u.levels + '</span><span>' + spr("spr_nm_icons", 1) + u.played + '</span></div>' +
    '<button class="btn blanco px" data-fic="' + esc(u.username) + '">Perfil</button>' +
    '<button class="btn blanco px" data-ver="' + esc(u.username) + '">Sus niveles</button>' +
    (puedo("admin_mensajes") && u.username.toLowerCase() !== yo.username.toLowerCase() ? '<button class="btn blanco px" data-msg="' + esc(u.username) + '">Mensaje</button>' : '') +
    (u.protegida ? '<span class="etiqueta gris">Protegida</span>' : u.username.toLowerCase() === yo.username.toLowerCase() ? '' :
    (puedo("admin_bloqueos") ? '<button class="btn blanco px" data-blq="' + esc(u.username) + '">Bloqueos</button>' : '') +
    (puedo("admin_hacer_admin") ? '<button class="btn px" data-adm="' + esc(u.username) + '" data-v="' + (u.is_admin ? 0 : 1) + '">' + (u.is_admin ? 'Quitar admin' : 'Hacer admin') + '</button>' : '') +
    (puedo("admin_bloquear") ? '<button class="btn ' + (u.banned ? '' : 'malo ') + 'px" data-ban="' + esc(u.username) + '" data-v="' + (u.banned ? 0 : 1) + '">' + (u.banned ? 'Desbloquear' : 'Bloquear') + '</button>' : '')) + '</div>').join("")
    || '<div class="vacio">No se encontraron usuarios</div>';
  pintarBustos($("ut"));
}
$("ub").onclick = () => { uPage = 0; cargarUsuarios(); };
$("uonline").onclick = () => { $("uonline").classList.toggle("on"); $("ub").click(); };
$("uq").onkeydown = (e) => { if (e.key === "Enter") $("ub").click(); };
$("up").onclick = () => { if (uPage > 0) { uPage--; cargarUsuarios(); } };
$("un").onclick = () => { if (uPage < uPages - 1) { uPage++; cargarUsuarios(); } };

document.addEventListener("click", async (e) => {
  const b = e.target.closest("button, canvas[data-fic]"); if (!b) return;
  const d = b.dataset;
  try {
    if (d.kaizo) { await api("/api/admin/levels/" + d.kaizo + "/kaizo", "POST", { value: d.v === "1" }); cargarNiveles(); }
    if (d.star) { await api("/api/admin/levels/" + d.star + "/promising", "POST", { value: d.v === "1" }); cargarNiveles(); }
    else if (d.del && await confirmar("¿Borrar el nivel " + d.del + "?\\nNo se puede deshacer.")) { await api("/api/admin/levels/" + d.del, "DELETE"); $("reportes").classList.contains("hidden") ? cargarNiveles() : cargarReportes(); }
    else if (d.comok) { await api("/api/admin/comments/" + d.comok + "/report", "DELETE"); cargarReportes(); }
    else if (d.comdel && await confirmar("¿Borrar este comentario?\\nNo se puede deshacer.")) { await api("/api/admin/comments/" + d.comdel, "DELETE"); cargarReportes(); }
    else if (d.clr) { await api("/api/admin/reports/" + d.clr, "DELETE"); cargarReportes(); }
    else if (d.ban && await confirmar((d.v === "1" ? "¿Bloquear a " : "¿Desbloquear a ") + d.ban + "?")) { await api("/api/admin/users/" + d.ban + "/ban", "POST", { value: d.v === "1" }); cargarUsuarios(); }
    else if (d.adm && await confirmar((d.v === "1" ? "¿Hacer administrador a " : "¿Quitar administrador a ") + d.adm + "?")) {
      await api("/api/admin/users/" + d.adm + "/admin", "POST", { value: d.v === "1" }); cargarUsuarios();
      // Al hacerlo administrador se abren sus bloqueos, por si no debe poder hacerlo todo
      if (d.v === "1" && puedo("admin_bloqueos")) abrirBloqueos(d.adm);
    }
    else if (d.blq) abrirBloqueos(d.blq);
    else if (d.fic) abrirFicha(d.fic);
    else if (d.msg) {
      const t = await pedirTexto("Mensaje para " + d.msg + " (le sale arriba en la pantalla del juego, con tu nombre)", "Escribe el mensaje");
      if (t) { await api("/api/admin/users/" + d.msg + "/message", "POST", { texto: t }); confirmar("Enviado. Le llegará en unos segundos si está jugando (si no, al volver a entrar).", true); }
    }
    else if (d.ver) { $("nq").value = d.ver; ponerFiltro(0); nPage = 0; mostrar("niveles"); }
  } catch (err) { confirmar("Error: " + err.message, true); }
});

// Personaje personalizado de una cuenta, como lo dibuja el juego (dibujar_pj de obj_online_mundo): el
// personaje, la piel y la ropa teñidos, el estampado del pecho y los accesorios recortados por la camiseta
const IMG = {};
function img(n) { if (!IMG[n]) { IMG[n] = new Image(); IMG[n].src = S[n].src; } return IMG[n]; }
const PJ_SPR = ["spr_SMB_mario_big_idle", "spr_SMB_luigi_big_idle", "spr_SMB_toad_big_idle", "spr_SMB_toadette_big_idle"];
const precargaPj = Promise.all(PJ_SPR.concat(["spr_nm_piel", "spr_nm_ropa", "spr_nm_noentiendo", "spr_nm_mauricio", "spr_nm_fantasma", "spr_nm_carita", "spr_nm_icons", "spr_nm_recorte"])
  .map((n) => { const i = img(n); return i.complete ? 0 : new Promise((r) => { i.onload = i.onerror = r; }); }));
const NM_COLS = [[255,255,255],[228,24,24],[40,170,60],[40,100,230],[250,200,0],[250,120,20],[250,110,180],[140,60,200],[40,40,48],[245,245,245],[140,140,150],[130,80,40],[110,200,250]];
const NM_PIEL = [[255,183,98],[255,214,170],[232,160,100],[176,112,64],[112,68,38]];
const NM_CAM = [[140,115,24],[26,145,46],[255,255,255],[255,255,255]];
const NM_EST = [-1, 9, 8, 2, 10, 7, -2, -3, -4], NM_CHAPAS = [9, 8, 10, 7, 5, 2];
const NM_CEN = [[5,4],[5,4],[4.5,4],[4.5,4],[5,4],[6,4],[5,4],[4.5,4.5],[3.5,4.5],[5,4],[5,4],[3.5,4]];
const NM_MIN = [0,0,0,0,0,0,0,0,0,-20,-20,-20,0,0,-20,-20,-20,-20,-20,0,0,0,0], NM_MAX = [12,13,13,12,12,9,6,6,6,20,20,20,4,4,20,20,20,20,20,6,6,6,6];
const NM_TAM = [0.4, 0.55, 0.7, 0.85, 1, 1.15, 1.3];
const ORIGEN = { spr_nm_noentiendo: [60, 12], spr_nm_mauricio: [60, 29], spr_nm_fantasma: [24, 24], spr_nm_carita: [24, 24] };
const cl = (v, a, b) => Math.max(a, Math.min(b, v));
function ropaDe(s) {
  const r = [0,0,0,0,0,0,0,0,0,0,0,0,2,2,0,0,0,0,0,4,4,4,4];
  const p = String(s || "").split(",").map(Number);
  if ((p.length !== 20 && p.length !== 24) || p.some((v) => isNaN(v))) return [r, 0];
  for (let i = 0; i < 19; i++) r[i] = cl(p[i], NM_MIN[i], NM_MAX[i]);
  if (p.length > 20) for (let i = 19; i < 23; i++) r[i] = cl(p[i + 1], NM_MIN[i], NM_MAX[i]);
  return [r, cl(p[19], 0, 4)];
}
// Fotograma f de un sprite de 32x32 teñido como en GameMaker (el color multiplica)
function capa(g, n, f, col) {
  const s = S[n], c = document.createElement("canvas"); c.width = s.w; c.height = s.h;
  const t = c.getContext("2d");
  t.drawImage(img(n), f * s.w, 0, s.w, s.h, 0, 0, s.w, s.h);
  if (col) {
    t.globalCompositeOperation = "multiply"; t.fillStyle = "rgb(" + col.join(",") + ")"; t.fillRect(0, 0, s.w, s.h);
    t.globalCompositeOperation = "destination-in"; t.drawImage(img(n), f * s.w, 0, s.w, s.h, 0, 0, s.w, s.h);
  }
  g.drawImage(c, 0, 0);
}
function pjBase(pj, r, piel) {
  const c = document.createElement("canvas"); c.width = c.height = 32;
  const g = c.getContext("2d");
  capa(g, PJ_SPR[pj], 0);
  const cp = NM_PIEL[piel];
  if (piel > 0) capa(g, "spr_nm_piel", pj, cp);
  const cam = r[1] === 13 ? cp : (r[1] === 0 ? NM_CAM[pj] : NM_COLS[r[1]]);
  for (const k of [0, 1, 4]) if (r[k] > 0) capa(g, "spr_nm_ropa", k * 4 + pj, r[k] === 13 ? cp : NM_COLS[r[k]]);
  const peto = r[2], pant = r[3];
  if (peto === 13) {
    capa(g, "spr_nm_ropa", 8 + pj, cam);
    if (pj < 2) { g.fillStyle = "rgb(" + cam.join(",") + ")"; g.fillRect(13, 19, 1, 1); g.fillRect(18, 19, 1, 1); }
  } else if (peto > 0) capa(g, "spr_nm_ropa", 8 + pj, NM_COLS[peto]);
  if (pj < 2 && peto !== 13) { if (peto > 0) capa(g, "spr_nm_ropa", 12 + pj, NM_COLS[peto]); }
  else if (pant > 0) capa(g, "spr_nm_ropa", 12 + pj, NM_COLS[pant]);
  return c;
}
function elPos(pj, el, r) {
  const b = el === 0 ? (pj < 2 ? [16, 14.5] : [16, 19]) : (pj < 2 ? [[16, 17], [10, 16.5], [21, 16.5]] : [[16, 21.5], [10, 20], [22, 20]])[el - 1];
  const l = el === 0 ? (pj < 2 ? [-1, 4, -1, 1] : [-1, 3, -1, 1]) : (pj < 2 ? [[-4, 1, -3, 3], [-2, 2, -1, 1], [-2, 2, -1, 1]] : [[-1, 1, -2, 2], [-2, 2, -1, 1], [-2, 2, -1, 1]])[el - 1];
  const i = el === 0 ? [14, 15] : [8 + el, 15 + el];
  return [b[0] + cl(r[i[1]], l[2], l[3]), b[1] + cl(r[i[0]], l[0], l[1])];
}
const tamEl = (r, el) => NM_TAM[r[19 + el] ?? 4];
function dib(g, n, f, x, y, sx, sy, ang = 0) {
  const s = S[n], o = ORIGEN[n] || [0, 0];
  g.save(); g.translate(x, y); g.rotate(-ang * Math.PI / 180); g.scale(sx, sy);
  g.drawImage(img(n), f * s.w, 0, s.w, s.h, -o[0], -o[1], s.w, s.h); g.restore();
}
// Personaje entero a escala k, con su sombra; devuelve el lienzo (y dónde quedó el cuerpo, para recortar el busto)
function pjLienzo(pj, outfit, k) {
  pj = cl(pj | 0, 0, 3);
  const [r, piel] = ropaDe(outfit);
  const ex = k * (1 + (r[13] - 2) * 0.12), ey = k * (1 + (r[12] - 2) * 0.1);
  const W = Math.ceil(40 * k), y0 = Math.ceil(6.4 * k), H = y0 + Math.ceil(34 * k), x = W / 2;
  const c = document.createElement("canvas"); c.width = W; c.height = H;
  const g = c.getContext("2d"); g.imageSmoothingEnabled = false;
  g.fillStyle = "rgba(0,0,0,.18)"; g.beginPath(); g.ellipse(x, y0 + 31.75 * k, 7 * ex, 1.25 * k, 0, 0, 7); g.fill();
  const bx = x - 16 * ex, by = y0 + 32 * (k - ey);
  g.drawImage(pjBase(pj, r, piel), bx, by, 32 * ex, 32 * ey);
  if (r[5] > 0) {
    const p = elPos(pj, 0, r), e = NM_EST[r[5] - 1], t = tamEl(r, 0), px = bx + p[0] * ex, py = by + p[1] * ey;
    if (e === -1 || e === -2) dib(g, e === -1 ? "spr_nm_noentiendo" : "spr_nm_mauricio", 0, px, py, 10 * t * ex / 120, 10 * t * ey / 120);
    else if (e === -4) dib(g, "spr_nm_fantasma", new Date().getMonth() === 11 ? 1 : 0, px, py, 7 * t * ex / 48, 7 * t * ey / 48);
    else if (e === -3) dib(g, "spr_nm_carita", 0, px, py, 7 * t * ex / 48, 7 * t * ey / 48);
    else dib(g, "spr_nm_icons", e, px - NM_CEN[e][0] * 0.5 * t * ex, py - NM_CEN[e][1] * 0.5 * t * ey, 0.5 * t * ex, 0.5 * t * ey);
  }
  if (r[6] > 0 || r[7] > 0 || r[8] > 0) {
    const a = document.createElement("canvas"); a.width = a.height = 128;
    const ga = a.getContext("2d"); ga.imageSmoothingEnabled = false;
    for (let hu = 0; hu < 3; hu++) {
      if (r[6 + hu] <= 0) continue;
      const pp = elPos(pj, hu + 1, r), fr = NM_CHAPAS[r[6 + hu] - 1], ang = [0, 20, -20][hu], es = 0.32 * 4 * tamEl(r, hu + 1);
      const ox = NM_CEN[fr][0] * es, oy = NM_CEN[fr][1] * es, a1 = ang * Math.PI / 180, a2 = (ang - 90) * Math.PI / 180;
      const rx = ox * Math.cos(a1) + oy * Math.cos(a2), ry = -ox * Math.sin(a1) - oy * Math.sin(a2);
      dib(ga, "spr_nm_icons", fr, pp[0] * 4 - rx, pp[1] * 4 - ry, es, es, ang);
    }
    ga.globalCompositeOperation = "destination-out";
    ga.drawImage(img("spr_nm_recorte"), pj * 32, 0, 32, 32, 0, 0, 128, 128);
    g.drawImage(a, bx, by, 32 * ex, 32 * ey);
  }
  c.cuerpo = [bx, by, ex, ey, pj];
  return c;
}
// Busto (cabeza y pecho, como el icono del juego) en los <canvas class="busto"> de un contenedor
async function pintarBustos(cont) {
  await precargaPj;
  cont.querySelectorAll("canvas.busto").forEach((cv) => {
    const L = pjLienzo(cv.dataset.pj, cv.dataset.ropa, 2), [bx, by, ex, ey, pj] = L.cuerpo;
    const g = cv.getContext("2d"); g.imageSmoothingEnabled = false; g.clearRect(0, 0, cv.width, cv.height);
    g.drawImage(L, bx + 6 * ex, by + (pj < 2 ? 0 : 2) * ey, 20 * ex, 19 * ey, 0, 0, cv.width, cv.height);
  });
}
// Ficha de una cuenta: su personaje, sus números y sus amigos (pulsando un amigo se abre la suya)
async function abrirFicha(nombre) {
  $("ficha").classList.remove("hidden");
  $("fcont").innerHTML = cargando;
  const cerrar = () => $("ficha").classList.add("hidden");
  $("fcerrar").onclick = cerrar;
  $("ficha").onclick = (e) => { if (e.target === $("ficha")) cerrar(); };
  let d;
  try { d = await api("/api/admin/users/" + encodeURIComponent(nombre) + "/profile"); }
  catch (err) { $("fcont").innerHTML = '<div class="vacio">Error: ' + esc(err.message) + '</div>'; return; }
  const amigo = (a, txt) => '<button class="amigo px" data-fic="' + esc(a.name) + '"><canvas class="busto" data-pj="' + a.character + '" data-ropa="' + esc(a.outfit) + '" width="40" height="38"></canvas><span>' + esc(a.name) +
    (a.en_linea ? ' <span class="etiqueta ok"><span class="punto"></span>Jugando</span>' : '') + '<small>' + txt + ' ' + fecha(a.since) + '</small></span></button>';
  const lista = (t, arr, txt) => arr.length ? '<h3>' + t + ' (' + arr.length + ')</h3><div class="amigos">' + arr.map((a) => amigo(a, txt)).join("") + '</div>' : '';
  $("fcont").innerHTML = '<h2>' + esc(d.username) + ' ' + (d.banned ? '<span class="etiqueta">Bloqueado</span>' : d.is_admin ? '<span class="etiqueta am">Admin</span>' : '<span class="etiqueta ok">Activo</span>') +
      (d.en_linea ? ' <span class="etiqueta ok"><span class="punto"></span>Jugando</span>' + (d.menu ? ' <span class="etiqueta gris">' + esc(menuTxt(d.menu)) + '</span>' : '') : '') + '</h2>' +
    '<div class="arriba"><div class="pjgrande" id="fpj"></div><div class="datos">' +
      '<b>Personaje</b><span>' + ["Mario", "Luigi", "Toad", "Toadette"][cl(d.character, 0, 3)] + (d.outfit ? '' : ' (sin personalizar)') + '</span>' +
      '<b>ID de creador</b><span>' + esc(d.maker_id) + '</span>' +
      '<b>Alta</b><span>' + fecha(d.created_at) + '</span>' +
      '<b>Última vez</b><span>' + (d.en_linea ? 'Conectado ahora' : fechaHora(d.last_seen)) + '</span>' +
      '<b>Niveles subidos</b><span>' + d.uploaded + '</span>' +
      '<b>Me gusta</b><span>' + d.likes + '</span>' +
      '<b>Partidas en sus niveles</b><span>' + d.plays + '</span>' +
      '<b>Niveles jugados</b><span>' + d.played + '</span>' +
      '<b>Niveles superados</b><span>' + d.cleared + '</span>' +
      '<b>Amigos</b><span>' + d.amigos.length + '</span>' +
    '</div></div>' +
    (lista("Amigos", d.amigos, "Amigos desde el") || '<h3>Amigos</h3><div class="vacio">Todavía no tiene amigos</div>') +
    lista("Solicitudes que ha enviado", d.enviadas, "Enviada el") +
    lista("Solicitudes que ha recibido", d.recibidas, "Recibida el");
  await precargaPj;
  $("fpj").appendChild(pjLienzo(d.character, d.outfit, 5));
  pintarBustos($("fcont"));
}

// Ventana de bloqueos de una cuenta: lo del juego siempre y, si es administradora, lo del panel
async function abrirBloqueos(nombre) {
  const d = await api("/api/admin/users/" + encodeURIComponent(nombre) + "/blocks");
  const fila = ([k, t]) => '<label class="opcion' + (d.blocks.includes(k) ? ' on' : '') + '"><input type="checkbox" value="' + esc(k) + '"' + (d.blocks.includes(k) ? ' checked' : '') + '>' + esc(t) + '</label>';
  $("btitulo").textContent = "Bloqueos de " + d.username;
  $("blista").innerHTML = '<h3>En el juego</h3>' + d.juego.map(fila).join("") +
    (d.is_admin ? '<h3>Como administrador</h3>' + d.admin.map(fila).join("") : '');
  $("blista").querySelectorAll("input").forEach((i) => i.onchange = () => i.parentNode.classList.toggle("on", i.checked));
  $("bloqueos").classList.remove("hidden");
  const cerrar = () => $("bloqueos").classList.add("hidden");
  $("bcerrar").onclick = $("bcancelar").onclick = cerrar;
  $("bloqueos").onclick = (e) => { if (e.target === $("bloqueos")) cerrar(); };
  $("bguardar").onclick = async () => {
    // Si deja de ser administradora se guardan igual: vuelven a valer si se le da otra vez
    const marcados = [...$("blista").querySelectorAll("input:checked")].map((i) => i.value);
    const ocultos = d.is_admin ? [] : d.blocks.filter((k) => d.admin.some(([a]) => a === k));
    try { await api("/api/admin/users/" + encodeURIComponent(d.username) + "/blocks", "POST", { blocks: marcados.concat(ocultos) }); cerrar(); cargarUsuarios(); }
    catch (err) { confirmar("Error: " + err.message, true); }
  };
}

// Estrellitas de la cabecera
for (let i = 0; i < 7; i++) {
  const e = document.createElement("span");
  e.className = "estrellita";
  e.style.cssText = "left:" + (Math.random() * 100) + "%;top:" + (6 + Math.random() * 70) + "px;background-image:url(" + S.spr_nm_ministar.src + ");--d:" + (0.9 + Math.random() * 1.6).toFixed(2) + "s;animation-delay:-" + (Math.random() * 2).toFixed(2) + "s";
  document.querySelector("header").prepend(e);
}

// Esquinas al pasar el ratón por botones, pestañas y fichas
const esq = $("esquinas");
esq.querySelectorAll("i").forEach((i) => i.style.backgroundImage = "url(" + S.spr_nm_buttons_hover.src + ")");
let esqSobre = null;
function ponerEsquinas() {
  if (!esqSobre || !document.body.contains(esqSobre)) { esq.style.display = "none"; esqSobre = null; return; }
  const r = esqSobre.getBoundingClientRect();
  Object.assign(esq.style, { display: "block", left: r.left + "px", top: r.top + "px", width: r.width + "px", height: r.height + "px" });
}
document.addEventListener("mouseover", (e) => {
  const t = e.target.closest(".btn, .tab:not(.on), .sprbtn, .flecha:not(:disabled), .stat, .ficha, .persona, input, select");
  if (t !== esqSobre) { esqSobre = t; ponerEsquinas(); }
});
addEventListener("scroll", ponerEsquinas, true);
addEventListener("resize", ponerEsquinas);
setInterval(ponerEsquinas, 120);   // las fichas se mueven al entrar y al ensancharse

// Fundido a negro al cambiar de pestaña
const _mostrar = mostrar;
mostrar = (t) => {
  $("fundido").classList.add("on");
  setTimeout(() => { _mostrar(t); $("fundido").classList.remove("on"); }, 170);
};

// Entrada escalonada de fichas y contadores que suben al cargar
new MutationObserver((ms) => {
  for (const m of ms) {
    let i = 0;
    m.addedNodes.forEach((n) => {
      if (n.nodeType !== 1 || !n.matches(".ficha, .stat, .persona")) return;
      n.style.setProperty("--i", i++); n.classList.add("entra");
      n.querySelectorAll("b").forEach((b) => {
        const fin = parseInt(b.textContent, 10) || 0, ini = performance.now();
        if (!fin) return;
        const paso = (ahora) => { const f = Math.min(1, (ahora - ini) / 600); b.textContent = Math.round(fin * f); if (f < 1) requestAnimationFrame(paso); };
        requestAnimationFrame(paso);
      });
    });
  }
}).observe(document.querySelector("main"), { childList: true, subtree: true });

// Rebote de la estrella al marcar un prometedor y temblor si falla el inicio de sesión
document.addEventListener("click", (e) => { const b = e.target.closest(".sprbtn"); if (b) { b.classList.remove("pop"); void b.offsetWidth; b.classList.add("pop"); } }, true);
new MutationObserver(() => { if ($("lerr").textContent) { const f = $("login"); f.classList.remove("tiembla"); void f.offsetWidth; f.classList.add("tiembla"); } }).observe($("lerr"), { childList: true, characterData: true, subtree: true });

$("perfil").classList.add("hidden");

// Icono de la pestaña: el robot sin sesión y, con la sesión iniciada, el personaje que la cuenta tiene
// elegido en el juego (spr_nm_player: 0 Mario, 1 Luigi, 2 Toad, 3 Toadette), pixelados
let personaje = 0;
function ponerIcono(conSesion) {
  const s = conSesion ? S.spr_nm_player : S.spr_nm_robot, img = new Image();
  const f = conSesion ? personaje : 0;
  img.onload = () => {
    const c = document.createElement("canvas"); c.width = c.height = 64;
    const g = c.getContext("2d"); g.imageSmoothingEnabled = false;
    const k = Math.floor(64 / Math.max(s.w, s.h)), w = s.w * k, h = s.h * k;
    g.drawImage(img, f * s.w, 0, s.w, s.h, (64 - w) / 2, (64 - h) / 2, w, h);
    $("icono").href = c.toDataURL("image/png");
  };
  img.src = s.src;
}
ponerIcono(false);

// Cambia el personaje del perfil y del icono (con el rebote) si es distinto del que hay
function ponerCursor(n) {
  // Origen del sprite (4,4) dibujado en mouse - 1, al doble: la punta está en (10,10)
  document.documentElement.style.setProperty("--cursor", "url(" + S.cursores[n] + ") 10 10, auto");
}
ponerCursor(0);
function ponerPersonaje(n) {
  n = Math.max(0, Math.min(3, n | 0));
  if (n === personaje) return;
  personaje = n;
  ponerCursor(n);
  $("perfil").style.backgroundPosition = (-n * 52) + "px 0, 0 0";
  $("perfil").classList.remove("pop"); void $("perfil").offsetWidth; $("perfil").classList.add("pop");
  ponerIcono(true);
}
// Si se cambia de personaje en el juego, el panel lo ve en unos segundos
setInterval(async () => {
  if (!token || document.hidden) return;
  try { const me = await api("/api/me"); ponerPersonaje(me.character | 0); } catch (e) {}
}, 4000);
// Al cerrar la ventana se cierra también la sesión en el servidor
addEventListener("pagehide", () => {
  if (token) fetch("/api/logout", { method: "POST", keepalive: true, headers: { Authorization: "Bearer " + token } }).catch(() => {});
});
</script>
</body>
</html>`;
