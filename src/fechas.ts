import { getCollection } from "astro:content";

export const fechaLarga = (fecha: Date) => fecha.toLocaleDateString("es-ES", { day: "numeric", month: "long", year: "numeric", timeZone: "UTC" });

export const articulosPorFecha = async () => (await getCollection("blog")).sort((a, b) => b.data.fecha.getTime() - a.data.fecha.getTime());
