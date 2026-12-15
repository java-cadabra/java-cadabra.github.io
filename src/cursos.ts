import { itinerarios } from "./itinerarios";

interface Curso { titulo: string; tema: string; descripcion: string; icono?: string; itinerario: string }

interface Premio { tarjetas: number; abiertas: number; imagenes: { src: string; width: number; height: number; alt: string }[] }

const archivos = import.meta.glob<Curso>("../cursos/*.json", { eager: true, import: "default" });
/** La chuleta completa de cada curso, que genera herramientas/exportar.py (src/premios/<curso>/premio.json). */
const premios = import.meta.glob<Premio>("./premios/*/premio.json", { eager: true, import: "default" });

export const cursos = Object.entries(archivos).map(([ruta, { titulo, descripcion, icono, itinerario }]) => {
  const id = ruta.split("/").pop()!.replace(".json", "");
  if (!itinerarios.some((i) => i.id === itinerario)) throw new Error(`cursos/${id}.json: itinerario desconocido «${itinerario}» (ver src/itinerarios.ts)`);
  const premio = premios[`./premios/${id}/premio.json`];
  return { id, titulo, descripcion, icono: icono ?? id, itinerario, href: `/cursos/${id}/`, premio };
});

/** Los cursos por itinerario, en el orden de la academia; sin los itinerarios vacíos. */
export const porItinerario = itinerarios
  .map((i) => ({ ...i, cursos: cursos.filter((c) => c.itinerario === i.id) }))
  .filter((i) => i.cursos.length > 0);
