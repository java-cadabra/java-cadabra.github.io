import rutas from "./rutas.json";

/** Itinerarios de los cursos, en el orden y con los títulos de la academia de forja-skills. Salen de src/rutas.json, que
 * genera `herramientas/exportar.py rutas` desde temas/academia.json (privado). Cada curso dice el suyo en
 * cursos/<curso>.json ("itinerario"); la página de cursos agrupa por ellos y no muestra los vacíos. */
export const itinerarios: { id: string; titulo: string }[] = rutas.itinerarios;
