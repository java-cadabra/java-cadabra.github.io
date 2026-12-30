---
title: "Primeros pasos con MapStruct"
description: "Qué escribe MapStruct al compilar, cómo se instala con Maven y el primer mapper de la clínica: de una visita a su DTO."
sidebar: {"order": 1, "label": "01 · Primeros pasos con MapStruct", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué código escribe MapStruct y en qué momento.
- Instalarlo en un proyecto con Java 25: la biblioteca y su procesador.
- Cambiar un mapper escrito a mano por una interfaz con `@Mapper`.
- Decirle con `@Mapping` de dónde sale un dato que no encuentra solo.
- Leer el código generado y reconocer una instalación a medias.

</div>

## Qué es MapStruct

MapStruct **escribe por ti el código que copia los datos de un objeto a otro**. Tú declaras una interfaz con el método que quieres y él genera la clase que lo hace.

<div class="aviso info">
<p class="aviso-titulo">Qué son un DTO y un mapper</p>

Un **DTO** (*data transfer object*) es un objeto que solo lleva datos de un sitio a otro. En la clínica, `VisitaDTO` es lo que devuelve la API, y así `Visita`, con sus reglas de negocio, no sale del dominio. Un **mapper** es la clase que convierte uno en otro.

</div>

La clínica tiene hoy este mapper, escrito a mano:

```java
@Component
public class VisitaMapper {

    public VisitaDTO aDTO(Visita visita) {
        return new VisitaDTO(
                visita.getId().valor(),
                visita.getMascotaId().valor(),
                visita.getVeterinario(),
                visita.getFechaHora(),
                visita.getMotivo(),
                visita.getEstado().name());
    }
}
```

No es difícil, pero hay que repetirlo por cada pareja de clases, y es fácil equivocarse. `veterinario` y `motivo` son los dos `String`: si los cambias de orden, compila igual y la API devuelve los datos cruzados. MapStruct los empareja **por su nombre**, no por su posición.

## Cómo funciona

MapStruct es un procesador de anotaciones: trabaja **mientras se compila**.

<pre class="mermaid">flowchart LR
  A[&quot;VisitaMapper.java&lt;br&gt;interfaz con @Mapper&quot;] --&gt; B[&quot;Compilador de Java&lt;br&gt;+ MapStruct&quot;]
  B --&gt; C[&quot;VisitaMapperImpl.java&lt;br&gt;código generado&quot;]
  C --&gt; D[&quot;VisitaMapperImpl.class&quot;]</pre>

*Tú escribes la interfaz. MapStruct escribe la clase que la implementa, y el compilador compila las dos.*

<div class="aviso info">
<p class="aviso-titulo">Qué es un procesador de anotaciones</p>

Es un programa que el compilador de Java ejecuta mientras compila, para que lea las anotaciones del código y haga algo con ellas. Spring es distinto: lee `@Service` cuando la aplicación arranca, no al compilar.

</div>

De ahí salen tres ventajas:

- **Los errores salen al compilar.** Si MapStruct no sabe convertir un dato, no hay `.class` ni aplicación que arrancar.
- **El código generado es Java normal**, con llamadas a getters y constructores. Puedes abrirlo, leerlo y ponerle un punto de parada.
- **No usa reflexión**, así que no pierde tiempo averiguando qué copiar mientras la aplicación funciona.

<div class="aviso info">
<p class="aviso-titulo">Qué es la reflexión</p>

Es la forma que tiene Java de mirar una clase mientras el programa se ejecuta: qué métodos tiene y cómo llamarlos por su nombre, escrito en un texto. Es flexible, pero un nombre equivocado no falla hasta que se ejecuta.

</div>

## Instalarlo

MapStruct son **dos artefactos**, y hacen falta los dos:

| Artefacto | Qué lleva | Dónde va |
|---|---|---|
| `mapstruct` | Las anotaciones | Dependencias |
| `mapstruct-processor` | El generador de código | Procesadores |

<div class="pestanas">

<p class="pestana-titulo">Maven (pom.xml)</p>

En `<properties>`, la versión, para escribirla una sola vez:

```xml
<org.mapstruct.version>1.7.0</org.mapstruct.version>
```

En `<dependencies>`:

```xml
<dependency>
    <groupId>org.mapstruct</groupId>
    <artifactId>mapstruct</artifactId>
    <version>${org.mapstruct.version}</version>
</dependency>
```

En `<build><plugins>`:

```xml
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-compiler-plugin</artifactId>
    <configuration>
        <annotationProcessorPaths>
            <path>
                <groupId>org.mapstruct</groupId>
                <artifactId>mapstruct-processor</artifactId>
                <version>${org.mapstruct.version}</version>
            </path>
        </annotationProcessorPaths>
    </configuration>
</plugin>
```

<p class="pestana-titulo">Gradle (build.gradle)</p>

```groovy
dependencies {
    implementation("org.mapstruct:mapstruct:1.7.0")
    annotationProcessor("org.mapstruct:mapstruct-processor:1.7.0")
}
```

Si también escribes mappers en los tests, añade el procesador con `testAnnotationProcessor`.

</div>

<!-- /pestañas -->

<div class="aviso info">
<p class="aviso-titulo">En Spring Boot</p>

Comprobado en la clínica, con Spring Boot 4.2.0:
- **La versión** no la fija Spring Boot, al contrario que la de Lombok: sin `<version>`, Maven no sabe cuál usar.
- **El JAR final** lleva dentro `mapstruct-1.7.0.jar`, que pesa 37 kB. El procesador se queda fuera, porque solo hace falta al compilar.

</div>

## El primer mapper

Un mapper de MapStruct es una interfaz con `@Mapper` y un método por cada conversión. El parámetro es el **origen** y lo que devuelve, el **destino**:

```java
@Mapper(componentModel = "spring")
public interface VisitaMapper {

    VisitaDTO aDTO(Visita visita);
}
```

No hay cuerpo ni lista de datos. MapStruct mira qué necesita `VisitaDTO` y busca en `Visita` algo que se llame igual:

| El DTO pide | La visita tiene | ¿Sale solo? |
|---|---|---|
| `UUID id` | `VisitaId getId()` | — |
| `UUID mascotaId` | `MascotaId getMascotaId()` | — |
| `String veterinario` | `String getVeterinario()` | ✅ |
| `LocalDateTime fechaHora` | `LocalDateTime getFechaHora()` | ✅ |
| `String motivo` | `String getMotivo()` | ✅ |
| `String estado` | `EstadoVisita getEstado()` | ✅ |

El estado es un enum en un lado y un texto en el otro, pero esa conversión la conoce: usa el nombre del enum. Los dos identificadores no los sabe convertir, y lo dice al compilar.

### Indicar de dónde sale un dato

`VisitaId` es un record que guarda un `UUID` en `valor`. Con `@Mapping` se le dice que lo coja de ahí:

```java
@Mapping(target = "id", source = "id.valor")
@Mapping(target = "mascotaId", source = "mascotaId.valor")
VisitaDTO aDTO(Visita visita);
```

- `target` es el nombre del dato en el **destino**, `VisitaDTO`.
- `source` es el camino en el **origen**, `Visita`. El punto entra en un objeto: `id.valor` es `visita.getId().valor()`.

Se escriben los nombres de los datos, no los de los métodos: `veterinario`, no `getVeterinario`. Solo hace falta un `@Mapping` para lo que MapStruct no resuelve solo.

<div class="aviso ojo">
<p class="aviso-titulo">Un nombre mal escrito no compila</p>

Aunque `target` y `source` son textos, MapStruct los comprueba al compilar y propone el que más se parece:

```text
No property named "id.valr" exists in source parameter(s). Did you mean "id.valor"?
```

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Un dato sin origen no rompe la compilación</p>

Si `VisitaDTO` pide un dato que `Visita` no tiene, MapStruct solo avisa, y el DTO lleva `null`. Con el motivo llamado `descripcion` en el DTO:

```text
Unmapped target property: "descripcion".
```

El capítulo 03 explica cómo convertir ese aviso en un error.

</div>

### Que Spring lo encuentre

`VisitaServicio` recibe el mapper en su constructor, y quien se lo da es Spring. Por eso el mapper a mano llevaba `@Component`. En la interfaz se consigue con `componentModel = "spring"`: MapStruct pone `@Component` en la clase que genera, y el servicio no cambia. El capítulo 06 trata las demás opciones.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>componentModel</code>, compila pero la aplicación no arranca</p>

La clase se genera, pero sin `@Component`, y Spring no la ve:

```text
APPLICATION FAILED TO START

Parameter 3 of constructor in dev.javacadabra.clinica.aplicacion.servicio.VisitaServicio required a bean of type 'dev.javacadabra.clinica.aplicacion.mapper.VisitaMapper' that could not be found.
```

Con `./mvnw test`, el resumen del final solo dice `Failed to load ApplicationContext`. Este mensaje está más arriba en la salida.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Sin el procesador, sale el mismo error</p>

Si `mapstruct-processor` no está en `annotationProcessorPaths`, la interfaz compila igual, porque es Java correcto, pero nadie escribe la clase. Para distinguir los dos casos, ejecuta `./mvnw clean test` y mira si existe `VisitaMapperImpl` en `target/generated-sources/annotations`: si no está, falta el procesador; si está, falta `componentModel`. El `clean` importa: sin él puede quedar la clase de una compilación anterior, y hasta los tests pasan.

</div>

## Leer lo que ha generado

El código queda en `target/generated-sources/annotations`, en el mismo paquete que la interfaz y con `Impl` al final del nombre. Esto es lo principal de `VisitaMapperImpl`:

```java
@Component
public class VisitaMapperImpl implements VisitaMapper {

    @Override
    public VisitaDTO aDTO(Visita visita) {
        if ( visita == null ) {
            return null;
        }
        // …declara una variable por dato

        id = visitaIdValor( visita );
        mascotaId = visitaMascotaIdValor( visita );
        veterinario = visita.getVeterinario();
        fechaHora = visita.getFechaHora();
        motivo = visita.getMotivo();
        if ( visita.getEstado() != null ) {
            estado = visita.getEstado().name();
        }

        VisitaDTO visitaDTO = new VisitaDTO( id, mascotaId, veterinario, fechaHora, motivo, estado );

        return visitaDTO;
    }

    private UUID visitaIdValor(Visita visita) {
        VisitaId id = visita.getId();
        if ( id == null ) {
            return null;
        }
        return id.valor();
    }
    // …y visitaMascotaIdValor, igual
}
```

Hace lo mismo que el mapper a mano, con una diferencia: **comprueba los nulos**. Con una visita nula, el de antes lanzaba una `NullPointerException` y este devuelve `null`. El capítulo 12 explica cómo cambiarlo.

<div class="aviso ojo">
<p class="aviso-titulo">No edites la clase generada</p>

`target` se borra con `./mvnw clean` y la clase se vuelve a escribir en cada compilación. Lo que quieras cambiar va en la interfaz.

</div>

## Ayuda en el IDE

El complemento **MapStruct Support** de IntelliJ IDEA completa los nombres dentro de `target` y `source` y marca los que no existen. Se instala en `File > Settings > Plugins > Marketplace`, buscando «MapStruct Support», o desde [su página](https://plugins.jetbrains.com/plugin/10036-mapstruct-support). Eclipse tiene [el suyo](https://marketplace.eclipse.org/content/mapstruct-eclipse-plugin). Son opcionales: MapStruct funciona igual sin ellos.

## Práctica

Vas a instalar MapStruct en la clínica y a cambiar `VisitaMapper` por una interfaz. `MascotaMapper` se queda como está: es la práctica del capítulo 02.

- [ ] Clona [clinica-veterinaria](https://github.com/vicente-priego-aviles/clinica-veterinaria-tutoriales), ábrelo y crea tu rama desde la etiqueta `base-1`: `git switch -c tutorial/mapstruct base-1`.
- [ ] Ejecuta `./mvnw test` antes de tocar nada: 6 tests en verde.
- [ ] Añade al `pom.xml` la propiedad con la versión 1.7.0, la dependencia `mapstruct` y el `maven-compiler-plugin` con `mapstruct-processor` en `annotationProcessorPaths`.
- [ ] En `VisitaMapper` (paquete `aplicacion.mapper`), quita `@Component` y convierte la clase en una interfaz con `@Mapper(componentModel = "spring")` e `import org.mapstruct.Mapper;`. Deja solo la firma de `aDTO`, terminada en punto y coma.
- [ ] Ejecuta `./mvnw test`. No compila, y MapStruct dice qué dos datos no sabe convertir:

  ```text
  Can't map property "VisitaId id" to "UUID id". Consider to declare/implement a mapping method: "UUID map(VisitaId value)".
  Can't map property "MascotaId mascotaId" to "UUID mascotaId". Consider to declare/implement a mapping method: "UUID map(MascotaId value)".
  ```

- [ ] El mensaje propone escribir un método, que es otra solución; se ve en el capítulo 08. Aquí, añade un `@Mapping` por cada identificador, con `import org.mapstruct.Mapping;`.
- [ ] Vuelve a ejecutar `./mvnw test`: otra vez 6 en verde, y sin tocar `VisitaServicio`.
- [ ] Abre `VisitaMapperImpl` en `target/generated-sources/annotations` y busca de dónde sale cada dato.
- [ ] Ejecuta `./mvnw clean test`: tiene que compilar y quedar en verde. Después, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En el `pom.xml`, dentro de `<properties>`, debajo de `java.version`:

```xml
<org.mapstruct.version>1.7.0</org.mapstruct.version>
```

Dentro de `<dependencies>`:

```xml
<dependency>
    <groupId>org.mapstruct</groupId>
    <artifactId>mapstruct</artifactId>
    <version>${org.mapstruct.version}</version>
</dependency>
```

Dentro de `<build><plugins>`, junto al plugin de Spring Boot:

```xml
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-compiler-plugin</artifactId>
    <configuration>
        <annotationProcessorPaths>
            <path>
                <groupId>org.mapstruct</groupId>
                <artifactId>mapstruct-processor</artifactId>
                <version>${org.mapstruct.version}</version>
            </path>
        </annotationProcessorPaths>
    </configuration>
</plugin>
```

Y `VisitaMapper.java`, entero:

```java
package dev.javacadabra.clinica.aplicacion.mapper;

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

import dev.javacadabra.clinica.aplicacion.dto.VisitaDTO;
import dev.javacadabra.clinica.dominio.modelo.Visita;

@Mapper(componentModel = "spring")
public interface VisitaMapper {

    @Mapping(target = "id", source = "id.valor")
    @Mapping(target = "mascotaId", source = "mascotaId.valor")
    VisitaDTO aDTO(Visita visita);
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cuándo escribe MapStruct el código: al compilar o al arrancar la aplicación?</summary>

Al compilar. Por eso un dato que no sabe convertir es un error de compilación y no un fallo con la aplicación en marcha.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>mapstruct</code> y <code>mapstruct-processor</code>?</summary>

El primero trae las anotaciones y va en las dependencias. El segundo genera el código y va en `annotationProcessorPaths`.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo hace falta un <code>@Mapping</code>?</summary>

Cuando MapStruct no encuentra el dato o no sabe convertirlo. Si se llama igual en los dos lados y el tipo coincide o tiene conversión automática, como de enum a texto, no hace falta.

</details>

<details class="aviso pregunta">
<summary>En <code>@Mapping(target = &quot;id&quot;, source = &quot;id.valor&quot;)</code>, ¿a qué objeto pertenece cada nombre?</summary>

`target`, al destino (`VisitaDTO`). `source`, al origen (`Visita`): entra en su `id` y coge el `valor`.

</details>

<details class="aviso pregunta">
<summary>La aplicación compila, pero al arrancar dice que falta un bean de tipo <code>VisitaMapper</code>. ¿Qué miras?</summary>

Si existe `VisitaMapperImpl` en `target/generated-sources/annotations` después de un `./mvnw clean test`. Si no está, falta el procesador; si está, falta `componentModel = "spring"`.

</details>

## Para la chuleta

<img src="/img/cursos/mapstruct/comunes/01-chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="223" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `mapstruct` | Trae las anotaciones |
| `mapstruct-processor` | Genera el código |
| `annotationProcessorPaths` | Maven: el procesador |
| `annotationProcessor` | Gradle: el procesador |
| `@Mapper interface …` | Genera la clase |
| `componentModel="spring"` | Mapper con @Component |
| `@Mapping(target, source)` | De dónde sale un dato |
| `source = "id.valor"` | Entra en un objeto |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Introducción](https://mapstruct.org/documentation/1.7/reference/html/#introduction)
- [Instalación](https://mapstruct.org/documentation/1.7/reference/html/#setup)
- [Definir un mapper](https://mapstruct.org/documentation/1.7/reference/html/#defining-mapper)
- [Obtener un mapper](https://mapstruct.org/documentation/1.7/reference/html/#retrieving-mapper)
- Comprobado con MapStruct 1.7.0, Java 25 y Spring Boot 4.2.0 en la clínica: los mensajes de error, el código generado, la versión que no fija Spring Boot y lo que lleva el JAR. La pestaña de Gradle, con Gradle 9.9.4 y sin Spring.

</details>
