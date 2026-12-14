interface Curso { titulo: string; tema: string; descripcion: string; icono?: string }

const archivos = import.meta.glob<Curso>("../cursos/*.json", { eager: true, import: "default" });

export const cursos = Object.entries(archivos).map(([ruta, { titulo, descripcion, icono }]) => {
  const id = ruta.split("/").pop()!.replace(".json", "");
  return { id, titulo, descripcion, icono: icono ?? id, href: `/cursos/${id}/` };
});
