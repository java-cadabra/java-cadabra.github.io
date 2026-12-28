---
title: "Cómo funciona Claude Code por dentro"
description: "El bucle que sigue Claude para resolver una tarea, las herramientas con las que actúa y la ventana de contexto en la que cabe todo lo que sabe."
sidebar: {"order": 2, "label": "02 · Cómo funciona Claude Code por dentro", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Reconocer las tres fases con las que Claude resuelve una tarea.
- Saber qué herramientas usa y leerlas en la pantalla.
- Entender qué es la ventana de contexto y qué la llena.
- Consultar cuánto llevas gastado con `/context`.

</div>

## El modelo y lo que lo rodea

Claude Code tiene dos partes. El **modelo** (Claude) lee, razona y decide el siguiente paso. El **programa** que has instalado le da herramientas para actuar, pide permiso cuando hace falta y lleva la cuenta de lo que el modelo puede ver.

Un modelo solo escribe texto. Son las herramientas las que le permiten abrir un archivo o lanzar unos tests.

## El bucle agéntico

Cuando le pides algo, Claude repite tres fases hasta terminar:

<pre class="mermaid">flowchart LR
    P[Tu petición] --&gt; R[Reunir contexto]
    R --&gt; A[Actuar]
    A --&gt; C[Comprobar]
    C --&gt;|Falta algo| R
    C --&gt;|Todo bien| F[Respuesta]</pre>

*El bucle: cada resultado decide el paso siguiente.*

| Fase | Qué hace | Ejemplo |
|---|---|---|
| Reunir contexto | Busca y lee | Abre el script y sus pruebas |
| Actuar | Cambia algo | Corrige una línea |
| Comprobar | Mira si funciona | Vuelve a lanzar las pruebas |

No siempre pasa por las tres. Una pregunta puede quedarse en la primera; arreglar un fallo puede dar varias vueltas.

Tú también formas parte del bucle: puedes detenerlo con `Esc` o corregirlo escribiendo mientras trabaja.

<div class="aviso consejo">
<p class="aviso-titulo">Dale algo con lo que comprobar</p>

Claude acierta más si puede saber por sí mismo si ha terminado. «Arregla el cálculo y comprueba que pasa `pruebas.sh`» funciona mejor que «arregla el cálculo».

</div>

## Las herramientas

| Grupo | Para qué | Cómo se ve |
|---|---|---|
| Archivos | Leer, crear y editar | `Read 1 file`, `Update(precio.sh)` |
| Búsqueda | Encontrar archivos y texto | `Listed 1 directory` |
| Ejecución | Lanzar órdenes de terminal | `Bash(bash pruebas.sh)` |
| Web | Buscar y leer páginas | `Web Search`, `Fetch` |

Hay más: para preguntarte, para encargar trabajo a otro agente o para entender el código como lo hace un IDE. Las piezas que añaden herramientas o conocimientos (skills, MCP, subagentes) se estudian en la parte 3.

No tienes que elegir la herramienta. Claude decide, y la misma tarea puede salir por dos caminos: a veces cambia una línea con su herramienta de edición y otras, con una orden de terminal como `sed`. El resultado es el mismo, pero no los permisos que pide ni lo que se puede deshacer, como verás en los dos capítulos siguientes.

La pantalla resume lo que hace. Pulsa **`Ctrl+O`** para ver el detalle completo de cada paso, y otra vez para volver.

## A qué tiene acceso

Al abrir `claude` en una carpeta, puede usar:

- **Los archivos** de esa carpeta y sus subcarpetas. Fuera de ella, según los permisos.
- **Tu terminal**: cualquier orden que puedas lanzar tú.
- **El estado de Git**: la rama, los cambios sin commit y los últimos commits.
- **Tus instrucciones**, si las hay: el archivo `CLAUDE.md` y la memoria, que se estudian en el capítulo 6.

Todo se ejecuta en tu ordenador, pero lo que Claude lee se envía al modelo para que pueda razonar sobre ello.

## La ventana de contexto

La **ventana de contexto** es todo lo que el modelo tiene delante en un momento dado. Es su memoria de trabajo, y tiene un límite.

<div class="aviso info">
<p class="aviso-titulo">Qué es un token</p>

Los modelos no cuentan palabras, sino *tokens*: trozos de texto, a menudo más cortos que una palabra. El tamaño de la ventana y el consumo se miden en tokens. `32.2k` son 32 200.

</div>

Se va llenando con esto:

| Qué entra | Cuándo |
|---|---|
| Instrucciones y herramientas de Claude Code | Al abrir la sesión |
| Tu `CLAUDE.md` y la memoria | Al abrir la sesión |
| Tus mensajes y sus respuestas | En cada turno |
| Los archivos que lee | Al leerlos |
| La salida de las órdenes | Al ejecutarlas |

Los archivos y las salidas largas son lo que más pesa. Por eso una sesión larga se llena aunque tú hayas escrito poco.

## Ver cuánto llevas

`/context` enseña el reparto. Esto es parte de lo que sale en una sesión recién abierta:

```text
27.7k/400k tokens (7%)

System prompt: 3.3k (0.8%)
System tools: 9.7k (2%)
MCP tools: 7.1k (2%)
Skills: 3k (0.8%)
Messages: 2.6k (0.7%)
Free space: 339.3k (85%)
Autocompact buffer: 33k (8%)
```

Ya hay algo ocupado antes de escribir nada: son las instrucciones y las herramientas. Tus cifras serán otras, porque dependen del modelo y de lo que tengas instalado. **`Messages`** es la conversación, y es la línea que crece al trabajar.

## Qué pasa cuando se llena

Cuando se acerca al límite, Claude Code **compacta**: cambia la conversación por un resumen y sigue. No tienes que hacer nada, y se conservan tus peticiones y lo principal del código. Pero los detalles del principio se pueden perder.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: lo que dijiste al principio se puede olvidar</p>

Si una instrucción tiene que valer siempre («no toques la carpeta `legacy`»), no la dejes solo en un mensaje. Escríbela en `CLAUDE.md`, que se vuelve a leer después de compactar.

</div>

Lo que ya sabes del capítulo 1 es la mejor ayuda: `/clear` al cambiar de tarea. Una ventana sin restos de la tarea anterior deja sitio para lo que importa ahora. Cómo controlar el resumen y el gasto es el capítulo 5.

**Cada sesión empieza de cero.** Claude no recuerda lo que hablasteis ayer, salvo que reabras esa sesión o que esté escrito en `CLAUDE.md` o en la memoria.

## Práctica

Un script calcula mal el IVA y sus pruebas fallan. Vas a mirar cómo lo resuelve Claude y cuánto contexto gasta. Prepara la carpeta:

```bash
mkdir -p ~/practicas-claude/cap02 && cd ~/practicas-claude/cap02
git init

cat > precio.sh <<'FIN'
#!/bin/bash
# Uso: precio.sh IMPORTE — añade el 21 % de IVA
importe=$1
echo $((importe * 12 / 10))
FIN

cat > pruebas.sh <<'FIN'
#!/bin/bash
# Comprueba precio.sh con dos importes
fallos=0
for caso in "100 121" "200 242"; do
  read -r importe esperado <<< "$caso"
  sale=$(bash precio.sh "$importe")
  if [ "$sale" = "$esperado" ]; then
    echo "bien: $importe -> $sale"
  else
    echo "MAL: $importe -> $sale, tenía que ser $esperado"
    fallos=$((fallos + 1))
  fi
done
exit $fallos
FIN

echo "# Precios con IVA" > README.md
git add . && git commit -m "Primera versión"
```

- [ ] Lanza `bash pruebas.sh` en la terminal: tienen que salir dos líneas con `MAL`.
- [ ] Abre `claude`, escribe `/context` y apunta el total y la línea `Messages`.
- [ ] Pide: «Las pruebas fallan: averigua por qué y arréglalo». Si te pide permiso, lee la orden y acéptala.
- [ ] Pulsa `Ctrl+O` y busca las tres fases: qué ha leído, qué ha cambiado y con qué lo ha comprobado. Vuelve con `Ctrl+O`.
- [ ] Mira si ha cambiado el archivo con `Update` o con una orden `Bash`.
- [ ] Escribe `/context` otra vez y compara `Messages`.
- [ ] Compruébalo tú: `! bash pruebas.sh` tiene que dar dos líneas con `bien`.
- [ ] Sal con `/exit` **sin hacer commit**: los capítulos 3 y 4 parten de la versión con el fallo.

<details class="aviso ejemplo">
<summary>Solución</summary>

El fallo está en la última línea de `precio.sh`: multiplicar por 12 y dividir entre 10 añade un 20 %. Lo normal es que quede así:

```bash
echo $((importe * 121 / 100))
```

Al probar esta práctica, Claude leyó los dos scripts, cambió la línea con `sed`, lanzó `pruebas.sh` y avisó de que Bash descarta los céntimos. `Messages` pasó de 2,6k a 7,6k. A ti te saldrán otros números y quizá otro orden.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cuáles son las tres fases del bucle?</summary>

Reunir contexto, actuar y comprobar. Se repiten hasta terminar.

</details>

<details class="aviso pregunta">
<summary>¿Qué podría hacer Claude sin herramientas?</summary>

Solo responder con texto.

</details>

<details class="aviso pregunta">
<summary>Has escrito tres mensajes cortos y la ventana está medio llena. ¿Por qué?</summary>

Porque también cuentan los archivos que ha leído y la salida de las órdenes, además de las instrucciones y las herramientas.

</details>

<details class="aviso pregunta">
<summary>¿Qué se puede perder al compactar?</summary>

Los detalles del principio de la conversación. Lo que está en `CLAUDE.md` se vuelve a leer.

</details>

<details class="aviso pregunta">
<summary>¿Recuerda Claude mañana lo que habéis hablado hoy?</summary>

No, si abres una sesión nueva. Sí, si reabres la misma, con `claude -c` por ejemplo.

</details>

## Para la chuleta

<img src="/img/cursos/claude-code/comunes/02-chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `leer → actuar → probar` | El bucle de Claude |
| `Ctrl+O` | Detalle de cada paso |
| `/context` | Qué llena la ventana |
| `Messages` | Lo que ocupa la charla |
| `compactar` | Resume al llenarse |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Claude Code, en inglés: [cómo funciona](https://code.claude.com/docs/en/how-claude-code-works), [la ventana de contexto](https://code.claude.com/docs/en/context-window) y [órdenes](https://code.claude.com/docs/en/commands).
- Comprobado con Claude Code 2.1.358 en Linux, en una sesión real en modo Auto: `/context` antes y después, el arreglo de la práctica y `Ctrl+O`. La compactación y lo demás salen de la documentación.

</details>
