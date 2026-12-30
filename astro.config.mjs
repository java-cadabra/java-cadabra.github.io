// @ts-check
import { readFileSync } from "node:fs";
import { defineConfig } from "astro/config";
import starlight from "@astrojs/starlight";
import { pluginLineNumbers } from "@expressive-code/plugin-line-numbers";

// Gramática oficial de LikeC4 v1.61.1 (MIT): packages/vscode/likec4.tmLanguage.json
const likec4 = JSON.parse(readFileSync(new URL("./src/gramaticas/likec4.tmLanguage.json", import.meta.url), "utf-8"));

export default defineConfig({
  site: "https://java-cadabra.github.io",
  trailingSlash: "always",
  // La portada en español estuvo en /es/ hasta que la web incluyó los cursos y el blog.
  redirects: {
    "/es/": "/",
    // El capítulo se publicó con otro nombre el 2026-12-28.
    "/cursos/linting-java/02-formato-sin-discusiones/": "/cursos/linting-java/02-spotless/",
  },
  integrations: [
    starlight({
      title: "JavaCadabra",
      description: "Un poco de magia para Java, sin trucos.",
      locales: { root: { label: "Español", lang: "es" } },
      favicon: "/favicon.svg",
      disable404Route: true, // src/pages/404.astro
      customCss: ["./src/estilos/javacadabra.css"],
      components: {
        SiteTitle: "./src/componentes/Nombre.astro",
        SocialIcons: "./src/componentes/Menu.astro",
        Banner: "./src/componentes/Aviso.astro",
        PageTitle: "./src/componentes/Titulo.astro",
        Footer: "./src/componentes/Pie.astro",
        Sidebar: "./src/componentes/Barra.astro",
        MarkdownContent: "./src/componentes/Contenido.astro",
      },
      // Los mensajes de error (bloques text) son líneas largas: se parten para leerlos enteros.
      // Números de línea: solo en los bloques que lo pidan (```java showLineNumbers), cuando el texto cita líneas.
      expressiveCode: { plugins: [pluginLineNumbers()], defaultProps: { showLineNumbers: false, overridesByLang: { text: { wrap: true } } }, shiki: { langs: [{ ...likec4, name: "likec4" }] } },
      // Dentro de un curso, la barra se reordena: ese curso, los de antes y después y el resto (src/routeData.ts)
      routeMiddleware: "./src/routeData.ts",
      sidebar: [
        // Plegados: solo se abre el curso que se está leyendo (src/componentes/Barra.astro)
        { label: "Git", collapsed: true, items: [{ autogenerate: { directory: "cursos/git" } }] },
        { label: "Docker", collapsed: true, items: [{ autogenerate: { directory: "cursos/docker" } }] },
        { label: "Claude Code", collapsed: true, items: [{ autogenerate: { directory: "cursos/claude-code" } }] },
        { label: "LikeC4", collapsed: true, items: [{ autogenerate: { directory: "cursos/likec4" } }] },
        { label: "ArchUnit", collapsed: true, items: [{ autogenerate: { directory: "cursos/archunit" } }] },
        { label: "Microservicios con Spring", collapsed: true, items: [{ autogenerate: { directory: "cursos/microservicios" } }] },
        { label: "JUnit", collapsed: true, items: [{ autogenerate: { directory: "cursos/junit" } }] },
        { label: "AssertJ", collapsed: true, items: [{ autogenerate: { directory: "cursos/assertj" } }] },
        { label: "Mockito", collapsed: true, items: [{ autogenerate: { directory: "cursos/mockito" } }] },
        { label: "Java: fundamentos", collapsed: true, items: [{ autogenerate: { directory: "cursos/java-fundamentos" } }] },
        { label: "Linting en Java", collapsed: true, items: [{ autogenerate: { directory: "cursos/linting-java" } }] },
        { label: "Lombok", collapsed: true, items: [{ autogenerate: { directory: "cursos/lombok" } }] },
        { label: "MapStruct", collapsed: true, items: [{ autogenerate: { directory: "cursos/mapstruct" } }] },
        { label: "Maven", collapsed: true, items: [{ autogenerate: { directory: "cursos/maven" } }] },
        { label: "Spring Framework", collapsed: true, items: [{ autogenerate: { directory: "cursos/spring-framework" } }] },
        { label: "BPMN, DMN y FEEL", collapsed: true, items: [{ autogenerate: { directory: "cursos/bpmn" } }] },
        { label: "Micrometer", collapsed: true, items: [{ autogenerate: { directory: "cursos/micrometer" } }] },
      ],
      head: [
        { tag: "link", attrs: { rel: "alternate", type: "application/rss+xml", title: "Blog de JavaCadabra", href: "/rss.xml" } },
        // La imagen al compartir cualquier página; los artículos con cabecera ponen la suya (src/pages/blog/[id].astro)
        { tag: "meta", attrs: { property: "og:image", content: "https://java-cadabra.github.io/compartir-es.png" } },
        { tag: "meta", attrs: { property: "og:image:width", content: "1280" } },
        { tag: "meta", attrs: { property: "og:image:height", content: "640" } },
        { tag: "meta", attrs: { property: "og:image:alt", content: "JavaCadabra" } },
      ],
    }),
  ],
});
