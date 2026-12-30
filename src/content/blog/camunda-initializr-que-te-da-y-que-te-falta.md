---
titulo: "Camunda Initializr: qué te da y qué te falta"
descripcion: "Camunda Initializr genera un proyecto que funciona en minutos. También un test que pasa con un worker roto y un .jar que no arranca. Qué cambiar antes de usarlo."
fecha: 2026-12-30
etiquetas: ["camunda", "spring-boot", "java"]
borrador: false
cabecera: "/img/blog/camunda-initializr-que-te-da-y-que-te-falta/cabecera-test-verde-worker-roto.svg"
compartir: "/img/blog/camunda-initializr-que-te-da-y-que-te-falta/cabecera-test-verde-worker-roto.png"
---

[Camunda Initializr](https://start.camunda.com/) genera un proyecto de Camunda 8 con un proceso de ejemplo que funciona. También trae un test. Rompí un worker a propósito, lo lancé tres veces y las tres salió en verde.

Merece la pena para empezar, pero <mark>es un punto de partida, no una plantilla</mark>. Esto es lo que da y lo que yo cambiaría.

## Qué te da

<a class="ampliar" href="/img/blog/camunda-initializr-que-te-da-y-que-te-falta/camunda-initializr-web.png"><img src="/img/blog/camunda-initializr-que-te-da-y-que-te-falta/camunda-initializr-web.png" alt="La página de Camunda Initializr, con los tres pasos para crear un proyecto" width="600" height="417" loading="lazy" /></a>

Eliges Java o Node.js, pones un nombre y descargas un `.zip`. En Java es un proyecto Maven con Spring Boot 4.1 y Camunda 8.10. Dentro hay un pedido en tres pasos: comprobar el inventario, cobrar y enviar. Cada uno tiene su worker, que solo escribe en el log.

## Ponerlo en marcha

Primero, la línea de comandos de Camunda, que necesita Node.js 22.18 o superior aunque tu proyecto sea de Java:

```shell
npm install -g @camunda8/cli
c8ctl cluster start 8.10
```

La web propone una versión exacta. Cuando lo probé era la `8.10.14` y daba un 404, porque no todas las versiones tienen descarga para trabajar en local. Con `8.10` funciona. Son unos 900 MB.

Después, desde la carpeta del proyecto:

```shell
mvn spring-boot:run
```

Y en otra terminal:

```shell
c8ctl deploy ./src/main/resources/process.bpmn
c8ctl create pi --id=my-project-process
```

En el log aparecen los tres workers, uno detrás de otro, y el proceso termina. Puedes verlo en Operate, en `http://localhost:8080/operate`, con usuario y contraseña `demo`.

## El test que no se entera

Si marcas *Camunda Process Test*, el proyecto trae un test que arranca Camunda en Docker, crea un pedido y comprueba que termina. Lo importante está aquí:

```java
processTestContext.mockJobWorker("check-inventory").thenComplete();
processTestContext.mockJobWorker("charge-payment").thenComplete();
processTestContext.mockJobWorker("ship-items").thenComplete();

CamundaAssert.assertThat(processInstance).isCompleted();
```

Simula los tres workers, pero `@SpringBootTest` arranca también los de verdad. Hay dos para cada tarea. Cuando todo va bien, en mis pruebas el trabajo lo hacían los reales.

Entonces puse una excepción al principio de `CheckInventoryWorker`. El worker real falla, Camunda reintenta el job, lo recoge el simulado y lo completa. El test pasa.

Hay que decidir qué se quiere probar. Si son los workers, sobran las simulaciones:

```java
@Test
void elPedidoTerminaConLosWorkersReales() {
  client.newDeployResourceCommand().addResourceFromClasspath("process.bpmn").send().join();

  var pedido = client.newCreateInstanceCommand()
      .bpmnProcessId("my-project-process")
      .latestVersion()
      .variables(Map.of("item", "portatil"))
      .send()
      .join();

  CamundaAssert.assertThat(pedido)
      .isCompleted()
      .hasVariable("item", "portatil allocated");
}
```

Este falla con el worker roto y pasa con el sano. Si lo que quieres es probar solo el diagrama, deja las simulaciones y apaga los reales, como recomienda la [documentación de Camunda](https://docs.camunda.io/docs/apis-tools/testing/utilities/):

```java
@SpringBootTest(properties = {"camunda.client.worker.defaults.enabled=false"})
```

## El `.jar` que no arranca

`mvn package` termina bien. Pero al ejecutar el resultado con `java -jar`:

```text
no hay ningún atributo de manifiesto principal en target/my-project-1.0.0-SNAPSHOT.jar
```

El `pom.xml` importa las versiones de Spring Boot, pero no hereda de su proyecto padre. Y es el padre quien prepara el `.jar` para que se pueda ejecutar.

## La variable que llega vacía

La misma ausencia tiene otra consecuencia, más difícil de ver. Este es el worker de ejemplo:

```java
@Variable(name = "item") @Nullable String itemOrdered
```

Lo natural en tu siguiente worker es escribir `@Variable String item`. Lo hice, creé un pedido con `item = portatil` y el worker recibió `null`. No hubo error: el proceso terminó como si nada.

Java no guarda los nombres de los parámetros si no se compila con `-parameters`, y esa opción también la pone el padre. Camunda lo avisa al arrancar, 15 veces, incluso con el proyecto recién generado. Es fácil acostumbrarse a no leerlo.

Las dos cosas se arreglan igual. Añade esto al `pom.xml` y quita la importación de `spring-boot-dependencies`, que ya no hace falta:

```xml
<parent>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-starter-parent</artifactId>
  <version>4.1.4</version>
  <relativePath/>
</parent>
```

Con ese cambio, el `.jar` arranca, la variable llega y los avisos desaparecen.

## Que el proceso se despliegue solo

La aplicación no despliega el diagrama: si lo cambias, tienes que acordarte de lanzar `c8ctl deploy`. Con una anotación en la clase principal, lo hace al arrancar:

```java
@SpringBootApplication
@Deployment(resources = "classpath:process.bpmn")
public class ProcessOrderApplication {
```

## Antes de construir encima

1. Hereda de `spring-boot-starter-parent`.
2. Decide qué prueba el test: los workers o el diagrama.
3. Rompe un worker a propósito y comprueba que algún test se pone en rojo.
4. Despliega el proceso al arrancar.
5. Añade un `.gitignore`, que tampoco viene.

<div class="aviso info">
<p class="aviso-titulo">Las versiones cambian</p>

Todo esto es de diciembre de 2026, con Camunda 8.10. Initializr puede corregirlo en cualquier momento: el punto 3 es la forma rápida de saberlo.

</div>

## Para seguir

Los workers de ejemplo no tratan errores ni repeticiones. De eso van [Un buen worker de Camunda en Spring Boot](/blog/un-buen-worker-de-camunda-en-spring-boot/) y [Un error de negocio no es un fallo técnico](/blog/un-error-de-negocio-no-es-un-fallo-tecnico/). Y para escribir más tests, la [guía de Camunda Process Test](https://docs.camunda.io/docs/apis-tools/testing/getting-started/).
