#!/usr/bin/env python3
"""Exporta a la web los artículos y los cursos desde sus originales, que están fuera de este repositorio.

Va en un solo sentido: lee los originales y rehace las carpetas generadas de este proyecto. Nunca escribe en los
originales, salvo ordenar-imagenes, que solo mueve imágenes dentro de la carpeta _img de los artículos.

Uso (desde cualquier carpeta):
  python3 -I herramientas/exportar.py todo [--borradores]        artículos y cursos
  python3 -I herramientas/exportar.py articulos [--borradores]   solo artículos (estado: publicado)
  python3 -I herramientas/exportar.py curso likec4               solo un curso (capítulos con estudio: estudiado;
                                                                 con "borradores" en su JSON, también los demás, avisados)
  python3 -I herramientas/exportar.py rutas                       solo el orden de los cursos (src/rutas.json, desde academia.json)
  python3 -I herramientas/exportar.py ordenar-imagenes [--aplicar]

Las rutas de los originales y los nombres que no pueden salir están en origenes.local.json, que no se versiona (ver README).

Se para sin escribir nada si algo privado llegaría a la web.
"""
import argparse
import html
import json
import re
import shutil
import struct
import sys
import unicodedata
from pathlib import Path

WEB = Path(__file__).resolve().parent.parent
DOMINIO = "https://java-cadabra.github.io"
IMAGENES = {".png", ".jpg", ".jpeg", ".webp", ".gif", ".svg", ".avif"}
# Si algo de esto aparece en lo exportado, no se publica.
PRIVADO = re.compile(
    r"/home/\w+|~/(?:Vaults|Proyectos|IdeaProjects)"
    r"|\]\(\.\./docs/|%%|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_\w+|-----BEGIN [A-Z ]*PRIVATE KEY")
TIPOS = {  # tipo de aviso de Obsidian -> clase y título por defecto
    "abstract": ("resumen", "Resumen"), "summary": ("resumen", "Resumen"), "tldr": ("resumen", "Resumen"),
    "info": ("info", "Información"), "note": ("info", "Nota"), "todo": ("info", "Pendiente"),
    "tip": ("consejo", "Consejo"), "hint": ("consejo", "Consejo"), "success": ("consejo", "Hecho"),
    "important": ("consejo", "Importante"),
    "warning": ("ojo", "Ojo"), "caution": ("ojo", "Ojo"), "attention": ("ojo", "Ojo"),
    "danger": ("peligro", "Peligro"), "error": ("peligro", "Error"), "bug": ("peligro", "Error"),
    "failure": ("peligro", "Fallo"),
    "question": ("pregunta", "Pregunta"), "faq": ("pregunta", "Pregunta"), "help": ("pregunta", "Pregunta"),
    "example": ("ejemplo", "Ejemplo"), "quote": ("cita", "Cita"), "cite": ("cita", "Cita"),
}


# Un enlace de Obsidian sin convertir. Dentro del código es texto (los enlaces de LikeC4 se escriben así).
WIKI = re.compile(r"\[\[")


def sin_codigo(texto):
    """El texto con el código vaciado, sin cambiar los números de línea."""
    texto = re.sub(r"^(\s*)(`{3,}|~{3,}).*?^\1\2\s*$", lambda m: "\n" * m[0].count("\n"), texto, flags=re.S | re.M)
    texto = re.sub(r"<code>.*?</code>", "", texto)     # el de los títulos de los avisos
    return re.sub(r"(`+)(?!`).+?(?<!`)\1(?!`)", "", texto)


class ErrorExportacion(Exception):
    pass


def locales():
    ruta = WEB / "origenes.local.json"
    if not ruta.is_file():
        raise ErrorExportacion("falta origenes.local.json, con las rutas de los originales (ver README.md)")
    return json.loads(ruta.read_text(encoding="utf-8"))


def carpeta_articulos():
    return Path(locales()["articulos"]).expanduser()


def vetar(nombres):
    """Añade a PRIVADO los nombres propios de este equipo."""
    global PRIVADO
    PRIVADO = re.compile("|".join([PRIVADO.pattern, *map(re.escape, nombres)]))


def slug(texto):
    t = unicodedata.normalize("NFKD", texto).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]+", "-", t).strip("-")


def leer_nota(ruta):
    """Devuelve (propiedades, cuerpo). Entiende el frontmatter que se usa aquí: escalares y listas simples."""
    texto = ruta.read_text(encoding="utf-8")
    m = re.match(r"---\n(.*?)\n---\n?", texto, re.S)
    if not m:
        return {}, texto
    props, clave = {}, None
    for linea in m[1].split("\n"):
        if item := re.match(r"\s+- (.*)", linea):
            if clave and isinstance(props.get(clave), list):
                props[clave].append(item[1].strip().strip("\"'"))
        elif par := re.match(r"([\w-]+):\s*(.*)", linea):
            clave, valor = par[1], par[2].strip()
            if valor.startswith("[") and valor.endswith("]"):
                props[clave] = [v.strip().strip("\"'") for v in valor[1:-1].split(",") if v.strip()]
            else:
                props[clave] = valor.strip("\"'") if valor else []
    return props, texto[m.end():]


def frontmatter(datos):
    # JSON es YAML válido: así no hay que preocuparse por comillas ni dos puntos
    # (las fechas van sin comillas: entre comillas, Astro las toma como texto)
    def valor(v):
        if not isinstance(v, str):
            return json.dumps(v, ensure_ascii=False)
        if re.fullmatch(r"\d{4}-\d\d-\d\d", v):
            return v
        # Las marcas de imagen llevan \\x00, que json escaparía, y preparar() las busca tal cual
        return '"' + "\x00".join(json.dumps(p, ensure_ascii=False)[1:-1] for p in v.split("\x00")) + '"'

    return "---\n" + "".join(f"{k}: {valor(v)}\n" for k, v in datos.items()) + "---\n\n"


def medidas(ruta):
    """Ancho y alto de un PNG o un SVG, para que la página no salte al cargar. (None, None) si no se sabe."""
    datos = ruta.read_bytes()
    if datos[:8] == b"\x89PNG\r\n\x1a\n":
        return struct.unpack(">II", datos[16:24])
    if ruta.suffix == ".svg":
        m = re.search(rb'viewBox="[\d.-]+[ ,]+[\d.-]+[ ,]+([\d.]+)[ ,]+([\d.]+)"', datos)
        if m:
            return round(float(m[1])), round(float(m[2]))
    return None, None


class Imagenes:
    """Reparte las imágenes: las de una sola página, en la carpeta de esa página; las compartidas, en comunes/."""

    def __init__(self, base, cambios_svg=()):
        self.base = base            # p. ej. img/cursos/likec4
        self.cambios_svg = cambios_svg
        self.usos = {}              # ruta de origen -> páginas que la usan

    def usar(self, origen, pagina):
        if not origen.is_file():
            raise ErrorExportacion(f"{pagina}: no existe la imagen {origen}")
        self.usos.setdefault(origen.resolve(), [])
        if pagina not in self.usos[origen.resolve()]:
            self.usos[origen.resolve()].append(pagina)
        return f"\x00IMG:{origen.resolve()}\x00"

    def contenido(self, origen):
        """Lo que se copia: igual que el original, salvo los textos internos de los SVG."""
        if origen.suffix != ".svg":
            return origen.read_bytes()
        texto = origen.read_text(encoding="utf-8")
        for antes, despues in self.cambios_svg:
            texto = texto.replace(antes, despues)
        return texto.encode()

    def destinos(self):
        rutas = {}
        for origen, paginas in self.usos.items():
            carpeta = paginas[0] if len(paginas) == 1 else "comunes"
            # 01-index.png dentro de 01-primeros-pasos/ no necesita repetir el número
            nombre = slug(origen.stem)
            numero = re.match(r"(\d\d)-", carpeta)
            if numero and nombre.startswith(numero[0]):
                nombre = nombre[3:]
            ruta = f"{self.base}/{carpeta}/{nombre}{origen.suffix.lower()}"
            if ruta in rutas.values():
                raise ErrorExportacion(f"dos imágenes distintas irían a {ruta}")
            rutas[origen] = ruta
        return rutas


def en_linea(texto):
    """Markdown mínimo para los títulos de los avisos."""
    partes = re.split(r"(`[^`]+`)", texto)
    for i, p in enumerate(partes):
        if p.startswith("`"):
            partes[i] = f"<code>{html.escape(p[1:-1])}</code>"
        else:
            p = html.escape(p, quote=False)
            p = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", p)
            partes[i] = re.sub(r"\*(.+?)\*", r"<em>\1</em>", p)
    return "".join(partes)


class Conversor:
    """De Markdown de Obsidian a Markdown con HTML, que Astro entiende sin complementos."""

    def __init__(self, pagina, imagenes, resolver_imagen, resolver_enlace, resolver_nota):
        self.pagina = pagina
        self.imagenes = imagenes
        self.resolver_imagen = resolver_imagen  # nombre o ruta -> Path
        self.resolver_enlace = resolver_enlace  # (texto, destino) -> Markdown
        self.resolver_nota = resolver_nota      # (nota, texto) -> Markdown

    def convertir(self, texto):
        salida, prosa, cita = [], [], []
        lineas = texto.split("\n")

        def vaciar():
            if prosa:
                salida.append(self.prosa("\n".join(prosa)))
                prosa.clear()

        def vaciar_cita():
            if cita:
                vaciar()
                salida.append(self.cita([re.sub(r"^> ?", "", c) for c in cita]))
                cita.clear()

        i = 0
        while i < len(lineas):
            linea = lineas[i]
            if re.fullmatch(r"\s*<!-- /?pestañas?: [^>]*-->\s*", linea):   # marcas internas de las pestañas
                i += 1
                continue
            if linea.startswith(">"):
                cita.append(linea)
                i += 1
                continue
            vaciar_cita()
            if dentro := re.match(r"(\s+)> ?\[!", linea):   # un aviso dentro de una lista: conserva su sangría
                vaciar()
                sangria, aviso = dentro[1], []
                while i < len(lineas) and lineas[i].startswith(sangria + ">"):
                    aviso.append(re.sub(r"^> ?", "", lineas[i][len(sangria):]))
                    i += 1
                salida.append("\n".join(sangria + x if x else x for x in self.cita(aviso).rstrip("\n").split("\n")))
                continue
            if valla := re.match(r"(\s*)(`{3,}|~{3,})\s*([\w-]*)", linea):
                vaciar()
                fin = i + 1
                while fin < len(lineas) and not re.match(rf"\s*{re.escape(valla[2])}\s*$", lineas[fin]):
                    fin += 1
                if valla[3] == "tabs":
                    salida.append(self.pestanas(lineas[i + 1:fin]))
                else:
                    salida.append(self.codigo(valla[3], lineas[i:fin + 1]))
                i = fin + 1
                continue
            prosa.append(linea)
            i += 1
        vaciar_cita()
        vaciar()
        return "\n".join(salida)

    def codigo(self, lenguaje, lineas):
        if lenguaje in ("dataview", "dataviewjs", "base", "tasks", "query"):
            raise ErrorExportacion(f"{self.pagina}: un bloque {lenguaje} consulta la bóveda y no se puede exportar")
        if lenguaje == "mermaid":
            return f'<pre class="mermaid">{html.escape(chr(10).join(lineas[1:-1]))}</pre>\n'
        return "\n".join(lineas)

    def pestanas(self, lineas):
        """Las pestañas de Obsidian (~~~tabs con líneas «tab: Título») salen como apartados seguidos."""
        partes, actual = [], None
        for linea in lineas:
            if t := re.fullmatch(r"tab: (.+)", linea.strip()):
                actual = [t[1].strip(), []]
                partes.append(actual)
            elif actual:
                actual[1].append(linea)
        if not partes:
            raise ErrorExportacion(f"{self.pagina}: un bloque tabs sin ninguna línea «tab:»")
        cuerpo = "\n".join(f'<p class="pestana-titulo">{en_linea(t)}</p>\n\n{self.convertir(chr(10).join(c)).strip()}\n'
                           for t, c in partes)
        return f'<div class="pestanas">\n\n{cuerpo}\n</div>\n'

    def cita(self, lineas):
        m = re.match(r"\[!([\w-]+)\]([-+]?)\s*(.*)", lineas[0])
        if not m:
            return "\n".join("> " + x for x in self.convertir("\n".join(lineas)).split("\n"))
        clase, defecto = TIPOS.get(m[1].lower(), ("info", "Nota"))
        titulo = en_linea(m[3] or defecto)
        cuerpo = self.convertir("\n".join(lineas[1:])).strip("\n")
        if m[2]:
            abierto = " open" if m[2] == "+" else ""
            return f'<details class="aviso {clase}"{abierto}>\n<summary>{titulo}</summary>\n\n{cuerpo}\n\n</details>\n'
        return f'<div class="aviso {clase}">\n<p class="aviso-titulo">{titulo}</p>\n\n{cuerpo}\n\n</div>\n'

    def prosa(self, texto):
        # El código en línea no se toca. Los comentarios se quitan antes, porque pueden ocupar varias líneas.
        guardado = []

        def guardar(m):
            guardado.append(m[0])
            return f"\x01{len(guardado) - 1}\x01"

        texto = re.sub(r"(`+)(?!`).+?(?<!`)\1(?!`)", guardar, texto)
        texto = re.sub(r"%%.*?%%", "", texto, flags=re.S)
        if "%%" in texto:
            raise ErrorExportacion(f"{self.pagina}: hay un comentario %% sin cerrar")
        texto = re.sub(r"!\[\[([^\]|]+?)(?:\\?\|([^\]]*))?\]\]", self._incrustar, texto)
        texto = re.sub(r"!\[((?:[^\[\]]|\[[^\]]*\])*)\]\(([^)\s]+)\)", self._imagen, texto)
        texto = re.sub(r"(?<!!)\[([^\[\]]+)\]\(([^)\s]+)\)", lambda m: self.resolver_enlace(m[1], m[2]), texto)
        texto = re.sub(r"\[\[([^\]|]+?)(?:\\?\|([^\]]*))?\]\]", self._nota, texto)
        texto = re.sub(r"==(?=\S)(.+?)(?<=\S)==", r"<mark>\1</mark>", texto)
        texto = re.sub(r"^(\s*[-*] )\[[xX]\] ", r"\1[ ] ", texto, flags=re.M)
        return re.sub(r"\x01(\d+)\x01", lambda m: guardado[int(m[1])], texto)

    def _incrustar(self, m):
        destino, opcion = m[1].strip(), (m[2] or "").strip()
        if Path(destino).suffix.lower() not in IMAGENES:
            raise ErrorExportacion(f"{self.pagina}: ![[{destino}]] publicaría el contenido de otra nota")
        alt, _, ancho = opcion.rpartition("|")      # ![[imagen.png|texto alternativo|600]]
        if not ancho.isdigit():
            alt, ancho = opcion, ""
        if not alt:
            print(f"  {self.pagina}: {destino} no tiene texto alternativo: ![[{destino}|qué se ve|600]]")
        return self._etiqueta(destino, alt, ancho)

    def _imagen(self, m):
        alt, ancho = m[1], ""
        if a := re.match(r"(.*)\|(\d+)$", alt, re.S):
            alt, ancho = a[1], a[2]
        if m[2].startswith(("http://", "https://")):
            raise ErrorExportacion(f"{self.pagina}: la imagen {m[2]} está en otra web: guárdala en _img")
        return self._etiqueta(m[2], alt, ancho)

    def _etiqueta(self, destino, alt, ancho):
        origen = self.resolver_imagen(destino)
        marca = self.imagenes.usar(origen, self.pagina)
        w, h = medidas(origen)
        reducida = w and w > int(ancho or 640) * 1.5    # en la página no se leería: se abre a tamaño completo
        atributos = f'src="{marca}" alt="{html.escape(alt)}"'
        if ancho and w:
            h, w = round(h * int(ancho) / w), int(ancho)
        if w or ancho:
            atributos += f' width="{w or ancho}"' + (f' height="{h}"' if h else "")
        img = f'<img {atributos} loading="lazy" />'
        return f'<a class="ampliar" href="{marca}">{img}</a>' if reducida else img

    def _nota(self, m):
        nota, _, ancla = m[1].partition("#")
        texto = (m[2] or "").strip() or (Path(nota).name if nota else ancla.lstrip("^"))
        if not nota:
            return f"[{texto}](#{slug(ancla)})"
        return self.resolver_nota(Path(nota.strip()).name, texto)


def preparar(paginas, imagenes):
    """Pone las rutas definitivas de las imágenes y comprueba que no sale nada privado."""
    destinos = imagenes.destinos()
    listas, fallos = {}, []
    for ruta, texto in paginas.items():
        texto = re.sub(r"\x00IMG:(.*?)\x00", lambda m: "/" + destinos[Path(m[1])], texto)
        texto = re.sub(r"\n{3,}", "\n\n", texto).strip() + "\n"
        fallos += [f"{ruta}:{n}: {x[0]}" for n, l in enumerate(texto.split("\n"), 1) for x in PRIVADO.finditer(l)]
        fallos += [f"{ruta}:{n}: {x[0]}" for n, l in enumerate(sin_codigo(texto).split("\n"), 1) for x in WIKI.finditer(l)]
        listas[ruta] = texto
    copias = {ruta: imagenes.contenido(origen) for origen, ruta in destinos.items()}
    for ruta, datos in copias.items():
        if ruta.endswith(".svg") and (x := PRIVADO.search(datos.decode())):
            fallos.append(f"{ruta}: {x[0]}")
    if fallos:
        raise ErrorExportacion("algo privado llegaría a la web:\n  " + "\n  ".join(fallos))
    return listas, copias


def escribir(carpetas, paginas, copias):
    """Rehace las carpetas generadas. Solo se llama cuando todo lo anterior ha ido bien."""
    for carpeta in carpetas:
        shutil.rmtree(WEB / carpeta, ignore_errors=True)
        (WEB / carpeta).mkdir(parents=True)
    for ruta, texto in paginas.items():
        (WEB / ruta).parent.mkdir(parents=True, exist_ok=True)
        (WEB / ruta).write_text(texto, encoding="utf-8")
    for ruta, datos in copias.items():
        (WEB / "public" / ruta).parent.mkdir(parents=True, exist_ok=True)
        (WEB / "public" / ruta).write_bytes(datos)


def enlace_web(texto, destino):
    """Los enlaces a la propia web se dejan relativos: valen igual en local y publicados."""
    if destino.startswith(DOMINIO + "/"):
        destino = destino[len(DOMINIO):]
    elif not destino.startswith(("http://", "https://", "#", "mailto:")):
        raise ErrorExportacion(f"enlace a un archivo local: [{texto}]({destino})")
    return f"[{texto}]({destino})"


# ── Artículos ────────────────────────────────────────────────────────────────

def buscar_imagen(carpeta, articulo, destino):
    """Primero la carpeta del artículo, después las comunes y por último lo que esté sin ordenar en _img."""
    nombre = Path(destino).name
    for c in (carpeta / "_img" / articulo, carpeta / "_img/_comunes", carpeta / "_img"):
        if (c / nombre).is_file():
            return c / nombre
    raise ErrorExportacion(f"{articulo}: no encuentro la imagen {nombre} en _img/{articulo}, _img/_comunes ni _img")


def articulos(borradores=False, carpeta=None):
    carpeta = carpeta or carpeta_articulos()
    publicados, omitidos = {}, []
    for ruta in sorted(carpeta.glob("*.md")):
        props, cuerpo = leer_nota(ruta)
        estado = props.get("estado")
        if estado == "publicado" or (estado == "borrador" and borradores):
            publicados[ruta.stem] = (props, cuerpo, props.get("slug") or slug(ruta.stem))
        else:
            omitidos.append(ruta.stem)
    slugs = [s for _, _, s in publicados.values()]
    if len(slugs) != len(set(slugs)):
        raise ErrorExportacion("dos artículos tienen el mismo slug")

    paginas, imagenes, privadas = {}, Imagenes("img/blog"), []
    for nombre, (props, cuerpo, s) in publicados.items():
        for campo in ("fecha", "descripcion"):
            if not props.get(campo):
                raise ErrorExportacion(f"{nombre}: falta la propiedad {campo}")

        def nota(destino, texto, nombre=nombre):
            if destino in publicados:
                return f"[{texto}](/blog/{publicados[destino][2]}/)"
            privadas.append(f"{nombre} → {destino}")
            return texto

        titulo = re.search(r"^# (.+)$", cuerpo, re.M)
        cuerpo = re.sub(r"^# .+\n", "", cuerpo, count=1, flags=re.M)
        conversor = Conversor(s, imagenes, lambda d, s=s: buscar_imagen(carpeta, s, d), enlace_web, nota)
        portada = {}
        if props.get("cabecera"):
            # La de la página y, para compartir el enlace, un PNG con el mismo nombre: las redes no admiten SVG
            cabecera = buscar_imagen(carpeta, s, props["cabecera"])
            portada = {"cabecera": imagenes.usar(cabecera, s), "compartir": imagenes.usar(cabecera.with_suffix(".png"), s)}
        paginas[f"src/content/blog/{s}.md"] = frontmatter({
            "titulo": titulo[1] if titulo else nombre, "descripcion": props["descripcion"], "fecha": props["fecha"],
            "etiquetas": [t for t in props.get("tags", []) if t != "blog"],
            "borrador": props["estado"] != "publicado", **portada,
        }) + conversor.convertir(cuerpo)
    listas, destinos = preparar(paginas, imagenes)
    escribir(["src/content/blog", "public/img/blog"], listas, destinos)
    print(f"Artículos: {len(listas)} exportados, {len(destinos)} imágenes.")
    for o in omitidos:
        print(f"  sin exportar (estado): {o}")
    for p in privadas:
        print(f"  enlace a nota privada, queda el texto: {p}")


def ordenar_imagenes(aplicar, carpeta=None):
    """Lleva cada imagen suelta de _img a la carpeta de su artículo, o a _comunes si la usan varios.

    Obsidian guarda lo que se pega en _img. Como los enlaces son por nombre (![[captura.png]]), siguen valiendo."""
    carpeta = carpeta or carpeta_articulos()
    usos = {}
    for ruta in carpeta.glob("*.md"):
        props, cuerpo = leer_nota(ruta)
        for destino in re.findall(r"!\[\[([^\]|]+)", cuerpo):
            usos.setdefault(Path(destino.strip()).name, set()).add(props.get("slug") or slug(ruta.stem))
    guardadas = [p for p in (carpeta / "_img").rglob("*") if p.is_file() and p.suffix.lower() in IMAGENES]
    for imagen in sorted(guardadas):
        articulos_ = usos.get(imagen.name, set())
        if not articulos_:
            print(f"  nadie la usa: {imagen.relative_to(carpeta)}")
            continue
        destino = carpeta / "_img" / (next(iter(articulos_)) if len(articulos_) == 1 else "_comunes") / imagen.name
        if destino == imagen:
            continue
        if destino.exists():
            print(f"  ya existe otra con ese nombre, no se mueve: {imagen.relative_to(carpeta)}")
            continue
        print(f"  {'movida' if aplicar else 'se movería'}: {imagen.relative_to(carpeta)} → {destino.relative_to(carpeta)}")
        if aplicar:
            destino.parent.mkdir(parents=True, exist_ok=True)
            imagen.rename(destino)


# ── Cursos ───────────────────────────────────────────────────────────────────

def capitulo(cuerpo, regla, nombre, correccion):
    """Adapta un capítulo para quien lo lee en la web. Cada cambio tiene que encontrarse: si no, se para."""
    for antes, despues in regla:
        if antes not in cuerpo:
            raise ErrorExportacion(f"{nombre}: ya no está el texto que se sustituye: {antes[:60]}…")
        cuerpo = cuerpo.replace(antes, despues)
    cuerpo = re.sub(r"^# .+\n", "", cuerpo, count=1, flags=re.M)
    cuerpo = re.sub(r"\n---\n\n\[Índice del tutorial\].*\Z", "\n", cuerpo, flags=re.S)
    # Sin "correccion" (null), el curso no tiene corrector: el capítulo ya dice cómo comprobar la práctica.
    # «Corrige la práctica» o «Guarda los archivos y corrige la práctica»: se queda lo de guardar
    cuerpo, n = re.subn(
        r"^- \[[ x]\] (?:(Guarda[^\n.]*?) y c|C)orrige la práctica.*?(?=^- \[|^>|^#)",
        lambda m: f"- [ ] {m[1] + '. ' if m[1] else ''}{correccion}\n",
        cuerpo, flags=re.S | re.M) if correccion else (cuerpo, 1)
    if n != 1:
        raise ErrorExportacion(f"{nombre}: no encuentro el paso «Corrige la práctica»")
    # Fuentes: «[Página](../docs/…) (nota) · [oficial](url)» → «[Página](url) (nota)»
    # (también la traducción de otro tema: ../../../spring/spring-boot/docs/…)
    cuerpo = re.sub(r"\[([^\]]+)\]\((?:\.\./)+(?:[\w-]+/)*docs/[^)]+\)(.*?) · \[oficial\]\(([^)]+)\)", r"[\1](\3)\2", cuerpo)
    # La columna Tarjeta es un identificador interno de la chuleta
    return re.sub(r"(^\| )Tarjeta \| (Entrada .*?\n)\|---(\|.*?\n)((?:\|.*\n?)+)", lambda m:
                  m[1] + m[2] + m[3] + re.sub(r"^\| [\w-]+ \| ", "| ", m[4], flags=re.M), cuerpo, flags=re.M)


def tarjetas_de(cuerpo):
    """Las tarjetas que estrena o amplía un capítulo: la primera columna de su tabla «Para la chuleta»."""
    m = re.search(r"^## Para la chuleta\s*\n(.*?)(?=^## |\Z)", cuerpo, re.S | re.M)
    filas = [f for f in (m[1].splitlines() if m else []) if f.strip().startswith("|")][2:]
    return {re.split(r"(?<!\\)\|", f)[1].strip().strip("`") for f in filas}


def premio(nombre, conf, origen, capitulos, imagenes):
    """El premio del curso: la chuleta completa, con las tarjetas de lo publicado abiertas (ADR-0052 de forja-skills).

    Sale de _img/premio.svg (y premio_2.svg… si la chuleta tiene hojas), que dibuja tutorial.py con todo lo escrito.
    Solo con "borradores": sin ellos lo publicado es solo lo estudiado y la imagen enseñaría capítulos sin publicar.
    Devuelve el apartado de la presentación y los datos de la tarjeta de /cursos, o None si no hay premio."""
    if not conf.get("borradores"):
        print(f"  {nombre}: sin borradores, no sale el premio")
        return None
    hojas_ = sorted(origen.glob("_img/premio*.svg"), key=lambda p: (len(p.stem), p.stem))
    if not hojas_:
        print(f"  {nombre}: no hay _img/premio.svg (pasa tutorial.py por el tema)")
        return None
    cfg = json.loads((origen / "chuleta.json").read_text(encoding="utf-8"))
    tarjetas = [t for h in cfg.get("hojas", [cfg]) for f in h["filas"] for t in f]
    publicadas = set().union(*(tarjetas_de(c) for _, c in capitulos.values()))
    abiertas = [t for t in tarjetas if t["id"] in publicadas]
    imagenes_ = []
    for i, ruta in enumerate(hojas_):
        w, h = medidas(ruta)
        hoja = f", hoja {i + 1}" if len(hojas_) > 1 else ""
        imagenes_.append({"src": imagenes.usar(ruta, "premio"), "width": w, "height": h,
                          "alt": f"Chuleta completa de {conf['tema']}{hoja}"})
    nombres = ", ".join(t.get("en_nota", t["titulo"].capitalize()) for t in tarjetas)
    falta = ("Ya están todas abiertas." if len(abiertas) == len(tarjetas) else
             f"Ya hay {len(abiertas)} de {len(tarjetas)} abiertas; las que llevan candado se abren al publicarse su capítulo.")
    figuras = "".join(f'<a class="ampliar" href="{x["src"]}"><img src="{x["src"]}" alt="{html.escape(x["alt"])}"'
                      f' width="{x["width"]}" height="{x["height"]}" loading="lazy" /></a>' for x in imagenes_)
    seccion = ["## Tu premio al terminar", "",
               f"Al terminar el curso te llevas su chuleta completa: {len(tarjetas)} tarjetas con la sintaxis de cada "
               f"capítulo ({nombres}). {falta} Lo visto hasta ahora, en tablas, está en la [chuleta]({f'/cursos/{nombre}/chuleta/'}).",
               "", f'<div class="premio-hojas not-content">{figuras}</div>', ""]
    return {"seccion": seccion,
            "datos": {"tarjetas": len(tarjetas), "abiertas": len(abiertas), "imagenes": imagenes_}}


BORRADOR = ('<div class="aviso ojo">\n<p class="aviso-titulo">Capítulo en borrador</p>\n\n'
            "Todavía no está revisado: puede tener errores y cambiar.\n\n</div>\n\n")


def practicas(nombre, origen, capitulos):
    """Con "practicas" en el JSON: lo que hace falta para empezar la práctica de cada capítulo publicado, para descargarlo.

    Es el guion que la monta (capNN.sh) o, si parte de un diagrama, el diagrama (capNN/viaje.bpmn)."""
    guiones = {}
    for pagina in capitulos:
        carpeta, cap = origen / "comprobaciones" / pagina[:2], f"practicas/{nombre}/cap{pagina[:2]}"
        archivos = {ruta: f"{cap}/{ruta.name}" for ruta in sorted(carpeta.glob("*.bpmn"))} or {carpeta / "preparar.sh": f"{cap}.sh"}
        for ruta, destino in archivos.items():
            if not ruta.is_file():
                continue
            texto = ruta.read_text(encoding="utf-8")
            if x := PRIVADO.search(texto):
                raise ErrorExportacion(f"algo privado llegaría a la web:\n  {ruta.name} del capítulo {pagina[:2]}: {x[0]}")
            guiones[destino] = texto.encode()
    return guiones


def curso(nombre, origen=None):
    conf = json.loads((WEB / "cursos" / f"{nombre}.json").read_text(encoding="utf-8"))
    origen = Path(origen or locales()["cursos"][nombre]).expanduser()
    base, docs = f"/cursos/{nombre}", f"src/content/docs/cursos/{nombre}"
    capitulos, borradores = {}, set()
    for ruta in sorted(origen.glob("[0-9][0-9]-*.md")):
        props, cuerpo = leer_nota(ruta)
        if props.get("estudio") == "estudiado":
            capitulos[ruta.stem] = (props, cuerpo)
        elif conf.get("borradores"):
            capitulos[ruta.stem] = (props, cuerpo)
            borradores.add(ruta.stem)
    if not capitulos:
        raise ErrorExportacion(f"{nombre}: ningún capítulo tiene estudio: estudiado")

    def enlace(texto, destino):
        if re.fullmatch(r"[\w-]+\.md", destino):
            pagina = Path(destino).stem
            if pagina == "index":
                return f"[{texto}]({base}/)"
            return f"[{texto}]({base}/{pagina}/)" if pagina in capitulos or pagina == "chuleta" else texto
        return enlace_web(texto, destino)

    def sin_notas(destino, texto):
        raise ErrorExportacion(f"{nombre}: un curso no enlaza a notas de la bóveda: [[{destino}]]")

    imagenes, paginas = Imagenes(f"img/cursos/{nombre}", conf.get("cambios_svg", [])), {}

    def convertir(pagina, cuerpo):
        return Conversor(pagina, imagenes, lambda d: origen / d, enlace, sin_notas).convertir(cuerpo)

    correccion = conf["correccion"]
    for pagina, (props, cuerpo) in capitulos.items():
        n = int(props["capitulo"])
        if isinstance(conf["correccion"], dict):  # un texto por capítulo
            if f"{n:02d}" not in conf["correccion"]:
                raise ErrorExportacion(f"{nombre}: falta la corrección del capítulo {n:02d}")
            correccion = conf["correccion"][f"{n:02d}"]
        lateral = {"order": n, "label": f"{n:02d} · {props['title']}"}
        if pagina in borradores:
            lateral["badge"] = {"text": "Borrador", "variant": "caution"}
        paginas[f"{docs}/{pagina}.md"] = frontmatter({
            "title": props["title"], "description": props["description"], "sidebar": lateral,
            "lastUpdated": props.get("updated") or None,
        }).replace("lastUpdated: null\n", "") + (BORRADOR if pagina in borradores else "") + convertir(
            pagina, capitulo(cuerpo, conf["cambios"].get(f"{n:02d}", []), pagina, correccion))

    # Portada: la tabla de capítulos sale del índice del original, sin lo interno
    _, indice = leer_nota(origen / "index.md")
    cuerpo = [conf["presentacion"], ""]
    for parte, tabla in re.findall(r"^## (Parte .+?)\n(.*?)(?=^## |\Z)", indice, re.S | re.M):
        cuerpo += [f"## {parte}", "", "| N.º | Capítulo | Qué se aprende |", "|---|---|---|"]
        for num, titulo, aprende in re.findall(r"^\| (\d\d) \| (.+?) \| (.+?) \| ", tabla, re.M):
            titulo = re.sub(r"\[(.+?)\]\(.+?\)", r"\1", titulo)
            pagina = next((p for p in capitulos if p.startswith(num + "-")), None)
            celda = f"[{titulo}]({base}/{pagina}/)" if pagina else f'{titulo} <span class="chip chip-proximamente">próximamente</span>'
            if pagina in borradores:
                celda += ' <span class="chip chip-borrador">borrador</span>'
            cuerpo.append(f"| {num} | {celda} | {aprende} |")
        cuerpo.append("")
    if (premio_ := premio(nombre, conf, origen, capitulos, imagenes)):
        cuerpo += premio_["seccion"]
        paginas[f"src/premios/{nombre}/premio.json"] = json.dumps(premio_["datos"], ensure_ascii=False, indent=2).replace("\\u0000", "\x00")  # marcas de imagen
    if not (WEB / "public/licencias" / f"{nombre}.txt").is_file():
        raise ErrorExportacion(f"{nombre}: falta la licencia de la documentación original en public/licencias/{nombre}.txt")
    cuerpo += ["## Licencia", "", conf["licencia"]]
    paginas[f"{docs}/index.md"] = frontmatter({
        "title": conf["titulo"], "description": conf["descripcion"],
        "sidebar": {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}}) + "\n".join(cuerpo)

    _, chuleta = leer_nota(origen / "chuleta.md")
    chuleta = re.sub(r"^(?:# |Generada por |Capítulos estudiados: |La hoja \d).*\n", "", chuleta, flags=re.M)
    vacia = "> [!note] Todavía vacía" in chuleta
    chuleta = re.sub(r"^> \[!note\] Todavía vacía\n(?:>.*\n?)*", "", chuleta, flags=re.M)
    entrada = "La sintaxis de los capítulos publicados. Crece con cada capítulo nuevo.\n\n"
    if borradores:
        # La chuleta del original solo recoge lo estudiado: lo demás va aparte, con la imagen de cada capítulo
        entrada = ("Todavía no hay capítulos revisados: aquí está la sintaxis de cada capítulo en borrador.\n\n" if vacia
                   else "La sintaxis de los capítulos revisados. Debajo, la de los que siguen en borrador.\n\n")
        chuleta += "\n## Capítulos en borrador\n\n" if not vacia else "\n"
        for pagina in sorted(borradores):
            props = capitulos[pagina][0]
            n = int(props["capitulo"])
            chuleta += f"### [{n:02d} · {props['title']}]({pagina}.md)\n\n"
            if (origen / "_img" / f"{n:02d}-chuleta.svg").is_file():
                chuleta += f"![Chuleta del capítulo {n:02d}](_img/{n:02d}-chuleta.svg)\n\n"
    paginas[f"{docs}/chuleta.md"] = frontmatter({
        "title": f"Chuleta de {conf['tema']}", "description": f"La sintaxis de {conf['tema']} vista hasta ahora en el curso.",
        "sidebar": {"order": 99, "label": "Chuleta", "attrs": {"class": "icono icono-chuleta"}}}) + convertir(
            "chuleta", entrada + chuleta)

    listas, destinos = preparar(paginas, imagenes)
    guiones = practicas(nombre, origen, capitulos) if conf.get("practicas") else {}
    carpetas = [docs, f"public/img/cursos/{nombre}", f"src/premios/{nombre}"]
    escribir(carpetas + ([f"public/practicas/{nombre}"] if guiones else []), listas, {**destinos, **guiones})
    print(f"Curso {nombre}: {len(capitulos)} capítulos, {len(destinos)} imágenes.")


def rutas(academia=None, blog=None):
    """El orden de los cursos para la web (ADR-0059 de forja-skills): src/rutas.json con los itinerarios, los cursos
    (publicados y previstos) y sus relaciones, desde temas/academia.json. De lo privado del plan (fechas, notas, enlaces a
    Obsidian) no sale nada: solo id, título, itinerario, si está publicado y adónde lleva."""
    ruta = Path(academia or locales()["academia"]).expanduser()
    plan = json.loads(ruta.read_text(encoding="utf-8"))
    raiz = ruta.parent  # temas/ de forja-skills, donde están las fichas
    blog = Path(blog).expanduser() if blog else carpeta_articulos()
    cursos = []
    for c in plan["cursos"]:
        if c.get("propuesta"):  # 💡 por confirmar: no se anuncia
            continue
        tema = c.get("tema")
        ident = c.get("id") or tema.split("/")[-1]
        web = WEB / "cursos" / f"{ident}.json"
        d = {"id": ident, "titulo": c.get("titulo") or ident, "itinerario": c["itinerario"], "tipo": "curso", "href": None}
        if web.is_file():
            d["titulo"], d["href"] = json.loads(web.read_text(encoding="utf-8"))["tema"], f"/cursos/{ident}/"
        elif tema and not c.get("titulo") and (ficha := raiz / tema / f"{ident}.md").is_file():
            d["titulo"] = leer_nota(ficha)[0].get("title") or ident
        if c.get("formato") == "post":
            d["tipo"] = "articulo"
            nota = blog / f"{c.get('articulo')}.md"
            if c.get("articulo") and nota.is_file():
                props, _ = leer_nota(nota)
                if props.get("estado") == "publicado":
                    d["href"] = f"/blog/{props.get('slug') or slug(nota.stem)}/"
        d["publicado"] = d["href"] is not None
        cursos.append(d)
    ids = {d["id"] for d in cursos}
    sin_plan = sorted(p.stem for p in (WEB / "cursos").glob("*.json") if p.stem not in ids)
    if sin_plan:
        raise ErrorExportacion(f"cursos de la web que no están en academia.json: {', '.join(sin_plan)}")
    itinerarios = [{"id": i["id"], "titulo": i["titulo"]} for i in plan["itinerarios"]]
    for d in cursos:
        if d["itinerario"] not in {i["id"] for i in itinerarios}:
            raise ErrorExportacion(f"{d['id']}: itinerario desconocido «{d['itinerario']}»")
    relaciones = [{"de": r["de"], "a": r["a"], "tipo": r["tipo"]} for r in plan.get("relaciones", [])
                  if r["de"] in ids and r["a"] in ids]
    datos = {"itinerarios": itinerarios, "cursos": cursos, "relaciones": relaciones}
    texto = json.dumps(datos, ensure_ascii=False, indent=2) + "\n"
    if PRIVADO.search(texto):
        raise ErrorExportacion(f"src/rutas.json llevaría algo privado: {PRIVADO.search(texto)[0]}")
    (WEB / "src" / "rutas.json").write_text(texto, encoding="utf-8")
    publicados = sum(d["publicado"] for d in cursos)
    print(f"Rutas: {len(cursos)} cursos ({publicados} publicados), {len(relaciones)} relaciones.")


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="orden", required=True)
    for orden in ("todo", "articulos"):
        sub.add_parser(orden).add_argument("--borradores", action="store_true", help="solo para verlos en local")
    sub.add_parser("curso").add_argument("nombre")
    sub.add_parser("rutas")
    sub.add_parser("ordenar-imagenes").add_argument("--aplicar", action="store_true")
    a = p.parse_args()
    try:
        vetar(locales()["vetados"])
        if a.orden in ("todo", "articulos"):
            articulos(a.borradores)
        if a.orden == "todo":
            for conf in sorted((WEB / "cursos").glob("*.json")):
                curso(conf.stem)
        if a.orden in ("todo", "rutas"):
            rutas()
        if a.orden == "curso":
            curso(a.nombre)
        if a.orden == "ordenar-imagenes":
            ordenar_imagenes(a.aplicar)
    except ErrorExportacion as e:
        sys.exit(f"No se ha exportado: {e}")


if __name__ == "__main__":
    main()
