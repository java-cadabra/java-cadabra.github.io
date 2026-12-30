---
title: "Planificar cambios con diffs"
description: "Cómo proponer un cambio de la arquitectura en LikeC4 sin tocar el modelo: el bloque diff con remove, add y views, compararlo en el navegador, sus errores y solapamientos, aplicarlo o descartarlo y borrar un elemento con safe-delete."
sidebar: {"order": 14, "label": "14 · Planificar cambios con diffs", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Proponer un cambio de la arquitectura sin tocar el modelo.
- Ver en el navegador el antes, los cambios y el después.
- Saber cuándo un diff tiene errores y cuándo choca con otro.
- Ver qué archivos cambiaría, aplicarlo o descartarlo.
- Borrar un elemento con todo lo que lo menciona.

</div>

## Una propuesta que no toca el modelo

Tu modelo cuenta cómo es el sistema hoy. Quieres proponer un cambio y que otros lo vean antes de decidir. Si editas el modelo, los diagramas enseñan algo que aún no existe. Si haces una copia, tendrás dos modelos que se separan con el tiempo.

Un **diff** es un conjunto de cambios con nombre que se guarda junto al modelo, pero aparte: qué se quita y qué se añade. El modelo sigue igual hasta que lo **aplicas**.

<div class="aviso info">
<p class="aviso-titulo">Se parece a una migración de base de datos pendiente</p>

En Flyway escribes un archivo con los `ALTER TABLE` y la base de datos no cambia hasta que lo ejecutas. Un diff es lo mismo para el modelo, con una ventaja: antes de aplicarlo ves dibujado cómo quedará.

</div>

## El bloque `diff`

Un diff va en el nivel de arriba del archivo, como `model` o `views`, y lo normal es darle un archivo propio. Este propone que la tarjeta la valide Pagos, y no Clientes:

```likec4
diff cobros 'Pagos habla con la pasarela' {
  description 'La tarjeta se valida al cobrar, en el servicio de pagos'

  remove {
    reservas.servicio-clientes -> pasarela 'Valida la tarjeta'
  }

  add {
    reservas.servicio-pagos -> pasarela 'Valida la tarjeta y cobra'
    extend reservas.servicio-pagos {
      metadata {
        puerto '9094'
      }
    }
  }
}
```

- **`cobros`** es su nombre, el que usarás en las órdenes. El título y la descripción son para quien lo lee.
- **`remove`** enumera lo que se quita: elementos, por su nombre completo, o relaciones. Al quitar un elemento se van también sus hijos y todas sus relaciones.
- **`add`** lleva lo que se añade, escrito como en `model`: elementos, relaciones y `extend`.

Los ejemplos del capítulo funcionan con tu modelo. Si los pruebas, ponlos en `arquitectura/cambios/cobros.c4` y borra ese archivo antes de la práctica.

### Añadir a algo que ya existe

Para meter un servicio dentro de `reservas`, usa `extend` con su nombre completo, como en el capítulo 05:

```likec4
add {
  extend reservas {
    servicio-facturas = servicio 'Facturas'
  }
}
```

<div class="aviso ojo">
<p class="aviso-titulo">En un diff, <code>extend</code> sustituye los metadatos</p>

En `model`, repetir una clave junta los valores: `puerto` acabaría siendo `['9084', '9094']`. En el `add` de un diff, el valor nuevo **sustituye** al anterior: al aplicar `cobros`, el puerto de Pagos es `9094`.

</div>

En un diff no se puede extender una relación. Para cambiarla, quítala en `remove` y añádela de nuevo en `add`, como hace `cobros`.

### Un recorrido del cambio

El tercer bloque, `views`, es opcional y solo admite vistas dinámicas. Sirve para contar cómo funcionará lo nuevo:

```likec4
views {
  dynamic view cobrar-directo {
    title 'Recorridos / Cobrar'
    variant sequence
    camunda -> reservas.servicio-pagos
    reservas.servicio-pagos -> pasarela
  }
}
```

El bloque va dentro del diff, debajo de `add`. La carpeta va en el título, «Recorridos /», porque al aplicar el diff la vista se mueve al primer bloque `views` del modelo, no al que se llama «Recorridos» (observado con la 1.61.1).

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>likec4 start</code>, la vista de un diff no se abre</p>

La guía dice que sale en la barra lateral, en «In this diff». Con la 1.61.1 no sale ahí. Si abres su dirección en `likec4 start`, sale un error; con la vista `avisar` de la práctica, este:

```text
The diagram avisar does not exist or contains errors
```

El diff está bien. En el sitio construido con `likec4 build` sí se abre, en `/view/avisar/`. Y al aplicar el diff pasa a ser una vista normal.

</div>

## Comparar el antes y el después

Con algún diff en la carpeta, el navegador muestra un panel arriba a la derecha. Pone «As-is (no diff)», que es tu modelo de siempre. Al elegir un diff aparecen tres modos:

| Modo | Qué muestra |
|---|---|
| `As-is` | el modelo de hoy |
| `Changes` | los dos a la vez, con colores |
| `To-be` | cómo quedará |

<a class="ampliar" href="/img/cursos/likec4/14-planificar-cambios-con-diffs/cambios.png"><img src="/img/cursos/likec4/14-planificar-cambios-con-diffs/cambios.png" alt="Vista conectados en modo Changes: el panel del diff arriba a la derecha, la flecha de Clientes a la pasarela en rojo, la de Pagos a la pasarela en verde y Pagos con borde naranja" width="600" height="473" loading="lazy" /></a>

*El diff `cobros` en modo «Changes». En verde, lo añadido; en rojo y más claro, lo quitado; en naranja, lo modificado: Pagos cambia de puerto.*

Las cajas no se mueven al pasar de un modo a otro, así que es fácil ver la diferencia. La dirección termina en `?diff=cobros`: si la compartes, quien la abra verá ese diff.

<div class="aviso ojo">
<p class="aviso-titulo">El sitio publicado también enseña tus diffs</p>

`likec4 build` incluye los diffs que encuentra. Si publicas los diagramas y la propuesta aún no es pública, excluye su carpeta en `likec4.config.json`, con `"exclude": ["cambios/**"]`.

</div>

## Cuando el diff no encaja

### Errores: el diff no se puede aplicar

`likec4 validate` también revisa los diffs. El fallo más habitual es quitar algo que no existe tal como lo escribes. Aquí falta el título de la relación:

```likec4
remove {
  reservas.servicio-clientes -> pasarela
}
```

```text
No relation matches (by source, kind, target, title and direction). The model may have changed since the diff was written
```

Una relación se reconoce por su origen, destino, tipo, título y dirección: cópiala tal como está en el modelo. El mismo error saldrá si alguien cambia el modelo después de escribir tú el diff, y eso es bueno: te avisa de que la propuesta se ha quedado vieja.

<div class="aviso ojo">
<p class="aviso-titulo">Añadir un elemento que ya existe da errores en otros archivos</p>

Si tu diff añade otro `servicio-pagos` en `reservas`, falla el diff y también `reservas.c4`, `vistas.c4` y `despliegue.c4`, que no has tocado. Busca esta línea, que dice la causa:

```text
Duplicate element name servicio-pagos (reservas.servicio-pagos)
```

Se arregla con otro nombre o, si querías cambiar el que hay, con `extend`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Un nombre de vista repetido no se detecta hasta aplicar</p>

La guía dice que la vista de un diff tiene que usar un nombre libre. Con la 1.61.1, si la llamas `pago`, como la del capítulo 09, `likec4 validate` da el modelo por válido. Al aplicarlo, los archivos se escriben y quedan con este error:

```text
Duplicate view 'pago'
```

Se arregla cambiando el nombre en el diff antes de aplicarlo.

</div>

### Solapamientos: dos diffs que chocan

Dos diffs **se solapan** si cambian la misma parte del modelo: los dos quitan lo mismo, los dos dan valores distintos al mismo metadato, o uno usa algo que solo añade el otro. Es como un conflicto al fusionar ramas de Git, pero avisado antes. Si otro diff, `puertos`, también cambia el puerto de Pagos:

```text
Overlaps with diff puertos: both set metadata 'puerto' of reservas.servicio-pagos. Agree on it with the owners of both diffs
```

Es un aviso, no un error: el modelo es válido. Aun así, `validate` falla si le pones `--max-warnings 0`, como en tu script «validar» y en tu CI. LikeC4 no decide por ti, pero se niega a aplicar el diff hasta que lo confirmes con `--accept-overlaps`.

## Aplicar o descartar

Hay cuatro órdenes, y se lanzan desde `arquitectura/`. Para ver qué diffs hay y qué vistas cambian:

```bash
npx likec4 diff list
```

```text
cobros Pagos habla con la pasarela
  adds 0 element(s) and 1 relation(s), removes 0 element(s) and 1 relation(s), modifies 1 element(s)
  changes 8 view(s): servicios, docker, pago, reservar, tareas, conectados, mapa, index
```

Para ver los cambios de cada archivo, sin escribir nada:

```bash
npx likec4 diff apply cobros --dry-run
```

La salida es como la de `git diff`: `+` para las líneas nuevas y `-` para las que se van. Si te convence, aplícalo:

```bash
npx likec4 diff apply cobros
```

Y si se rechaza, descártalo. Se borra el diff y el modelo no cambia:

```bash
npx likec4 diff discard cobros
```

Al aplicar, cada cosa va a su sitio: lo de `extend`, a la definición del elemento; las relaciones, al bloque `model` donde está su origen; las vistas, a un bloque `views`. Lo que mencionaba algo quitado se va con ello.

<div class="aviso ojo">
<p class="aviso-titulo">Al aplicar se pierde el porqué</p>

El título, la descripción y los comentarios del diff se borran con él; solo se salvan los comentarios de dentro de un elemento añadido. Si la razón importa, escríbela en la `description` del elemento o en el mensaje del commit.

</div>

El archivo del diff no desaparece: se queda vacío, y lo borras tú (observado con la 1.61.1). No hay orden para deshacer. Haz un commit antes de aplicar y, si no te gusta el resultado, vuelve atrás con Git.

<div class="aviso info">
<p class="aviso-titulo">También desde el editor</p>

Según la guía, con el cursor sobre el nombre del diff tienes las acciones de código **Apply diff** y **Discard diff**; sobre el nombre de un elemento, **Safe delete**.

</div>

## Borrar sin dejar restos: `safe-delete`

A veces no hay propuesta que discutir: solo quieres borrar un elemento. Si lo haces a mano, quedan relaciones y vistas que lo nombran, y el modelo falla. `safe-delete` lo borra con todo lo que lo menciona, como el «Safe Delete» de IntelliJ, que busca los usos antes de borrar una clase.

Empieza siempre por `--dry-run`, que informa y no toca nada:

```bash
npx likec4 safe-delete reservas.servicio-reservas.cancelar-coche --dry-run
```

```text
Orphans (use --orphans to remove): reservas.servicio-reservas.datos
Removed together with the element (2):
  reservas.c4:58:49 camunda -[tarea]-> reservas.servicio-reservas.cancelar-coche 'Deshace la rese...
  servicios/servicio-reservas.c4:14:5 cancelar-coche -> datos 'Cancela la reserva de coche' undefined
Removed only with --scoped-views or --dynamic-steps (2):
  vistas.c4:115:47 camunda -> reservas.servicio-reservas.cancelar-coche
  vistas.c4:116:36 reservas.servicio-reservas.cancelar-coche -> reservas.servicio-reservas.datos
```

Es parte de la salida. El primer grupo se borra siempre. Lo demás, solo si lo pides:

| Opción | Borra también |
|---|---|
| `--dynamic-steps` | los pasos que lo usan |
| `--scoped-views` | sus vistas `view of` |
| `--orphans` | lo que se queda sin relaciones |

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>--dynamic-steps</code>, el modelo puede quedar roto</p>

Si el elemento sale en un recorrido y no pones la opción, se borra igual y sus pasos se quedan. La orden termina con `error(s) left to fix manually`. Repetirla con la opción ya no sirve, porque el elemento no existe. Mira antes el `--dry-run` y pon las opciones a la primera.

</div>

Los diffs que nombran el elemento no se tocan: el `--dry-run` los enumera en «Fix manually», para que los arregles tú.

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

Hoy los avisos al cliente están en `servicio-clientes`: son los workers `notificar-reserva-fallida` y `notificar-tarjeta-invalida`, que solo preparan el mensaje, sin enviarlo. En la práctica propones sacarlos a un servicio de notificaciones que además los envíe. En tu modelo esos avisos no están dibujados, así que no hay nada que quitar: el diff solo añade.

</div>

## Práctica

Parte de tu modelo del capítulo 13. Solo creas un archivo; no toques los demás. Si has probado los ejemplos, bórralos antes.

### La propuesta

- [ ] En `arquitectura/`, crea la carpeta `cambios` y, dentro, el archivo `notificaciones.c4`.
- [ ] Escribe en él el diff `notificaciones`, con el título `'Servicio de notificaciones'` y una descripción que diga qué propone.
- [ ] Añade su bloque `add`.
- [ ] Dentro, extiende `reservas` con un `servicio` llamado `servicio-notificaciones`, de título `'Notificaciones'` y con el metadato `puerto '9085'`.
- [ ] Debajo del `extend`, ya fuera de sus llaves, añade una relación de tipo `tarea` de `camunda` al servicio nuevo, con el título `'Avisa al cliente'`.
- [ ] Ponle a esa relación el metadato `tipo` con dos valores: `'notificar-reserva-fallida'` y `'notificar-tarjeta-invalida'`.
- [ ] Debajo, añade una relación sin tipo del servicio nuevo a `cliente`, con el título `'Envía el aviso'`.

### El recorrido

- [ ] Debajo de `add`, dentro del diff, añade un bloque `views` con la vista dinámica `avisar`.
- [ ] Ponle el título `'Recorridos / Avisar al cliente'` y haz que se abra como secuencia.
- [ ] Escribe dos pasos sin título, uno por línea: de `camunda` al servicio nuevo, y del servicio nuevo a `cliente`.

### Compararla

- [ ] Desde `arquitectura/`, arranca el navegador de diagramas y abre `http://localhost:5173`:

  ```bash
  npx likec4 start
  ```

- [ ] Abre «Los servicios con relaciones», en la carpeta «Servicios». Notificaciones no aparece.
- [ ] En el panel de arriba a la derecha, elige «Servicio de notificaciones»: sale en verde, con sus dos flechas.
- [ ] Pasa por «As-is» y «To-be» y mira qué cambia.
- [ ] Para el servidor con `Ctrl + C` y mira qué archivos cambiarían:

  ```bash
  npx likec4 diff apply notificaciones --dry-run
  ```

### Corregir

- [ ] Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
### Aplicarla en una copia

En el proyecto, la propuesta se queda pendiente. Para ver qué pasa al aplicarla, usa una copia que después borras.

- [ ] Desde `arquitectura/`, copia la carpeta:

  ```bash
  cp -r . /tmp/arquitectura-copia
  ```

- [ ] Entra en la copia:

  ```bash
  cd /tmp/arquitectura-copia
  ```

- [ ] Aplica el diff:

  ```bash
  npx likec4 diff apply notificaciones
  ```

- [ ] Abre los archivos de la copia: `reservas.c4` tiene el servicio y sus relaciones, `vistas.c4` tiene la vista `avisar` y `cambios/notificaciones.c4` está vacío.
- [ ] Mira qué se llevaría borrar el servicio nuevo:

  ```bash
  npx likec4 safe-delete reservas.servicio-notificaciones --dry-run
  ```

- [ ] Sal de la copia:

  ```bash
  cd -
  ```

- [ ] Bórrala:

  ```bash
  rm -r /tmp/arquitectura-copia
  ```

<details class="aviso ejemplo">
<summary>Solución</summary>

Un archivo nuevo, `arquitectura/cambios/notificaciones.c4`:

```likec4
diff notificaciones 'Servicio de notificaciones' {
  description 'Los avisos al cliente salen de Clientes y pasan a un servicio propio'

  add {
    extend reservas {
      servicio-notificaciones = servicio 'Notificaciones' {
        metadata {
          puerto '9085'
        }
      }
    }
    camunda .tarea reservas.servicio-notificaciones 'Avisa al cliente' {
      metadata {
        tipo ['notificar-reserva-fallida', 'notificar-tarjeta-invalida']
      }
    }
    reservas.servicio-notificaciones -> cliente 'Envía el aviso'
  }

  views {
    dynamic view avisar {
      title 'Recorridos / Avisar al cliente'
      variant sequence
      camunda -> reservas.servicio-notificaciones
      reservas.servicio-notificaciones -> cliente
    }
  }
}
```

Así queda «Los servicios con relaciones» en modo «Changes», sin el panel:

<a class="ampliar" href="/img/cursos/likec4/14-planificar-cambios-con-diffs/notificaciones.png"><img src="/img/cursos/likec4/14-planificar-cambios-con-diffs/notificaciones.png" alt="Vista conectados con el diff notificaciones: el servicio Notificaciones con borde verde y, también en verde, la flecha que le llega de Camunda 8 y la que va de él al Cliente" width="560" height="481" loading="lazy" /></a>

`diff apply --dry-run` cambia tres archivos: añade líneas a `reservas.c4` y a `vistas.c4`, y quita todas las de `cambios/notificaciones.c4`.

</details>

## Repaso

<details class="aviso pregunta">
<summary>Escribes un diff que añade un servicio y abres tus vistas sin elegirlo. ¿Sale el servicio?</summary>

No. El modelo es el de siempre hasta que aplicas el diff. Para verlo, elige el diff en el panel de arriba a la derecha.

</details>

<details class="aviso pregunta">
<summary>Pagos tiene <code>puerto &#x27;9084&#x27;</code>. ¿Cómo queda si un <code>extend</code> pone <code>puerto &#x27;9094&#x27;</code> en <code>model</code>? ¿Y en el <code>add</code> de un diff aplicado?</summary>

En `model` se juntan: `['9084', '9094']`. En el diff se sustituye: `9094`.

</details>

<details class="aviso pregunta">
<summary>¿Cómo cambias el título de una relación con un diff?</summary>

La quitas en `remove`, escrita tal como está en el modelo, y la añades en `add` con el título nuevo. Un diff no puede extender relaciones.

</details>

<details class="aviso pregunta">
<summary>Tu diff era válido y hoy da <code>No relation matches</code>. ¿Qué ha pasado?</summary>

Que la relación que quita ya no está así en el modelo: alguien la ha borrado o le ha cambiado el título o el tipo. Revisa si la propuesta sigue teniendo sentido y actualízala.

</details>

<details class="aviso pregunta">
<summary>¿En qué se diferencian un error y un solapamiento?</summary>

Con errores, el diff no se puede aplicar hasta arreglarlos. Un solapamiento es un aviso de que choca con otro diff: se aplica con `--accept-overlaps`, cuando os hayáis puesto de acuerdo.

</details>

<details class="aviso pregunta">
<summary>¿Por qué conviene lanzar <code>safe-delete</code> primero con <code>--dry-run</code>?</summary>

Porque dice qué opciones necesitas. Si borras sin `--dynamic-steps` algo que sale en un recorrido, sus pasos se quedan y el modelo deja de ser válido.

</details>

## Para la chuleta

<img src="/img/cursos/likec4/comunes/14-chuleta.svg" alt="Lo que añade el capítulo 14 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `diff d 'Título' { … }` | Propuesta sin aplicar |
| `remove { a.b }` | Lo que se quita |
| `add { extend a { … } }` | Lo que se añade |
| `likec4 diff list` | Lista los diffs |
| `diff apply d --dry-run` | Enseña los cambios |
| `likec4 diff apply d` | Lo aplica al modelo |
| `likec4 diff discard d` | Borra la propuesta |
| `likec4 safe-delete a.b` | Borra elemento y menciones |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Diferencias del modelo](https://likec4.dev/dsl/diff/)
- [Extensión del modelo](https://likec4.dev/dsl/extend/)

</details>
