import { itinerarios } from "./itinerarios";

interface Curso { titulo: string; tema: string; descripcion: string; icono?: string; itinerario: string }

const archivos = import.meta.glob<Curso>("../cursos/*.json", { eager: true, import: "default" });

export const cursos = Object.entries(archivos).map(([ruta, { titulo, descripcion, icono, itinerario }]) => {
  const id = ruta.split("/").pop()!.replace(".json", "");
  if (!itinerarios.some((i) => i.id === itinerario)) throw new Error(`cursos/${id}.json: itinerario desconocido «${itinerario}» (ver src/itinerarios.ts)`);
  return { id, titulo, descripcion, icono: icono ?? id, itinerario, href: `/cursos/${id}/` };
});

/** Los cursos por itinerario, en el orden de la academia; sin los itinerarios vacíos. */
export const porItinerario = itinerarios
  .map((i) => ({ ...i, cursos: cursos.filter((c) => c.itinerario === i.id) }))
  .filter((i) => i.cursos.length > 0);
