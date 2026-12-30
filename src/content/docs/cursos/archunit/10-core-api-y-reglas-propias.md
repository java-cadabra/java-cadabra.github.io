---
title: "Core API y reglas propias"
description: "Escribir reglas que ArchUnit no trae: explorar las clases importadas, elegirlas con un DescribedPredicate y comprobarlas con una ArchCondition propia."
sidebar: {"order": 10, "label": "10 · Core API y reglas propias", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Preguntar a una clase importada qué campos, métodos y dependencias tiene.
- Elegir clases con un predicado propio.
- Comprobar algo a tu medida con una condición propia.
- Escribir mensajes que digan qué hay que arreglar.

</div>

## Cuando no hay frase para tu regla

«Un agregado no guarda a otro agregado: guarda su identificador». Es una regla de diseño de la clínica, y no hay ningún `should()…` que la diga.

<div class="aviso info">
<p class="aviso-titulo">Qué es un agregado</p>

En el diseño guiado por el dominio (DDD), un objeto que se guarda y se modifica entero, con sus reglas. `Mascota` y `Visita` lo son. `Visita` no lleva dentro una `Mascota`, sino un `MascotaId`: así cada una se carga y se guarda por su cuenta.

</div>

Toda regla tiene dos huecos, y los dos se pueden rellenar con código tuyo:

```java
classes()
    .that(PREDICADO)     // qué clases miro
    .should(CONDICIÓN)   // qué les exijo
```

| Pieza | Clase | Qué contesta |
|---|---|---|
| Predicado | `DescribedPredicate<JavaClass>` | Sí o no: ¿miro esta clase? |
| Condición | `ArchCondition<JavaClass>` | Qué está mal, y dónde |

## Lo que sabe una clase importada

ArchUnit representa cada clase con un `JavaClass`. Se parece a `Class`, la de Java, pero sabe además quién usa a quién:

| Pregunta | Método |
|---|---|
| Sus campos | `getFields()` |
| Sus métodos | `getMethods()` |
| Un campo que puede no estar | `tryGetField("id")` |
| De qué depende | `getDirectDependenciesFromSelf()` |
| Quién la usa | `getDirectDependenciesToSelf()` |
| Qué métodos llama | `getMethodCallsFromSelf()` |
| Las referencias como `LocalDate::now` | `getMethodReferencesFromSelf()` |

La última tapa un hueco del capítulo 04: `callMethod` no ve las referencias a métodos, pero una condición tuya sí puede mirarlas.

## Un predicado propio

En la clínica, un agregado es una clase con un campo `id` cuyo tipo acaba en `Id`:

```java
static final DescribedPredicate<JavaClass> son_agregados = new DescribedPredicate<>("son agregados") {
    @Override
    public boolean test(JavaClass clase) {
        return clase.isTopLevelClass() && clase.tryGetField("id")
                .filter(campo -> campo.getRawType().getSimpleName().endsWith("Id"))
                .isPresent();
    }
};
```

El texto del principio, «son agregados», no es un comentario: sale en el mensaje cuando la regla falla.

`isTopLevelClass()` deja fuera las clases escritas dentro de otra. Hace falta porque `Mascota` tiene un `Builder` (la clase que la construye) con los mismos campos.

<div class="aviso consejo">
<p class="aviso-titulo">Para algo corto</p>

`DescribedPredicate.describe("son agregados", clase -> …)` hace lo mismo con una lambda. Y los predicados ya hechos, como `resideInAPackage` o `assignableTo`, se combinan con `.and(…)` y `.or(…)`. Están en `JavaClass.Predicates`.

</div>

## Una condición propia

La condición no devuelve sí o no. Recibe una lista de **eventos** y apunta en ella lo que encuentra:

```java
new ArchCondition<>("apuntar a otros agregados por su id") {
    @Override
    public void check(JavaClass clase, ConditionEvents eventos) {
        for (JavaField campo : clase.getFields()) {
            // …si el campo guarda un agregado:
            eventos.add(SimpleConditionEvent.violated(campo, "El campo … guarda el agregado … entero"));
        }
    }
};
```

Una clase puede dar varios eventos, uno por cada fallo.

<div class="aviso ojo">
<p class="aviso-titulo">El tipo de un campo no siempre está a la vista</p>

`campo.getRawType()` de una `List<Mascota>` es `List`, y no ves la `Mascota` de dentro. `getAllInvolvedRawTypes()` devuelve todos los tipos que aparecen: `List` y `Mascota`. También ve dentro de un array.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Una condición con solo infracciones no sirve con <code>noClasses()</code></p>

`noClasses()` da la vuelta a la condición: falla con los eventos que **se cumplen** (`satisfied`). Si tu condición solo apunta `violated`, con `noClasses()` pasa siempre. Para que valga con las dos, apunta también lo que se cumple:

```java
eventos.add(new SimpleConditionEvent(clase, metodos == 1, clase.getSimpleName() + " tiene " + metodos + " métodos"));
```

El segundo argumento dice si se cumple.

</div>

## El mensaje es para quien lo rompe

El texto del evento es lo que leerá otra persona dentro de unos meses. Di dónde está y qué pasa:

```text
El campo dev.javacadabra.clinica.dominio.modelo.Visita.mascota guarda el agregado Mascota entero
```

Si el motivo no es evidente, añádelo a la regla con `because(…)`.

<div class="aviso info">
<p class="aviso-titulo">En clinica-veterinaria</p>

Hoy no la incumple nadie. Es una regla para el futuro: el día que alguien meta una `Mascota` entera en `Visita` «porque es más cómodo», el test explicará por qué no.

</div>

## Práctica

- [ ] Crea `ReglasPropias` y reúnela en `ArquitecturaTest` con un campo `ArchTests`.
- [ ] Escribe el predicado `son_agregados` y la condición que recorre los campos. El mensaje tiene que decir en qué clase está el campo. Usa `getAllInvolvedRawTypes()` y reutiliza el predicado: `son_agregados.test(tipo)`.
- [ ] Con ellos, escribe la regla `los_agregados_se_apuntan_por_id`.
- [ ] Escribe `un_metodo_por_caso_de_uso`: cada clase de `..puerto.entrada..` tiene exactamente un método. Haz que la condición sirva también con `noClasses()`.
- [ ] Ejecuta `./mvnw test`: todo en verde, con 24 tests.
- [ ] Ninguna ha fallado, así que no sabes si funcionan. Añade a `Visita` un campo `private java.util.List<Mascota> otras;` y un segundo método a `ContarVisitasCasoUso` (con `default` y cuerpo, para no tocar el servicio). Lee los mensajes y deshazlo.
- [ ] Compara tu regla con la solución. Que salga en verde no basta: tiene que haber fallado en el paso anterior.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`ReglasPropias.java`:

```java
package dev.javacadabra.clinica;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.classes;

import java.util.Set;

import com.tngtech.archunit.base.DescribedPredicate;
import com.tngtech.archunit.core.domain.JavaClass;
import com.tngtech.archunit.core.domain.JavaField;
import com.tngtech.archunit.junit.ArchTest;
import com.tngtech.archunit.lang.ArchCondition;
import com.tngtech.archunit.lang.ArchRule;
import com.tngtech.archunit.lang.ConditionEvents;
import com.tngtech.archunit.lang.SimpleConditionEvent;

class ReglasPropias {

    /** Un agregado tiene un campo «id» de un tipo propio, como MascotaId. */
    static final DescribedPredicate<JavaClass> son_agregados = new DescribedPredicate<>("son agregados") {
        @Override
        public boolean test(JavaClass clase) {
            return clase.isTopLevelClass() && clase.tryGetField("id")
                    .filter(campo -> campo.getRawType().getSimpleName().endsWith("Id"))
                    .isPresent();
        }
    };

    static final ArchCondition<JavaClass> apuntar_a_otros_agregados_por_su_id =
            new ArchCondition<>("apuntar a otros agregados por su id") {
                @Override
                public void check(JavaClass clase, ConditionEvents eventos) {
                    for (JavaField campo : clase.getFields()) {
                        for (JavaClass tipo : campo.getAllInvolvedRawTypes()) {
                            if (son_agregados.test(tipo)) {
                                eventos.add(SimpleConditionEvent.violated(campo,
                                        "El campo " + campo.getFullName() + " guarda el agregado "
                                                + tipo.getSimpleName() + " entero"));
                            }
                        }
                    }
                }
            };

    static final ArchCondition<JavaClass> tener_un_solo_metodo = new ArchCondition<>("tener un solo método") {
        @Override
        public void check(JavaClass clase, ConditionEvents eventos) {
            int metodos = clase.getMethods().size();
            eventos.add(new SimpleConditionEvent(clase, metodos == 1,
                    clase.getSimpleName() + " tiene " + metodos + " métodos"));
        }
    };

    @ArchTest
    static final ArchRule los_agregados_se_apuntan_por_id = classes()
            .that(son_agregados)
            .should(apuntar_a_otros_agregados_por_su_id);

    @ArchTest
    static final ArchRule un_metodo_por_caso_de_uso = classes()
            .that().resideInAPackage("..puerto.entrada..")
            .should(tener_un_solo_metodo);
}
```

En `ArquitecturaTest`:

```java
@ArchTest
static final ArchTests propias = ArchTests.in(ReglasPropias.class);
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre un predicado y una condición?</summary>

El predicado elige las clases que se miran. La condición comprueba cada una y apunta lo que está mal.

</details>

<details class="aviso pregunta">
<summary>¿Para qué sirve el texto que recibe <code>new DescribedPredicate&lt;&gt;(&quot;…&quot;)</code>?</summary>

Para formar la frase de la regla, que es lo que se lee cuando falla.

</details>

<details class="aviso pregunta">
<summary>Tu condición no ve que un campo <code>List&lt;Mascota&gt;</code> guarda mascotas. ¿Por qué?</summary>

Porque `getRawType()` solo da `List`. `getAllInvolvedRawTypes()` da también `Mascota`.

</details>

<details class="aviso pregunta">
<summary>Escribes <code>noClasses().should(miCondicion)</code> y nunca falla. ¿Qué revisas?</summary>

Que la condición apunte también lo que se cumple. `noClasses()` falla con esos eventos, no con las infracciones.

</details>

## Para la chuleta

<img src="/img/cursos/archunit/comunes/10-chuleta.svg" alt="Lo que añade el capítulo 10 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `DescribedPredicate<…>` | Qué clases mirar |
| `ArchCondition<JavaClass>` | Qué exigirles |
| `SimpleConditionEvent` | Apunta un resultado |
| `clase.getFields()` | Campos de la clase |
| `getAllInvolvedRawTypes` | Tipos de dentro |
| `classes().that(p)` | Usa tu predicado |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [La Lang API](https://www.archunit.org/userguide/html/000_Index.html#_the_lang_api) (crear reglas propias, predicados y condiciones predefinidos)
- [La Core API](https://www.archunit.org/userguide/html/000_Index.html#_the_core_api) (el dominio de clases importadas)
- Comprobado con ArchUnit 1.5.1 en la clínica, porque la guía no lo dice: `getAllInvolvedRawTypes()`, `isTopLevelClass()`, `describe`, los eventos con `noClasses()`, las referencias a métodos y los mensajes.

</details>
