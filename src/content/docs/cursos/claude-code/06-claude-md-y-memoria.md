---
title: "CLAUDE.md y memoria"
description: "Escribir en CLAUDE.md lo que Claude tiene que saber siempre, elegir dónde ponerlo, separar reglas por archivos y revisar lo que Claude recuerda por su cuenta."
sidebar: {"order": 6, "label": "06 · CLAUDE.md y memoria", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Escribir un `CLAUDE.md` que Claude pueda cumplir.
- Elegir entre el del proyecto, el tuyo y el local.
- Crear reglas que solo se cargan con ciertos archivos.
- Ver, corregir y borrar lo que Claude recuerda por su cuenta.

</div>

## Dos formas de recordar

Cada sesión empieza de cero. Lo que pasa de una a otra viaja por dos caminos:

| | `CLAUDE.md` | Memoria automática |
|---|---|---|
| Quién lo escribe | Tú | Claude |
| Qué contiene | Normas e instrucciones | Preferencias y correcciones |
| Dónde está | En el proyecto o en tu carpeta | En tu carpeta |
| Se comparte con el equipo | ✅ | — |

Las dos se leen al abrir la sesión y ocupan sitio en la ventana de contexto.

<div class="aviso ojo">
<p class="aviso-titulo">Claude puede saltarse una instrucción</p>

`CLAUDE.md` y la memoria son contexto, no un cerrojo. Claude intenta cumplirlos, pero no está garantizado. Para impedir algo están las reglas `deny` del capítulo 3; para que algo se ejecute siempre, los hooks, que son el capítulo 12.

</div>

## Qué poner en CLAUDE.md

Es un archivo Markdown normal, en la raíz del proyecto. Escribe en él lo que, si no, tendrías que repetir:

- Claude comete el mismo error por segunda vez.
- Escribes la misma aclaración que en la sesión anterior.
- Una persona nueva en el equipo también necesitaría saberlo.

```markdown
# Calculadora

Scripts de Bash para hacer cuentas, uno por operación, en `scripts/`.

## Normas

- Si faltan datos, el script escribe `ERROR: faltan datos` en la salida de error y termina con el código 2.
- Después de crear o cambiar un script, ejecuta `bash comprobar.sh`.
```

Funciona mejor si cada norma se puede **comprobar**:

| Vaga | Concreta |
|---|---|
| Formatea bien el código | Usa dos espacios de sangrado |
| Prueba los cambios | Ejecuta `mvn test` antes del commit |
| Ordena los archivos | Los controladores van en `web/` |

Y déjalo **corto**, por debajo de 200 líneas: cuanto más largo, más contexto gasta y peor se cumple. No hace falta contar lo que Claude ve leyendo el código, como la lista de carpetas o de dependencias. Tampoco pongas dos normas que se contradigan: puede elegir cualquiera.

<div class="aviso consejo">
<p class="aviso-titulo">Empezar con <code>/init</code></p>

En un proyecto que ya existe, `/init` lo lee y escribe un primer `CLAUDE.md`. Quita lo que sobre y añade lo que solo sabe el equipo. Si ya había uno, propone mejoras.

</div>

## Dónde ponerlo

| Archivo | Vale para | ¿Va a Git? |
|---|---|:---:|
| `CLAUDE.md` | El proyecto, todo el equipo | ✅ |
| `CLAUDE.local.md` | El proyecto, solo tú | — |
| `~/.claude/CLAUDE.md` | Todos tus proyectos | — |

Se leen **todos** y se suman; ninguno sustituye a otro. El tuyo va primero y el del proyecto, después. Añade `CLAUDE.local.md` al `.gitignore` para no subirlo.

También puede haber un `CLAUDE.md` en una subcarpeta. No se carga al empezar, sino cuando Claude toca un archivo de esa carpeta.

Para reutilizar otro archivo, escribe su ruta con `@` delante:

```markdown
Las órdenes del proyecto están en @README.md
```

Así entra entero en el contexto: sirve para ordenar, no para gastar menos.

<div class="aviso info">
<p class="aviso-titulo">Si el proyecto tiene <code>AGENTS.md</code></p>

Es el mismo tipo de archivo, compartido con otras herramientas de programación con IA. De entrada, Claude Code lo lee solo si no hay ningún `CLAUDE.md` en el proyecto. Si tienes los dos, pon `@AGENTS.md` en la primera línea del `CLAUDE.md`.

</div>

## Reglas para algunos archivos

Una norma que solo afecta a una parte del proyecto no tiene por qué cargarse siempre. Ponla en un archivo de `.claude/rules/` y di en `paths` cuándo interesa:

```markdown
---
paths:
  - "*.md"
---

- Los documentos terminan con una sección `## Pendiente`.
```

Cuando Claude lee o edita un archivo que encaja, la regla entra en la conversación y se ve en la pantalla: `Loaded .claude/rules/documentos.md`.

| Patrón | Encaja con |
|---|---|
| `*.md` | Los `.md` de cualquier carpeta |
| `/*.md` | Los `.md` de la raíz |
| `src/api/**/*.java` | Los `.java` de `src/api` y sus subcarpetas |

Sin `paths`, la regla se carga siempre, igual que `CLAUDE.md`.

## La memoria automática

Mientras trabaja, Claude apunta por su cuenta lo que cree que servirá otro día: tus preferencias, tus correcciones, decisiones que no están en el código. No guarda algo en todas las sesiones.

También puedes pedírselo:

```text
Recuerda que, cuando me expliques un script, quiero un ejemplo de uso al final
```

Lo guarda en `~/.claude/projects/<proyecto>/memory/`, en archivos Markdown: uno por recuerdo y un índice, `MEMORY.md`. Al abrir la sesión solo se lee el principio del índice, hasta 200 líneas; los demás, cuando hacen falta. Es de **ese proyecto y ese ordenador**: no se sube a Git ni pasa a otros proyectos.

<div class="aviso ojo">
<p class="aviso-titulo">«Recuerda…» no escribe en <code>CLAUDE.md</code></p>

Va a la memoria automática, que solo ves tú. Si la norma es para el equipo, dilo: «añade a `CLAUDE.md` que…».

</div>

## Ver y corregir

- **`/memory`** abre los archivos de instrucciones en tu editor, la carpeta de la memoria automática (`Open auto-memory folder`) y el interruptor para apagarla.
- **`/context all`** enseña, en `Memory files`, qué `CLAUDE.md` se han cargado al empezar.

Los recuerdos son archivos tuyos: puedes corregirlos o borrarlos. Hazlo cuando Claude insista en algo que ya no vale.

Si Claude no hace caso a una norma, mira por este orden: que el archivo salga en `/context all`, que la norma sea concreta y que ninguna otra diga lo contrario.

<div class="aviso info">
<p class="aviso-titulo">Cambiar <code>CLAUDE.md</code> con la sesión abierta</p>

Se lee al empezar. Para que cuenten los cambios, usa `/clear` o `/compact`, o abre otra sesión.

</div>

## Práctica

Vas a pedir lo mismo sin `CLAUDE.md` y con él. El proyecto trae un comprobador que exige una línea `# Uso:` en cada script.

```bash
mkdir -p ~/practicas-claude/cap06/scripts && cd ~/practicas-claude/cap06
git init

cat > scripts/sumar.sh <<'FIN'
#!/bin/bash
# Uso: sumar.sh A B
echo $(($1 + $2))
FIN

cat > comprobar.sh <<'FIN'
#!/bin/bash
# Cada script de scripts/ tiene que decir cómo se usa
fallos=0
for s in scripts/*.sh; do
  grep -q '^# Uso: ' "$s" || { echo "MAL: a $s le falta la línea # Uso:"; fallos=1; }
done
[ $fallos = 0 ] && echo "bien"
exit $fallos
FIN

git add . && git commit -m "Primera versión"
```

- [ ] Abre `claude` y pide: «Crea scripts/restar.sh, que reste dos números. No ejecutes nada».
- [ ] Mira qué hace si faltan datos: `! bash scripts/restar.sh; echo "código $?"`. Apunta el mensaje y el código.
- [ ] Bórralo con `! rm scripts/restar.sh` y crea `CLAUDE.md`, con tu editor, con el ejemplo de la calculadora de este capítulo.
- [ ] Escribe `/clear` y después `/context all`: en `Memory files` tiene que salir `CLAUDE.md`.
- [ ] Pide: «Crea scripts/restar.sh, que reste dos números». Esta vez tiene que lanzar `comprobar.sh` sin que se lo digas.
- [ ] Repite la prueba sin datos: ahora sale `ERROR: faltan datos` y `código 2`.
- [ ] Pide: «Recuerda que, cuando me expliques un script, quiero un ejemplo de uso al final».
- [ ] Escribe `/clear` y pide: «Explícame scripts/sumar.sh en pocas palabras». Tiene que acabar con un ejemplo.
- [ ] Escribe `/memory`, elige `Open auto-memory folder` y busca el recuerdo que ha guardado.
- [ ] Sal con `/exit`.

<details class="aviso ejemplo">
<summary>Solución</summary>

Al probar esta práctica, el primer script salió con el mensaje `Uso: … <número1> <número2>` y el código 1. Era correcto, pero no como lo quiere este proyecto. Con `CLAUDE.md`, el segundo quedó así:

```bash
#!/bin/bash
# Uso: restar.sh A B
if [ $# -lt 2 ]; then
  echo "ERROR: faltan datos" >&2
  exit 2
fi
echo $(($1 - $2))
```

Además, Claude avisó de que `sumar.sh` no cumplía la norma nueva, y no lo tocó.

El recuerdo es un archivo como `ejemplo-al-explicar-scripts.md`, y `MEMORY.md` tiene una línea que lo resume. Al usarlo, la pantalla dice `recalled 1 memory`.

</details>

## Repaso

<details class="aviso pregunta">
<summary>Tu equipo quiere que Claude ejecute siempre <code>mvn test</code> antes de un commit. ¿Dónde lo escribes?</summary>

En el `CLAUDE.md` del proyecto, que va a Git. Si tiene que cumplirse sin excepción, en un hook.

</details>

<details class="aviso pregunta">
<summary>¿Y si prefieres las respuestas cortas en todos tus proyectos?</summary>

En `~/.claude/CLAUDE.md`.

</details>

<details class="aviso pregunta">
<summary>Has pedido «recuerda que usamos dos espacios». ¿Lo sabrá el Claude de otra persona del equipo?</summary>

No. Está en tu memoria automática. Para compartirlo tiene que ir en `CLAUDE.md`.

</details>

<details class="aviso pregunta">
<summary>¿Se ahorra contexto partiendo <code>CLAUDE.md</code> en archivos con <code>@</code>?</summary>

No, se cargan todos. Para ahorrar, usa reglas con `paths`.

</details>

<details class="aviso pregunta">
<summary>Cambias <code>CLAUDE.md</code> y Claude sigue con la norma antigua. ¿Por qué?</summary>

Lo leyó al abrir la sesión. Usa `/clear` o abre otra.

</details>

## Para la chuleta

<img src="/img/cursos/claude-code/comunes/06-chuleta.svg" alt="Lo que añade el capítulo 06 a la chuleta" width="700" height="334" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `CLAUDE.md` | Normas del proyecto |
| `~/.claude/CLAUDE.md` | Tus normas, en todos |
| `CLAUDE.local.md` | Tuyas, aquí, sin Git |
| `/init` | Escribe el primero |
| `@README.md` | Incluye otro archivo |
| `.claude/rules/` | Reglas por archivos |
| `Recuerda que…` | Va a tu memoria |
| `/memory` | Ver y corregir |
| `/context all` | Qué se ha cargado |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Claude Code, en inglés: [cómo recuerda Claude tu proyecto](https://code.claude.com/docs/en/memory) y [la ventana de contexto](https://code.claude.com/docs/en/context-window).
- Comprobado con Claude Code 2.1.358 en Linux, en sesiones reales: el mismo encargo sin `CLAUDE.md` y con él, `/context all`, el recuerdo guardado y usado después de `/clear`, la regla con `paths` y el menú de `/memory`. `/init`, `AGENTS.md`, los archivos de subcarpetas y lo demás salen de la documentación.

</details>
