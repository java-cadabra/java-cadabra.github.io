---
titulo: "Skills de desarrollo en skills.sh: qué son y cómo instalarlas"
descripcion: "He publicado mis skills de desarrollo en skills.sh. Qué es una skill, cómo buscarla, instalarla y actualizarla, y qué mirar antes de fiarte de una."
fecha: 2026-12-23
etiquetas: ["ia", "herramientas", "java"]
borrador: false
cabecera: "/img/blog/skills-de-desarrollo-en-skills-sh/cabecera-skill-de-la-chistera.svg"
compartir: "/img/blog/skills-de-desarrollo-en-skills-sh/cabecera-skill-de-la-chistera.png"
---

Le he preguntado a Claude qué import necesita `@SuperBuilder` en Lombok 1.18.48, la biblioteca que genera getters, constructores y builders en Java. Me ha respondido esto:

> El import es `lombok.experimental.SuperBuilder` y, hasta donde sé, sigue siendo experimental.

Era verdad hasta hace poco. En la 1.18.48, `@SuperBuilder` pasó al paquete principal. El import antiguo todavía compila, pero [Lombok avisa](https://projectlombok.org/features/SuperBuilder) de que acabará desapareciendo.

Después he instalado una skill y he repetido la pregunta:

> El import es `lombok.SuperBuilder`. Ya no es experimental: en la 1.18.48 pasó al paquete principal.

Hice la pregunta seis veces, tres sin la skill y tres con ella, y siempre pasó lo mismo. Le quité a Claude la búsqueda en internet, para ver qué sabe por sí solo; si hubiera podido buscar, quizá habría encontrado el dato. Al menos, sin la skill avisaba de que no había podido comprobarlo.

La skill de Lombok es una de las cinco que he publicado en [skills.sh](https://www.skills.sh/agent-paradise/skills). Te enseño cómo funciona.

## Qué es una skill

Es una carpeta con un archivo `SKILL.md`: instrucciones que el agente lee cuando le hacen falta. Al empezar solo ve su nombre y su descripción. Si tu pregunta encaja, abre el resto.

La de Lombok tiene esta forma:

```text
.claude/skills/lombok/
├── SKILL.md
└── references/
    ├── builders.md
    ├── lombok-config.md
    └── …
```

No enseña Lombok desde cero, porque el modelo ya lo conoce. Lleva la letra pequeña: desde qué versión existe algo, en qué paquete está hoy o qué valores admite una opción.

## Qué es skills.sh

[skills.sh](https://www.skills.sh/) es un directorio de skills, hecho por Vercel. Sirven para Claude Code, Cursor, Codex, GitHub Copilot y otros agentes.

<a class="ampliar" href="/img/blog/skills-de-desarrollo-en-skills-sh/skills-sh-portada.png"><img src="/img/blog/skills-de-desarrollo-en-skills-sh/skills-sh-portada.png" alt="Portada de skills.sh el 23 de diciembre de 2026: el comando de instalación, los agentes compatibles y la clasificación por instalaciones" width="700" height="438" loading="lazy" /></a>

Las skills no se suben a ningún sitio: están en repositorios de GitHub, y la herramienta `skills` las descarga de allí. Una aparece en el directorio cuando alguien la instala. El número de instalaciones sale de la [telemetría anónima](https://www.skills.sh/docs/cli) de esa herramienta, que se desactiva con `DISABLE_TELEMETRY=1`.

## Las que he publicado

<a class="ampliar" href="/img/blog/skills-de-desarrollo-en-skills-sh/skills-sh-agent-paradise.png"><img src="/img/blog/skills-de-desarrollo-en-skills-sh/skills-sh-agent-paradise.png" alt="Listado de agent-paradise en skills.sh el 23 de diciembre de 2026, con las skills y sus instalaciones" width="700" height="416" loading="lazy" /></a>

Están recién publicadas y las pocas instalaciones que ves son mías, de probarlas.

| Skill | Para qué |
|---|---|
| `git-conventions` | commits, ramas y pull requests con las normas de tu repositorio |
| `lombok` | anotaciones, versiones y `lombok.config` |
| `archunit` | tests de arquitectura en Java |
| `likec4-extended` | diagramas de arquitectura como código |
| `camunda-8` | cambios de Camunda 8.10 que los modelos aún no conocen |

La primera vale para cualquier lenguaje. Las demás solo interesan si usas esa herramienta.

No esperes milagros. Con tres preguntas de Lombok que la skill no había visto, la nota media pasó del 89 % al 97 %. El modelo ya sabía casi todo, y la mejora estuvo en los detalles.

## Los comandos

Solo necesitas [Node.js](https://nodejs.org/) y git. No hay que instalar nada antes: `npx` descarga la herramienta.

### Ver qué hay en un repositorio

```shell
npx skills add agent-paradise/skills --list
```

Enseña el nombre y la descripción de cada skill, sin instalar ninguna.

### Buscar

```shell
npx skills find lombok
```

```text
full-stack-skills/java-skills@lombok-patterns 117 installs
└ https://skills.sh/full-stack-skills/java-skills/lombok-patterns

agent-paradise/skills@lombok 1 install
└ https://skills.sh/agent-paradise/skills/lombok
…
```

Salen muchas más, también de temas parecidos. Las instalaciones dicen cuánta gente la ha probado, no si es buena.

### Instalar

En la carpeta de tu proyecto:

```shell
npx skills add agent-paradise/skills --skill lombok --agent claude-code
```

```text
Installed 1 skill
  ✓ lombok (copied)
    → ./.claude/skills/lombok

Done! Review skills before use; they run with full agent permissions.
```

Cambia `claude-code` por tu agente o quita `--agent` para elegirlo. Con `--global` queda disponible en todos tus proyectos. Yo prefiero instalarlas en el proyecto: la carpeta se sube a git y la tiene todo el equipo.

### Ver las instaladas

```shell
npx skills list
```

```text
lombok  .claude/skills/lombok
  Agents: Claude Code  ·  Source: agent-paradise/skills
```

### Actualizar

```shell
npx skills check     # ¿hay algo nuevo o cambiado?
npx skills update    # instala lo nuevo
```

`check` también avisa si alguien ha tocado una skill a mano:

```text
✎ lombok has local changes
1 skill(s) differ from skills-lock.json; run npx skills install --force to restore them
```

### Quitar

```shell
npx skills remove lombok
```

## Antes de instalar una

Una skill son instrucciones para un programa que puede leer tus archivos y ejecutar comandos. La herramienta lo recuerda al terminar: se usan con todos los permisos del agente. Trátala como una dependencia más.

<a class="ampliar" href="/img/blog/skills-de-desarrollo-en-skills-sh/skills-sh-lombok.png"><img src="/img/blog/skills-de-desarrollo-en-skills-sh/skills-sh-lombok.png" alt="Página de la skill lombok en skills.sh el 23 de diciembre de 2026, con el aviso de que todavía no se ha analizado su seguridad" width="700" height="438" loading="lazy" /></a>

En la página de la mía hay un aviso en naranja: skills.sh todavía no ha analizado su seguridad. Con la mía o con la de cualquiera, mira esto:

1. **Lee el `SKILL.md` entero.** Suele ser corto. Desconfía si pide ejecutar algo que no tiene que ver con su tema.
2. **Mira si trae scripts**, y qué hacen. Las mías son solo texto.
3. **Comprueba quién la publica** y si el repositorio se mantiene.
4. **Busca de dónde salen sus datos.** Una skill de una biblioteca debería decir con qué versión se comprobó.

<div class="aviso consejo">
<p class="aviso-titulo">Menos es más</p>

La descripción de cada skill ocupa sitio en todas las conversaciones. Instala las que uses en ese proyecto, no todas las que te gusten.

</div>

## Fijar la versión

Si no dices otra cosa, `add` trae lo que haya hoy en el repositorio. Para pedir una versión concreta se añade su etiqueta de git:

```shell
npx skills add agent-paradise/skills#lombok-v1.0.0 --skill lombok
```

La herramienta apunta el commit exacto en `skills-lock.json`. Súbelo a git, y `npx skills install` repondrá esa misma copia en otra máquina.

Hay otra opción, [APM](https://microsoft.github.io/apm/), el gestor de paquetes para agentes de Microsoft. Se parece más a Maven o npm: un `apm.yml` dice qué quieres y un `apm.lock.yaml`, qué se instaló.

```yaml
dependencies:
  apm:
    - agent-paradise/skills/skills/lombok#lombok-v1.0.0
```

Es la que uso en [meta-harness](/meta-harness-factory/), mi instalador para preparar proyectos de código con Claude Code: según lo que encuentra en el proyecto, le pide a APM las skills que tocan, con su versión. Ese cambio es de esta semana y la versión pública todavía no lo tiene.

Si quieres probar con una, empieza por `git-conventions`: commits hacemos todos.
