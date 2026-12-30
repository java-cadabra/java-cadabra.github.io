---
title: "IDE, commit y CI"
description: "Qué comprobar en cada momento: el IDE mientras escribes, un hook de Git en cada commit y GitHub Actions como juez, para que el aviso llegue pronto y el build no se haga lento."
sidebar: {"order": 9, "label": "09 · IDE, commit y CI", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué comprobar en cada momento, según lo que tarda.
- Hacer que Git rechace un commit con el código mal colocado.
- Lanzar todas las herramientas en GitHub cada vez que alguien sube cambios.
- Impedir que se mezcle en `main` algo que no pasa.

</div>

## Todo puesto y nadie lo lanza

El ejemplo de este capítulo son **los turnos de la clínica**: un programa pequeño que dice cuántos minutos trabaja cada persona. Es también el proyecto de la práctica. Tiene dos clases, `Turno` y `Cuadrante`, y las herramientas del curso ya puestas: Spotless, Error Prone, NullAway y SpotBugs. Todo pasa.

El problema es otro. Luis cambia una línea, lanza el programa, ve que funciona, hace el commit y lo sube. No ha lanzado `mvn verify`. Al día siguiente, Marta descarga los cambios y el build le falla a ella, en un archivo que no ha tocado.

Las herramientas estaban puestas, pero dependían de que alguien se acordara.

## Cuanto antes, mejor; cuanto más lento, después

<img src="/img/cursos/linting-java/09-ide-commit-y-ci/cuatro-momentos.svg" alt="El IDE al escribir, el formato en cada commit, mvn verify antes de subir y todo en el servidor" width="690" height="97" loading="lazy" />

*Los tres primeros ahorran tiempo. El último es el que decide.*

Un aviso mientras escribes cuesta unos segundos. El mismo aviso al día siguiente cuesta media mañana, porque ya estabas en otra cosa. Pero si cada commit tarda medio minuto, la gente busca cómo saltárselo.

Por eso importa cuánto tarda cada cosa. Esto es lo que mide la aplicación del capítulo 08, con 35 clases y sus tests:

| Qué se lanza | Segundos |
|---|---|
| `mvn spotless:check` | 1 |
| `mvn clean compile`, sin Error Prone ni NullAway | 1,3 |
| `mvn clean compile`, con los dos | 2,6 |
| `mvn clean verify`, sin SpotBugs | 8 |
| `mvn clean verify`, con todo | 11 |

Los números de tu proyecto serán otros, pero el orden suele ser el mismo. De ahí sale el reparto:

| Momento | Formato | Error Prone y NullAway | Tests | SpotBugs |
|---|---|---|---|---|
| Al escribir | ✅ | En parte | — | — |
| Al compilar | — | ✅ | — | — |
| En cada commit | ✅ | — | — | — |
| Antes de subir | ✅ | ✅ | ✅ | ✅ |
| En el servidor | ✅ | ✅ | ✅ | ✅ |

## Al escribir: el IDE

En IntelliJ IDEA, los complementos se instalan en **Settings** > **Plugins** > **Marketplace**. Hay dos que merecen la pena con lo que ya tienes:

- [google-java-format](https://plugins.jetbrains.com/plugin/8527-google-java-format), para que el IDE coloque el código igual que Spotless. Hay que activarlo en cada proyecto y elegir el estilo AOSP, que es el que usamos en el curso. Pide además unas opciones para arrancar el IDE, que están en su [página](https://github.com/google/google-java-format#intellij-android-studio-and-other-jetbrains-ides).
- [SonarQube for IDE](https://plugins.jetbrains.com/plugin/7973-sonarqube-for-ide), antes llamado SonarLint, que subraya errores mientras escribes. No necesita ningún servidor.

Los dos son una ayuda, no una garantía: cada persona tiene su IDE y su versión. Lo que vale es lo que dice Maven.

<div class="aviso consejo">
<p class="aviso-titulo">Lo que no hace falta instalar</p>

Si el IDE compila con Maven, Error Prone y NullAway ya salen en su ventana de compilación. Y `mvn spotless:apply` coloca el código igual sin ningún complemento.

</div>

## En cada commit: un *hook* de Git

Un ***hook*** es un programa que Git lanza en un momento concreto. El de `pre-commit` se ejecuta antes de crear el commit: si termina con error, no hay commit.

Se escribe en un archivo que se llama `pre-commit`, sin extensión. Git los busca en `.git/hooks`, una carpeta que no se comparte con nadie, así que lo pondremos en otra que sí se guarda, `.githooks`:

```sh
#!/bin/sh
# Antes de cada commit: ¿está bien colocado el código?
mvn -q spotless:check
```

La opción `-q` hace que Maven solo escriba si algo va mal.

Hacen falta dos cosas más. Darle permiso para ejecutarse:

```bash
chmod +x .githooks/pre-commit
```

Y decirle a Git que mire en esa carpeta. Esto lo hace cada persona una vez, en su copia del proyecto:

```bash
git config core.hooksPath .githooks
```

Desde ahora, un commit con el código mal colocado no llega a crearse:

```text
[ERROR] … The following files had format violations:
[ERROR]     src/main/java/dev/ejemplo/clinica/Turno.java
[ERROR]         -······return···Duration.between(entrada,·salida);
[ERROR]         +········return·Duration.between(entrada,·salida);
[ERROR] Run 'mvn spotless:apply' to fix these violations.
```

Se arregla con `mvn spotless:apply`, `git add` y otra vez el commit.

<div class="aviso ojo">
<p class="aviso-titulo">Sin permiso de ejecución, el commit pasa</p>

Git se salta el *hook* y crea el commit. Solo deja una pista:

```text
hint: The '.githooks/pre-commit' hook was ignored because it's not set as executable.
```

Si lo ves, falta el `chmod +x`. Haz después un commit con el cambio: Git también guarda ese permiso.

</div>

<div class="aviso info">
<p class="aviso-titulo">¿Y por qué no <code>mvn verify</code> en el <em>hook</em>?</p>

Porque tarda. Un *hook* que hace esperar en cada commit acaba quitado, y saltárselo es fácil: basta con `git commit --no-verify`. Es una ayuda para quien quiere usarla, no un control.

</div>

## En el servidor: GitHub Actions

El control de verdad tiene que estar donde nadie pueda olvidarlo. **GitHub Actions** ejecuta lo que le digas en una máquina limpia cada vez que alguien sube cambios. A eso se le llama **integración continua**, o CI.

Se configura con un archivo dentro del proyecto, `.github/workflows/build.yml`, que se llama **flujo** (*workflow*). Este se lanza al subir cambios a `main` y en cada ***pull request***, que es una propuesta de cambio en GitHub: se revisa antes de mezclarla.

```yaml
name: Build

on:
  push:
    branches: [main]
  pull_request:

permissions:
  contents: read

jobs:
  verificar:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-java@v6
        with:
          distribution: temurin
          java-version: 25
          cache: maven
      - run: mvn --batch-mode verify
```

| Parte | Qué dice |
|---|---|
| `on` | Cuándo: al subir a `main` y en cada *pull request* |
| `permissions` | Solo puede leer el código |
| `checkout` | Descarga el proyecto |
| `setup-java` | Instala Java 25 y guarda las dependencias para la próxima vez |
| `run` | La orden, la misma que usas tú |

La última línea es la importante. Todas las herramientas del curso están enganchadas a `verify`, así que con esa orden se lanzan todas. No hay que nombrarlas, ni volver a tocar este archivo cuando añadas otra.

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>mvn test</code> sale verde y no comprueba casi nada</p>

Spotless, Checkstyle, PMD y SpotBugs trabajan en `verify`, que va después de `test`. Con `mvn test` solo se enteran Error Prone y NullAway, que van dentro del compilador.

</div>

<div class="aviso info">
<p class="aviso-titulo">Si tu proyecto tiene <code>mvnw</code></p>

Usa `./mvnw --batch-mode verify`. Así el servidor lanza la misma versión de Maven que tú, y no la que tenga instalada.

</div>

## Que no se pueda mezclar en rojo

El flujo avisa con una marca roja en el *pull request*, pero el botón de mezclar sigue funcionando. Para bloquearlo, en la página del repositorio en GitHub:

1. **Settings** > **Rules** > **Rulesets**.
2. **New ruleset** > **New branch ruleset**. Ponle un nombre y, en **Enforcement status**, elige **Active**.
3. En **Target branches**, añade la rama por defecto.
4. Marca **Require status checks to pass** y añade `verificar`, que es el nombre del trabajo en el archivo.

Para que `verificar` aparezca en la lista, el flujo tiene que haberse ejecutado antes alguna vez. En un repositorio privado hace falta un plan de pago de GitHub.

<div class="aviso consejo">
<p class="aviso-titulo">Si el servidor se hace lento</p>

No quites herramientas: reparte. Deja en cada *pull request* lo rápido y lanza SpotBugs aparte, en otro trabajo que se ejecute a la vez. Con `-Dspotbugs.skip` se salta en el primero.

</div>

## Práctica

Los turnos de la clínica, en un repositorio de Git y con todas las herramientas puestas. Harás que nadie tenga que acordarse de lanzarlas.

- [ ] Descarga el [script que monta el proyecto](/practicas/linting-java/cap09.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/linting-java/cap09.sh
  mkdir cap09 && cd cap09 && bash ../cap09.sh
  ```

  Hace falta Git, con tu nombre y tu correo configurados. En Windows, usa Git Bash. Deja el script fuera de `cap09`.

- [ ] Comprueba que todo pasa con `mvn clean verify`.
- [ ] Crea `.githooks/pre-commit`, dale permiso y dile a Git que lo use.
- [ ] Ponlo a prueba: mueve una línea de `Turno.java` unos espacios y haz un commit con `git commit -am "Prueba"`. Tiene que rechazarlo.
- [ ] Arréglalo con `mvn spotless:apply`.
- [ ] Escribe `.github/workflows/build.yml`.
- [ ] Guarda las dos cosas en un commit. Esta vez, el *hook* lo deja pasar.
- [ ] Comprueba que Git rechaza un commit con el formato roto y acepta el commit cuando lo arreglas. Después, compara tu proyecto con la solución.
- [ ] Si quieres verlo funcionar, sube el proyecto a un repositorio tuyo de GitHub y abre la pestaña **Actions**.

<details class="aviso ejemplo">
<summary>Solución</summary>

Copia y pega cada bloque en la terminal, en orden y dentro de `cap09`.

La carpeta del *hook*:

```bash
mkdir -p .githooks
```

El *hook*, en `.githooks/pre-commit`:

```bash
cat > .githooks/pre-commit <<'FIN'
#!/bin/sh
# Antes de cada commit: ¿está bien colocado el código?
mvn -q spotless:check
FIN
```

Permiso para ejecutarlo:

```bash
chmod +x .githooks/pre-commit
```

Que Git mire en esa carpeta:

```bash
git config core.hooksPath .githooks
```

La carpeta de los flujos de GitHub Actions:

```bash
mkdir -p .github/workflows
```

El flujo, en `.github/workflows/build.yml`:

```bash
cat > .github/workflows/build.yml <<'FIN'
name: Build

on:
  push:
    branches: [main]
  pull_request:

permissions:
  contents: read

jobs:
  verificar:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-java@v6
        with:
          distribution: temurin
          java-version: 25
          cache: maven
      - run: mvn --batch-mode verify
FIN
```

Prepara el commit:

```bash
git add .githooks .github
```

Hazlo. El *hook* se ejecuta y lo deja pasar:

```bash
git commit -m "Comprueba el formato en cada commit y todo en GitHub"
```

Comprueba que todo pasa:

```bash
mvn clean verify
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué en el commit solo se comprueba el formato?</summary>

Porque tarda un segundo. Si el *hook* hace esperar, la gente se lo salta.

</details>

<details class="aviso pregunta">
<summary>Has creado el <em>hook</em> y un commit mal colocado pasa igual. ¿Qué dos cosas miras?</summary>

Que el archivo tenga permiso de ejecución (`chmod +x`) y que Git mire en su carpeta (`git config core.hooksPath .githooks`).

</details>

<details class="aviso pregunta">
<summary>Si ya hay un <em>hook</em>, ¿para qué hace falta el servidor?</summary>

Porque el *hook* se puede saltar con `--no-verify`, o no estar activado en esa copia. El servidor lo comprueba siempre, y además lanza todo.

</details>

<details class="aviso pregunta">
<summary>El flujo lanza <code>mvn test</code> y sale verde con el código mal colocado. ¿Por qué?</summary>

Porque Spotless trabaja en `verify`, que va después. Hay que lanzar `mvn verify`.

</details>

<details class="aviso pregunta">
<summary>Añades otra herramienta al <code>pom.xml</code>. ¿Qué cambias en GitHub Actions?</summary>

Nada, si está enganchada a `verify`.

</details>

<details class="aviso pregunta">
<summary>El flujo sale en rojo y alguien mezcla igualmente. ¿Cómo se evita?</summary>

Con una regla del repositorio que exija que `verificar` pase antes de mezclar.

</details>

## Para la chuleta

<img src="/img/cursos/linting-java/comunes/09-chuleta.svg" alt="Lo que añade el capítulo 09 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `.githooks/pre-commit` | Se lanza en cada commit |
| `core.hooksPath` | Dónde están los hooks |
| `git commit --no-verify` | Se los salta |
| `mvn -q` | Solo escribe si falla |
| `.github/workflows/` | Lo que lanza GitHub |
| `-Dspotbugs.skip` | Sin SpotBugs, esta vez |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [*hooks* de Git](https://git-scm.com/docs/githooks), [Maven en GitHub Actions](https://docs.github.com/en/actions/tutorials/build-and-test-code/java-with-maven), [reglas de un repositorio](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository) y [google-java-format](https://github.com/google/google-java-format).
- Comprobado con el JDK 25 y Maven 3.10.3: el *hook*, el commit rechazado, el aviso sin permiso y los tiempos, en un portátil con 16 hilos y con las dependencias ya descargadas. El flujo se ha revisado con `actionlint` 1.7.12, pero no se ha ejecutado en GitHub. Los complementos del IDE y las reglas del repositorio, solo con la documentación.

</details>
