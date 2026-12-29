import contextlib
import importlib.util
import io
import json
import tempfile
import unittest
from pathlib import Path

ruta = Path(__file__).resolve().parent.parent / "exportar.py"
spec = importlib.util.spec_from_file_location("exportar", ruta)
exportar = importlib.util.module_from_spec(spec)
spec.loader.exec_module(exportar)

PNG = b"\x89PNG\r\n\x1a\n" + b"\0\0\0\rIHDR" + (800).to_bytes(4, "big") + (400).to_bytes(4, "big")
CABECERA = "---\nestado: {}\nfecha: 2026-12-14\ndescripcion: Prueba\n---\n\n# {}\n\n"


class Articulos(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.notas, self.web = Path(tmp.name) / "notas", Path(tmp.name) / "web"
        (self.notas / "_img").mkdir(parents=True)
        self.web.mkdir()
        original = exportar.WEB
        exportar.WEB = self.web
        self.addCleanup(setattr, exportar, "WEB", original)

    def nota(self, nombre, cuerpo, estado="publicado"):
        (self.notas / f"{nombre}.md").write_text(CABECERA.format(estado, nombre) + cuerpo, encoding="utf-8")

    def imagen(self, ruta):
        (self.notas / "_img" / ruta).parent.mkdir(parents=True, exist_ok=True)
        (self.notas / "_img" / ruta).write_bytes(PNG)

    def exportar(self, **kw):
        with contextlib.redirect_stdout(io.StringIO()):
            exportar.articulos(carpeta=self.notas, **kw)
        return {p.stem: p.read_text(encoding="utf-8") for p in (self.web / "src/content/blog").glob("*.md")}

    def test_solo_salen_los_publicados(self):
        self.nota("Uno", "Hola")
        self.nota("Dos", "Hola", "borrador")
        self.nota("Tres", "Hola", "idea")
        self.assertEqual(set(self.exportar()), {"uno"})
        self.assertEqual(set(self.exportar(borradores=True)), {"uno", "dos"})

    def test_enlaces_a_notas(self):
        self.nota("Uno", "[[Dos]], [[Privada|texto]] y [[Dos#Parte|otro]]")
        self.nota("Dos", "Hola")
        uno = self.exportar()["uno"]
        self.assertIn("[Dos](/blog/dos/), texto y [otro](/blog/dos/)", uno)
        self.assertNotIn("Privada", uno)

    def test_se_para_si_algo_privado_saldria(self):
        for cuerpo in ("![[Privada]]", "![[Privada#Parte]]", "%%sin cerrar", "```dataview\nLIST\n```",
                       "mira /home/usuario/x", "> [!note]\n> ![[Privada]]", "[x](../otra.md)"):
            with self.subTest(cuerpo):
                self.nota("Uno", cuerpo)
                with self.assertRaises(exportar.ErrorExportacion):
                    self.exportar()
        self.assertFalse((self.web / "src").exists(), "no debe escribir nada si falla")

    def test_corchetes_dobles_en_el_codigo(self):
        self.nota("Uno", "`[[a.b]]` y\n\n```c4\ndescription 'Usa [[pasarela]]'\n```")
        self.assertIn("[[pasarela]]", self.exportar()["uno"])

    def test_corchetes_dobles_fuera_del_codigo(self):
        with self.assertRaises(exportar.ErrorExportacion):
            exportar.preparar({"a.md": "texto [[sin convertir]]"}, exportar.Imagenes("img"))

    def test_quita_los_comentarios(self):
        self.nota("Uno", "antes %%secreto%% después\n\n%%\notro\n\nsecreto\n%%\nfin")
        self.assertNotIn("secreto", self.exportar()["uno"])

    def test_no_toca_el_codigo(self):
        self.nota("Uno", "`a == b == c`\n\n```c4\na -> b ==x== // [x](y.md)\n```")
        uno = self.exportar()["uno"]
        self.assertNotIn("<mark>", uno)
        self.assertIn("// [x](y.md)", uno)

    def test_conserva_los_numeros_de_linea(self):
        self.nota("Uno", "```java showLineNumbers\nint a;\n```\n\n> [!example]- Solución\n> ```java showLineNumbers\n> int b;\n> ```")
        self.assertEqual(self.exportar()["uno"].count("```java showLineNumbers\n"), 2)

    def test_aviso_dentro_de_una_lista(self):
        self.nota("Uno", "- Uno\n\n  > [!info] Título\n  > Texto\n  >\n  > ```bash\n  > ls\n  > ```\n\n- Dos")
        self.assertIn('- Uno\n\n  <div class="aviso info">\n  <p class="aviso-titulo">Título</p>\n\n  Texto\n\n'
                      "  ```bash\n  ls\n  ```\n\n  </div>\n\n- Dos", self.exportar()["uno"])

    def test_cabecera(self):
        texto = CABECERA.format("publicado", "Uno").replace("estado:", "cabecera: portada.svg\nestado:")
        (self.notas / "Uno.md").write_text(texto + "Hola", encoding="utf-8")
        (self.notas / "_img/uno").mkdir()
        (self.notas / "_img/uno/portada.svg").write_text('<svg viewBox="0 0 2 1"/>', encoding="utf-8")
        with self.assertRaises(exportar.ErrorExportacion, msg="sin PNG no hay imagen para compartir"):
            self.exportar()
        self.imagen("uno/portada.png")
        uno = self.exportar()["uno"]
        self.assertIn('cabecera: "/img/blog/uno/portada.svg"', uno)
        self.assertIn('compartir: "/img/blog/uno/portada.png"', uno)
        self.assertTrue((self.web / "public/img/blog/uno/portada.png").is_file())

    def test_reparto_de_imagenes(self):
        self.imagen("uno/a.png")
        self.imagen("_comunes/logo.png")
        self.nota("Uno", "![[a.png|Una caja|200]] ![[logo.png|Logo]]")
        self.nota("Dos", "![[logo.png|Logo]]")
        uno = self.exportar()["uno"]
        self.assertIn('src="/img/blog/uno/a.png" alt="Una caja" width="200" height="100"', uno)
        self.assertIn('src="/img/blog/comunes/logo.png"', uno)

    def test_ordenar_imagenes(self):
        for n in ("a.png", "b.png", "suelta.png"):
            self.imagen(n)
        self.nota("Uno", "![[a.png]] ![[b.png]]")
        self.nota("Dos", "![[b.png]]", "borrador")
        with contextlib.redirect_stdout(io.StringIO()):
            exportar.ordenar_imagenes(False, self.notas)
            self.assertTrue((self.notas / "_img/a.png").exists(), "sin --aplicar no mueve nada")
            exportar.ordenar_imagenes(True, self.notas)
        self.assertEqual({str(p.relative_to(self.notas / "_img")) for p in self.notas.rglob("*.png")},
                         {"uno/a.png", "_comunes/b.png", "suelta.png"})


CAPITULO = """---
title: {titulo}
description: Prueba
capitulo: {n}
estudio: {estudio}
---

# {titulo}

Texto.

<!-- pestañas: build-tool -->
~~~tabs

tab: Maven (pom.xml)
<!-- pestaña: maven -->

```xml
<dependency/>
```

tab: Gradle
<!-- pestaña: gradle -->

```groovy
implementation 'x'
```
~~~

- [ ] Corrige la práctica:

  ```bash
  practica.py x comprobar {n}
  ```

- [ ] Guarda el resultado.
"""


class Cursos(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tutorial, self.web = Path(tmp.name) / "tutorial", Path(tmp.name) / "web"
        (self.tutorial / "_img").mkdir(parents=True)
        (self.web / "cursos").mkdir(parents=True)
        (self.web / "public/licencias").mkdir(parents=True)
        (self.web / "public/licencias/x.txt").write_text("MIT")
        original = exportar.WEB
        exportar.WEB = self.web
        self.addCleanup(setattr, exportar, "WEB", original)
        for n, titulo, estudio in ((1, "Uno", "estudiado"), (2, "Dos", "para-estudiar")):
            (self.tutorial / f"0{n}-{titulo.lower()}.md").write_text(
                CAPITULO.format(n=n, titulo=titulo, estudio=estudio), encoding="utf-8")
        (self.tutorial / "_img/02-chuleta.svg").write_text("<svg/>")
        (self.tutorial / "index.md").write_text(
            "# X\n\n## Parte 1 · Todo\n\n| N.º | Capítulo | Qué se aprende | Estado |\n|---|---|---|---|\n"
            "| 01 | [Uno](01-uno.md) | a | x |\n| 02 | [Dos](02-dos.md) | b | x |\n| 03 | Tres | c | x |\n",
            encoding="utf-8")
        (self.tutorial / "chuleta.md").write_text(
            "# Chuleta\n\n> [!note] Todavía vacía\n> Aún no hay ningún capítulo marcado como estudiado.\n",
            encoding="utf-8")

    def exportar(self, **conf):
        conf = {"titulo": "Curso X", "tema": "X", "descripcion": "d", "presentacion": "p", "correccion": "Compara.",
                "cambios": {}, "licencia": "MIT", **conf}
        (self.web / "cursos/x.json").write_text(exportar.json.dumps(conf), encoding="utf-8")
        with contextlib.redirect_stdout(io.StringIO()):
            exportar.curso("x", self.tutorial)
        docs = self.web / "src/content/docs/cursos/x"
        return {p.stem: p.read_text(encoding="utf-8") for p in docs.glob("*.md")}

    def test_sin_borradores_solo_sale_lo_estudiado(self):
        paginas = self.exportar()
        self.assertEqual(set(paginas), {"index", "chuleta", "01-uno"})
        self.assertIn('Dos <span class="chip chip-proximamente">próximamente</span>', paginas["index"])
        self.assertNotIn("Capítulos en borrador", paginas["chuleta"])

    def test_con_borradores_salen_avisados(self):
        paginas = self.exportar(borradores=True)
        self.assertEqual(set(paginas), {"index", "chuleta", "01-uno", "02-dos"})
        self.assertIn("Capítulo en borrador", paginas["02-dos"])
        self.assertIn('"badge": {"text": "Borrador"', paginas["02-dos"])
        self.assertNotIn("Capítulo en borrador", paginas["01-uno"])
        self.assertIn('[Dos](/cursos/x/02-dos/) <span class="chip chip-borrador">borrador</span>', paginas["index"])
        self.assertIn('Tres <span class="chip chip-proximamente">próximamente</span>', paginas["index"])
        self.assertIn("[02 · Dos](/cursos/x/02-dos/)", paginas["chuleta"])
        self.assertIn("/img/cursos/x/", paginas["chuleta"])
        self.assertNotIn("Todavía vacía", paginas["chuleta"])

    def test_premio_con_lo_publicado(self):
        for n, tarjeta in ((1, "a"), (2, "b")):
            ruta = next(self.tutorial.glob(f"0{n}-*.md"))
            ruta.write_text(ruta.read_text() + f"\n## Para la chuleta\n\n| Tarjeta | Entrada | Qué hace |\n|---|---|---|\n"
                            f"| {tarjeta} | `x` | y |\n", encoding="utf-8")
        tarjetas = [{"id": i, "titulo": i.upper()} for i in "abc"]
        (self.tutorial / "chuleta.json").write_text(exportar.json.dumps({"filas": [tarjetas]}), encoding="utf-8")
        (self.tutorial / "_img/premio.svg").write_text('<svg viewBox="0 0 853 1080">ACTUALIZAR</svg>')
        sin = self.exportar()
        self.assertNotIn("Tu premio", sin["index"])
        self.assertFalse((self.web / "src/premios/x/premio.json").exists())
        con = self.exportar(borradores=True, cambios_svg=[["ACTUALIZAR", "CURSO"]])
        self.assertIn("## Tu premio al terminar", con["index"])
        self.assertLess(con["index"].index("Tu premio"), con["index"].index("## Licencia"))
        self.assertIn("3 tarjetas con la sintaxis de cada capítulo (A, B, C). Ya hay 2 de 3 abiertas", con["index"])
        datos = exportar.json.loads((self.web / "src/premios/x/premio.json").read_text(encoding="utf-8"))
        self.assertEqual((datos["tarjetas"], datos["abiertas"]), (3, 2))
        self.assertEqual(datos["imagenes"][0]["src"], "/img/cursos/x/premio/premio.svg")
        self.assertEqual((datos["imagenes"][0]["width"], datos["imagenes"][0]["height"]), (853, 1080))
        self.assertIn("CURSO", (self.web / "public/img/cursos/x/premio/premio.svg").read_text())

    def test_practicas_para_descargar(self):
        for n in ("01", "02"):
            (self.tutorial / "comprobaciones" / n).mkdir(parents=True)
            (self.tutorial / "comprobaciones" / n / "preparar.sh").write_text("git init\n")
        self.exportar()
        self.assertFalse((self.web / "public/practicas").exists())   # sin "practicas" no sale
        self.exportar(practicas=True)
        self.assertEqual([p.name for p in (self.web / "public/practicas/x").iterdir()], ["cap01.sh"])  # solo lo publicado
        (self.tutorial / "comprobaciones/01/preparar.sh").write_text("cd ~/Proyectos/x\n")
        with self.assertRaises(exportar.ErrorExportacion):
            self.exportar(practicas=True)

    def test_practica_que_parte_de_un_diagrama(self):
        carpeta = self.tutorial / "comprobaciones/01"
        carpeta.mkdir(parents=True)
        (carpeta / "preparar.sh").write_text('cp "$(dirname "$0")/viaje.bpmn" .\n')
        (carpeta / "viaje.bpmn").write_text("<definitions/>")
        self.exportar(practicas=True)
        publicado = [str(p.relative_to(self.web / "public/practicas/x")) for p in (self.web / "public/practicas/x").rglob("*") if p.is_file()]
        self.assertEqual(publicado, ["cap01/viaje.bpmn"])   # el guion copiaría un archivo que no está

    def test_pestanas_como_apartados(self):
        uno = self.exportar()["01-uno"]
        self.assertNotIn("~~~", uno)
        self.assertNotIn("pestaña", uno)
        self.assertIn('<p class="pestana-titulo">Maven (pom.xml)</p>', uno)
        self.assertIn('<p class="pestana-titulo">Gradle</p>', uno)
        self.assertIn("```groovy\nimplementation 'x'\n```", uno)
        self.assertIn("- [ ] Compara.", uno)
        self.assertNotIn("practica.py", uno)

    def test_guarda_y_corrige(self):
        ruta = self.tutorial / "01-uno.md"
        ruta.write_text(ruta.read_text().replace("- [ ] Corrige la práctica:", "- [ ] Guarda los dos archivos y corrige la práctica:"))
        self.assertIn("- [ ] Guarda los dos archivos. Compara.", self.exportar()["01-uno"])

    def test_una_correccion_por_capitulo(self):
        paginas = self.exportar(borradores=True, correccion={"01": "Mira el uno.", "02": "Mira el dos."})
        self.assertIn("- [ ] Mira el uno.", paginas["01-uno"])
        self.assertIn("- [ ] Mira el dos.", paginas["02-dos"])
        with self.assertRaises(exportar.ErrorExportacion):
            self.exportar(borradores=True, correccion={"01": "Mira el uno."})

    def test_curso_sin_corrector(self):
        ruta = self.tutorial / "01-uno.md"
        texto = ruta.read_text()
        ruta.write_text(texto[:texto.index("- [ ] Corrige la práctica:")] + "- [ ] Compruébalo tú.\n")
        with self.assertRaises(exportar.ErrorExportacion):   # con corrector, el paso es obligatorio
            self.exportar()
        self.assertIn("- [ ] Compruébalo tú.", self.exportar(correccion=None)["01-uno"])

    def test_fuentes_de_otro_tema(self):
        ruta = self.tutorial / "01-uno.md"
        ruta.write_text(ruta.read_text() + "\n- [Métricas](../../../spring/spring-boot/docs/4/m.md) (nota) · [oficial](https://x.org/m)\n")
        self.assertIn("- [Métricas](https://x.org/m) (nota)", self.exportar()["01-uno"])



class Rutas(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        raiz = Path(tmp.name)
        self.web, self.temas, self.blog = raiz / "web", raiz / "temas", raiz / "blog"
        for c in (self.web / "cursos", self.web / "src", self.temas / "testing/assertj", self.blog):
            c.mkdir(parents=True)
        original = exportar.WEB
        exportar.WEB = self.web
        self.addCleanup(setattr, exportar, "WEB", original)
        (self.web / "cursos/junit.json").write_text('{"tema": "JUnit"}', encoding="utf-8")
        (self.temas / "testing/assertj/assertj.md").write_text("---\ntitle: AssertJ\n---\n", encoding="utf-8")
        (self.blog / "SDKMAN.md").write_text("---\nestado: publicado\nslug: varios-jdk\n---\n", encoding="utf-8")
        self.plan = {
            "itinerarios": [{"id": "testing", "titulo": "🧪 Testing"}, {"id": "codigo", "titulo": "☕ Código"}],
            "cursos": [
                {"tema": "testing/junit", "itinerario": "testing"},
                {"tema": "testing/assertj", "itinerario": "testing", "columna": "siguiente", "cuando": "2027-T1"},
                {"id": "sdkman", "titulo": "SDKMAN", "itinerario": "codigo", "formato": "post", "articulo": "SDKMAN",
                 "nota": "privada"},
                {"id": "idea", "titulo": "Idea", "itinerario": "codigo", "propuesta": True},
                {"id": "docker", "titulo": "Docker", "itinerario": "codigo",
                 "enlace": "obsidian://open?vault=cerebro-digital"},
            ],
            "relaciones": [{"de": "junit", "a": "assertj", "tipo": "conviene antes"},
                           {"de": "sdkman", "a": "junit", "tipo": "ayuda antes"},
                           {"de": "junit", "a": "lejano", "tipo": "sigue en"},
                           {"de": "idea", "a": "junit", "tipo": "sigue en"}],
        }

    def rutas(self):
        plan = self.temas / "academia.json"
        plan.write_text(json.dumps(self.plan), encoding="utf-8")
        with contextlib.redirect_stdout(io.StringIO()):
            exportar.rutas(academia=plan, blog=self.blog)
        return json.loads((self.web / "src/rutas.json").read_text(encoding="utf-8"))

    def test_publicados_previstos_y_articulos(self):
        cursos = {c["id"]: c for c in self.rutas()["cursos"]}
        self.assertEqual(cursos["junit"], {"id": "junit", "titulo": "JUnit", "itinerario": "testing", "tipo": "curso",
                                           "href": "/cursos/junit/", "publicado": True})
        self.assertEqual((cursos["assertj"]["titulo"], cursos["assertj"]["publicado"]), ("AssertJ", False))
        self.assertEqual((cursos["sdkman"]["tipo"], cursos["sdkman"]["href"]), ("articulo", "/blog/varios-jdk/"))
        self.assertNotIn("idea", cursos)

    def test_nada_privado_y_solo_relaciones_entre_cursos_del_plan(self):
        datos = self.rutas()
        texto = json.dumps(datos, ensure_ascii=False)
        for privado in ("2027-T1", "privada", "obsidian://", "siguiente"):
            self.assertNotIn(privado, texto)
        self.assertEqual([(r["de"], r["a"]) for r in datos["relaciones"]], [("junit", "assertj"), ("sdkman", "junit")])

    def test_curso_de_la_web_fuera_del_plan(self):
        (self.web / "cursos/lombok.json").write_text('{"tema": "Lombok"}', encoding="utf-8")
        with self.assertRaisesRegex(exportar.ErrorExportacion, "lombok"):
            self.rutas()

if __name__ == "__main__":
    unittest.main()
