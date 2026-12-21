// La barra lateral según el curso que se lee (ADR-0059 de forja-skills): primero ese curso, abierto; luego los que
// conviene hacer antes y los que siguen, y al final el resto de cursos, plegado y por itinerario. Todo sale de
// src/rutas.json (herramientas/exportar.py rutas). Fuera de los cursos, la barra queda como la deja Starlight.
import { defineRouteMiddleware } from "@astrojs/starlight/route-data";
import type { StarlightRouteData } from "@astrojs/starlight/route-data";
import rutas from "./rutas.json";

type Entrada = StarlightRouteData["sidebar"][number];
type Curso = (typeof rutas.cursos)[number];

/** Cuántos cursos previstos («próximamente») salen como mucho en cada sección. */
const PREVISTOS = 2;
const porId = new Map(rutas.cursos.map((c) => [c.id, c]));

function enlace(c: Curso, clase: string, insignia?: string): Entrada {
  if (!c.publicado) {
    // Sin enlace: no se puede pulsar ni llegar con el tabulador (estilo en src/estilos/javacadabra.css)
    return { type: "link", label: c.titulo, href: `/cursos/mapa/#${c.id}`, isCurrent: false,
      badge: { text: "próximamente", variant: "default" },
      attrs: { class: `${clase} curso-previsto`, "aria-disabled": "true", tabindex: "-1" } };
  }
  return { type: "link", label: c.titulo, href: c.href!, isCurrent: false,
    badge: insignia ? { text: insignia, variant: "note" } : c.tipo === "articulo" ? { text: "artículo", variant: "note" } : undefined,
    attrs: { class: clase } };
}

/** Los publicados primero, en el orden del plan, y como mucho PREVISTOS de los que aún no están. */
function seccion(label: string, pares: { curso: Curso; insignia?: string }[]): Entrada[] {
  const publicados = pares.filter((p) => p.curso.publicado);
  const previstos = pares.filter((p) => !p.curso.publicado).slice(0, PREVISTOS);
  const entries = [...publicados, ...previstos].map((p) => enlace(p.curso, "curso-relacion", p.insignia));
  return entries.length ? [{ type: "group", label, entries, collapsed: false, badge: undefined }] : [];
}

export function barra(sidebar: Entrada[], id: string): Entrada[] {
  const propio = sidebar.find((e) => e.type === "group" && e.entries.some((s) => s.type === "link" && s.href.startsWith(`/cursos/${id}/`)));
  if (!propio || !porId.has(id)) return sidebar;
  const antes = rutas.relaciones.filter((r) => r.a === id && porId.has(r.de))
    .map((r) => ({ curso: porId.get(r.de)!, insignia: r.tipo === "ayuda antes" ? "opcional" : undefined }));
  const despues = rutas.relaciones.filter((r) => r.de === id && porId.has(r.a)).map((r) => ({ curso: porId.get(r.a)! }));
  const otros: Entrada[] = rutas.itinerarios
    .map((i) => ({ i, cursos: rutas.cursos.filter((c) => c.itinerario === i.id && c.publicado && c.tipo === "curso" && c.id !== id) }))
    .filter(({ cursos }) => cursos.length > 0)
    .map(({ i, cursos }) => ({ type: "group", label: i.titulo, collapsed: false, badge: undefined,
      entries: cursos.map((c) => enlace(c, "curso-otro")) }));
  return [
    { ...propio, collapsed: false },
    ...seccion("Antes, conviene", antes),
    ...seccion("Después", despues),
    ...(otros.length ? [{ type: "group", label: "Otros cursos", entries: otros, collapsed: true, badge: undefined } as Entrada] : []),
  ];
}

export const onRequest = defineRouteMiddleware((context) => {
  const id = context.url.pathname.match(/^\/cursos\/([^/]+)\//)?.[1];
  if (!id) return;
  const ruta = context.locals.starlightRoute;
  ruta.sidebar = barra(ruta.sidebar, id);
});
