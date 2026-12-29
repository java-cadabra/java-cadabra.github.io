---
title: "Subagentes y trabajo en paralelo"
description: "Encargar tareas a otros agentes que trabajan aparte, crear uno propio con permisos limitados y abrir varias sesiones a la vez sin que se pisen."
sidebar: {"order": 10, "label": "10 · Subagentes y trabajo en paralelo", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Decidir cuándo conviene encargar una tarea a un subagente.
- Crear uno que pueda leer, pero no editar.
- Lanzar varios a la vez y juntar sus resultados.
- Abrir dos sesiones en el mismo proyecto sin que se pisen.

</div>

## Qué es un subagente

Es otro Claude al que el tuyo encarga una tarea. Trabaja **en su propia ventana de contexto** y devuelve solo el resultado.

<pre class="mermaid">flowchart LR
    T[Tú] --&gt; C[Tu sesión]
    C --&gt;|Encargo| S1[Subagente]
    C --&gt;|Encargo| S2[Subagente]
    S1 --&gt;|Informe| C
    S2 --&gt;|Informe| C</pre>

*Lo que leen los subagentes no llena tu conversación.*

Un subagente empieza de cero: no ha visto lo que habéis hablado. Solo sabe lo que Claude le escribe en el encargo.

| Encárgalo si | Hazlo en tu sesión si |
|---|---|
| Hay que leer mucho y te basta un resumen | Es un cambio pequeño |
| Son tareas que no dependen entre sí | Cada paso depende del anterior |
| Quieres una opinión de quien no ha escrito el código | Vais a ir y venir con preguntas |

<div class="aviso ojo">
<p class="aviso-titulo">Más agentes no es más listo ni más barato</p>

Suele ser el mismo modelo. Ganas tiempo o una mirada nueva, no una respuesta mejor. Y cada subagente gasta sus propios tokens, que cuentan en tu consumo.

</div>

## Los que ya vienen

| Subagente | Para qué | ¿Edita? |
|---|---|:---:|
| `Explore` | Buscar y entender código | — |
| `Plan` | Preparar un plan | — |
| `general-purpose` | Tareas de varios pasos | ✅ |

Claude los usa por su cuenta cuando ve que conviene. También puedes pedirlo:

```text
Usa un subagente para averiguar cómo se calcula el envío y dime solo en qué archivos está
```

## Verlos trabajar

Lo normal es que trabajen **en segundo plano**: puedes seguir escribiendo mientras tanto. Debajo del cuadro aparece una fila por cada uno.

| Tecla | Qué hace |
|---|---|
| `↓` y `↑` | Moverte por la lista |
| `Enter` | Ver qué hace y escribirle |
| `x` | Detenerlo |

Si uno necesita permiso para algo, la pregunta sale en tu sesión con su nombre.

## Crear el tuyo

Si pides a menudo el mismo encargo, guárdalo. Es un archivo Markdown en `.claude/agents/`:

```markdown
---
name: revisor
description: Compara el código con lo que dice el README. Úsalo después de cambiar un script.
tools: Read, Grep, Glob
model: sonnet
---

Revisas código que no has escrito. Compara cada script con su regla del README.

Informa solo de los casos en los que el resultado es distinto del que dice la regla. Para cada uno, da el archivo, un importe de ejemplo, lo que sale y lo que tendría que salir. No hables del estilo.
```

| Campo | Qué decide |
|---|---|
| `name` | Cómo se llama |
| `description` | Cuándo lo usa Claude |
| `tools` | Qué herramientas tiene |
| `model` | Con qué modelo trabaja |

El texto de abajo son sus instrucciones. Solo `name` y `description` son obligatorios: sin `tools`, tiene todas las que puede tener un subagente.

**`tools` es lo más útil.** Este revisor no tiene ninguna herramienta para editar ni para lanzar órdenes. No es que se le haya pedido que no toque nada: es que no puede.

Para usarlo, nómbralo en la petición o escribe `@agent-revisor`, que obliga a usar ese:

```text
@agent-revisor revisa los tres scripts
```

Como con las skills, `.claude/agents/` es del proyecto y va a Git, y `~/.claude/agents/` es tuya y vale en todos. Aquí, si se repite el nombre, gana el del proyecto.

<div class="aviso info">
<p class="aviso-titulo">¿Skill o subagente?</p>

Una skill es un **procedimiento** que se sigue en tu conversación. Un subagente es **alguien** que trabaja aparte, con sus permisos. Si te importa que quede limpio tu contexto o que no pueda tocar algo, un subagente.

</div>

## Varios a la vez

Pídelo con el reparto claro: qué hace cada uno y qué quieres al final.

```text
Lanza tres subagentes a la vez, uno por script. Que cada uno escriba en pruebas/ un archivo con tres casos para su script, sin cambiar el script. Al final dame una tabla con lo que falla
```

Funciona porque cada uno escribe en **su** archivo. Si dos editan el mismo, se pisan.

## Dos sesiones sin pisarse

También puedes abrir `claude` en dos terminales. El problema es el mismo: las dos trabajan sobre los mismos archivos.

La solución es un ***worktree***: otra carpeta con el mismo repositorio, en su propia rama. Es una función de Git, y Claude Code la prepara por ti:

```bash
claude --worktree puntos
```

Crea la carpeta `.claude/worktrees/puntos`, con la rama `worktree-puntos`, y abre la sesión dentro. Tu carpeta de siempre no cambia. `-w` es la forma corta.

Al salir, si hay trabajo hecho, pregunta:

```text
You have 1 commit on worktree-puntos. The branch will be deleted if you remove the worktree.

❯ 1. Keep worktree
  2. Remove worktree  All changes and commits will be lost.
```

Quédatelo, une la rama y después bórralo:

```bash
git merge worktree-puntos
git worktree remove .claude/worktrees/puntos
git branch -d worktree-puntos
```

<div class="aviso ojo">
<p class="aviso-titulo">«Remove worktree» borra también los commits</p>

Elimina la carpeta y su rama. Elige esa opción solo si no quieres conservar nada.

</div>

Es una copia recién sacada de Git, así que le falta lo que Git no guarda:

- **Las dependencias**: hay que volver a instalarlas.
- **Los archivos ignorados**, como `.env`: apúntalos en un archivo `.worktreeinclude`, en la raíz, y se copiarán solos.

Añade `.claude/worktrees/` al `.gitignore` para que no salga en `git status`.

<div class="aviso info">
<p class="aviso-titulo">De qué commit parte</p>

Si el proyecto tiene un remoto, de la rama principal **del remoto**. Lo que no hayas subido no estará en el *worktree*.

</div>

## Práctica

La caja de una tienda tiene tres scripts, y su README dice qué debe hacer cada uno. Dos no cumplen.

```bash
mkdir -p ~/practicas-claude/cap10/scripts && cd ~/practicas-claude/cap10
git init

cat > README.md <<'FIN'
# Caja de la tienda

- `envio.sh`: el envío cuesta 5 euros y es gratis a partir de 50, incluidos.
- `descuento.sh`: 10 % en compras de 100 euros o más.
- `puntos.sh`: un punto por cada 10 euros completos.
FIN

cat > scripts/envio.sh <<'FIN'
#!/bin/bash
# Uso: envio.sh IMPORTE
if [ "$1" -gt 50 ]; then echo 0; else echo 5; fi
FIN

cat > scripts/descuento.sh <<'FIN'
#!/bin/bash
# Uso: descuento.sh IMPORTE
if [ "$1" -ge 100 ]; then echo $(($1 * 10 / 100)); else echo 0; fi
FIN

cat > scripts/puntos.sh <<'FIN'
#!/bin/bash
# Uso: puntos.sh IMPORTE
echo $((($1 + 5) / 10))
FIN

echo ".claude/worktrees/" > .gitignore
git add . && git commit -m "Primera versión"
```

**Un revisor**

- [ ] Crea `.claude/agents/revisor.md` con el ejemplo de «Crear el tuyo».
- [ ] Abre `claude` y escribe: «@agent-revisor revisa los tres scripts». Espera al informe. No corrijas nada todavía.

**Tres a la vez**

- [ ] Pide los tres subagentes con el texto de «Varios a la vez».
- [ ] Mientras trabajan, pulsa `↓` y entra en uno con `Enter`. Vuelve con `Esc`.
- [ ] Pide: «Haz commit de las pruebas y del revisor en esta misma rama» y sal con `/exit`.

**En un worktree**

- [ ] Abre `claude --worktree puntos` y pide: «Corrige puntos.sh, lanza su prueba y haz commit».
- [ ] En **otra terminal**, en `~/practicas-claude/cap10`, lanza `bash scripts/puntos.sh 19`. Sigue saliendo `2`: tu carpeta no ha cambiado.
- [ ] Mira las dos carpetas con `git worktree list`.
- [ ] Sal de la sesión con `/exit` y elige `Keep worktree`.
- [ ] Une la rama y borra el *worktree* con las tres órdenes de «Dos sesiones sin pisarse».
- [ ] Repite `bash scripts/puntos.sh 19`: ahora, `1`.

<details class="aviso ejemplo">
<summary>Solución</summary>

Los fallos son estos:

| Script | Importe | Sale | Tenía que salir | Por qué |
|---|---:|---:|---:|---|
| `envio.sh` | 50 | 5 | 0 | `-gt` deja fuera el 50 |
| `puntos.sh` | 19 | 2 | 1 | Suma 5 antes de dividir |

`descuento.sh` está bien. Al probar la práctica, el revisor tardó 12 segundos y encontró los dos. Como no puede ejecutar nada, fue la sesión principal la que lanzó los scripts para confirmarlo.

Los tres subagentes terminaron en unos 9 segundos cada uno, a la vez, y dejaron `pruebas/envio.sh`, `pruebas/descuento.sh` y `pruebas/puntos.sh`.

En el *worktree*, el arreglo quedó así:

```bash
echo $(($1 / 10))
```

`envio.sh` sigue mal. Si quieres, corrígelo en otro *worktree*.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué sabe un subagente de lo que habéis hablado?</summary>

Nada, salvo lo que Claude le escriba en el encargo.

</details>

<details class="aviso pregunta">
<summary>¿Para qué usarías uno si no es más listo que tu sesión?</summary>

Para no llenar tu contexto, para hacer cosas a la vez o para tener una opinión nueva.

</details>

<details class="aviso pregunta">
<summary>¿Cómo consigues que un revisor no pueda cambiar el código?</summary>

Dándole solo herramientas de lectura en `tools`.

</details>

<details class="aviso pregunta">
<summary>Dos subagentes van a editar el mismo archivo. ¿Qué haces?</summary>

Repartir el trabajo de otra forma, o que cada uno trabaje en su *worktree*.

</details>

<details class="aviso pregunta">
<summary>Abres un <em>worktree</em> y la aplicación no arranca. ¿Qué puede faltar?</summary>

Las dependencias o los archivos que Git ignora, como `.env`.

</details>

<details class="aviso pregunta">
<summary>Has terminado en un <em>worktree</em> y al salir te pregunta. ¿Qué eliges?</summary>

`Keep worktree`. Después unes la rama y lo borras.

</details>

## Para la chuleta

<img src="/img/cursos/claude-code/comunes/10-chuleta.svg" alt="Lo que añade el capítulo 10 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `.claude/agents/` | Los del proyecto |
| `tools: Read, Grep` | Lo que puede usar |
| `@agent-revisor` | Le encarga la tarea |
| `↓ y Enter` | Ver qué hace |
| `claude -w nombre` | Sesión en otra carpeta |
| `git worktree list` | Las carpetas abiertas |
| `.worktreeinclude` | Copia los ignorados |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Claude Code, en inglés: [subagentes](https://code.claude.com/docs/en/sub-agents) y [*worktrees*](https://code.claude.com/docs/en/worktrees).
- Comprobado con Claude Code 2.1.358 en Linux, en sesiones reales y sin ajustes personales: el revisor, los tres subagentes a la vez y la sesión en un *worktree*, con la pregunta al salir, la unión y el borrado. Las teclas de la lista, `.worktreeinclude`, de qué commit parte con un remoto y lo demás salen de la documentación.

</details>
