/** Itinerarios de los cursos, en el orden y con los títulos de la academia de forja-skills (temas/academia.json, privado).
 * Cada curso dice el suyo en cursos/<curso>.json ("itinerario"); la página de cursos agrupa por ellos y no muestra los vacíos. */
export const itinerarios = [
  { id: "herramientas", titulo: "🧰 Herramientas y despliegue" },
  { id: "testing", titulo: "🧪 Testing" },
  { id: "arquitectura", titulo: "🏛️ Arquitectura y DDD" },
  { id: "codigo", titulo: "☕ Código Java" },
  { id: "construccion", titulo: "🔧 Construcción" },
  { id: "spring", titulo: "🌱 Spring y persistencia" },
  { id: "procesos", titulo: "⚙️ Procesos" },
  { id: "integracion", titulo: "🔗 Integración y resiliencia" },
  { id: "observabilidad", titulo: "📈 Observabilidad" },
  { id: "interfaz", titulo: "🖥️ Interfaz" },
] as const;
