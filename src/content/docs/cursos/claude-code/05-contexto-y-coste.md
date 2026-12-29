---
title: "Contexto y coste"
description: "Mirar lo que gastas, mantener pequeña la conversación con /clear y /compact, elegir modelo y esfuerzo, y no romper la caché sin querer."
sidebar: {"order": 5, "label": "05 · Contexto y coste", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Ver lo que gastas con `/usage`.
- Elegir entre `/clear`, `/compact` y `/rewind`.
- Pedir las cosas de forma que Claude lea menos.
- Cambiar de modelo y de esfuerzo sabiendo qué cuesta.
- Evitar lo que rompe la caché.

</div>

## Por qué una conversación larga gasta más

El modelo no recuerda nada entre un paso y el siguiente. Cada vez, Claude Code le envía **la conversación entera**: las instrucciones, tus mensajes, los archivos leídos y las salidas de las órdenes.

Por eso un archivo grande no se paga una sola vez: viaja también en todos los pasos que vengan después. Y por eso «gracias» cuesta más al final de una sesión larga que al principio.

Gastar menos consiste, sobre todo, en llevar menos cosas encima. De paso, Claude trabaja mejor, porque lo importante no se pierde entre lo que ya no sirve.

## Ver lo que gastas

`/context`, del capítulo 2, dice cuánto ocupa la conversación **ahora**. `/usage` dice cuánto has gastado **hasta ahora**. Esto es parte de lo que enseña:

```text
Session
Estimated cost:         $0.3016
Prompt cache (main):    2 requests · 57% of input tokens from cache · no misses · warm

Current session                          54% used
Resets 2:40am
Current week (all models)                25% used
```

- **Con una suscripción**, mira las barras: qué parte de tu límite llevas usada y cuándo se renueva. `Estimated cost` no es lo que vas a pagar.
- **Con una cuenta de Console**, que se paga por uso, mira `Estimated cost`. Es una estimación: la factura está en Console.

Más abajo, con una suscripción, sale en qué se te va el consumo y qué puedes hacer. Por ejemplo, `Start fresh when you switch tasks · run /clear`. Pulsa `d` para ver el último día y `w` para la última semana. Solo cuenta lo hecho en ese ordenador.

## Vaciar, resumir o volver atrás

| Situación | Usa |
|---|---|
| Cambias de tarea | `/clear` |
| Sigues con la misma, pero la charla ya es larga | `/compact` |
| Te has metido por un camino que no vale | `/rewind` |

`/clear` es lo más barato: empieza de cero. Si crees que volverás, ponle nombre al salir, `/clear informe`, y la encontrarás con `/resume`.

`/compact` cambia la conversación por un resumen. Es lo mismo que hace Claude Code solo cuando se llena la ventana, pero lo lanzas tú y puedes decirle qué no debe perder:

```text
/compact conserva los números de los pedidos sin cobrar
```

Hazlo entre dos pasos, cuando acabas algo, y no a mitad de un cambio. Después de compactar se vuelve a leer el `CLAUDE.md` de la raíz del proyecto; lo que solo estaba en la conversación queda como lo cuente el resumen.

`/rewind` es mejor que `/compact` para olvidar un intento fallido: quita esos mensajes en vez de resumirlos.

<div class="aviso info">
<p class="aviso-titulo">Cuándo compacta solo</p>

En los modelos actuales con una ventana de un millón de tokens, Claude Code compacta al acercarse a los 400 000, para que las sesiones largas gasten menos. Se cambia con `/autocompact`, pero lo recomendado es dejarlo en `auto`.

</div>

## Que lea menos

Lo que más llena la ventana son los archivos y las salidas largas. Unas cuantas costumbres lo reducen:

- **Di dónde está.** «El fallo está en `@precio.sh`, al calcular el IVA» evita que recorra medio proyecto.
- **Pide que filtre.** «Busca con `grep` las líneas con `ERROR`» en vez de «lee el registro».
- **Acorta las salidas.** `! mvn -q test` escribe mucho menos que `! mvn test`.
- **Deja el `CLAUDE.md` corto**: se carga en todas las sesiones. La documentación aconseja menos de 200 líneas.
- **Encarga lo pesado a un subagente**: lee en su propia ventana y devuelve un resumen. Gasta igualmente, pero no llena la tuya. Es el capítulo 10.

## Modelo y esfuerzo

El **modelo** decide la capacidad y el precio. El **esfuerzo**, cuánto razona antes de actuar; ese razonamiento también se paga.

| Orden | Para qué |
|---|---|
| `/model` | Elegir el modelo |
| `/effort` | Elegir el esfuerzo: `low`, `medium`, `high`, `xhigh` o `max` |

Para la mayor parte del trabajo de programación, la documentación aconseja Opus, y Sonnet, que cuesta menos, para tareas sencillas y bien definidas. En cuanto al esfuerzo, empieza con el que viene puesto. `low` va bien para cambios pequeños que vas a revisar; `high`, cuando hay casos difíciles o hay que comprobar mucho.

<div class="aviso ojo">
<p class="aviso-titulo"><code>Enter</code> cambia el modelo para todas las sesiones</p>

En los menús de `/model` y `/effort`, `Enter` guarda la elección como la tuya por defecto. Para cambiar solo la sesión abierta, pulsa **`s`**. Escribir la orden con el valor, como `/effort low`, también lo guarda.

</div>

## La caché

Volver a procesar toda la conversación en cada paso sería lento y caro. Para evitarlo, el servidor guarda lo que ya ha procesado: es la **caché de prompts**. Funciona sola.

<div class="aviso info">
<p class="aviso-titulo">Cuánto ahorra</p>

Leer de la caché cuesta entre el 2,5 % y el 10 % de lo que cuesta procesar ese texto de nuevas, según el modelo. Guardarlo la primera vez cuesta más de lo normal: un 25 % más si la caché dura cinco minutos y el doble si dura una hora.

</div>

Tiene una regla: solo sirve si **el principio de lo que se envía es idéntico** al de la vez anterior. Añadir al final no la rompe; cambiar algo del principio obliga a procesar otra vez todo lo que va detrás.

| Acción | ¿Se conserva la caché? |
|---|:---:|
| Seguir hablando | ✅ |
| Editar archivos | ✅ |
| Cambiar de modo de permisos | ✅ |
| `/rewind` | ✅ |
| Cambiar de modelo | — |
| `/compact` | En parte |
| Una pausa larga | — |

- **Cambiar de modelo**: cada uno tiene su caché. Si la caché sigue viva, Claude Code avisa antes: `This conversation is cached for the current model`. Elige el modelo al empezar la tarea.
- **Cambiar el esfuerzo** la conserva en los modelos más recientes y la rompe en los anteriores.
- **`/compact`** la rehace, pero con una conversación mucho más corta.
- **Una pausa larga**: la caché caduca. Dura una hora desde el último mensaje con una suscripción, y cinco minutos si pagas por uso o ya has pasado el límite de tu plan.

<div class="aviso consejo">
<p class="aviso-titulo">Compacta antes de la pausa, no después</p>

Resumir también obliga a leer toda la conversación. Con la caché caliente es barato; al volver al día siguiente, no. Si vas a dejar una sesión larga, haz `/compact` antes de irte.

</div>

En `/usage`, la línea `Prompt cache` lo resume: qué parte ha salido de la caché, cuántas veces ha fallado (`misses`) y si sigue viva (`warm`) o ha caducado (`cold`).

## Práctica

Vas a hacer la misma pregunta de dos formas y a comparar lo que ocupan. Prepara un registro de 600 pedidos:

```bash
mkdir -p ~/practicas-claude/cap05 && cd ~/practicas-claude/cap05
git init

for i in $(seq 1 600); do
  estado="INFO  pedido $i cobrado: $((i * 7 % 90 + 10)) euros"
  case $i in
    137|412|588) estado="ERROR pedido $i sin cobrar: tarjeta caducada" ;;
  esac
  printf '2026-12-01 10:%02d:%02d %s\n' $((i / 60)) $((i % 60)) "$estado"
done > pedidos.log

git add . && git commit -m "Registro de pedidos"
```

- [ ] Abre `claude`, escribe `/context` y apunta `Messages`.
- [ ] Pide: «Lee pedidos.log entero, sin usar órdenes de terminal, y dime qué pedidos no se han cobrado».
- [ ] Escribe `/context` otra vez y apunta cuánto ha crecido `Messages`.
- [ ] Escribe `/usage`, busca `Prompt cache` y cierra con `Esc`.
- [ ] Escribe `/compact conserva los números de los pedidos sin cobrar` y vuelve a mirar `/context`.
- [ ] Pregunta: «¿Qué pedidos no se han cobrado? Responde de memoria, sin leer nada». Tiene que acertar los tres.
- [ ] Empieza de cero con `/clear` y pide lo mismo de otra forma: «Busca con grep las líneas con ERROR de pedidos.log y dime qué pedidos no se han cobrado».
- [ ] Mira `/context` por última vez y compara con la lectura completa.
- [ ] Escribe `/effort`, mira en qué nivel estás y sal con `Esc`, sin cambiar nada.
- [ ] Sal con `/exit`.

<details class="aviso ejemplo">
<summary>Solución</summary>

Los pedidos sin cobrar son el 137, el 412 y el 588. Al probar esta práctica, `Messages` quedó así:

| Momento | `Messages` |
|---|---:|
| Al empezar | 2,6k |
| Después de leer el archivo entero | 27,7k |
| Después de `/compact` | 6,6k |
| Con `grep`, en una sesión nueva | 6,7k |

La respuesta fue la misma. Leer el archivo entero añadió 25 000 tokens, y `grep`, unos 4 000, y eso que Claude lanzó una segunda orden para asegurarse. A ti te saldrán otros números, pero la diferencia será parecida.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué un archivo grande sigue costando después de leerlo?</summary>

Porque forma parte de la conversación, que se envía entera en cada paso.

</details>

<details class="aviso pregunta">
<summary>Has terminado una tarea y empiezas otra que no tiene que ver. ¿<code>/clear</code> o <code>/compact</code>?</summary>

`/clear`. Un resumen de lo anterior no te sirve y ocupa sitio.

</details>

<details class="aviso pregunta">
<summary>Tienes una suscripción y <code>/usage</code> dice <code>Estimated cost: $3.20</code>. ¿Vas a pagar eso?</summary>

No. Con una suscripción, lo que cuenta son las barras de uso.

</details>

<details class="aviso pregunta">
<summary>Quieres probar otro modelo solo en esta sesión. ¿Qué tecla pulsas en <code>/model</code>?</summary>

`s`. Con `Enter` se queda guardado para las siguientes.

</details>

<details class="aviso pregunta">
<summary>Vuelves a una sesión larga al día siguiente y la primera respuesta tarda más. ¿Por qué?</summary>

La caché ha caducado y hay que procesar otra vez toda la conversación.

</details>

<details class="aviso pregunta">
<summary>¿Rompe la caché editar un archivo que Claude ya había leído?</summary>

No. En la conversación sigue la copia que leyó.

</details>

## Para la chuleta

<img src="/img/cursos/claude-code/comunes/05-chuleta.svg" alt="Lo que añade el capítulo 05 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `/usage` | Lo que llevas gastado |
| `/compact conserva …` | Resume sin perder eso |
| `/clear nombre` | Vacía y guarda con nombre |
| `/model` | Elige el modelo |
| `/effort` | Elige cuánto razona |
| `/model, tecla s` | Solo en esta sesión |
| `/autocompact` | Cuándo compacta solo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Claude Code, en inglés: [costes](https://code.claude.com/docs/en/costs), [caché de prompts](https://code.claude.com/docs/en/prompt-caching), [la ventana de contexto](https://code.claude.com/docs/en/context-window) y [modelos y esfuerzo](https://code.claude.com/docs/en/model-config). Los porcentajes de la caché salen de los [precios de la API](https://platform.claude.com/docs/en/about-claude/pricing).
- Comprobado con Claude Code 2.1.358 en Linux, en sesiones reales con una suscripción: las dos formas de preguntar, `/usage`, `/compact` y lo que conserva, `/clear`, los menús de `/model`, `/effort` y `/autocompact`, y el aviso al cambiar de modelo. La duración de la caché, el pago por uso y lo demás salen de la documentación.

</details>
