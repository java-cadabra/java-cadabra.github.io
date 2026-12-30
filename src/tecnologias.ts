import * as si from "simple-icons";
import type { SimpleIcon } from "simple-icons";

/** Logos por etiqueta. Un SimpleIcon se dibuja con su color oficial; una ruta es un logo propio de public/logos/tecnologias. */
const LOGOS: Record<string, SimpleIcon | string> = {
  archunit: "/logos/tecnologias/archunit.svg",
  assertj: "/logos/tecnologias/assertj.svg", // el oficial (icon.svg de assertj/assertj, Apache 2.0)
  likec4: "/logos/tecnologias/likec4.svg",
  lombok: "/logos/tecnologias/lombok.png",
  mapstruct: "/logos/tecnologias/mapstruct.png", // el de la organización mapstruct en GitHub
  micrometer: "/logos/tecnologias/micrometer.svg",
  mockito: "/logos/tecnologias/mockito.png", // el vaso del logo oficial (mockito/mockito, MIT)
  bpmn: "/logos/tecnologias/bpmn.svg", // propio: BPMN no tiene un logo que se pueda usar
  "linting-java": "/logos/tecnologias/linting-java.svg", // list-checks, de Lucide (ISC): el linting no tiene logo
  camunda: si.siCamunda,
  "claude-code": si.siClaude,
  docker: si.siDocker,
  git: si.siGit,
  github: si.siGithub,
  "github-actions": si.siGithubactions,
  gradle: si.siGradle,
  hibernate: si.siHibernate,
  java: si.siOpenjdk,
  junit: "/logos/tecnologias/junit.svg", // el de Simple Icons lleva un 5; este es el oficial (junit.org/logo, CC BY-NC-ND 4.0)
  kafka: si.siApachekafka,
  kubernetes: si.siKubernetes,
  linux: si.siLinux,
  maven: si.siApachemaven,
  microservicios: si.siSpring,
  mongodb: si.siMongodb,
  neo4j: si.siNeo4j,
  obsidian: si.siObsidian,
  postgresql: si.siPostgresql,
  spring: si.siSpring,
  "spring-boot": si.siSpringboot,
  "spring-framework": si.siSpring,
  vaadin: si.siVaadin,
};

// El fondo de las etiquetas (--sl-color-accent-low en src/estilos/javacadabra.css): contrasta menos que el de la página,
// así que el color que vale en él vale en los dos.
const FONDOS = { claro: "f1e6f8", oscuro: "2d1540" };

const canales = (hex: string) => [0, 2, 4].map((i) => parseInt(hex.slice(i, i + 2), 16));
const luminancia = (hex: string) => {
  const [r, g, b] = canales(hex).map((c) => (c / 255 <= 0.03928 ? c / 255 / 12.92 : ((c / 255 + 0.055) / 1.055) ** 2.4));
  return 0.2126 * r! + 0.7152 * g! + 0.0722 * b!;
};
export const contraste = (a: string, b: string) => {
  const [x, y] = [luminancia(a), luminancia(b)];
  return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
};

/** El color oficial, oscurecido o aclarado solo lo necesario para llegar a 3:1 (mínimo de WCAG para iconos). */
export function legible(hex: string, fondo: keyof typeof FONDOS) {
  const meta = fondo === "claro" ? 0 : 255;
  for (let mezcla = 0; mezcla <= 1; mezcla += 0.02) {
    const color = canales(hex).map((c) => Math.round(c + (meta - c) * mezcla).toString(16).padStart(2, "0")).join("");
    if (contraste(color, FONDOS[fondo]) >= 3) return `#${color}`;
  }
  return fondo === "claro" ? "#000000" : "#ffffff";
}

// #spring/boot y #Spring Boot valen igual que #spring-boot
const clave = (etiqueta: string) => etiqueta.toLowerCase().replace(/[\s/_]+/g, "-");

export const logo = (etiqueta: string) => LOGOS[clave(etiqueta)];
/** La primera etiqueta con logo: es la que identifica al artículo. */
export const principal = (etiquetas: string[]) => etiquetas.find((e) => logo(e));
