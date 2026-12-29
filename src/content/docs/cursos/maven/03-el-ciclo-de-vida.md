---
title: "El ciclo de vida"
description: "Qué hace cada fase de Maven, por qué una orden ejecuta también las anteriores, cuándo limpiar, y qué pasa de verdad al saltarse los tests."
sidebar: {"order": 3, "label": "03 · El ciclo de vida", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué hace cada fase, y elegir la que necesitas.
- Leer lo que escribe Maven, plugin a plugin.
- Cuándo hace falta `clean`.
- Saltarte los tests, y darte cuenta de que alguien los ha apagado.

</div>

## Una orden, varias fases

Construir un proyecto tiene siempre los mismos pasos, y en el mismo orden. Maven los llama **fases**, y a la lista entera, **ciclo de vida**.

Cuando pides una fase, Maven hace **esa y todas las anteriores**:

<img src="/img/cursos/maven/03-el-ciclo-de-vida/fases.svg" alt="Hasta dónde llegan mvn test, mvn package y mvn install" width="690" height="290" loading="lazy" />

*En gris, lo que no se hace. Son las fases principales; entre ellas hay otras. No hace falta escribir `mvn compile test package`.*

| Fase | Qué hace |
|---|---|
| `validate` | Comprueba que el proyecto está completo |
| `compile` | Compila tu código |
| `test` | Compila los tests y los ejecuta |
| `package` | Crea el JAR |
| `verify` | Hace las comprobaciones extra, si el proyecto las tiene |
| `install` | Copia el JAR a `~/.m2/repository` |
| `deploy` | Lo publica en un repositorio compartido |

Hay más, hasta 23, pero casi nunca se escriben: son huecos entre estas. Si un paso falla, Maven se para ahí: con un test en rojo no hay JAR.

<div class="aviso info">
<p class="aviso-titulo">¿<code>package</code>, <code>verify</code> o <code>install</code>?</p>

Acostúmbrate a `mvn verify` para probar que todo está bien. En un proyecto sencillo hace lo mismo que `package`, pero incluye las comprobaciones que se añadan después, como los tests de integración (capítulo 07). `install` solo hace falta si **otro proyecto de tu ordenador** va a usar este JAR.

</div>

## Quién hace el trabajo

Una fase es solo un momento. El trabajo lo hace un plugin que está enganchado a ella. Por eso Maven escribe un bloque por plugin:

```text
[INFO] --- compiler:3.16.0:compile (default-compile) @ caja ---
[INFO] --- surefire:3.6.1:test (default-test) @ caja ---
[INFO] --- jar:3.5.1:jar (default-jar) @ caja ---
```

Se lee así: `surefire` es el plugin (su nombre completo es `maven-surefire-plugin`), `3.6.1` su versión, `test` la tarea que hace (en inglés, *goal*) y `caja` el proyecto. Cuando algo falla, el último bloque dice quién ha sido.

También se puede pedir una tarea suelta, con dos puntos: `mvn help:effective-pom`, del capítulo anterior, es una. Así **no** se ejecuta ninguna fase antes.

<div class="aviso ojo">
<p class="aviso-titulo"><code>mvn jar:jar</code> no compila ni pasa los tests</p>

Por eso `mvn jar:jar` no es lo mismo que `mvn package`. Empaqueta lo que haya en `target/classes`, sin compilar ni pasar los tests.

</div>

## Empezar de cero: `clean`

`clean` borra `target`. No está en la lista de antes, porque es otro ciclo de vida: solo se hace si lo pides.

<img src="/img/cursos/maven/03-el-ciclo-de-vida/clean.svg" alt="mvn clean package: primero borra target y después hace las fases" width="560" height="131" loading="lazy" />

*Se escriben las dos, y Maven las hace en ese orden.*

Maven aprovecha lo ya compilado, así que normalmente `clean` no hace falta y solo lo hace todo más lento. Cuándo sí:

- Has **borrado o renombrado** un archivo de `src/main/resources`. La copia vieja sigue en `target/classes`, y el programa la encuentra.
- Pasa algo que no tiene sentido y quieres descartar restos.
- Vas a entregar o publicar el resultado.

## Los tests

Con `mvn test`, si uno falla:

```text
[ERROR] Failures: 
[ERROR]   CajaTest.conDescuento:16 expected: <1800> but was: <1990>
[INFO] 
[ERROR] Tests run: 2, Failures: 1, Errors: 0, Skipped: 0
```

Clase, método y línea; lo que se esperaba y lo que ha salido. *Failures* son comprobaciones que no se cumplen. *Errors*, tests que acaban con una excepción que nadie esperaba, como un `NullPointerException`.

### Saltárselos

| Orden | Compila los tests | Los ejecuta |
|---|---|---|
| `mvn package` | ✅ | ✅ |
| `mvn package -DskipTests` | ✅ | — |
| `mvn package -Dmaven.test.skip=true` | — | — |

De las dos formas de saltárselos, usa `-DskipTests`: al menos te enteras si los tests ya no compilan.

<div class="aviso ojo">
<p class="aviso-titulo"><code>BUILD SUCCESS</code> no significa que haya tests</p>

Sin tests también dice `BUILD SUCCESS`. La diferencia es una línea que pasa desapercibida:

```text
[INFO] --- surefire:3.6.1:test (default-test) @ caja ---
[INFO] Tests are skipped.
```

Si no lo has pedido tú, alguien los ha apagado. Lo más habitual es un `<skipTests>true</skipTests>` en las propiedades del `pom.xml`; también puede ser `maven.test.skip`. Busca siempre `Tests run:`.

</div>

## Menos ruido

| Opción | Para qué |
|---|---|
| `-q` | Solo los errores |
| `-ntp` | Sin el avance de las descargas |
| `-o` | Sin conexión: usa solo lo ya descargado |

## Práctica

Una caja registradora que dice `BUILD SUCCESS` y cobra mal. La causa está escondida detrás de los tests.

- [ ] Descarga el [script que monta el proyecto](/practicas/maven/cap03.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/maven/cap03.sh
  mkdir cap03 && cd cap03 && bash ../cap03.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap03`.

- [ ] Lanza `mvn test`. ¿Cuántos tests se han ejecutado? Averigua por qué en el `pom.xml` y arréglalo.
- [ ] Vuelve a lanzarlo. Ahora falla un test: corrige `Caja.java`, **no** el test. El descuento es un tanto por ciento.
- [ ] Crea el JAR con `mvn package` y ejecuta `java -cp target/classes dev.ejemplo.Caja`. Tendría que decir `Total: 1800 céntimos`, pero cree que siguen las ofertas de verano: busca `ofertas.properties` en `src` y en `target`.
- [ ] Vuelve a crear el JAR desde cero, sin restos de antes, y comprueba el total.
- [ ] Crea `respuestas.txt`, junto al `pom.xml`, con dos líneas y la respuesta detrás de los dos puntos:

  | Línea | Qué hay que averiguar |
  |---|---|
  | `jar:` | la primera fase con la que ya tienes el JAR |
  | `repositorio:` | la fase que lo copia a `~/.m2/repository` |

- [ ] Compara tu proyecto, y lo que escribe el programa, con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap03`. Las dos primeras órdenes borran una línea del `pom.xml` y cambian el cálculo en `Caja.java`; también puedes hacerlo en el editor (en macOS, mejor así, porque su `sed` es distinto):

```bash
sed -i '/<skipTests>/d' pom.xml
sed -i 's/return precio - descuento;/return precio - precio * descuento \/ 100;/' src/main/java/dev/ejemplo/Caja.java
mvn clean package
java -cp target/classes dev.ejemplo.Caja
cat > respuestas.txt <<'FIN'
jar: package
repositorio: install
FIN
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué hace <code>mvn package</code> además de crear el JAR?</summary>

Todo lo anterior: compila, compila los tests y los pasa.

</details>

<details class="aviso pregunta">
<summary>¿Borra <code>mvn package</code> lo que había en <code>target</code>?</summary>

No. Para eso está `clean`: `mvn clean package`.

</details>

<details class="aviso pregunta">
<summary>Has borrado un archivo de <code>src/main/resources</code> y el programa lo sigue encontrando. ¿Por qué?</summary>

Porque la copia sigue en `target/classes`. Se quita con `mvn clean`.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo hace falta <code>mvn install</code>?</summary>

Cuando otro proyecto de tu ordenador va a usar este JAR. Para comprobar que todo está bien, basta `mvn verify`.

</details>

<details class="aviso pregunta">
<summary>¿Garantiza <code>BUILD SUCCESS</code> que los tests han pasado?</summary>

No: pueden estar apagados. Hay que ver `Tests run:` con el número que esperas.

</details>

## Para la chuleta

<img src="/img/cursos/maven/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `mvn test` | Compila y pasa los tests |
| `mvn verify` | Eso, el JAR y lo extra |
| `mvn install` | Copia el JAR a ~/.m2 |
| `mvn clean package` | Empaqueta desde cero |
| `-DskipTests` | Salta los tests unitarios |
| `-q` | Solo los errores |
| `-o` | Sin conexión |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Maven, en inglés: [el ciclo de vida](https://maven.apache.org/guides/introduction/introduction-to-the-lifecycle.html), [Clean Plugin](https://maven.apache.org/plugins/maven-clean-plugin/), [saltarse los tests](https://maven.apache.org/surefire/maven-surefire-plugin/examples/skipping-tests.html) e [Install Plugin](https://maven.apache.org/plugins/maven-install-plugin/).
- Comprobado con Maven 3.10.3 y el JDK 25: las órdenes, sus salidas y los mensajes de error.

</details>
