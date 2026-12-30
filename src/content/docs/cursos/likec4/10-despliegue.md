---
title: "Despliegue"
description: "Cómo se dibuja en LikeC4 dónde se ejecuta cada pieza: nodos de despliegue anidados, instancias con instanceOf, relaciones que solo existen en el despliegue y vistas de despliegue con sus grupos, sus saltos y sus límites."
sidebar: {"order": 10, "label": "10 · Despliegue", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Distinguir el modelo lógico, que ya tienes, del modelo de despliegue.
- Describir máquinas, redes y contenedores con nodos metidos unos dentro de otros.
- Colocar en ellos las piezas de tu modelo con `instanceOf`, una o varias veces.
- Añadir relaciones que solo existen en el despliegue.
- Dibujarlo con una vista de despliegue y saber qué no admite.

</div>

## Qué hay y dónde se ejecuta

Tu modelo dice qué piezas hay: seis servicios, Camunda 8 y una pasarela de pagos. No dice **dónde se ejecutan**. Eso puede cambiar sin tocar ni una línea de Java: hoy todo corre en tu equipo con Docker, y mañana Pagos podría tener dos copias en dos servidores.

LikeC4 separa las dos cosas en dos modelos:

| | Modelo lógico | Modelo de despliegue |
|---|---|---|
| Responde a | ¿qué hay? | ¿dónde se ejecuta? |
| Bloque | `model` | `deployment` |
| Piezas | elementos | nodos e instancias |
| Tipos | `element` | `deploymentNode` |
| Vista | `view` | `deployment view` |

<div class="aviso info">
<p class="aviso-titulo">Se parece a una clase y sus objetos</p>

`Pagos`, en el modelo lógico, es como una clase de Java: se describe una vez. En el despliegue creas **instancias** de ella, tantas como copias se ejecuten. La descripción no se repite: cada instancia la toma de su elemento.

</div>

Los ejemplos del capítulo funcionan con tu modelo del capítulo 09 e imaginan un despliegue con dos servidores en Madrid. Si quieres probarlos, ponlos en un archivo nuevo, `arquitectura/prueba.c4`, y bórralo antes de la práctica.

## Los nodos: dónde

Un **nodo de despliegue** es un sitio donde se ejecuta algo: una máquina, una red, un contenedor de Docker, una zona de la nube… LikeC4 no trae ninguno hecho. Los tipos los declaras tú en `specification`, como los de elemento, pero con `deploymentNode`:

```likec4
specification {
  deploymentNode sede {
    notation 'Centro de datos'
  }
  deploymentNode servidor {
    notation 'Servidor'
    style {
      color gray
    }
  }
}
```

Dentro caben las propiedades que ya conoces, como `notation` y `technology`. El color y el icono van en `style`.

Con los tipos declarados, el bloque `deployment` describe los sitios, unos dentro de otros:

```likec4
deployment {
  sede madrid 'Madrid' {
    servidor uno 'Servidor 1'
    servidor dos 'Servidor 2'
  }
}
```

Se lee como el modelo: tipo, nombre y título. El nombre no se puede repetir dentro del mismo nodo, y el nombre completo lleva puntos: `madrid.uno`.

<div class="aviso ojo">
<p class="aviso-titulo">El tipo de nodo tiene que estar declarado</p>

Si escribes `pod uno` sin declarar `pod`, `likec4 validate` falla:

```text
Could not resolve reference to DeploymentNodeKind named 'pod'.
```

Se arregla con `deploymentNode pod` en `specification`. Un `element pod` no vale: los tipos de elemento son del modelo lógico.

</div>

## Las instancias: qué se ejecuta ahí

`instanceOf` pone en un nodo una pieza del modelo lógico. Rellena los dos servidores:

```likec4
deployment {
  sede madrid 'Madrid' {
    servidor uno 'Servidor 1' {
      instanceOf camunda
      instanceOf reservas.servicio-clientes.datos
    }
    servidor dos 'Servidor 2' {
      pagos-1 = instanceOf reservas.servicio-pagos
      pagos-2 = instanceOf reservas.servicio-pagos
      instanceOf reservas.servicio-vuelos
      copia = instanceOf reservas.servicio-clientes.datos {
        title 'Copia de cliente_db'
        technology 'H2, solo lectura'
      }
    }
  }
}
```

Aquí hay tres ideas:

- **Sin nombre propio**, la instancia se llama como el elemento, con la última parte de su nombre: `madrid.uno.camunda` y `madrid.uno.datos`.
- **Con nombre propio** (`pagos-1 = …`) puedes poner dos instancias del mismo elemento en el mismo nodo.
- **Entre llaves** cambias lo que esa instancia tiene de distinto. Lo que no cambias lo hereda: `copia` sigue teniendo la forma de cilindro de las bases de datos. El modelo lógico no cambia.

<a class="ampliar" href="/img/cursos/likec4/10-despliegue/madrid.png"><img src="/img/cursos/likec4/10-despliegue/madrid.png" alt="Madrid con dos servidores: en el primero, Camunda 8 y cliente_db; en el segundo, la copia de cliente_db, Vuelos y dos cajas de Pagos" width="640" height="247" loading="lazy" /></a>

*El ejemplo, dibujado. Las flechas «Procesa el pago» no están escritas en el despliegue. La de «Copia los cambios» sí: la añades en el apartado siguiente.*

<div class="aviso ojo">
<p class="aviso-titulo">Dos instancias iguales sin nombre chocan</p>

Con dos `instanceOf reservas.servicio-pagos` seguidos, las dos se llamarían igual:

```text
Duplicate instance name "madrid.dos.servicio-pagos"
```

El mensaje sale dos veces, una por instancia. Se arregla dándoles nombre: `pagos-1 = instanceOf …`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>instanceOf</code> lleva el nombre completo</p>

Con `instanceOf servicio-pagos`, `likec4 validate` falla:

```text
Could not resolve reference to Referenceable named 'servicio-pagos'.
```

El servicio está dentro de `reservas`. Se arregla con `instanceOf reservas.servicio-pagos`.

</div>

## Las relaciones: heredadas y propias

El despliegue **hereda** las relaciones del modelo lógico. Camunda 8 encarga una tarea a Pagos, y Pagos tiene dos instancias: por eso salen dos flechas «Procesa el pago».

Solo escribes las que faltan, las que no tienen sentido en el modelo lógico. Aquí, que una base de datos se copia en la otra. Va dentro de `madrid`, debajo de los dos servidores:

```likec4
uno.datos -> dos.copia 'Copia los cambios'
```

Las dos puntas son instancias del mismo elemento, así que en el modelo lógico no podrías contarlo. También puedes unir nodos enteros, y usar tipos de relación y propiedades, como en el capítulo 04. Si los dos se hablan entre sí, `<->` dibuja una punta en cada extremo.

<div class="aviso ojo">
<p class="aviso-titulo">El modelo lógico no ve el despliegue</p>

El despliegue usa piezas del modelo, pero no al revés. Una relación hacia `madrid.uno` dentro de `model` falla. El primer error es este:

```text
Could not resolve reference to Referenceable named 'madrid'.
```

Se arregla llevándola al bloque `deployment`.

</div>

## La vista de despliegue

Se escribe con `deployment view`. Dentro hay `include`, `exclude` y `style`, como en las vistas del capítulo 06, pero nombras **nodos e instancias**, no elementos:

```likec4
views {
  deployment view en-madrid {
    title 'En Madrid'
    include madrid, madrid.uno.*, madrid.dos.*
  }
}
```

Es la vista de la imagen de arriba. Los selectores son los que conoces. Esto es lo que saca cada uno en el ejemplo (observado con la 1.61.1):

| Predicado | Qué sale |
|---|---|
| `madrid` | solo la caja de Madrid |
| `madrid.*` | los dos servidores, cerrados |
| `madrid.dos.*` | las instancias del Servidor 2 |
| `madrid.**` | lo de dentro que tiene relaciones |

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>.**</code> pueden faltar piezas</p>

`include madrid.**` parece «todo», pero Vuelos no sale, porque no se relaciona con nada de lo que se ve. Tampoco sale la caja de Madrid. No hay error ni aviso (observado con la 1.61.1). Si quieres verlo todo, incluye los hijos de cada nodo con `.*`, como en `en-madrid`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">En una vista de despliegue no caben elementos del modelo</p>

Con `include reservas.servicio-pagos`, `likec4 validate` falla:

```text
Deployment view predicate must reference deployment model
```

Se arregla con el nombre en el despliegue: `include madrid.dos.pagos-1`. Al revés pasa algo parecido: si olvidas la palabra `deployment` y escribes `view en-madrid`, el error es `Could not resolve reference to Referenceable named 'madrid'`.

</div>

### Un nodo con una sola instancia

En la práctica, cada contenedor lleva dentro un único servicio. Si incluyes el contenedor y no su instancia, LikeC4 no dibuja una caja dentro de otra: el contenedor toma el color y el icono de la instancia y, si no tiene título propio, también el título (observado con la 1.61.1). Así, `servicio-pagos` sale como «Pagos», en verde y con el icono de Java. Si incluyes también la instancia, salen las dos cajas, y la de fuera recupera su nombre.

### Ver dónde está cada cosa: `includeAncestors`

Una vista dibuja lo que incluyes, y pueden faltar los nodos de alrededor. En esta, sin la primera línea saldrían los dos servidores, pero no Madrid:

```likec4
views {
  deployment view tarea-de-pago {
    includeAncestors true
    include madrid.uno.camunda, madrid.dos.pagos-1
  }
}
```

`includeAncestors true` añade todos los **ancestros** de lo que ya se ve: el nodo que lo contiene, el que contiene a ese y así hasta arriba. No añade ni quita relaciones.

### Saltar a otra vista

`navigateTo` funciona como en el capítulo 06, dentro de `with`, y puede llevar a una vista normal:

```likec4
views {
  deployment view servidores {
    include madrid.uno.camunda with {
      navigateTo tareas
    }
    include madrid.dos.*
  }
}
```

La caja de Camunda 8 sale con la lupa que abre `tareas`.

### Agrupar

`group` dibuja un recuadro, como en el capítulo 08, sin crear ningún nodo. También va **antes** que el `include` general; si va después, sale vacío.

```likec4
views {
  deployment view cobros {
    include madrid.dos
    group 'Cobros' {
      color amber
      include madrid.dos.pagos-1, madrid.dos.pagos-2
    }
    include madrid.dos.*
  }
}
```

El recuadro «Cobros» sale dentro del Servidor 2, el nodo que contiene a las dos instancias.

<div class="aviso ojo">
<p class="aviso-titulo">Un grupo con piezas de nodos distintos hace desaparecer la vista</p>

En un grupo, todo tiene que estar directamente en el mismo nodo. Si juntas `madrid.uno.camunda` y `madrid.dos.pagos-1`, la vista entera deja de existir. La guía dice que es un error, pero `likec4 validate` termina con `✓ Valid` y solo escribe este aviso (observado con la 1.61.1):

```text
Cannot place deployment group "G": members "madrid.uno.camunda" and "madrid.dos.pagos-1" have different deployment parents ("madrid.uno" and "madrid.dos"). All members must share the same deployment parent.
```

Se arregla con un grupo dentro de cada servidor. Si una vista de despliegue no aparece en el menú, busca este aviso.

</div>

### Lo que no admite

| En una vista de despliegue | ¿Vale? | En su lugar |
|---|:-:|---|
| `with { navigateTo … }` en una caja | ✅ | |
| `with { color … }` en una caja | — | `style` |
| `with { color … }` en una relación | ✅ | |
| `style` dentro de la vista | ✅ | |
| `style` del bloque `views` | — | `style` en la vista |
| `global style …` | — | `style` en la vista |

De los que no valen, solo `global style` da error. Los otros dos se ignoran en silencio.

<div class="aviso ojo">
<p class="aviso-titulo">Un <code>with</code> sin <code>navigateTo</code> no incluye nada</p>

`include madrid.uno with { color red }` no pinta la caja de rojo: no la incluye. Si es la única línea de la vista, el diagrama sale vacío y `likec4 validate` no dice nada. Se arregla en dos líneas: `include madrid.uno` y `style madrid.uno { color red }`.

</div>

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

El despliegue real está en dos archivos. `docker-compose-camunda.yml` arranca Camunda 8 y Elasticsearch, donde Camunda guarda los datos que enseñan sus pantallas. `docker-compose.yml` arranca los seis servicios, un contenedor por servicio, y los conecta a la red que crea el primero. Elasticsearch no está en tu modelo lógico, porque ningún servicio tuyo lo usa. En el despliegue sí aparece, como un contenedor sin ninguna instancia dentro. Para no alargar la práctica, dejamos fuera `connectors`, otro contenedor de Camunda.

</div>

## Práctica

Parte de tu modelo del capítulo 09. Si has creado `prueba.c4`, bórralo antes. Vas a dibujar tu despliegue con Docker Compose.

### Los tipos de nodo

En `arquitectura/especificacion.c4`, dentro de `specification`:

- [ ] Declara el tipo de nodo `maquina`, con la notación `'Máquina'` y el color `gray`.
- [ ] Declara `plataforma`, con la notación `'Plataforma de contenedores'`, el color `gray` y el icono `tech:docker`.
- [ ] Declara `red`, con la notación `'Red de Docker'` y el color `gray`.
- [ ] Declara `contenedor`, con la notación `'Contenedor'` y sin estilos.

### Los sitios

- [ ] Crea el archivo `arquitectura/despliegue.c4`, con un bloque `deployment`.
- [ ] Dentro, crea la máquina `local`, con el título `'Equipo local'`.
- [ ] Dentro de `local`, crea la plataforma `docker`, con el título `'Docker'`.
- [ ] Dentro de `docker`, crea la red `viaje`, con el título `'Red camunda-platform'`.

### Los contenedores

Van todos dentro de `viaje` y sin título. Tampoco pongas nombre propio a las instancias.

- [ ] Crea el contenedor `servicio-clientes` y, dentro, una instancia de `reservas.servicio-clientes`.
- [ ] Haz lo mismo con los otros cinco: `servicio-vuelos`, `servicio-hoteles`, `servicio-alquiler-coches`, `servicio-pagos` y `servicio-reservas`.
- [ ] Crea el contenedor `camunda` y, dentro, una instancia de `camunda`.
- [ ] En esa instancia, cambia la tecnología por `'camunda/camunda:8.9.6'`, la imagen de Docker, y pon el resumen (`summary`) `'Puertos 8080, 9600 y 26500'`.
- [ ] Crea el contenedor `elasticsearch`, sin instancia. Ponle la tecnología `'Elasticsearch 8.17.10'`, el resumen `'Puertos 9200 y 9300'` y el icono `tech:elasticsearch`.
- [ ] Debajo de los contenedores, aún dentro de `viaje`, añade la relación del contenedor `camunda` a `elasticsearch`, con el título `'Guarda los datos de los procesos'`.

### La vista

- [ ] Al final de `arquitectura/vistas.c4`, crea otro bloque `views` con la carpeta `'Despliegue'`.
- [ ] Dentro, crea la vista de despliegue `docker`, con el título `'Con Docker Compose'`.
- [ ] Haz que muestre los nodos de alrededor de lo que incluyas.
- [ ] Incluye todos los hijos de la red, con `.*`.
- [ ] Encima de ese `include`, crea el grupo `'docker-compose-camunda.yml'`, de color `amber`, con los contenedores `camunda` y `elasticsearch`.
- [ ] En el grupo, haz que la caja de `camunda` lleve a la vista `tareas`.
- [ ] Guarda los tres archivos.

### Mirar el resultado

- [ ] Desde `arquitectura/`, arranca el navegador de diagramas y abre `http://localhost:5173`:

  ```bash
  npx likec4 start
  ```

- [ ] Abre «Con Docker Compose», en la carpeta «Despliegue». Hay ocho contenedores dentro de tres nodos, y dos de ellos están en el grupo.
- [ ] Busca las cuatro flechas que no has escrito en `despliegue.c4`: vienen de tu modelo lógico.
- [ ] Pulsa la lupa de Camunda 8: se abre «Qué encarga Camunda».

### Corregir

- [ ] Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

En `arquitectura/especificacion.c4`, dentro de `specification`, encima de los tipos de relación:

```likec4
  // tipos de nodo de despliegue
  deploymentNode maquina {
    notation 'Máquina'
    style {
      color gray
    }
  }
  deploymentNode plataforma {
    notation 'Plataforma de contenedores'
    style {
      color gray
      icon tech:docker
    }
  }
  deploymentNode red {
    notation 'Red de Docker'
    style {
      color gray
    }
  }
  deploymentNode contenedor {
    notation 'Contenedor'
  }
```

El archivo nuevo, `arquitectura/despliegue.c4`:

```likec4
deployment {
  maquina local 'Equipo local' {
    plataforma docker 'Docker' {
      red viaje 'Red camunda-platform' {
        contenedor servicio-clientes {
          instanceOf reservas.servicio-clientes
        }
        contenedor servicio-vuelos {
          instanceOf reservas.servicio-vuelos
        }
        contenedor servicio-hoteles {
          instanceOf reservas.servicio-hoteles
        }
        contenedor servicio-alquiler-coches {
          instanceOf reservas.servicio-alquiler-coches
        }
        contenedor servicio-pagos {
          instanceOf reservas.servicio-pagos
        }
        contenedor servicio-reservas {
          instanceOf reservas.servicio-reservas
        }
        contenedor camunda {
          instanceOf camunda {
            technology 'camunda/camunda:8.9.6'
            summary 'Puertos 8080, 9600 y 26500'
          }
        }
        contenedor elasticsearch {
          technology 'Elasticsearch 8.17.10'
          summary 'Puertos 9200 y 9300'
          icon tech:elasticsearch
        }
        camunda -> elasticsearch 'Guarda los datos de los procesos'
      }
    }
  }
}
```

Al final de `arquitectura/vistas.c4`, debajo del bloque de los recorridos:

```likec4
views 'Despliegue' {
  deployment view docker {
    title 'Con Docker Compose'
    includeAncestors true
    group 'docker-compose-camunda.yml' {
      color amber
      include
        local.docker.viaje.camunda with {
          navigateTo tareas
        },
        local.docker.viaje.elasticsearch
    }
    include local.docker.viaje.*
  }
}
```

Así queda la vista `docker`:

<a class="ampliar" href="/img/cursos/likec4/10-despliegue/docker.png"><img src="/img/cursos/likec4/10-despliegue/docker.png" alt="Equipo local, Docker y la red camunda-platform, uno dentro de otro; dentro, un grupo ámbar con Camunda 8 y Elasticsearch, y los seis servicios en verde" width="700" height="338" loading="lazy" /></a>

*Vuelos, Hoteles y Alquiler de coches no tienen flechas porque tampoco las tienen en tu modelo lógico. El cliente y la pasarela no salen: no se despliegan aquí. La flecha `[...]` reúne las dos tareas que Camunda encarga a Reservas.*

</details>

## Repaso

<details class="aviso pregunta">
<summary>Mañana ejecutas tres copias de Pagos. ¿Qué cambias, el modelo lógico o el despliegue?</summary>

Solo el despliegue: tres instancias de `reservas.servicio-pagos`, cada una con su nombre. Pagos sigue siendo una sola pieza del modelo lógico.

</details>

<details class="aviso pregunta">
<summary>¿Cómo se llama la instancia que crea <code>instanceOf reservas.servicio-vuelos</code> dentro de <code>madrid.dos</code>?</summary>

`madrid.dos.servicio-vuelos`: toma la última parte del nombre del elemento.

</details>

<details class="aviso pregunta">
<summary>En la vista sale una flecha de Camunda 8 a Pagos que no has escrito en <code>deployment</code>. ¿De dónde viene?</summary>

Del modelo lógico. El despliegue hereda sus relaciones, y salen entre las instancias que se ven.

</details>

<details class="aviso pregunta">
<summary>Escribes <code>include local.docker.viaje.**</code> y faltan tres servicios. ¿Por qué?</summary>

Porque `.**` deja fuera lo que no se relaciona con nada de lo que se ve. Con `local.docker.viaje.*` salen todos los contenedores.

</details>

<details class="aviso pregunta">
<summary>Tu vista de despliegue ha desaparecido del menú y <code>likec4 validate</code> dice que todo es válido. ¿Qué miras?</summary>

Si hay un grupo con piezas de nodos distintos. La pista es el aviso `Cannot place deployment group`, que sale antes de `✓ Valid`.

</details>

<details class="aviso pregunta">
<summary>¿Por qué Elasticsearch está en el despliegue y no en el modelo lógico?</summary>

Porque es un detalle de cómo se ejecuta Camunda: ningún servicio tuyo lo usa. Un nodo puede existir sin ninguna instancia dentro.

</details>

## Para la chuleta

<img src="/img/cursos/likec4/comunes/10-chuleta.svg" alt="Lo que añade el capítulo 10 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `deploymentNode <tipo>` | Tipo de nodo |
| `deployment { … }` | Dónde se ejecuta |
| `instanceOf a.b` | Pone ahí una pieza |
| `n = instanceOf a.b` | Instancia con nombre |
| `deployment view v { … }` | Vista de despliegue |
| `includeAncestors true` | Muestra los nodos padre |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Modelo de despliegue](https://likec4.dev/dsl/deployment/model/)
- [Vistas de despliegue](https://likec4.dev/dsl/deployment/views/)

</details>
