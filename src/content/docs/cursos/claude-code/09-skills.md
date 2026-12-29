---
title: "Skills"
description: "Guardar en un archivo un procedimiento que repites, para que Claude lo use solo cuando toca o para lanzarlo tú con una orden."
sidebar: {"order": 9, "label": "09 · Skills", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Reconocer cuándo algo merece una skill.
- Escribir la primera y hacer que Claude la use solo.
- Pasarle datos y darle información al momento.
- Reservar una skill para lanzarla tú.
- Ver lo que cuestan y quitar las que sobran.

</div>

## Qué es una skill

Una **skill** es un procedimiento escrito en un archivo. Claude lo lee cuando hace falta y lo sigue.

Sirve para lo que explicas una y otra vez: cómo se escriben las notas de una versión, qué se revisa antes de publicar o qué formato lleva un informe.

| | `CLAUDE.md` | Skill |
|---|---|---|
| Qué contiene | Normas que valen siempre | Un procedimiento concreto |
| Cuándo se lee | En todas las sesiones | Cuando hace falta |
| Cómo se usa | Sola | Sola o con `/nombre` |

De entrada, Claude solo ve el nombre y la descripción de cada skill. El resto lo lee al usarla, así que una skill larga apenas ocupa mientras no se usa.

Claude Code ya trae algunas, como `/code-review`, `/verify` o `/doctor`, que revisa tu instalación y propone arreglos.

## La primera skill

Es una carpeta con un archivo `SKILL.md`. El nombre de la carpeta es el nombre de la orden:

```text
.claude/skills/novedades/SKILL.md   →   /novedades
```

Dentro, una cabecera entre `---` y las instrucciones:

```markdown
---
description: Escribe las novedades de una versión para los clientes. Úsala cuando pidan novedades, notas de versión o qué ha cambiado desde la última.
---

Escribe las novedades de la próxima versión, desde la última etiqueta de Git.

- Dos apartados, `Nuevo` y `Arreglado`. Si uno queda vacío, no lo pongas.
- Una frase por cambio, escrita para quien compra, sin palabras técnicas.
- Deja fuera lo que el cliente no nota, como los tests.
```

Se puede usar de dos formas:

- **Sin nombrarla**: «escribe las novedades de la próxima versión». Claude ve que encaja y la carga.
- **Con su orden**: `/novedades`.

En los dos casos el resultado sigue tus reglas. No hace falta reiniciar: si creas o cambias una skill con la sesión abierta, se nota al momento.

<div class="aviso consejo">
<p class="aviso-titulo">También te la puede escribir Claude</p>

Después de hacer algo a tu gusto, pide: «Guarda esto como una skill del proyecto». Revisa el archivo como cualquier otro cambio.

</div>

## La descripción decide

Claude elige la skill **solo por la descripción**. Tiene que decir qué hace y cuándo usarla, con las palabras que usarías tú al pedirlo:

| Vaga | Concreta |
|---|---|
| Ayuda con versiones | Escribe las novedades de una versión. Úsala cuando pidan novedades o notas de versión |
| Para la base de datos | Crea migraciones de Flyway. Úsala al añadir o cambiar tablas |

- **Si no se activa sola**, añade a la descripción las palabras que has usado.
- **Si se activa cuando no toca**, hazla más concreta.

## Dónde guardarla

| Carpeta | Para quién |
|---|---|
| `.claude/skills/` | El proyecto; va a Git |
| `~/.claude/skills/` | Tú, en todos tus proyectos |

Si hay dos con el mismo nombre, gana **la tuya**, al revés que con los ajustes del capítulo 8.

<div class="aviso info">
<p class="aviso-titulo">La carpeta <code>.claude/commands/</code></p>

Es la forma antigua: un archivo por orden, `.claude/commands/novedades.md`. Sigue funcionando. Para lo nuevo, mejor una skill, porque puede llevar otros archivos.

</div>

## Pasarle datos

Lo que escribas detrás de la orden sustituye a `$ARGUMENTS`:

```markdown
Escribe las novedades de la versión $ARGUMENTS.
```

Con `/novedades 1.1`, Claude recibe «Escribe las novedades de la versión 1.1». Si hay varios datos, `$0` es el primero, `$1` el segundo, y así.

## Darle información al momento

Una línea que empieza por `!` y lleva una orden entre comillas invertidas se ejecuta **antes** de que Claude lea la skill. En su lugar queda el resultado:

```markdown
Estos son los commits, del más nuevo al más antiguo:

!`git log --format="%s%d"`
```

Claude no tiene que buscar nada: ya lo tiene delante.

## Skills que solo lanzas tú

Hay cosas que no quieres que Claude decida hacer, como publicar una versión. Con `disable-model-invocation: true`, la skill solo funciona si escribes su orden:

```markdown
---
description: Publica una versión de la tienda.
argument-hint: "[versión]"
disable-model-invocation: true
allowed-tools: Bash(git tag *)
---

Publica la versión $ARGUMENTS:

1. Mira que no haya cambios sin commit. Si los hay, para y dilo.
2. Crea la etiqueta `v$ARGUMENTS` con el mensaje `Versión $ARGUMENTS`.
3. Enseña las etiquetas que hay.
```

| Campo | Qué hace |
|---|---|
| `disable-model-invocation` | Solo la lanzas tú |
| `argument-hint` | Recuerda qué datos espera |
| `allowed-tools` | No pide permiso para esas órdenes |

Además, su descripción no ocupa contexto, porque Claude no la ve.

<div class="aviso ojo">
<p class="aviso-titulo">Lee las skills que no has escrito tú</p>

`allowed-tools` da permisos sin preguntar, y las líneas con `!` ejecutan órdenes. Una skill descargada o de un proyecto ajeno puede llevar las dos cosas. Ábrela antes de usarla.

</div>

## Más de un archivo

Si una skill crece, deja en `SKILL.md` lo principal y pon lo demás al lado:

```text
novedades/
├── SKILL.md
├── ejemplos.md
└── scripts/
    └── commits.sh
```

Dile en `SKILL.md` cuándo mirar cada uno: «Si dudas con el tono, lee `ejemplos.md`». Solo se leen cuando hacen falta.

## Ver las que tienes

- **`/skills`** las enseña con lo que ocupan. La barra espaciadora cambia cuándo se puede usar cada una.
- **`/skill-doctor`** dice cuánto cuestan y cuáles no se usan nunca.
- Para **borrar** una, borra su carpeta.

Escribir skills que funcionen siempre, y medirlo, da para mucho más. Tendrá su propio curso.

## Práctica

Una tienda escribe unas notas para sus clientes en cada versión. Vas a pedirlas sin skill y con ella.

```bash
mkdir -p ~/practicas-claude/cap09 && cd ~/practicas-claude/cap09
git init

echo "# Tienda" > README.md
git add . && git commit -m "Primera versión" && git tag v1.0

echo "Se puede pagar con Bizum" >> README.md
git commit -am "Pago con Bizum"
echo "Descuento con cupones" >> README.md
git commit -am "Cupones de descuento en el carrito"
echo "El total ya no suma dos veces el envío" >> README.md
git commit -am "Corrige el total, que sumaba dos veces el envío"
echo "Tests más rápidos" >> README.md
git commit -am "Reordena los tests para que tarden menos"
```

**Una skill que usa Claude**

- [ ] Abre `claude` y pide: «Escribe las novedades de la próxima versión». Fíjate en el formato y en cuántas órdenes lanza.
- [ ] Crea `.claude/skills/novedades/SKILL.md` con tu editor:

```markdown
---
description: Escribe las novedades de una versión para los clientes. Úsala cuando pidan novedades, notas de versión o qué ha cambiado desde la última.
---

Escribe las novedades de la versión $ARGUMENTS.

Estos son los commits, del más nuevo al más antiguo. Usa solo los que van antes de la última etiqueta:

!`git log --format="%s%d"`

Reglas:

- Dos apartados, `Nuevo` y `Arreglado`. Si uno queda vacío, no lo pongas.
- Una frase por cambio, escrita para quien compra, sin palabras técnicas.
- Deja fuera lo que el cliente no nota, como los tests.
- Termina siempre con esta línea: `¿Dudas? Escríbenos a ayuda@tienda.example`.
- Responde en la conversación. No crees archivos.
```

- [ ] Escribe `/clear` y pide lo mismo, con las mismas palabras. Tiene que salir `Skill(novedades)` y la línea de las dudas.
- [ ] Escribe `/novedades 1.1`: ahora sabe el número de versión.

**Una skill que solo lanzas tú**

- [ ] Crea `.claude/skills/publicar/SKILL.md` con el ejemplo de «Skills que solo lanzas tú».
- [ ] Escribe `/skills`: `publicar` tiene que salir como `user-only`. Cierra con `Esc`.
- [ ] Pide: «Haz commit de las skills en esta misma rama».
- [ ] Escribe `/publicar 1.1`.
- [ ] Compruébalo con `! git tag -n` y sal con `/exit`.

<details class="aviso ejemplo">
<summary>Solución</summary>

Al probar esta práctica, la primera respuesta ya era buena: Claude miró los commits y apartó el de los tests. Pero eligió él los títulos, puso `Corregido` en vez de `Arreglado` y añadió varias notas al final. Otro día habría salido de otra forma.

Con la skill no tuvo que lanzar ninguna orden, porque los commits ya iban dentro, y salió esto:

```text
Nuevo

- Ya puedes pagar tus compras con Bizum.
- Ahora puedes usar cupones de descuento en el carrito.

Arreglado

- El total de tu compra ya es correcto: antes sumaba dos veces los gastos de envío.

¿Dudas? Escríbenos a ayuda@tienda.example
```

La línea del final es la prueba de que ha usado la skill: eso no podía adivinarlo.

Después de `/publicar 1.1`, `git tag -n` enseña `v1.0` y `v1.1`. Si había algo sin commit, la skill se para y lo dice.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cuándo va algo en una skill y no en <code>CLAUDE.md</code>?</summary>

Cuando es un procedimiento que solo hace falta a veces. Lo que vale siempre va en `CLAUDE.md`.

</details>

<details class="aviso pregunta">
<summary>Tienes una skill y Claude no la usa por su cuenta. ¿Qué cambias?</summary>

La descripción: añade cuándo usarla, con las palabras que empleas al pedirlo.

</details>

<details class="aviso pregunta">
<summary>¿Qué recibe Claude si escribes <code>/novedades 2.0</code> y la skill lleva <code>$ARGUMENTS</code>?</summary>

El texto de la skill con `2.0` en el sitio de `$ARGUMENTS`.

</details>

<details class="aviso pregunta">
<summary>¿Quién ejecuta la línea que empieza por <code>!</code>, y cuándo?</summary>

Claude Code, antes de que Claude lea la skill.

</details>

<details class="aviso pregunta">
<summary>¿Por qué poner <code>disable-model-invocation: true</code> en una skill que publica?</summary>

Para que nunca se lance porque Claude crea que toca. Solo con su orden.

</details>

<details class="aviso pregunta">
<summary>¿Qué miras antes de usar una skill ajena?</summary>

`allowed-tools`, las líneas con `!` y los scripts que traiga.

</details>

## Para la chuleta

<img src="/img/cursos/claude-code/comunes/09-chuleta.svg" alt="Lo que añade el capítulo 09 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `skills/nombre/SKILL.md` | Crea la orden /nombre |
| `description:` | Cuándo la usa Claude |
| `$ARGUMENTS` | Lo escrito tras la orden |
| `disable-model-invocation` | Solo la lanzas tú |
| `allowed-tools:` | Sin pedir permiso |
| `/skills` | Las que tienes |
| `/skill-doctor` | Coste y uso |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Claude Code, en inglés: [skills](https://code.claude.com/docs/en/skills) y [órdenes](https://code.claude.com/docs/en/commands).
- Comprobado con Claude Code 2.1.358 en Linux, en sesiones reales y sin ajustes personales: el mismo encargo sin skill y con ella, la skill con su orden y con un dato, los cambios con la sesión abierta, `/skills` y la skill manual. Los archivos de apoyo, `/skill-doctor`, qué skill gana si se repite el nombre y lo demás salen de la documentación.

</details>
