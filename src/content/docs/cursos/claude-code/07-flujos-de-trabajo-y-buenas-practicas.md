---
title: "Flujos de trabajo y buenas prácticas"
description: "Pedir con precisión, aclarar una idea antes de programarla, darle a Claude una comprobación que pueda ejecutar y hacer que otro revise el resultado."
sidebar: {"order": 7, "label": "07 · Flujos de trabajo y buenas prácticas", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Escribir peticiones que no haya que corregir después.
- Arreglar un fallo empezando por una prueba que lo demuestre.
- Convertir una idea a medias en una especificación.
- Darle a Claude una forma de saber si ha terminado.
- Pedir una revisión a quien no ha escrito el código.

</div>

## El recorrido

Un cambio pequeño se pide y ya está. Uno grande sale mejor por pasos:

<pre class="mermaid">flowchart LR
    E[Explorar] --&gt; P[Planificar]
    P --&gt; I[Implementar]
    I --&gt; V[Verificar]
    V --&gt;|Falla| I
    V --&gt;|Todo bien| C[Commit]</pre>

*Cada paso evita rehacer el siguiente.*

| Tarea | Por dónde empezar |
|---|---|
| Cambiar un texto o un nombre | Implementar |
| Arreglar un fallo | Una prueba que falle |
| Añadir algo que tienes claro | Planificar |
| Añadir algo que no tienes claro | Una entrevista |
| Trabajar en código que no conoces | Explorar |

## Explorar

En un proyecto nuevo, pregunta como a alguien del equipo: primero lo general y después lo concreto.

```text
Dame una visión general de este proyecto
```

```text
¿Qué archivos intervienen al devolver un libro?
```

```text
Sigue el camino de una devolución, desde la pantalla hasta la base de datos
```

Aquí una pregunta vaga no es un problema. «¿Qué mejorarías en este archivo?» puede descubrirte algo que no habrías preguntado.

## Pedir con precisión

Claude ve el código, pero no lo que tienes en la cabeza. Di **dónde** está el problema, **qué** pasa y **cómo** será cuando esté bien:

| En vez de | Prueba con |
|---|---|
| Arregla la multa | 40 días de retraso dan 800 y el máximo son 500. Está en `@multa.sh` |
| Añade un calendario | Sigue el modelo de `@Agenda.java`. Sin bibliotecas nuevas |
| Haz la pantalla de ajustes | Hazla completa: con sus errores, vacía y guardando los cambios |

El último caso importa porque Claude suele hacer lo mínimo que cumple la petición. Si quieres más, dilo.

Lo que ya tengas, dáselo en vez de describirlo: un archivo con `@`, una captura pegada con `Ctrl+V` (`Alt+V` en Windows) o el mensaje de error completo.

## Un fallo: primero, la prueba

Pide una prueba que falle **antes** de tocar el código:

```text
Un libro devuelto 40 días tarde da una multa de 800, pero el máximo son 500. Añade antes a pruebas.sh un caso que falle, enséñame el fallo y después arregla multa.sh
```

Si la prueba falla, demuestra que Claude ha entendido el problema. Cuando pasa, demuestra que lo ha resuelto. Y se queda en el proyecto por si el fallo vuelve.

## Una idea a medias: que te entreviste

Si todavía no sabes bien qué quieres, dale la vuelta y que pregunte Claude:

```text
Quiero que los socios jóvenes paguen menos multa, pero no lo he pensado bien. Entrévistame hasta que puedas escribir la especificación y guárdala en ESPECIFICACION.md. No cambies los scripts
```

Salen preguntas con opciones. Se elige con `↑`, `↓` y `Enter`, y `Type something else` deja escribir otra respuesta:

```text
Si un socio cumple 18 con el libro prestado, ¿qué edad cuenta?
❯ 1. Al devolver
  2. Al vencer el plazo
  3. Al sacar el libro
  4. Type something else
```

Es mejor contestar a esto ahora que descubrirlo con el código hecho. Lee el archivo cuando termine: Claude también decide detalles por su cuenta.

Después, **`/clear`** y a construir desde el archivo. La sesión nueva empieza limpia, con lo acordado por escrito.

## Planificar

Con la especificación hecha, o si ya tenías claro lo que quieres, entra en el modo Plan del capítulo 3:

```text
Lee @ESPECIFICACION.md y prepara un plan corto para implementarla
```

En el plan, mira tres cosas: qué archivos va a cambiar, qué deja fuera y **cómo va a comprobar** que funciona. Corregir una línea del plan cuesta menos que corregir el código.

## Que pueda comprobar su trabajo

Claude para cuando el trabajo *parece* terminado. Si puede ejecutar algo que responda bien o mal, lo sabe de verdad: cambia, comprueba, corrige y vuelve a comprobar sin que intervengas.

Sirve cualquier cosa cuyo resultado pueda leer: unos tests, una compilación, un *linter* (el programa que busca errores de estilo) o un script tuyo. Se puede exigir más o menos:

| Cómo | Quién decide que está bien |
|---|---|
| «Lanza las pruebas y sigue hasta que pasen» | Claude |
| `/goal` | Otro modelo, después de cada turno |
| Un hook `Stop` | Tu script |

Para casi todo basta la primera. **`/goal`** es para trabajos largos, en los que Claude puede parar a medias:

```text
/goal bash pruebas.sh termina con código 0 y git status está limpio
```

Empieza a trabajar en ese momento y no para hasta cumplirlo: `Goal achieved`. Quien lo juzga solo lee la conversación, no ejecuta nada, así que la condición tiene que verse en ella. `/goal clear` lo quita. Los hooks son el capítulo 12.

<div class="aviso consejo">
<p class="aviso-titulo">Pide la prueba, no la promesa</p>

«Todo funciona» dice poco. Pide la orden que ha lanzado y lo que ha salido: leerlo es más rápido que repetirlo tú.

</div>

## Que lo revise otro

Quien ha escrito el código tiende a darlo por bueno. Un subagente empieza sin haber visto la conversación y lo mira de nuevas:

```text
Usa un subagente para comparar los cambios con @ESPECIFICACION.md: que esté cada regla y que cada caso límite tenga su prueba. Que informe solo de lo que afecte al resultado, no del estilo. No cambies nada
```

Si no tienes especificación, **`/code-review`** busca errores en los cambios de tu rama. Con `--fix`, además, los corrige.

<div class="aviso ojo">
<p class="aviso-titulo">Un revisor siempre encuentra algo</p>

Se le ha pedido que busque problemas. Por eso conviene limitarlo a lo que afecta al resultado. Si corriges todo lo que diga, acabarás con código de más y pruebas para casos imposibles.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">La revisión sigue en segundo plano</p>

Claude te devuelve el control antes de que el subagente termine: `Waiting for 1 background agent to finish`. Espera al informe antes de pedir el commit. Al probar la práctica no se esperó, y el fallo que encontró la revisión ya estaba dentro.

</div>

## Corregir el rumbo

Mira el primer minuto. Es cuando se ve si ha entendido otra cosa.

| Qué pasa | Qué haces |
|---|---|
| Va por mal camino | `Esc` y le explicas |
| Quieres deshacer lo último | `/rewind` |
| Lo has corregido dos veces y sigue mal | `/clear` y una petición mejor |

El tercer caso es el que más cuesta. Otra corrección se suma a una conversación llena de intentos fallidos; una petición nueva, con lo que ya has aprendido, suele ir mejor.

## Commit y pull request

Pídelos con tus palabras: «haz commit», «crea una pull request». Para lo segundo Claude necesita poder entrar en tu repositorio; en GitHub, lo más sencillo es tener instalado `gh` y haber iniciado sesión. Lee la descripción antes de darla por buena.

<div class="aviso info">
<p class="aviso-titulo">El commit puede ir a una rama nueva</p>

Si estás en `main`, Claude puede crear una rama y hacer ahí el commit. Te lo dice al terminar. Si lo quieres en `main`, pídelo así.

</div>

## Consejos que ya no hacen falta

Circulan muchos trucos de modelos anteriores. La documentación los da por superados:

| Consejo antiguo | Hoy |
|---|---|
| `IMPORTANTE`, en mayúsculas | Una frase normal; si no admite excepciones, un hook |
| «Piensa paso a paso» | El esfuerzo, con `/effort` |
| «No pares hasta acabar» | Una comprobación que tenga que pasar |
| Explicar las carpetas en `CLAUDE.md` | Claude ya las ve |

Queda una palabra que sí hace algo: `ultrathink`, dentro de una petición, pide razonar más solo en esa.

## Práctica

Una biblioteca cobra 20 céntimos por día de retraso, desde el tercero. Vas a arreglar un fallo y a añadir una tarifa nueva, con el recorrido completo.

```bash
mkdir -p ~/practicas-claude/cap07 && cd ~/practicas-claude/cap07
git init

cat > multa.sh <<'FIN'
#!/bin/bash
# Uso: multa.sh DIAS — multa, en céntimos, por devolver un libro con retraso
dias=$1
if [ "$dias" -le 2 ]; then
  echo 0
else
  echo $((dias * 20))
fi
FIN

cat > pruebas.sh <<'FIN'
#!/bin/bash
# Comprueba multa.sh: días de retraso y multa esperada
fallos=0
for caso in "0 0" "2 0" "3 60" "10 200"; do
  read -r dias esperado <<< "$caso"
  sale=$(bash multa.sh "$dias")
  if [ "$sale" = "$esperado" ]; then
    echo "bien: $dias días -> $sale"
  else
    echo "MAL: $dias días -> $sale, tenía que ser $esperado"
    fallos=$((fallos + 1))
  fi
done
exit $fallos
FIN

git add . && git commit -m "Primera versión"
```

**El fallo**

- [ ] Abre `claude` y pide el arreglo con el texto de «Un fallo: primero, la prueba». Tiene que salir una línea con `MAL` antes de que cambie `multa.sh`.
- [ ] Compruébalo tú: `! bash multa.sh 40` tiene que dar `500`.
- [ ] Pide: «Haz commit de los cambios». Fíjate en qué rama lo deja.

**La tarifa nueva**

- [ ] Escribe `/clear` y pide la entrevista con el texto de «Una idea a medias». Contesta lo que quieras; con la primera opción de cada pregunta te saldrá algo parecido a la solución.
- [ ] Lee `ESPECIFICACION.md` y busca algo que haya decidido Claude y no tú.
- [ ] Escribe `/clear`, pasa a Plan con `Shift+Tab` y pide el plan con el texto de «Planificar».
- [ ] Busca en el plan cómo lo va a comprobar y acéptalo con `Yes, and use auto mode`.
- [ ] Pide la revisión con el texto de «Que lo revise otro» y **espera al informe**.
- [ ] Decide qué merece la pena corregir y pídelo.
- [ ] Escribe `/goal bash pruebas.sh termina con código 0 y git status está limpio`. Tiene que hacer el commit y acabar con `Goal achieved`.
- [ ] Sal con `/exit`.

<details class="aviso ejemplo">
<summary>Solución</summary>

Al probar esta práctica, el arreglo fue calcular la multa y dejarla en 500 si pasaba de ahí, con el caso `40 500` en `pruebas.sh`. El commit fue a una rama nueva, `tope-multa`.

La entrevista tuvo ocho preguntas. Con la primera opción de cada una quedó esto:

| | General | Joven |
|---|---|---|
| Edad | 18 o más, o sin indicar | De 0 a 17 |
| Días sin multa | 2 | 2 |
| Céntimos por día | 20 | 10 |
| Máximo | 500 | 250 |

Se usa así: `multa.sh 10 17` da `100`, y `multa.sh 10 18`, `200`. Claude decidió por su cuenta que una edad vacía o con decimales es un error, y lo dijo al terminar.

El plan empezaba por las pruebas: 15 casos nuevos, de los que 11 fallaban antes de tocar `multa.sh`. Con todas pasando, la revisión encontró un fallo de verdad: `multa.sh 10 '²'` daba `200` en vez de un error. Los 20 casos estaban bien, pero ninguno probaba eso.

A ti te saldrán otras preguntas y otro informe. Lo que tiene que coincidir es el final: todas las pruebas con `bien` y nada pendiente en `git status`.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué pedir que la prueba falle antes de arreglar el fallo?</summary>

Porque demuestra que reproduce el problema. Una prueba que nunca ha fallado puede no estar comprobando nada.

</details>

<details class="aviso pregunta">
<summary>¿Para qué sirve <code>/clear</code> entre la especificación y el código?</summary>

Para construir con la ventana limpia. Lo acordado no se pierde: está en el archivo.

</details>

<details class="aviso pregunta">
<summary>Claude dice «he terminado y todo funciona». ¿Qué le pides?</summary>

La orden que ha lanzado para comprobarlo y su salida.

</details>

<details class="aviso pregunta">
<summary>Has corregido dos veces lo mismo y sigue mal. ¿Qué haces?</summary>

`/clear` y una petición nueva que incluya lo que has aprendido.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no sirve «/goal que el código sea bueno»?</summary>

Porque nada en la conversación puede demostrarlo. Hace falta algo que se vea, como unas pruebas que pasan.

</details>

<details class="aviso pregunta">
<summary>La revisión devuelve doce sugerencias. ¿Las aplicas todas?</summary>

No. Solo las que afectan al resultado.

</details>

## Para la chuleta

<img src="/img/cursos/claude-code/comunes/07-chuleta.svg" alt="Lo que añade el capítulo 07 a la chuleta" width="700" height="334" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `prueba que falle antes` | Para arreglar un fallo |
| `Entrévistame…` | Aclara una idea a medias |
| `ESPECIFICACION.md` | Lo acordado, por escrito |
| `/goal condición` | Sigue hasta cumplirla |
| `/goal clear` | Quita el objetivo |
| `Usa un subagente…` | Revisión sin prejuicios |
| `/code-review` | Busca errores en tu rama |
| `2 fallos → /clear` | Mejor pedirlo de nuevo |
| `ultrathink` | Razona más, una vez |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Claude Code, en inglés: [buenas prácticas](https://code.claude.com/docs/en/best-practices), [flujos habituales](https://code.claude.com/docs/en/common-workflows), [`/goal`](https://code.claude.com/docs/en/goal) y [`/code-review`](https://code.claude.com/docs/en/code-review-local).
- Comprobado con Claude Code 2.1.358 en Linux, en sesiones reales y en modo Auto: la práctica entera, con la prueba que falla, la entrevista, el plan, la revisión con un subagente, los commits y `/goal`. Desde la entrevista, con `--safe-mode`, que apaga las personalizaciones del equipo. `/code-review`, las pull requests, `ultrathink` y los consejos superados salen de la documentación.

</details>
