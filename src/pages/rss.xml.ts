import rss from "@astrojs/rss";
import type { APIContext } from "astro";
import { articulosPorFecha } from "../fechas";

export async function GET(context: APIContext) {
  return rss({
    title: "Blog de JavaCadabra",
    description: "Artículos sobre Java, arquitectura y herramientas.",
    site: context.site!,
    items: (await articulosPorFecha())
      .filter(({ data }) => !data.borrador)
      .map(({ id, data }) => ({ title: data.titulo, description: data.descripcion, pubDate: data.fecha, link: `/blog/${id}/` })),
  });
}
