---
titulo: "Documentar la arquitectura como código"
descripcion: "Un diagrama dibujado a mano envejece en silencio. Si la arquitectura se escribe como código, se revisa, se valida y se versiona igual que el resto del proyecto."
fecha: 2026-12-14
etiquetas: ["arquitectura", "likec4"]
borrador: false
cabecera: "/img/blog/documentar-la-arquitectura-como-codigo/cabecera-codigo-a-diagrama.svg"
compartir: "/img/blog/documentar-la-arquitectura-como-codigo/cabecera-codigo-a-diagrama.png"
---

El README de [sistema-reservas-viaje](https://github.com/java-cadabra/sistema-reservas-viaje) tiene un diagrama hecho con caracteres: cajas, flechas y los puertos de cada servicio. Se entiende bien, pero nada impide que deje de ser verdad.

## Lo que ese diagrama no puede hacer

- **No se valida.** Si un servicio cambia de nombre, el dibujo sigue igual y nadie se entera.
- **Solo enseña una cosa.** Para ver únicamente los pagos hay que hacer otro dibujo, y mantener los dos.
- **Cuesta cambiarlo.** Añadir una caja obliga a recolocar las demás, así que se deja para otro día.

Una imagen exportada de una herramienta de dibujo tiene los mismos problemas, y además no se puede comparar en una *pull request*.

## Un modelo y muchas vistas

Con LikeC4, la arquitectura se escribe en archivos de texto. Por un lado están los elementos y sus relaciones, que forman <mark>un único modelo</mark>. Por otro, las vistas, que eligen qué parte de ese modelo se enseña:

```likec4
specification {
  element actor
  element sistema
}

model {
  cliente = actor 'Cliente'
  reservas = sistema 'Sistema de reservas de viaje'

  cliente -> reservas 'Reserva un viaje'
}

views {
  view index {
    include *
  }
}
```

El diagrama sale de ahí. Este es el del proyecto, con sus seis microservicios, y nadie ha colocado las cajas a mano:

<a class="ampliar" href="/img/blog/documentar-la-arquitectura-como-codigo/reservas-servicios-likec4.png"><img src="/img/blog/documentar-la-arquitectura-como-codigo/reservas-servicios-likec4.png" alt="Diagrama del sistema de reservas: el cliente llama a Reservas, que arranca el proceso en Camunda 8, y Camunda reparte las tareas entre los microservicios" width="720" height="271" loading="lazy" /></a>

*Los seis microservicios, Camunda 8 y la pasarela de pagos, generados desde el modelo.*

## Qué se gana

1. **Un cambio llega a todas las vistas.** Renombras un servicio una vez y cambia en todos los diagramas donde aparece.
2. **Los errores se ven.** Si una relación apunta a un elemento que no existe, `likec4 validate` falla, y esa comprobación se puede poner en la integración continua.
3. **Se revisa como el código.** En la *pull request* se lee qué relación se ha añadido, no que una imagen es distinta.

<div class="aviso ojo">
<p class="aviso-titulo">Lo que no hace</p>

Validar el modelo no demuestra que coincida con el código: solo que es coherente. Que alguien lo actualice cuando cambia la arquitectura sigue siendo cosa del equipo. La ventaja es que hacerlo cuesta una línea.

</div>

## Cuándo no compensa

Para explicar una idea en una reunión, la pizarra es más rápida. Y en un proyecto de un solo servicio hay poco que modelar. Empieza a compensar cuando hay varias piezas, varias personas o más de un diagrama que mantener.

## Para seguir

Tengo la sintaxis resumida en una chuleta de LikeC4. Si quieres aprenderlo paso a paso, sobre este mismo proyecto, está el [tutorial de LikeC4](/cursos/likec4/).
