import rutas from "./rutas.json";

/** El mapa de cursos (ADR-0059 de forja-skills): un grafo por niveles. Una franja por itinerario y una columna por
 * nivel: cada curso va una columna después del último que conviene hacer antes (cualquier relación lo pone detrás). Los
 * que no necesitan nada antes van a la primera, «Empieza aquí», aunque su «después» quede lejos. */

export const TARJETA = { ancho: 204, alto: 58 };
const MARGEN_DERECHO = 44; // sitio a la derecha de la última columna para las flechas que rodean el mapa
const ENTRE_COLUMNAS = 56, ENTRE_FILAS = 26, ENTRE_FRANJAS = 28, TITULO_FRANJA = 34, MARGEN_FRANJA = 14, CABECERA = 40;

/** Color de cada itinerario (borde de sus tarjetas y franja). */
export const COLORES: Record<string, string> = {
  herramientas: "#e07a2f", ia: "#4756d6", testing: "#17a2a2", arquitectura: "#3d7fd1", codigo: "#c0392b", construccion: "#a67c1a",
  spring: "#6db33f", procesos: "#c2307a", integracion: "#7c4dcc", observabilidad: "#d4a017", interfaz: "#e0567a",
};

export type Curso = (typeof rutas.cursos)[number];
/** bajo: la y del pasillo de debajo de su fila (entre filas o, en la última, entre franjas) */
export interface Tarjeta extends Curso { x: number; y: number; color: string; bajo: number; nivel: number; fila: number }
export interface Franja { id: string; titulo: string; y: number; alto: number; color: string }
export interface Flecha { de: string; a: string; tipo: string; d: string; puntos: number[][] }

export function niveles(ids: string[], relaciones: { de: string; a: string }[]): Map<string, number> {
  const antes = new Map(ids.map((id) => [id, relaciones.filter((r) => r.a === id).map((r) => r.de)]));
  const nivel = new Map<string, number>();
  const calcular = (id: string, camino: string[] = []): number => {
    if (nivel.has(id)) return nivel.get(id)!;
    if (camino.includes(id)) throw new Error(`rutas.json: relaciones en círculo: ${[...camino, id].join(" → ")}`);
    const n = Math.max(-1, ...antes.get(id)!.map((a) => calcular(a, [...camino, id]))) + 1;
    nivel.set(id, n);
    return n;
  };
  ids.forEach((id) => calcular(id));
  return nivel;
}

/** La fila de cada curso dentro de su franja, columna a columna: un curso se pone a la altura del primero que va antes
 * en la misma franja, y deja libre la fila por la que pasa una flecha que salta su columna. Así esas flechas van rectas
 * y no saltan por encima de otras tarjetas. */
export function filasDe(suyos: Curso[], nivel: Map<string, number>, columnas: number): Map<string, number> {
  const fila = new Map<string, number>();
  const mios = new Set(suyos.map((c) => c.id));
  const internas = rutas.relaciones.filter((r) => mios.has(r.de) && mios.has(r.a));
  for (let n = 0; n < columnas; n++) {
    const ocupadas = new Set<number>();
    // Filas por las que pasa una flecha de una columna anterior a una posterior
    const reservadas = new Set(internas.filter((r) => fila.has(r.de) && nivel.get(r.de)! < n && nivel.get(r.a)! > n)
      .map((r) => fila.get(r.de)!));
    const libre = (f: number) => !ocupadas.has(f) && !reservadas.has(f);
    for (const c of suyos.filter((c) => nivel.get(c.id) === n)) {
      const previas = internas.filter((r) => r.a === c.id && fila.has(r.de)).map((r) => fila.get(r.de)!);
      let f = previas.length ? Math.min(...previas) : 0;
      if (!libre(f)) {
        f = 0;
        while (!libre(f) && f < 50) f++;
      }
      ocupadas.add(f);
      fila.set(c.id, f);
    }
  }
  return fila;
}

/** Un camino de tramos rectos con las esquinas redondeadas. */
function esquinas(puntos: [number, number][], radio = 8): string {
  let d = `M${puntos[0][0]} ${puntos[0][1]}`;
  for (let i = 1; i < puntos.length - 1; i++) {
    const [px, py] = puntos[i - 1], [x, y] = puntos[i], [nx, ny] = puntos[i + 1];
    const r = Math.min(radio, Math.hypot(x - px, y - py) / 2, Math.hypot(nx - x, ny - y) / 2);
    const entrada = [x - Math.sign(x - px) * r, y - Math.sign(y - py) * r], salida = [x + Math.sign(nx - x) * r, y + Math.sign(ny - y) * r];
    d += `L${entrada[0]} ${entrada[1]}Q${x} ${y} ${salida[0]} ${salida[1]}`;
  }
  const [ux, uy] = puntos[puntos.length - 1];
  return d + `L${ux} ${uy}`;
}

/** Las franjas en el orden que hace más cortas las flechas entre itinerarios (solo en el mapa: la página de cursos
 * sigue el de la academia). Los itinerarios unidos por alguna relación forman un grupo; dentro de cada grupo se prueban
 * todos los órdenes (hasta 8 itinerarios) y, a igual largo, gana el que menos se aparta del de la academia. Los grupos
 * van en el orden de la academia, por su primer itinerario. */
export function ordenFranjas(itinerarios: string[], cruces: [string, string][]): string[] {
  const grupo = new Map(itinerarios.map((i) => [i, i]));
  const raiz = (i: string): string => (grupo.get(i) === i ? i : raiz(grupo.get(i)!));
  cruces.forEach(([a, b]) => grupo.set(raiz(a), raiz(b)));
  const grupos = new Map<string, string[]>();
  itinerarios.forEach((i) => grupos.set(raiz(i), [...(grupos.get(raiz(i)) ?? []), i]));
  const largo = (o: string[]) => cruces.filter(([a, b]) => o.includes(a) && o.includes(b))
    .reduce((s, [a, b]) => s + Math.abs(o.indexOf(a) - o.indexOf(b)), 0);
  const aparte = (o: string[]) => o.reduce((s, x, i) => s + Math.abs(i - o.slice().sort((a, b) => itinerarios.indexOf(a) - itinerarios.indexOf(b)).indexOf(x)), 0);
  const ordenes = (l: string[]): string[][] => (l.length <= 1 ? [l] : l.flatMap((x, i) => ordenes([...l.slice(0, i), ...l.slice(i + 1)]).map((o) => [x, ...o])));
  return [...grupos.values()].flatMap((g) => {
    if (g.length > 8) return g;
    let mejor = g, nota = [largo(g), aparte(g)];
    for (const o of ordenes(g)) {
      const n = [largo(o), aparte(o)];
      if (n[0] < nota[0] || (n[0] === nota[0] && n[1] < nota[1])) [mejor, nota] = [o, n];
    }
    return mejor;
  });
}

/** Cuántas veces se cortan las flechas: cada una como una línea quebrada (las curvas, en tramos cortos). */
export function cruces(flechas: Flecha[]): number {
  return parejas(flechas).length;
}

/** Las parejas de flechas que se cortan o van montadas una sobre otra. */
export function parejas(flechas: Flecha[]): [number, number][] {
  const lista: [number, number][] = [];
  const tramos = flechas.map((f) => f.puntos.slice(1).map((p, i) => [f.puntos[i], p] as const));
  // Cajas de cada flecha, para descartar enseguida las parejas que no pueden tocarse
  const caja = flechas.map((f) => [0, 1].map((k) => [Math.min(...f.puntos.map((p) => p[k])), Math.max(...f.puntos.map((p) => p[k]))]));
  const lejos = (i: number, j: number) => [0, 1].some((k) => caja[i][k][1] < caja[j][k][0] - 3 || caja[j][k][1] < caja[i][k][0] - 3);
  const giro = (a: number[], b: number[], c: number[]) => Math.sign((b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]));
  const cerca = (a: number[], b: number[]) => Math.abs(a[0] - b[0]) < 1 && Math.abs(a[1] - b[1]) < 1;
  for (let i = 0; i < tramos.length; i++) for (let j = i + 1; j < tramos.length; j++) {
    if (lejos(i, j)) continue;
    if (flechas[i].puntos.some((p) => flechas[j].puntos.some((q) => cerca(p, q)))) continue;  // comparten extremo
    // Se cortan, o van montadas una sobre otra (rectas en la misma línea más de 4 px)
    const solapa = (a: number[], b: number[], c: number[], d: number[]) => [0, 1].some((k) => {
      const o = 1 - k;  // k = 0: verticales (misma x); k = 1: horizontales (misma y)
      if (Math.abs(a[k] - b[k]) > 0.5 || Math.abs(c[k] - d[k]) > 0.5 || Math.abs(a[k] - c[k]) > 2) return false;
      return Math.min(Math.max(a[o], b[o]), Math.max(c[o], d[o])) - Math.max(Math.min(a[o], b[o]), Math.min(c[o], d[o])) > 4;
    });
    const corta = tramos[i].some(([a, b]) => tramos[j].some(([c, d]) =>
      (giro(a, b, c) * giro(a, b, d) < 0 && giro(c, d, a) * giro(c, d, b) < 0) || solapa(a, b, c, d)));
    if (corta) lista.push([i, j]);
  }
  return lista;
}

/** El mapa con las franjas en el orden que menos cruces deja. Parte del de flechas más cortas (ordenFranjas) y, en cada
 * grupo de itinerarios relacionados de hasta 6, prueba todos sus órdenes; a igual número de cruces, gana el más corto y,
 * después, el primero probado (el de partida). */
export function mapa() {
  const de = new Map(rutas.cursos.map((c) => [c.id, c.itinerario]));
  const entre = rutas.relaciones.map((r) => [de.get(r.de)!, de.get(r.a)!] as [string, string]).filter(([a, b]) => a !== b);
  let orden = ordenFranjas(rutas.itinerarios.map((i) => i.id), entre);
  const largo = (o: string[]) => entre.reduce((s, [a, b]) => s + Math.abs(o.indexOf(a) - o.indexOf(b)), 0);
  // Grupos de itinerarios unidos por relaciones; ordenFranjas deja cada uno en un tramo seguido
  const raiz = new Map(orden.map((i) => [i, i]));
  const de0 = (i: string): string => (raiz.get(i) === i ? i : de0(raiz.get(i)!));
  entre.forEach(([a, b]) => raiz.set(de0(a), de0(b)));
  const grupos: string[][] = [];
  for (const id of orden) {
    const g = grupos.find((g) => de0(g[0]) === de0(id));
    if (g) g.push(id); else grupos.push([id]);
  }
  const ordenes = (l: string[]): string[][] => (l.length <= 1 ? [l] : l.flatMap((x, i) => ordenes([...l.slice(0, i), ...l.slice(i + 1)]).map((o) => [x, ...o])));
  for (const g of grupos.filter((g) => g.length > 1 && g.length <= 6)) {
    const desde = orden.indexOf(g[0]);
    // Primero, con las flechas por defecto; los mejores se vuelven a medir con las flechas ya colocadas
    const pruebas = ordenes(g).map((o) => [...orden.slice(0, desde), ...o, ...orden.slice(desde + g.length)])
      .map((p) => ({ p, n: [cruces(construir(p).flechas), largo(p)] }))
      .sort((u, v) => u.n[0] - v.n[0] || u.n[1] - v.n[1]).slice(0, 5)
      .map(({ p, n }) => ({ p, n: [cruces(construir(p, true).flechas), n[1]] }))
      .sort((u, v) => u.n[0] - v.n[0] || u.n[1] - v.n[1]);
    orden = pruebas[0].p;
  }
  return construir(orden, true);
}

function construir(orden: string[], optimizar = false) {
  const ids = rutas.cursos.map((c) => c.id);
  const nivel = niveles(ids, rutas.relaciones);
  const columnas = Math.max(...nivel.values()) + 1;
  const franjas: Franja[] = [], tarjetas: Tarjeta[] = [];
  let y = CABECERA;
  for (const it of orden.map((id) => rutas.itinerarios.find((i) => i.id === id)!)) {
    const suyos = rutas.cursos.filter((c) => c.itinerario === it.id);
    if (!suyos.length) continue;
    const color = COLORES[it.id] ?? "#888";
    const fila = filasDe(suyos, nivel, columnas);
    const filas = Math.max(...fila.values()) + 1;
    const alto = TITULO_FRANJA + filas * (TARJETA.alto + ENTRE_FILAS) - ENTRE_FILAS + MARGEN_FRANJA;
    suyos.map((c) => [c, nivel.get(c.id)!, fila.get(c.id)!] as const).forEach(([c, n, f]) => {
      const arriba = y + TITULO_FRANJA + f * (TARJETA.alto + ENTRE_FILAS);
      const bajo = f === filas - 1 ? y + alto + ENTRE_FRANJAS / 2 : arriba + TARJETA.alto + ENTRE_FILAS / 2;
      tarjetas.push({ ...c, color, x: n * (TARJETA.ancho + ENTRE_COLUMNAS), y: arriba, bajo, nivel: n, fila: f });
    });
    franjas.push({ id: it.id, titulo: it.titulo, y, alto, color });
    y += alto + ENTRE_FRANJAS;
  }
  const donde = new Map(tarjetas.map((t) => [t.id, t]));
  const flechas = trazarTodas(tarjetas, donde, columnas, optimizar);
  const cabeceras = Array.from({ length: columnas }, (_, n) => ({ x: n * (TARJETA.ancho + ENTRE_COLUMNAS), texto: paso(n) }));
  return { ancho: columnas * (TARJETA.ancho + ENTRE_COLUMNAS) - ENTRE_COLUMNAS + MARGEN_DERECHO, alto: y, franjas, tarjetas, flechas, cabeceras };
}

export const paso = (nivel: number) => (nivel === 0 ? "Empieza aquí" : `Paso ${nivel + 1}`);

/** La versión del móvil: cada itinerario con sus cursos por pasos, y lo que viene de otros itinerarios o va a ellos. */
export function lista() {
  const { tarjetas } = mapa();
  const titulo = new Map(rutas.cursos.map((c) => [c.id, c.titulo]));
  const itinerario = new Map(rutas.cursos.map((c) => [c.id, c.itinerario]));
  return rutas.itinerarios.map((it) => {
    const suyas = tarjetas.filter((t) => t.itinerario === it.id).sort((a, b) => a.nivel - b.nivel || a.fila - b.fila);
    const niveles = [...new Set(suyas.map((t) => t.nivel))];
    const antes = (id: string) => rutas.relaciones.filter((r) => r.a === id && itinerario.get(r.de) !== it.id)
      .map((r) => titulo.get(r.de)! + (r.tipo === "ayuda antes" ? " (opcional)" : ""));
    // Sin números: la línea ya marca el orden. Lo que el primer grupo necesita de otros itinerarios va arriba, en
    // «Antes de empezar»; solo un primer grupo que no necesita nada lleva «Empieza aquí».
    const primeros = suyas.filter((t) => t.nivel === niveles[0]);
    return {
      ...it, color: COLORES[it.id] ?? "#888", publicados: suyas.filter((t) => t.publicado).length,
      antes: [...new Set(primeros.flatMap((t) => antes(t.id)))],
      pasos: niveles.map((n, i) => ({ titulo: i === 0 && n === 0 ? paso(0) : undefined,
        cursos: suyas.filter((t) => t.nivel === n).map((t) => ({ ...t, antes: i === 0 ? [] : antes(t.id),
          despues: rutas.relaciones.filter((r) => r.de === t.id && itinerario.get(r.a) !== it.id).map((r) => titulo.get(r.a)!) })) })),
    };
  }).filter((i) => i.pasos.length > 0);
}

type Lado = "izquierda" | "derecha" | "arriba" | "abajo";
type Rel = (typeof rutas.relaciones)[number];
interface Forma { sale: Lado; entra: Lado; pasillo?: boolean }

/** Las flechas del mapa. Cada una puede salir por la derecha, por arriba o por abajo de su origen y entrar por la
 * izquierda, la derecha, arriba o abajo de su destino. Se parte de una forma por defecto y, si optimizar, se prueban las
 * demás flecha a flecha: gana la que deja menos cruces, no pasa por encima de ninguna tarjeta y, después, es más corta y
 * tiene menos esquinas. En cada lado de una tarjeta, los puntos se reparten según por dónde viene la otra punta. */
function trazarTodas(tarjetas: Tarjeta[], donde: Map<string, Tarjeta>, columnas: number, optimizar: boolean): Flecha[] {
  const PASO = TARJETA.ancho + ENTRE_COLUMNAS;
  const centro = (id: string) => donde.get(id)!.y + TARJETA.alto / 2;
  const medio = (id: string) => donde.get(id)!.x + TARJETA.ancho / 2;
  const salto = (r: Rel) => Math.round((donde.get(r.a)!.x - donde.get(r.de)!.x) / PASO);
  const ultima = (columnas - 1) * PASO;
  const rels = rutas.relaciones;

  // Si un tramo pasa por encima de una tarjeta que no es de sus puntas
  const pisa = (puntos: number[][], r: Rel) => tarjetas.some((t) => t.id !== r.de && t.id !== r.a && puntos.slice(1).some((p, i) => {
    const q = puntos[i], pasos = Math.max(1, Math.ceil(Math.hypot(p[0] - q[0], p[1] - q[1]) / 5));
    for (let k = 0; k <= pasos; k++) {
      const x = q[0] + ((p[0] - q[0]) * k) / pasos, y = q[1] + ((p[1] - q[1]) * k) / pasos;
      if (x > t.x - 3 && x < t.x + TARJETA.ancho + 3 && y > t.y - 3 && y < t.y + TARJETA.alto + 3) return true;
    }
    return false;
  }));

  // La forma por defecto: recta desde abajo o arriba si su columna está libre; rodeando por la derecha si llega a la
  // última columna saltando tarjetas; si no, de derecha a izquierda.
  const porDefecto = (r: Rel): Forma => {
    const a = donde.get(r.de)!, b = donde.get(r.a)!;
    const baja = centro(r.a) > centro(r.de);
    const enMedio = tarjetas.filter((t) => t.x > a.x && t.x < b.x);
    const [arr, aba] = [Math.min(centro(r.de), centro(r.a)) - 4, Math.max(centro(r.de), centro(r.a)) + 4];
    const tapado = enMedio.some((t) => t.y < aba && t.y + TARJETA.alto > arr);
    if (salto(r) > 1 && tapado && Math.abs(b.y - a.y) >= TARJETA.alto) {
      const sy = baja ? a.y + TARJETA.alto : a.y, y2 = centro(r.a);
      const columna = !tarjetas.some((t) => t !== a && t.x === a.x && t.y + TARJETA.alto > Math.min(sy, y2) && t.y < Math.max(sy, y2));
      const fila = !enMedio.some((t) => t.y - 4 < y2 && t.y + TARJETA.alto + 4 > y2);
      if (columna && fila) return { sale: baja ? "abajo" : "arriba", entra: "izquierda" };
    }
    if (b.x === ultima && salto(r) > 1 && tapado) return { sale: "derecha", entra: "derecha" };
    return { sale: "derecha", entra: "izquierda" };
  };
  const opciones = (r: Rel): Forma[] => {
    if (fija(r)) return [fija(r)!];
    const baja = centro(r.a) > centro(r.de);
    const l: Forma[] = [{ sale: "derecha", entra: "izquierda" }, { sale: baja ? "abajo" : "arriba", entra: "izquierda" },
      { sale: "derecha", entra: baja ? "arriba" : "abajo" }, { sale: "derecha", entra: baja ? "arriba" : "abajo", pasillo: true }];
    l.push({ sale: baja ? "abajo" : "arriba", entra: baja ? "arriba" : "abajo" });
    if (donde.get(r.a)!.x === ultima) l.push({ sale: "derecha", entra: "derecha" });
    return l;
  };

  const trazar = (forma: Map<Rel, Forma>): Flecha[] => {
    // Puntos de cada lado de cada tarjeta, ordenados por la otra punta
    const lado = (r: Rel, punta: "de" | "a") => (punta === "de" ? forma.get(r)!.sale : forma.get(r)!.entra);
    const clave = (r: Rel, punta: "de" | "a") => {
      const otra = punta === "de" ? "a" : "de", l = lado(r, punta), lo = lado(r, otra);
      // Las que salen en vertical y giran hacia la derecha: la que gira más lejos, más a la izquierda
      if (punta === "de" && (l === "arriba" || l === "abajo")) {
        const gira = lo === "izquierda" ? centro(r.a) : lo === "arriba" ? donde.get(r.a)!.y - 14 : donde.get(r.a)!.y + TARJETA.alto + 14;
        return l === "arriba" ? gira : -gira;
      }
      if (l === "arriba" || l === "abajo") return medio(r[otra]) + centro(r[otra]) / 1e4;
      // Si la otra punta sale o entra en vertical, esta llega en horizontal a su propia altura
      // Si viene en vertical, llega por arriba del lado si baja y por abajo si sube
      if (punta === "a" && (lo === "arriba" || lo === "abajo")) return centro(r.a) + (lo === "abajo" ? -0.5 : 0.5);
      return centro(r[otra]);
    };
    const puerto = (r: Rel, punta: "de" | "a"): [number, number] => {
      const id = r[punta], t = donde.get(id)!, l = lado(r, punta);
      const mismos = rels.flatMap((s) => (["de", "a"] as const).filter((p) => s[p] === id && lado(s, p) === l).map((p) => ({ s, p })))
        .sort((u, v) => clave(u.s, u.p) - clave(v.s, v.p));
      const i = mismos.findIndex((m) => m.s === r && m.p === punta), n = mismos.length;
      const llega = punta === "a" ? 6 : 0;
      if (l === "izquierda" || l === "derecha") {
        const y = centro(id) + (i - (n - 1) / 2) * Math.min(14, (TARJETA.alto - 16) / Math.max(1, n - 1));
        return [l === "izquierda" ? t.x - llega : t.x + TARJETA.ancho + llega, y];
      }
      // Si salen flechas por arriba y por abajo, cada lado se aparta del centro: si no, parecen una sola línea que cruza la tarjeta
      const contrario = l === "arriba" ? "abajo" : "arriba";
      const ambos = rels.some((s) => (s.de === id && lado(s, "de") === contrario) || (s.a === id && lado(s, "a") === contrario));
      const x = medio(id) + (ambos ? (l === "arriba" ? 1 : -1) * TARJETA.ancho * 0.15 : 0)
        + (i - (n - 1) / 2) * Math.min(30, (TARJETA.ancho - 60) / Math.max(1, n - 1));
      return [x, l === "arriba" ? t.y - llega : t.y + TARJETA.alto + llega];
    };
    return rels.map((r, n) => {
      const f = forma.get(r)!, a = donde.get(r.de)!, b = donde.get(r.a)!;
      const [x1, y1] = puerto(r, "de"), [x2, y2] = puerto(r, "a");
      const con = (puntos: [number, number][], radio = 8) => ({ ...r, d: esquinas(puntos, radio), puntos });
      if (f.sale !== "derecha" && (f.entra === "arriba" || f.entra === "abajo")) {
        // Gira a media altura del hueco entre las dos tarjetas si es estrecho
        const hueco = f.entra === "arriba" ? b.y - (a.y + TARJETA.alto) : a.y - (b.y + TARJETA.alto);
        // El último tramo, en vertical y largo, para que la línea entre en la punta por su mitad; si el hueco es estrecho, gira
        // pegada a la tarjeta de salida
        const d = hueco > 0 && hueco < 34 ? hueco - 6 : 28;
        const yc = f.entra === "arriba" ? b.y - d : b.y + TARJETA.alto + d;
        return con([[x1, y1], [x1, yc], [x2, yc], [x2, y2]], Math.min(10, Math.max(3, (hueco > 0 && hueco < 34 ? hueco - d : d) - 1)));
      }
      if (f.sale !== "derecha") return con([[x1, y1], [x1, y2], [x2, y2]], 14);
      if (f.entra === "derecha") {
        const pasillo = (y2 > y1 ? a.bajo : a.y - ENTRE_FILAS / 2) + ((n % 3) - 1) * 4, xr = b.x + TARJETA.ancho + MARGEN_DERECHO / 2;
        return con([[x1, y1], [a.x + TARJETA.ancho + ENTRE_COLUMNAS / 2, y1], [a.x + TARJETA.ancho + ENTRE_COLUMNAS / 2, pasillo], [xr, pasillo], [xr, y2], [x2, y2]]);
      }
      if (f.entra === "arriba" || f.entra === "abajo") {
        if (!f.pasillo) return con([[x1, y1], [x2, y1], [x2, y2]], 12);
        // A la columna de al lado: baja pegada a la tarjeta de destino, por fuera de las que bajan más lejos
        const xm = salto(r) <= 1 ? b.x - 9 : b.x - ENTRE_COLUMNAS / 2 + ((n % 3) - 1) * 5;
        const yc = f.entra === "arriba" ? b.y - 28 : b.y + TARJETA.alto + 28;
        return con([[x1, y1], [xm, y1], [xm, yc], [x2, yc], [x2, y2]]);
      }
      // De derecha a izquierda
      const enMedio = tarjetas.filter((t) => t.x > a.x && t.x < b.x);
      const libre = !enMedio.some((t) => t.y < Math.max(y1, y2) + 4 && t.y + TARJETA.alto > Math.min(y1, y2) - 4);
      if (salto(r) <= 1 && Math.abs(y2 - y1) > TARJETA.alto) {
        // En ángulo recto por el hueco; las que salen de la misma tarjeta hacia el mismo lado, por líneas distintas
        const sentido = (s: Rel) => Math.sign(centro(s.a) - centro(s.de));
        const hermanas = rels.filter((s) => s.de === r.de && forma.get(s)!.sale === "derecha" && forma.get(s)!.entra === "izquierda"
          && salto(s) <= 1 && Math.abs(centro(s.a) - centro(s.de)) > TARJETA.alto && sentido(s) === sentido(r))
          .sort((s, t) => Math.abs(centro(t.a) - centro(r.de)) - Math.abs(centro(s.a) - centro(r.de)));
        const k = hermanas.indexOf(r), m = hermanas.length;
        const xm = x1 + ENTRE_COLUMNAS / 2 + (m > 1 ? (k - (m - 1) / 2) * 10 : ((n % 3) - 1) * 5);
        return con([[x1, y1], [xm, y1], [xm, y2], [x2, y2]], 10);
      }
      if (salto(r) <= 1 || libre) {
        const c = Math.max(ENTRE_COLUMNAS * 0.6, (x2 - x1) / 2);
        const curva = (t: number) => [0, 1].map((k) => { const [p0, p1, p2, p3] = k ? [y1, y1, y2, y2] : [x1, x1 + c, x2 - c, x2];
          return (1 - t) ** 3 * p0 + 3 * (1 - t) ** 2 * t * p1 + 3 * (1 - t) * t ** 2 * p2 + t ** 3 * p3; });
        return { ...r, d: `M${x1} ${y1}C${x1 + c} ${y1} ${x2 - c} ${y2} ${x2} ${y2}`, puntos: Array.from({ length: 17 }, (_, i) => curva(i / 16)) };
      }
      const desvio = (k: number) => ((k % 5) - 2) * 5;
      const xa = a.x + TARJETA.ancho + ENTRE_COLUMNAS / 2 + desvio(n), xb = b.x - ENTRE_COLUMNAS / 2 + desvio(n + 2);
      const pasillo = (y2 > y1 ? a.bajo : a.y - ENTRE_FILAS / 2) + ((n % 3) - 1) * 4;
      return con([[x1, y1], [xa, y1], [xa, pasillo], [xb, pasillo], [xb, y2], [x2, y2]]);
    });
  };

  // Formas pedidas a mano: el optimizador no las toca y coloca las demás alrededor
  const fijas: Record<string, Forma> = {
    "spring-boot>spring-security": { sale: "derecha", entra: "izquierda" },
    "spring-boot>springdoc-openapi": { sale: "abajo", entra: "izquierda" },
    "spring-boot>vaadin": { sale: "abajo", entra: "izquierda" },    "maven>gradle": { sale: "derecha", entra: "izquierda" },
    "maven>lombok": { sale: "abajo", entra: "izquierda" },
    "java-fundamentos>lombok": { sale: "derecha", entra: "izquierda" },
    "junit>archunit": { sale: "arriba", entra: "abajo" },
    "spring-data-jpa>spring-batch": { sale: "abajo", entra: "arriba" },
    // Corta una discontinua de Maven, pero cualquier otro camino es peor: el cruce no se puede quitar sin rodear OpenTelemetry
    "java-fundamentos>micrometer": { sale: "derecha", entra: "izquierda" },
  };
  // «abajo» o «arriba» al salir se leen como «en vertical, hacia donde esté el destino»: el orden de las franjas cambia
  const fija = (r: Rel): Forma | undefined => {
    const f = fijas[`${r.de}>${r.a}`];
    if (!f || (f.sale !== "abajo" && f.sale !== "arriba") || f.entra !== "izquierda") return f;
    return { ...f, sale: centro(r.a) > centro(r.de) ? "abajo" : "arriba" };
  };
  const forma = new Map(rels.map((r) => [r, fija(r) ?? porDefecto(r)]));
  if (!optimizar) return trazar(forma);
  const nota = (fl: Flecha[]) => {
    let pisadas = 0, largo = 0, esquinasN = 0;
    fl.forEach((f, i) => {
      if (pisa(f.puntos, rels[i])) pisadas++;
      largo += f.puntos.slice(1).reduce((s, p, k) => s + Math.hypot(p[0] - f.puntos[k][0], p[1] - f.puntos[k][1]), 0);
      if (!f.d.includes("C")) esquinasN += f.puntos.length - 2;
    });
    // Rectas paralelas muy juntas (menos de 10 px) a lo largo de más de 30 px: parecen una línea doble
    const rectos = fl.flatMap((f, i) => f.d.includes("C") ? [] : f.puntos.slice(1).map((p, k) => ({ i, a: f.puntos[k], b: p })));
    let pegadas = 0;
    for (let u = 0; u < rectos.length; u++) for (let v = u + 1; v < rectos.length; v++) {
      const s = rectos[u], t = rectos[v];
      if (s.i === t.i) continue;
      for (const k of [0, 1]) {
        const o = 1 - k;
        if (Math.abs(s.a[k] - s.b[k]) > 0.5 || Math.abs(t.a[k] - t.b[k]) > 0.5) continue;
        const dist = Math.abs(s.a[k] - t.a[k]);
        const juntos = Math.min(Math.max(s.a[o], s.b[o]), Math.max(t.a[o], t.b[o])) - Math.max(Math.min(s.a[o], s.b[o]), Math.min(t.a[o], t.b[o]));
        if (dist > 0.5 && dist < 10 && juntos > 30) pegadas++;
      }
    }
    // Entrar por la izquierda es lo esperado: entrar por otro lado solo si quita algo más que unas esquinas
    const raras = rels.filter((r) => !fija(r) && forma.get(r)!.entra !== "izquierda").length;
    return cruces(fl) * 100 + pisadas * 1000 + pegadas * 15 + largo / 100 + esquinasN * 2 + raras * 6;
  };
  let actual = nota(trazar(forma));
  for (let vuelta = 0; vuelta < 2; vuelta++) {
    for (const r of rels) {
      const antes = forma.get(r)!;
      for (const o of opciones(r)) {
        if (o.sale === antes.sale && o.entra === antes.entra && !!o.pasillo === !!antes.pasillo) continue;
        forma.set(r, o);
        const n = nota(trazar(forma));
        if (n < actual - 0.01) actual = n; else forma.set(r, antes);
        if (forma.get(r) === o) break;
      }
    }
  }
  // Todas las que salen de una tarjeta, a la vez, en vertical o por la derecha
  for (const id of new Set(rels.map((r) => r.de))) {
    const suyas = rels.filter((r) => r.de === id && salto(r) >= 1 && !fija(r));
    if (suyas.length < 2) continue;
    const antes = suyas.map((r) => forma.get(r)!);
    for (const vertical of [true, false]) {
      suyas.forEach((r) => forma.set(r, vertical ? { sale: centro(r.a) > centro(r.de) ? "abajo" : "arriba", entra: "izquierda" } : { sale: "derecha", entra: "izquierda" }));
      // las que van a la misma fila siguen por la derecha
      suyas.filter((r) => Math.abs(centro(r.a) - centro(r.de)) < TARJETA.alto).forEach((r) => forma.set(r, { sale: "derecha", entra: "izquierda" }));
      const n = nota(trazar(forma));
      if (n < actual - 0.01) { actual = n; antes.splice(0, antes.length, ...suyas.map((r) => forma.get(r)!)); }
    }
    suyas.forEach((r, k) => forma.set(r, antes[k]));
  }
  // Un cruce que no se quita moviendo una flecha puede quitarse moviendo las dos a la vez
  for (let vuelta = 0; vuelta < 2; vuelta++) {
    for (const [i, j] of parejas(trazar(forma))) {
      const [ri, rj] = [rels[i], rels[j]], [fi, fj] = [forma.get(ri)!, forma.get(rj)!];
      let mejor: [Forma, Forma] | null = null;
      for (const oi of opciones(ri)) for (const oj of opciones(rj)) {
        forma.set(ri, oi); forma.set(rj, oj);
        const n = nota(trazar(forma));
        if (n < actual - 0.01) { actual = n; mejor = [oi, oj]; }
      }
      forma.set(ri, mejor ? mejor[0] : fi); forma.set(rj, mejor ? mejor[1] : fj);
    }
  }
  return trazar(forma);
}
