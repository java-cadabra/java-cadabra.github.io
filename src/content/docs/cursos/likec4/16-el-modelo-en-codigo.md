---
title: "El modelo en código"
description: "Cómo leer el modelo de LikeC4 desde un script de Node.js, recorrer sus elementos, relaciones y vistas, convertir una norma de arquitectura en una comprobación que falla y qué más se puede hacer desde código."
sidebar: {"order": 16, "label": "16 · El modelo en código", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Para qué sirve leer tu modelo desde un programa.
- Cargarlo en un script y recorrer elementos, relaciones y vistas.
- Convertir una norma de arquitectura en una comprobación que falla.
- Qué más se puede hacer desde código: construir modelos, cambiarlos y generar archivos.

</div>

Este capítulo es opcional: para dibujar y publicar tu modelo no lo necesitas.

## Para qué leer el modelo desde un programa

Hasta ahora tu modelo sirve para mirarlo. Pero también es un conjunto de datos: qué servicios hay, en qué puerto escucha cada uno y quién llama a quién. Con un programa puedes:

- **sacar un informe**, como la lista de servicios con su puerto;
- **comprobar una norma**, como «todo servicio tiene un puerto», y parar la CI si no se cumple.

`likec4 validate` comprueba que el modelo está bien escrito. No sabe nada de tus normas: un servicio sin puerto es válido. Es la misma diferencia que hay en Java entre el compilador y ArchUnit.

<div class="aviso info">
<p class="aviso-titulo">Qué es la API del modelo</p>

Una API es el conjunto de clases y métodos que una biblioteca te ofrece. La **API del modelo** es la de LikeC4 para leer tus `.c4`. Viene en el paquete `likec4` que instalaste en el capítulo 12, y se usa desde JavaScript o TypeScript, no desde Java.

</div>

<pre class="mermaid">flowchart LR
  c4[&quot;Archivos .c4&quot;] --&gt; carga[&quot;LikeC4.fromWorkspace&quot;]
  carga --&gt; modelo[&quot;Modelo: elementos, relaciones y vistas&quot;]
  modelo --&gt; script[&quot;Tu script: informe y normas&quot;]</pre>

*El script no lee el texto de los `.c4`: LikeC4 los analiza y te da objetos ya enlazados.*

## El JavaScript que hace falta

<div class="aviso info">
<p class="aviso-titulo">Qué son Node.js y un archivo <code>.mjs</code></p>

**Node.js** ejecuta JavaScript fuera del navegador; ya lo usas para la CLI. Un `.mjs` es un archivo de JavaScript que puede usar `import`. No se compila: `node informe.mjs` lo ejecuta directamente, como `java Informe.java`.

</div>

Todo lo que vas a usar se parece a algo de Java:

| JavaScript | En Java |
|---|---|
| `const x = …` | `final var x = …` |
| `import { A } from 'b'` | `import b.A;` |
| `await tarea()` | `tarea().join()` |
| `for (const x of lista)` | `for (var x : lista)` |
| `x => x.title` | `x -> x.title()` |
| `console.log(x)` | `System.out.println(x)` |

Dos detalles más:

- Un texto entre comillas invertidas admite variables con `${…}`: `` `puerto ${puerto}` ``.
- `await` espera a que termine una operación que tarda, como leer archivos. Lo que devuelve sin él es una promesa, parecida a un `CompletableFuture`.

## Cargar el modelo

```js
import { LikeC4 } from 'likec4'

const likec4 = await LikeC4.fromWorkspace(import.meta.dirname, { throwIfInvalid: true })
const modelo = await likec4.computedModel()

console.log(modelo.element('camunda').title)

await likec4.dispose()
```

Escribe «Camunda 8». Línea a línea:

- `fromWorkspace` busca y analiza los `.c4` de una carpeta y de sus subcarpetas. `import.meta.dirname` es la carpeta del propio script: así funciona lo lances desde donde lo lances.
- `computedModel()` da el modelo **calculado**: ya se sabe qué muestra cada vista, pero no en qué posición. Es rápido y basta para leer. Para dibujar está `layoutedModel()`, con posiciones y tamaños.
- `dispose()` libera lo que LikeC4 tiene abierto, como cerrar un recurso en Java.

El modelo es de solo lectura: hagas lo que hagas con él, tus `.c4` no cambian.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>throwIfInvalid</code>, un modelo roto no detiene el script</p>

Por defecto, si un `.c4` tiene un error, LikeC4 lo escribe en la terminal y sigue con lo que ha entendido. En la prueba, con el tipo de la pasarela mal escrito, el script terminó bien, con código 0 (observado con la 1.61.1). Con `throwIfInvalid: true` se detiene, y entre lo que escribe está esto:

```text
Error: Invalid model:
  …/arquitectura/reservas.c4:43 Could not resolve reference to ElementKind named 'externa'.
```

El número de línea cuenta desde 0, como en `likec4 validate`: el error está en la 44 de tu editor.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Fuera de <code>arquitectura/</code>, el script no encuentra LikeC4</p>

Node.js busca los paquetes en el `node_modules` de la carpeta del script y en las de más arriba. Si guardas el script en otro sitio, o no has hecho `npm install`, falla:

```text
Error [ERR_MODULE_NOT_FOUND]: Cannot find package 'likec4' imported from …
```

</div>

## Recorrer el modelo

Los ejemplos que siguen van después de obtener `modelo` y antes de `dispose()`.

### Los elementos

`element` da un elemento por su nombre completo, y `elementsOfKind`, todos los de un tipo:

```js
const pagos = modelo.element('reservas.servicio-pagos')
console.log(pagos.title, pagos.technology)

for (const servicio of modelo.elementsOfKind('servicio')) {
  console.log(servicio.id, servicio.getMetadata('puerto'))
}
```

`id`, `title`, `kind` y `technology` son propiedades, sin paréntesis. `description` también, pero da un objeto: el texto está en `description.text`. Los metadatos se piden con `getMetadata('clave')`. Si el elemento no tiene esa clave, devuelve `undefined`, el «no hay valor» de JavaScript.

Si el nombre no existe, `element` lanza un error (`Element noexiste not found`) y `findElement` devuelve `null`.

<div class="aviso info">
<p class="aviso-titulo">Un metadato puede ser una lista</p>

Su valor es siempre un texto o una lista de textos, nunca un número: el puerto es `'9084'`. Es lista si la escribiste entre corchetes o si la misma clave se juntó con `extend`, como el `tipo` de la relación de Camunda 8 con Clientes en el capítulo 05. Se distingue con `Array.isArray(valor)`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Un tipo mal escrito no da error: la lista sale vacía</p>

`elementsOfKind('servico')` no falla, devuelve cero elementos. El bucle no da ninguna vuelta y tu norma parece cumplirse siempre. ArchUnit, en cambio, falla por defecto cuando una regla no encuentra ninguna clase. Aquí lo compruebas tú: primero, que has encontrado algo.

</div>

### Las relaciones

Desde un elemento puedes ir en las dos direcciones:

| Método | Qué da |
|---|---|
| `incoming()` | relaciones que llegan |
| `incomers()` | elementos de los que llegan |
| `outgoing()` | relaciones que salen |
| `outgoers()` | elementos a los que van |

```js
const reservas = modelo.element('reservas.servicio-reservas')

for (const relacion of reservas.incoming()) {
  console.log(`${relacion.source.title} -> ${relacion.target.title}: ${relacion.title}`)
}
```

```text
Cliente -> Reservas: Reserva un viaje
Camunda 8 -> Reservas: Reserva vuelo, hotel y coche
Camunda 8 -> Cancelar coche: Deshace la reserva de coche
```

La tercera llega a `cancelar-coche`, que está dentro de Reservas: por defecto cuentan también las relaciones de los hijos. Con `incoming('direct')` solo salen las del propio elemento.

### Las vistas

```js
for (const vista of pagos.views()) {
  console.log(vista.id, vista.title)
}
```

Son las vistas en las que sale Pagos. `modelo.views()` da todas, y `modelo.view('index')`, una.

### Iteradores: como un `Stream`

Casi todos los métodos que dan varias cosas devuelven un **iterador**. Se usa como un `Stream`: `filter`, `map` y, al final, `toArray()` para tener una lista.

```js
const nombres = pagos.incomers().map(e => e.title).toArray()
console.log(nombres.join(', '))
```

`join` une los textos de una lista, como `String.join`. Solo lo tienen las listas: sin `toArray()`, el error es `nombres.join is not a function`.

<div class="aviso ojo">
<p class="aviso-titulo">Un iterador solo se recorre una vez, y la segunda no avisa</p>

En Java, reutilizar un `Stream` lanza una excepción. Aquí, el segundo recorrido sale vacío sin decir nada (observado con la 1.61.1). Si vas a usar el resultado dos veces, guárdalo con `toArray()`.

</div>

## Una norma que falla

Un programa le dice a la terminal si ha ido bien con su **código de salida**: 0 es bien y cualquier otro número, mal. Es lo que mira la CI para poner un paso en rojo. En Java es `System.exit(1)`; aquí se apunta así:

```js
process.exitCode = 1
```

El script sigue hasta el final y sale con ese código. Así puedes enseñar todos los fallos juntos, y no solo el primero. Para los mensajes de error está `console.error`, el `System.err` de Java.

Con eso, una norma son tres pasos: buscar los elementos, apuntar los que no cumplen y salir con 1 si hay alguno.

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

Cada servicio lleva su puerto en `metadata` desde el capítulo 03. Si mañana añades un séptimo servicio y se te olvida el puerto, nada te avisa. La práctica lo arregla con `arquitectura/informe.mjs`. En GitHub Actions bastaría otro paso con `node informe.mjs`, después de instalar las dependencias; no lo pide la práctica.

</div>

Si llegas a tener muchas normas, la guía propone escribirlas como tests con **Vitest**, que es a JavaScript lo que JUnit a Java.

## Qué más se puede hacer desde código

No entra en la práctica. Es para que sepas que existe.

### Construir un modelo sin `.c4`: el builder

Un *builder* construye un objeto por pasos, como los de Lombok. El de LikeC4 sirve para tests o para crear un modelo desde otra fuente:

```js
import { Builder } from 'likec4/model/builder'

const modelo = Builder
  .specification({ elements: ['servicio'] })
  .model(({ servicio, rel }, _) => _(
    servicio('pagos', { title: 'Pagos' }),
    servicio('reservas', { title: 'Reservas' }),
    rel('reservas', 'pagos', 'Cobra'),
  ))
  .toLikeC4Model()

console.log(modelo.element('pagos').incomers().map(e => e.title).toArray())
```

Por cada tipo de la especificación hay una función con su nombre, aquí `servicio`. El resultado se consulta igual que tu modelo.

### Cambiar un modelo cargado

Hay dos formas, y solo una toca tus archivos:

| Forma | Cambia los `.c4` |
|---|---|
| `likec4.toBuilder()` | — |
| `likec4.modelEdits.apply(…)` | ✅ |

`toBuilder()` te da un builder con tu modelo dentro, para añadir piezas en memoria. Volver a declarar un elemento **sustituye** sus propiedades: las que no repitas se pierden.

`modelEdits` hace desde código lo que ya hace la CLI: aplicar un `diff` o borrar un elemento con todo lo que lo nombra. Antes de `apply`, `preview` enseña cómo quedaría cada archivo sin escribir nada.

### Un modelo con tipos

```bash
npx likec4 gen model -o modelo.ts
```

Crea un archivo de TypeScript, que es JavaScript con tipos, con todo tu modelo dentro. La ventaja es que el compilador conoce tus nombres: `likec4model.element('reservas.servicio-pago')`, sin la «s», no compila. Además, funciona en el navegador, donde `fromWorkspace` no puede leer archivos.

A cambio, es una foto fija: si cambias un `.c4`, hay que generarlo otra vez.

### De datos a `.c4`

`generate` va en sentido contrario: recibe datos y devuelve el texto de un `.c4`. Sirve para importar servicios desde otro sitio, como un catálogo:

```js
import { generate } from 'likec4/generators/likec4'

console.log(generate({
  elements: [{ id: 'pagos', kind: 'servicio', title: 'Pagos', metadata: { puerto: '9084' } }],
}))
```

```likec4
model {
  pagos = servicio 'Pagos' {
    metadata {
      puerto '9084'
    }
  }
}
```

<div class="aviso ojo">
<p class="aviso-titulo">No sirve para reescribir tus archivos</p>

Pierde los comentarios y el reparto en varios archivos. Y no admite `rank` ni `global style`, que usas desde los capítulos 07 y 08: con tu modelo entero, `likec4.toDSL()` falla con `not implemented` (observado con la 1.61.1). Para dar formato está `likec4 format`.

</div>

### Tu propia orden en `likec4 gen`

Un **generador** es una función que recibe el modelo y escribe archivos. Va en la configuración del proyecto, que entonces tiene que ser un archivo de código, como `likec4.config.mjs`, en vez de `likec4.config.json`:

```js
import { defineConfig } from 'likec4/config'

export default defineConfig({
  name: 'reservas-viaje',
  title: 'Sistema de reservas de viaje',
  generators: {
    puertos: async ({ likec4model, ctx }) => {
      const lineas = likec4model.elementsOfKind('servicio')
        .map(s => `${s.title}: ${s.getMetadata('puerto')}`)
        .toArray()
      await ctx.write({ path: 'puertos.txt', content: lineas.join('\n') })
    },
  },
})
```

`npx likec4 gen puertos` escribe `puertos.txt` junto a la configuración. Para un informe en la terminal, un script como el de la práctica es más sencillo.

## Práctica

Parte de tu modelo del capítulo 14, con LikeC4 instalado en `arquitectura/` desde el 12. Solo creas un archivo, `arquitectura/informe.mjs`; los `.c4` no cambian.

### Cargar el modelo

- [ ] Abre una terminal en `arquitectura/`. Si no existe la carpeta `node_modules`, instala las dependencias:

  ```bash
  npm install
  ```

- [ ] Crea `arquitectura/informe.mjs` e importa `LikeC4` de `'likec4'`.
- [ ] Carga la carpeta del script con `fromWorkspace`, y haz que se detenga si el modelo no es válido.
- [ ] Guarda en `modelo` el modelo calculado.

### El informe

- [ ] Guarda en `servicios` la lista de elementos de tipo `servicio`, con `toArray()`.
- [ ] Recorre `servicios` con un `for`. Dentro, guarda en `puerto` el metadato `puerto` del servicio.
- [ ] También dentro, guarda en `usuarios` los títulos de los elementos que lo usan, con `incomers()`.
- [ ] Escribe una línea por servicio con su título, su puerto y quién lo usa.
- [ ] Después del bucle, libera LikeC4 con `dispose()`.
- [ ] Ejecútalo:

  ```bash
  node informe.mjs
  ```

  Salen seis servicios. A Reservas lo usan Cliente y Camunda 8; a Vuelos, Hoteles y Alquiler de coches, nadie.

### La norma

- [ ] Antes del bucle, crea una lista vacía: `const fallos = []`.
- [ ] Si `servicios.length` es 0, añade un mensaje a `fallos` con `fallos.push('…')`.
- [ ] Dentro del bucle, si el servicio no tiene puerto (`if (!puerto)`), añade otro mensaje con su título.
- [ ] Al final del archivo, escribe cada fallo con `console.error`.
- [ ] Debajo, si `fallos.length` es mayor que 0, haz que el script salga con código 1.

### Comprobar que falla cuando debe

- [ ] Ejecuta otra vez `node informe.mjs` y, justo después, mira su código de salida. Tiene que ser 0:

  ```bash
  echo $?
  ```

- [ ] En `reservas.c4`, borra el bloque `metadata` de Vuelos y guarda.
- [ ] Repite las dos órdenes: ahora sale tu mensaje sobre Vuelos y el código es 1.
- [ ] Devuelve a Vuelos su puerto, `'9081'`, y guarda.

### Corregir

- [ ] Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

`arquitectura/informe.mjs`:

```js
import { LikeC4 } from 'likec4'

const likec4 = await LikeC4.fromWorkspace(import.meta.dirname, { throwIfInvalid: true })
const modelo = await likec4.computedModel()

const servicios = modelo.elementsOfKind('servicio').toArray()
const fallos = []

if (servicios.length === 0) {
  fallos.push('No hay ningún servicio en el modelo')
}

for (const servicio of servicios) {
  const puerto = servicio.getMetadata('puerto')
  const usuarios = servicio.incomers().map(e => e.title).toArray()

  console.log(`${servicio.title} · puerto ${puerto} · lo usan: ${usuarios.join(', ') || 'nadie'}`)

  if (!puerto) {
    fallos.push(`${servicio.title} no tiene puerto`)
  }
}

await likec4.dispose()

for (const fallo of fallos) {
  console.error(`FALLO: ${fallo}`)
}
if (fallos.length > 0) {
  process.exitCode = 1
}
```

Lo que escribe con tu modelo:

```text
Clientes · puerto 9080 · lo usan: Camunda 8
Vuelos · puerto 9081 · lo usan: nadie
Hoteles · puerto 9082 · lo usan: nadie
Alquiler de coches · puerto 9083 · lo usan: nadie
Pagos · puerto 9084 · lo usan: Camunda 8
Reservas · puerto 9090 · lo usan: Cliente, Camunda 8
```

Y sin el puerto de Vuelos, la línea de Vuelos dice `puerto undefined`, al final sale `FALLO: Vuelos no tiene puerto` y el código de salida es 1.

`|| 'nadie'` pone ese texto cuando no hay usuarios: en JavaScript, un texto vacío cuenta como falso. Por lo mismo funciona `if (!puerto)`.

</details>

## Repaso

<details class="aviso pregunta">
<summary>Un servicio no tiene puerto. ¿Lo detecta <code>likec4 validate</code>?</summary>

No. El modelo está bien escrito, así que es válido. Que todo servicio tenga puerto es una norma tuya y la compruebas con la API del modelo.

</details>

<details class="aviso pregunta">
<summary>Tu norma nunca falla, ni cuando quitas un puerto. ¿Qué miras primero?</summary>

Que el tipo de `elementsOfKind` esté bien escrito. Si no existe, la lista sale vacía sin dar error, y el bucle no comprueba nada.

</details>

<details class="aviso pregunta">
<summary>¿Por qué a Reservas le llega una relación que en el modelo va a <code>cancelar-coche</code>?</summary>

Porque `incoming()` cuenta también las relaciones de los hijos. Con `incoming('direct')` solo salen las del propio elemento.

</details>

<details class="aviso pregunta">
<summary>¿Por qué se pone <code>throwIfInvalid: true</code>?</summary>

Porque sin él un modelo con errores se carga a medias y el script puede terminar con código 0.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>fromWorkspace</code> y el modelo que crea <code>likec4 gen model</code>?</summary>

`fromWorkspace` lee los `.c4` cada vez que se ejecuta, y solo en Node.js. El otro es una foto fija con tipos, que también vale en el navegador y hay que volver a generar si cambia el modelo.

</details>

## Para la chuleta

<img src="/img/cursos/likec4/comunes/16-chuleta.svg" alt="Lo que añade el capítulo 16 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `LikeC4.fromWorkspace(c)` | Carga el modelo |
| `throwIfInvalid: true` | Falla si hay errores |
| `likec4.computedModel()` | Modelo para consultar |
| `m.elementsOfKind('t')` | Elementos de un tipo |
| `e.getMetadata('k')` | Un metadato |
| `e.incomers()` | Quién lo usa |
| `e.outgoers()` | A quién usa |
| `gen model -o m.ts` | Modelo con tipos |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [API del modelo](https://likec4.dev/tooling/model-api/)
- [Referencia del modelo](https://likec4.dev/tooling/model-api/reference/)
- [Builder del modelo](https://likec4.dev/tooling/model-api/builder/)
- [Cambiar el modelo desde el código](https://likec4.dev/tooling/model-api/edit/)
- [Modelo tipado](https://likec4.dev/tooling/code-generation/model/)
- [Generar DSL de LikeC4](https://likec4.dev/tooling/code-generation/dsl/)
- [Generadores personalizados](https://likec4.dev/tooling/code-generation/custom/)
- [Validar tu modelo en CI](https://likec4.dev/guides/validate-your-model/)

</details>
