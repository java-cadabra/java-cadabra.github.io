import { defineCollection } from "astro:content";
import { glob } from "astro/loaders";
import { z } from "astro/zod";
import { docsLoader } from "@astrojs/starlight/loaders";
import { docsSchema } from "@astrojs/starlight/schema";

export const collections = {
  docs: defineCollection({ loader: docsLoader(), schema: docsSchema() }),
  blog: defineCollection({
    loader: glob({ pattern: "*.md", base: "./src/content/blog" }),
    schema: z.object({
      titulo: z.string(),
      descripcion: z.string(),
      fecha: z.coerce.date(),
      etiquetas: z.array(z.string()).default([]),
      borrador: z.boolean().default(false),
      cabecera: z.string().optional(),
      compartir: z.string().optional(), // la cabecera en PNG, para las redes
    }),
  }),
};
