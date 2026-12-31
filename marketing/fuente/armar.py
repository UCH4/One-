# Arma los posts de Instagram de One: HTML con los colores de la app -> PNG de 1080x1350.
# Uso: python3 marketing/fuente/armar.py        -> todas
#      python3 marketing/fuente/armar.py 4-     -> solo las que empiezan con "4-"
import os, subprocess, pathlib, sys
AQUI = pathlib.Path(__file__).resolve().parent
SALIDA = AQUI.parent / "posts"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
SOLO = sys.argv[1] if len(sys.argv) > 1 else ""

ESTILO = """
* { box-sizing: border-box; margin: 0; padding: 0; }
body { width: 1080px; height: 1350px; overflow: hidden; background: #0e3b2a; color: #fff;
  font-family: -apple-system, "SF Pro Display", "Helvetica Neue", sans-serif; }
.hoja { position: relative; width: 1080px; height: 1350px; padding: 90px 86px; display: flex; flex-direction: column; }
.marca { display: flex; align-items: center; gap: 18px; font-weight: 800; font-size: 34px; letter-spacing: 1px; }
.marca img { width: 64px; height: 64px; border-radius: 15px; }
.paso { margin-left: auto; font-size: 26px; color: #c9ded3; font-weight: 600; }
h1 { font-family: "SF Pro Display", -apple-system, sans-serif; font-stretch: condensed; font-weight: 900;
  font-size: 118px; line-height: 0.95; letter-spacing: -2px; margin-top: 70px; }
h1 .lima, .lima { color: #d8f34e; }
.texto { font-size: 38px; line-height: 1.35; color: #c9ded3; margin-top: 34px; max-width: 860px; }
.abajo { margin-top: auto; }
.panel { background: #15503a; border-radius: 30px; padding: 34px 38px; }
.fila { display: flex; align-items: center; justify-content: space-between; font-size: 36px; padding: 16px 0; }
.fila + .fila { border-top: 2px solid #3b7259; }
.tenue { color: #c9ded3; }
.boton { display: inline-block; background: #d8f34e; color: #0a2c1f; font-weight: 800; font-size: 38px; padding: 26px 44px; border-radius: 20px; }
.boton2 { display: inline-block; background: #15503a; color: #fff; font-weight: 700; font-size: 38px; padding: 26px 44px; border-radius: 20px; }
.chip { display: inline-block; background: #15503a; border-radius: 99px; padding: 14px 28px; font-size: 30px; font-weight: 700; margin: 0 10px 12px 0; }
.chip.si { background: #d8f34e; color: #0a2c1f; }
.cancha { position: relative; height: 560px; border-radius: 30px; overflow: hidden;
  background: repeating-linear-gradient(90deg, #1c6b4a 0 120px, #20765 3 120px 240px); }
.cancha { background: repeating-linear-gradient(90deg, #1c6b4a 0 130px, #207653 130px 260px); }
.cancha .lineas { position: absolute; inset: 22px; border: 4px solid rgba(255,255,255,.6); border-radius: 6px; }
.cancha .medio { position: absolute; left: 50%; top: 22px; bottom: 22px; border-left: 4px solid rgba(255,255,255,.6); }
.cancha .circulo { position: absolute; left: 50%; top: 50%; width: 170px; height: 170px; margin: -85px; border: 4px solid rgba(255,255,255,.6); border-radius: 50%; }
.cancha .area { position: absolute; top: 50%; width: 110px; height: 230px; margin-top: -115px; border: 4px solid rgba(255,255,255,.6); }
.punto { position: absolute; transform: translate(-50%, -50%); text-align: center; font-size: 24px; font-weight: 700; }
.punto i { display: block; width: 74px; height: 74px; margin: 0 auto 8px; border-radius: 50%; background: #0a2c1f; border: 4px solid #fff; }
.punto.si i { background: #d8f34e; border-color: #d8f34e; box-shadow: 0 0 0 12px rgba(216,243,78,.25); }
.pin { position: absolute; width: 60px; height: 60px; border-radius: 50% 50% 50% 0; transform: rotate(-45deg); background: #d8f34e; }
.mapa { position: relative; height: 560px; border-radius: 30px; overflow: hidden; background: #1d2b26; }
.calle { position: absolute; background: #2d3d37; }
.globo { position: absolute; background: #fff; color: #0a2c1f; font-weight: 800; font-size: 26px; padding: 12px 20px; border-radius: 14px; }
.grande { font-size: 150px; font-weight: 900; line-height: 1; }
.estrella { color: #d8f34e; font-size: 44px; }
/* Versión 18: insignia de tester fundador, tarjeta de jugador, el link en un chat y la página que abre. */
.estrella5 { display: inline-block; flex: none; background: #0a2c1f;
  clip-path: polygon(50% 0%, 63.2% 31.8%, 97.6% 34.5%, 71.4% 57%, 79.4% 90.5%, 50% 72.5%, 20.6% 90.5%, 28.6% 57%, 2.4% 34.5%, 36.8% 31.8%); }
.insignia { display: inline-flex; align-items: center; background: #d8f34e; color: #0a2c1f; font-weight: 800; border-radius: 999px; white-space: nowrap; }
.brillo { display: grid; place-items: center; height: 440px; margin-top: 40px;
  background: radial-gradient(closest-side, rgba(216,243,78,.20), rgba(216,243,78,0)); }
.carta-caja { position: relative; flex: none; }
.carta { position: absolute; left: 0; top: 0; width: 960px; height: 1380px; transform-origin: 0 0; background: #0e3b2a;
  border: 10px solid #d8f34e; border-radius: 84px; padding: 64px 76px 46px; display: flex; flex-direction: column; align-items: center;
  box-shadow: 0 50px 120px rgba(0,0,0,.5); color: #fff; }
.carta .arriba { align-self: stretch; display: flex; justify-content: space-between; align-items: flex-start; }
.carta .num { font-size: 220px; font-weight: 900; color: #d8f34e; line-height: .9; letter-spacing: -6px; }
.carta .etq { font-size: 44px; font-weight: 800; color: #c9ded3; letter-spacing: 2px; margin-top: 8px; }
.carta .pos { font-size: 110px; font-weight: 900; line-height: 1; margin-top: 46px; }
.carta .foto { width: 350px; height: 350px; border-radius: 50%; background: #15503a; border: 8px solid #d8f34e; display: grid; place-items: center;
  font-size: 150px; font-weight: 900; margin-top: 4px; }
.carta .nombre { font-size: 96px; font-weight: 900; line-height: 1; letter-spacing: 1px; margin-top: 42px; }
.carta .insignia { margin-top: 24px; letter-spacing: 1px; }
.carta .raya { align-self: stretch; height: 4px; background: #3b7259; margin: 40px 24px 30px; }
.carta .datos { align-self: stretch; display: flex; }
.carta .datos div { flex: 1; text-align: center; }
.carta .datos b { display: block; font-size: 110px; font-weight: 900; color: #d8f34e; line-height: 1; }
.carta .datos span { font-size: 38px; font-weight: 800; color: #c9ded3; letter-spacing: 1px; }
.carta .rep { font-size: 40px; margin-top: 26px; }
.carta .pie { margin-top: auto; font-size: 36px; color: #c9ded3; }
.burbuja { width: 760px; background: #fff; color: #111b17; border-radius: 30px 30px 30px 8px; padding: 14px; box-shadow: 0 24px 60px rgba(0,0,0,.35); }
.burbuja .previa { background: #eef1ee; border-radius: 18px; overflow: hidden; }
.burbuja .previa img { display: block; width: 100%; height: 270px; object-fit: cover; object-position: 50% 55%; }
.burbuja .previa div { padding: 16px 22px 18px; }
.burbuja .previa b { display: block; font-size: 30px; }
.burbuja .previa span { font-size: 26px; color: #5d6964; }
.burbuja p { font-size: 28px; line-height: 1.32; padding: 16px 12px 0; }
.burbuja u { color: #12784f; text-decoration: none; font-size: 25px; }
.burbuja .hora { display: block; text-align: right; font-size: 22px; color: #8a948f; padding: 0 10px 4px; }
.pagina { width: 860px; background: #0e3b2a; border: 3px solid #3b7259; border-radius: 44px; padding: 34px 48px 46px; box-shadow: 0 30px 80px rgba(0,0,0,.45); }
.pagina .url { background: #15503a; color: #c9ded3; font-size: 24px; border-radius: 99px; padding: 12px 26px; margin-bottom: 40px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.pagina h2 { font-size: 72px; font-weight: 900; line-height: 1.05; }
.pagina p { font-size: 31px; line-height: 1.4; color: #c9ded3; margin: 18px 0 26px; }
.pagina p b { color: #fff; }
.pagina .panel { border-radius: 22px; padding: 18px 30px 8px; }
.pagina .fila { border-top: 2px solid #3b7259; font-size: 34px; }
.pagina .chico { font-size: 26px; }
.pagina .b1, .pagina .b2 { display: block; text-align: center; font-weight: 800; font-size: 32px; padding: 26px; border-radius: 20px; margin-top: 26px; }
.pagina .b1 { background: #d8f34e; color: #0a2c1f; }
.pagina .b2 { background: #15503a; color: #fff; margin-top: 14px; }
.pasos .fila { font-size: 36px; padding: 22px 0; }
.nro { display: inline-grid; place-items: center; width: 58px; height: 58px; border-radius: 50%; background: #d8f34e; color: #0a2c1f;
  font-size: 30px; font-weight: 900; margin-right: 24px; vertical-align: middle; }
.historia { position: absolute; inset: 0; padding: 230px 86px 300px; display: flex; flex-direction: column; }
.linea .fila { display: grid; grid-template-columns: 250px 1fr; gap: 26px; align-items: baseline; justify-content: start; font-size: 34px; padding: 20px 0; }
/* Versiones 19 y 20: el aviso que llega al teléfono, recortes de capturas reales, "¿Te falta gente?",
   los lugares guardados, la lista del grupo y el link del partido con el formulario para anotarse sin la app. */
.noti { display: flex; gap: 24px; align-items: flex-start; background: #fff; color: #111b17; border-radius: 34px;
  padding: 28px 34px 30px; box-shadow: 0 24px 60px rgba(0,0,0,.35); text-align: left; }
.noti img { width: 66px; height: 66px; border-radius: 16px; flex: none; margin-top: 4px; }
.noti .de { font-size: 24px; color: #5d6964; }
.noti b { display: block; font-size: 34px; line-height: 1.2; margin-top: 2px; }
.noti p { font-size: 29px; line-height: 1.32; color: #33403a; margin-top: 6px; text-wrap: pretty; }
.parejo { text-wrap: pretty; }
.rotulo { font-size: 24px; font-weight: 700; color: #c9ded3; letter-spacing: 1px; margin: 0 0 12px 4px; }
.recorte { display: block; width: 100%; border-radius: 28px; border: 3px solid #3b7259; }
.recorte.suelto { border: 0; border-radius: 0; }
.credito { font-size: 22px; line-height: 1.4; color: #c9ded3; margin-top: 14px; text-align: center; }
.flecha { position: relative; width: 4px; height: 44px; margin: 16px auto 34px; background: #d8f34e; }
.flecha::after { content: ""; position: absolute; left: -12px; bottom: -16px; border: 14px solid transparent; border-top: 18px solid #d8f34e; border-bottom: 0; }
.urgente { background: #15503a; border-radius: 30px; padding: 32px 38px 36px; }
.urgente h3 { font-size: 40px; font-weight: 800; }
.urgente p { font-size: 28px; line-height: 1.35; color: #c9ded3; margin: 8px 0 24px; }
.urgente .b { display: block; text-align: center; background: #0e3b2a; font-weight: 800; font-size: 32px; padding: 24px; border-radius: 18px; }
.guardados .tit { font-size: 38px; font-weight: 800; padding-bottom: 10px; }
.guardados .fila b { margin-left: 30px; }
.guardados p { font-size: 27px; line-height: 1.35; margin-top: 12px; text-wrap: pretty; }
.lista { padding: 12px 38px; }
.lista .fila { display: block; padding: 17px 0; }
.lista .fila b { display: block; font-size: 33px; }
.lista .fila span { display: block; font-size: 27px; line-height: 1.3; color: #c9ded3; margin-top: 4px; }
.chat { width: 600px; background: #fff; color: #111b17; border-radius: 30px 30px 30px 8px; padding: 22px 30px 12px;
  box-shadow: 0 24px 60px rgba(0,0,0,.35); font-size: 27px; line-height: 1.3; }
.chat .hora { display: block; text-align: right; font-size: 22px; color: #8a948f; }
.pagina .formu { padding: 22px 30px 26px; margin-top: 4px; }
.pagina .campo { display: flex; align-items: center; background: #0e3b2a; border: 2px solid #3b7259; border-radius: 14px;
  padding: 16px 22px; font-size: 30px; margin-top: 14px; }
.pagina .cursor { width: 3px; height: 34px; background: #d8f34e; margin-left: 4px; }
.pagina .baja { width: 16px; height: 16px; border-right: 3px solid #c9ded3; border-bottom: 3px solid #c9ded3; transform: rotate(45deg); margin: -8px 6px 0 auto; }
.pagina .b3 { display: block; text-align: center; background: #0e3b2a; font-weight: 800; font-size: 32px; padding: 22px; border-radius: 16px; margin-top: 16px; }
.pagina .formu p { font-size: 25px; margin: 14px 0 0; }
"""

def marca(paso=""):
    p = f'<span class="paso">{paso}</span>' if paso else ""
    return f'<div class="marca"><img src="icono.png">One{p}</div>'

def cancha(elegido):
    # Fútbol 5: arquero, cierre, dos alas y pivot de cada lado (solo uno marcado).
    lugares = [("Arquero", 9, 50), ("Cierre", 26, 50), ("Ala", 38, 22), ("Ala", 38, 78), ("Pivot", 43, 50),
               ("Pivot", 57, 50), ("Ala", 62, 22), ("Ala", 62, 78), ("Cierre", 74, 50), ("Arquero", 91, 50)]
    puntos = ""
    for i, (n, x, y) in enumerate(lugares):
        si = " si" if i == elegido else ""
        puntos += f'<div class="punto{si}" style="left:{x}%;top:{y}%"><i></i>{n if i == elegido or i < 5 else ""}</div>'
    return f'''<div class="cancha"><div class="lineas"></div><div class="medio"></div><div class="circulo"></div>
      <div class="area" style="left:22px"></div><div class="area" style="right:22px"></div>{puntos}</div>'''

def mapa():
    calles = ""
    for x in (120, 380, 640, 860):
        calles += f'<div class="calle" style="left:{x}px;top:0;bottom:0;width:26px"></div>'
    for y in (90, 260, 440):
        calles += f'<div class="calle" style="top:{y}px;left:0;right:0;height:26px"></div>'
    pines = [(250, 170, "Falta 1"), (520, 340, "Faltan 3"), (640, 150, "Falta arquero"), (180, 420, "Lleno: suplente")]
    for x, y, t in pines:
        calles += f'<div class="pin" style="left:{x}px;top:{y}px"></div><div class="globo" style="left:{x+50}px;top:{y-56}px">{t}</div>'
    return f'<div class="mapa">{calles}</div>'

# La insignia de tester fundador (InsigniaTester en Iconos.swift): cápsula lima con la estrella dibujada.
def insignia(alto, texto="Tester fundador"):
    estrella = round(alto * .44)
    return (f'<span class="insignia" style="height:{alto}px;padding:0 {round(alto * .42)}px;gap:{round(alto * .24)}px;font-size:{round(alto * .46)}px">'
            f'<i class="estrella5" style="width:{estrella}px;height:{estrella}px"></i>{texto}</span>')

# La tarjeta de jugador como la dibuja TarjetaAndroid.kt (sin el margen oscuro). Datos de ejemplo: la de "Vos".
def tarjeta(escala, giro=0):
    return f'''<div class="carta-caja" style="width:{round(960 * escala)}px;height:{round(1380 * escala)}px;transform:rotate({giro}deg)">
      <div class="carta" style="transform:scale({escala})">
        <div class="arriba"><div><div class="num">12</div><div class="etq">PARTIDOS</div></div><div class="pos">ARQ</div></div>
        <div class="foto">V</div><div class="nombre">VOS</div>{insignia(70, "TESTER FUNDADOR")}<i class="raya"></i>
        <div class="datos"><div><b>3</b><span>ORGANIZÓ</span></div><div><b>2</b><span>FIGURA</span></div></div>
        <div class="rep">Siempre cumple</div><div class="pie">One · @ucha.lab</div></div></div>'''

# El mensaje que arma One al tocar Compartir (textoParaCompartir en Tienda.swift), con la vista previa del link.
def burbuja():
    return '''<div class="burbuja">
      <div class="previa"><img src="../posts/enlace-partido.png"><div><b>Falta 1 · La Canchita</b><span>Fútbol 5 · mar 29/12 20:00</span></div></div>
      <p>Falta arquero para Fútbol 5<br>La Canchita<br>Mar. 29/12 a las 20:00<br><br>Sumate desde One:<br><u>https://one-avisos.almacena-gemini.workers.dev/p/…</u></p>
      <span class="hora">19:42</span></div>'''

# Lo que se abre al tocar el link (servidor-avisos/src/partido.js).
def pagina():
    return '''<div class="pagina"><div class="url">one-avisos.almacena-gemini.workers.dev/p/…</div>
      <h2><span class="lima">Falta 1</span> para jugar</h2>
      <p>Fede arma fútbol 5 en <b>La Canchita</b>.<br>mar 29/12 20:00</p>
      <div class="panel"><div class="tenue chico">Buscan</div><div class="fila"><span>arquero</span><b class="lima">1</b></div></div>
      <span class="b1">Abrir en One y pedir lugar</span><span class="b2">Bajar One para Android (beta)</span></div>'''

# Un aviso como llega al teléfono. Los títulos y textos son los que manda servidor-avisos (avisos.js y fijo.js).
def noti(titulo, texto, ancho=880):
    return (f'<div class="noti" style="width:{ancho}px"><img src="icono.png"><div><span class="de">One · ahora</span>'
            f'<b>{titulo}</b><p>{texto}</p></div></div>')

# Un pedazo de una captura real de la app (en fuente/capturas/, recortada para que no se vea nada más).
# suelto: sin marco, para los recortes que ya son un panel (el fondo de la app es el mismo verde de los posts).
def recorte(archivo, ancho="100%", suelto=False):
    return f'<img class="recorte{" suelto" if suelto else ""}" src="capturas/{archivo}" style="width:{ancho}">'

# "¿Te falta gente?": lo que ve quien organiza en su partido (UrgenteView en PartidoExtras.swift).
def urgente():
    return '''<div class="urgente"><h3>¿Te falta gente?</h3>
      <p>Avisales a los jugadores que están cerca de la cancha. Les llega a los que lo activaron, una sola vez por partido.</p>
      <span class="b">Avisar a los de la zona</span></div>'''

# Lugares guardados de un partido fijo o repetido (GuardadosView en PartidoExtras.swift). Nombres de ejemplo.
def guardados():
    return '''<div class="panel guardados"><div class="tit">Lugares guardados</div>
      <div class="fila"><span>Juan</span><span><span class="tenue">Arquero</span><b class="lima">Liberar</b></span></div>
      <div class="fila"><span>Nico</span><span><span class="tenue">Ala</span><b class="lima">Liberar</b></span></div>
      <p class="tenue">Falta que confirmen. Si alguien no viene, liberá su lugar y lo puede tomar otro.</p></div>'''

# La lista de todas las semanas en el grupo de WhatsApp (para la encuesta). Nombres de ejemplo.
def lista_grupo():
    filas = "".join(f"<br>{i}. {n}" for i, n in enumerate(["Juan", "Nico", "Fede"] + [""] * 7, 1))
    return f'<div class="chat"><b>Martes 21 h, La Canchita</b>{filas}<br>¿Quién más?<span class="hora">19:42</span></div>'

# El link del partido con el formulario para anotarse sin la app (servidor-avisos/src/partido.js).
# Es un pedazo de la página: falta "Abrir en One y pedir lugar", que va arriba del formulario, y lo de abajo.
def pagina_anotarse(zoom=1):
    return f'''<div class="pagina" style="zoom:{zoom}"><div class="url">one-avisos.almacena-gemini.workers.dev/p/…</div>
      <h2 style="font-size:64px"><span class="lima">Falta 1</span> para jugar</h2>
      <p>Fede arma fútbol 5 en <b>La Canchita</b>.<br>mar 29/12 21:00</p>
      <div class="panel formu"><div class="tenue chico">¿No tenés One? Anotate con tu nombre</div>
        <div class="campo">Tomi<i class="cursor"></i></div><div class="campo">arquero<i class="baja"></i></div>
        <span class="b3">Anotarme</span>
        <p class="tenue">Le llega a Fede. Si te acepta, tu nombre queda en el partido.</p></div></div>'''

POSTS = {
  # Carrusel 1: qué es One.
  "1-que-es-1": f'''{marca("1/6")}<h1>¿Te falta<br>uno para el<br><span class="lima">fútbol?</span></h1>
    <p class="texto">El grupo de WhatsApp que no contesta, el que se baja a último momento, el arquero que nunca aparece.</p>
    <div class="abajo"><span class="boton2">Deslizá →</span></div>''',
  "1-que-es-2": f'''{marca("2/6")}<h1 style="font-size:96px">Partidos<br><span class="lima">cerca tuyo</span></h1>
    <p class="texto">En el mapa ves los partidos de tu zona a los que les falta gente.</p><div class="abajo">{mapa()}</div>''',
  "1-que-es-3": f'''{marca("3/6")}<h1 style="font-size:96px">Pedí <span class="lima">tu puesto</span></h1>
    <p class="texto">Elegís de qué jugás y el organizador te acepta. Si está lleno, quedás de suplente.</p><div class="abajo">{cancha(0)}</div>''',
  "1-que-es-4": f'''{marca("4/6")}<h1 style="font-size:96px">¿Armás vos?<br><span class="lima">Estoy solo yo</span></h1>
    <p class="texto">Un toque y se busca el equipo entero menos tu puesto. A tus amigos les guardás el lugar.</p>
    <div class="abajo panel">
      <div class="fila"><span>Arquero</span><b class="lima">2</b></div><div class="fila"><span>Cierre</span><b class="lima">2</b></div>
      <div class="fila"><span>Ala</span><b class="lima">3</b></div><div class="fila"><span>Pivot</span><b class="lima">2</b></div>
      <div class="fila"><span>Juan · Arquero</span><span class="tenue">Lugar guardado</span></div></div>''',
  "1-que-es-5": f'''{marca("5/6")}<h1 style="font-size:96px">Nadie<br><span class="lima">se baja</span></h1>
    <p class="texto">Un día antes: “¿Venís?”. Bajarte a último momento baja tu reputación. Y después, resultado validado por los que jugaron.</p>
    <div class="abajo panel" style="text-align:center"><div class="tenue" style="font-size:32px">Claros vs Oscuros</div>
      <div class="grande lima">5 - 3</div><div style="font-size:32px;margin-top:10px">Figura: <b>Caro</b> <span class="estrella">★</span> · Validado por 6</div></div>''',
  "1-que-es-6": f'''{marca("6/6")}<h1>Probala<br><span class="lima">gratis</span></h1>
    <p class="texto">One está en beta para Android. Anotate, probala con tus amigos y decinos qué mejorar.</p>
    <div class="abajo"><span class="boton">Link en la bio</span><p class="texto" style="font-size:30px">iPhone: muy pronto.</p></div>''',
  # Post 2: buscamos testers.
  "2-testers": f'''{marca()}<h1>Buscamos<br><span class="lima">testers</span></h1>
    <p class="texto">Si jugás al fútbol con amigos (5, 7 u 11) y tenés Android, te necesitamos.</p>
    <div class="abajo panel">
      <div class="fila"><span>Usás la app antes que nadie</span><b class="lima">✓</b></div>
      <div class="fila"><span>Tus ideas entran en la app</span><b class="lima">✓</b></div>
      <div class="fila"><span>Gratis, sin publicidad</span><b class="lima">✓</b></div></div>
    <div style="margin-top:44px"><span class="boton">Link en la bio</span></div>''',
  # Post 3: novedades de la versión 14.
  "3-novedades-v14": f'''{marca("Versión 14")}<h1 style="font-size:104px">Lo nuevo<br>de <span class="lima">One</span></h1>
    <div class="abajo">
      <span class="chip si">¿Venís?</span><span class="chip">Suplentes</span><span class="chip si">Equipos parejos</span>
      <span class="chip">Grupos fijos</span><span class="chip si">Figura del partido</span><span class="chip">Quién pagó</span>
      <span class="chip si">Historial validado</span><span class="chip">Estadísticas</span><span class="chip si">Desafíos vs</span>
      <span class="chip">Amigos con lugar guardado</span><span class="chip si">Guía interactiva</span>
      <p class="texto" style="margin-top:30px">Actualizá desde el aviso de la app.</p></div>''',
  # Post: novedades de la versión 16.
  "3-novedades-v16": f'''{marca("Versión 16")}<h1 style="font-size:104px">Entrá con<br><span class="lima">Google</span></h1>
    <p class="texto">Un toque y adentro. Si ya tenías cuenta con mail, vinculala desde Configurar y entrás con cualquiera de las dos.</p>
    <div class="abajo">
      <span class="chip si">Continuar con Google</span><span class="chip">Todos los chats juntos</span><span class="chip si">Mapa más claro</span>
      <p class="texto" style="margin-top:30px">Actualizá desde el aviso de la app.</p></div>''',
  # Carrusel 4: versión 18. Tapa: tester fundador (el gancho para sumar testers); adentro, el link y la tarjeta.
  "4-novedades-v18-1": f'''{marca("Versión 18")}<h1>Quedá como<br><span class="lima">fundador</span></h1>
    <p class="texto">One está en beta para Android. Los que la usan ahora llevan esta insignia en su perfil. Para siempre.</p>
    <div class="brillo"><div style="text-align:center">{insignia(150)}
      <p class="texto" style="font-size:32px;margin:38px auto 0;max-width:760px">Sale en tu tarjeta de jugador y la ve el organizador cuando pedís lugar.</p></div></div>
    <div class="abajo"><span class="boton2">Deslizá →</span></div>''',
  "4-novedades-v18-2": f'''{marca("2/4")}<h1 style="font-size:96px">Pasalo por<br><span class="lima">WhatsApp</span></h1>
    <p class="texto" style="font-size:34px">En el partido tocás Compartir. El link dice qué puesto falta y abre One ahí mismo. Si no la tienen, la bajan.</p>
    <div class="abajo" style="display:flex;justify-content:center;padding-top:40px">{burbuja()}</div>''',
  "4-novedades-v18-3": f'''{marca("3/4")}<h1 style="font-size:96px">Tu tarjeta<br>de <span class="lima">jugador</span></h1>
    <p class="texto" style="font-size:34px">Partidos, puesto, veces figura y reputación, lista para tus historias. En tu perfil: Ver mi tarjeta de jugador.</p>
    <div class="abajo" style="display:flex;flex-direction:column;align-items:center">{tarjeta(0.45, -3)}
      <p class="tenue" style="font-size:24px;margin-top:22px">Tarjeta de ejemplo</p></div>''',
  "4-novedades-v18-4": f'''{marca("4/4")}<h1>¿Tenés<br><span class="lima">Android?</span></h1>
    <p class="texto">Si jugás con amigos, sumate a la beta. Es gratis.</p>
    <div class="abajo panel pasos">
      <div class="fila"><span><b class="nro">1</b>Tocá el link de la bio</span></div>
      <div class="fila"><span><b class="nro">2</b>Anotate con tu mail</span></div>
      <div class="fila"><span><b class="nro">3</b>Instalala y entrá</span>{insignia(56)}</div></div>
    <div style="margin-top:40px;display:flex;align-items:center;gap:34px"><span class="boton" style="flex:none">Link en la bio</span>
      <p class="tenue" style="font-size:28px;line-height:1.3">La insignia es para los que entran antes de que One salga en las tiendas.</p></div>''',
  # Carrusel 6: versiones 19 y 20 (salieron el mismo día). Tapa: partido fijo; después, falta uno cerca y el link sin la app.
  "6-novedades-v20-1": f'''{marca("Versiones 19 y 20")}<h1 style="font-size:104px">El de los martes<br><span class="lima">se arma solo</span></h1>
    <p class="texto parejo" style="font-size:35px">Partido fijo: cuando termina, se arma solo el de la semana que viene, con lugar guardado para los que jugaron.</p>
    <div style="margin-top:40px"><p class="rotulo">A VOS TE LLEGA</p>{noti("Se armó tu partido fijo", "La Canchita, mar 5/1 21:00. Los que jugaron tienen su lugar guardado hasta que confirman.", 908)}</div>
    <div style="margin-top:26px"><p class="rotulo">Y A LOS QUE JUGARON</p>{noti("Ya está el partido de la semana que viene", "La Canchita, mar 5/1 21:00. Tu lugar de arquero está guardado: tocá para confirmar.", 908)}</div>
    <div class="abajo"><span class="boton2">Deslizá →</span></div>''',
  "6-novedades-v20-2": f'''{marca("2/7")}<h1 style="font-size:96px">Lo prendés<br><span class="lima">una vez</span></h1>
    <p class="texto parejo" style="font-size:34px">Al crear el partido. ¿Una semana no se juega? Cancelás solo esa y la siguiente se arma igual.</p>
    <div style="margin-top:44px">{recorte("v20-fijo.png")}</div>
    <div style="margin-top:26px">{guardados()}</div>
    <p class="tenue abajo" style="font-size:28px">¿No es fijo? En tu partido tocás Repetir otra semana y listo.</p>''',
  "6-novedades-v20-3": f'''{marca("3/7")}<h1 style="font-size:96px">¿Se bajó uno?<br><span class="lima">Avisá a la zona</span></h1>
    <p class="texto parejo" style="font-size:34px">Si a tu partido le falta gente y se juega en los próximos 3 días, con un toque les avisás a los que juegan cerca.</p>
    <div style="margin-top:44px">{urgente()}</div><div class="flecha"></div>
    <div style="display:flex;justify-content:center">{noti("Falta 1 arquero cerca", "Fútbol 5 en La Canchita, mar 29/12 21:00. Tocá para pedir tu lugar.", 908)}</div>''',
  "6-novedades-v20-4": f'''{marca("4/7")}<h1 style="font-size:96px;line-height:1.02">¿Querés jugar<br><span class="lima">más seguido?</span></h1>
    <p class="texto parejo" style="font-size:34px">Prendé el aviso en Configurar y enterate cuando a alguien de tu zona le falta un jugador.</p>
    <div style="margin-top:50px">{recorte("v20-avisos.png", suelto=True)}</div>
    <div class="abajo panel" style="padding:28px 34px"><p class="parejo" style="font-size:30px;line-height:1.35">Solo les llega a los que lo prendieron, y por ahora solo en Android. Cuantos más jueguen en tu zona, más sirve.</p></div>''',
  "6-novedades-v20-5": f'''{marca("5/7")}<h1 style="font-size:96px">Sin la app,<br><span class="lima">igual se anota</span></h1>
    <p class="texto parejo" style="font-size:33px">El link que pasás por WhatsApp ahora tiene un formulario: tu amigo pone su nombre y su puesto, y vos lo aceptás.</p>
    <div style="display:flex;justify-content:center;margin-top:36px">{pagina_anotarse(0.82)}</div>
    <p class="tenue parejo" style="font-size:25px;text-align:center;margin-top:30px">En los partidos públicos: no en los que son solo para amigos o de un grupo.</p>''',
  "6-novedades-v20-6": f'''{marca("6/7")}<h1 style="font-size:96px">Y <span class="lima">además</span></h1>
    <div class="panel lista" style="margin-top:44px">
      <div class="fila"><b>Agregar al calendario</b><span>Con hora, lugar y detalle. También desde el link.</span></div>
      <div class="fila"><b>Lista de espera automática</b><span>Si alguien se baja, entra solo el primero que esperaba.</span></div>
      <div class="fila"><b>Nivel y quiénes juegan</b><span>Tranqui, intermedio o competitivo. Abierto, femenino o mixto.</span></div>
      <div class="fila"><b>Alias para pagar</b><span>El que organiza pone su alias: lo copiás y tocás Ya le pagué.</span></div>
      <div class="fila"><b>Mirar partidos sin cuenta</b><span>Ves el mapa. La cuenta te la pide para pedir lugar o armar uno.</span></div>
      <div class="fila"><b>Reportar un problema</b><span>En Configurar o, en Android, sacudiendo el teléfono.</span></div>
      <div class="fila"><b>Arreglado</b><span>El mapa ya no se cierra en algunos Android.</span></div></div>''',
  "6-novedades-v20-7": f'''{marca("7/7")}<h1 style="font-size:96px;line-height:1">¿Tenés Android<br>y jugás con<br><span class="lima">amigos?</span></h1>
    <p class="texto parejo" style="font-size:35px">Sumate a la beta y armá ahí el de todas las semanas. Es gratis.</p>
    <div class="abajo panel pasos">
      <div class="fila"><span><b class="nro">1</b>Tocá el link de la bio</span></div>
      <div class="fila"><span><b class="nro">2</b>Anotate con tu mail</span></div>
      <div class="fila"><span><b class="nro">3</b>Instalala y creá tu cuenta</span>{insignia(56)}</div></div>
    <div style="margin-top:40px;display:flex;align-items:center;gap:34px"><span class="boton" style="flex:none">Link en la bio</span>
      <p class="tenue parejo" style="font-size:28px;line-height:1.3">¿Primero querés chusmear? Tocá Mirar partidos sin cuenta.</p></div>''',
  # Post 7: prueba cerrada en Google Play. Play pide 12 testers 14 días seguidos para salir; apuntamos a 20.
  "7-play-testers": f'''{marca("Google Play")}<h1 style="font-size:104px;line-height:1">One llega a<br><span class="lima">Google Play</span></h1>
    <p class="texto parejo" style="font-size:35px">Antes de salir, Play pide una prueba cerrada: al menos 12 personas, 14 días seguidos. Me faltás vos.</p>
    <div class="abajo panel pasos">
      <div class="fila"><span><b class="nro">1</b>Unite al grupo con la cuenta de Google del celu</span></div>
      <div class="fila"><span><b class="nro">2</b>Aceptá la prueba</span></div>
      <div class="fila"><span><b class="nro">3</b>Bajala de Play</span>{insignia(56)}</div></div>
    <div style="margin-top:40px;display:flex;align-items:center;gap:34px"><span class="boton" style="flex:none">Link en la bio</span>
      <p class="tenue parejo" style="font-size:28px;line-height:1.3">Solo Android. No la desinstales en esos 14 días: si te salís, el conteo se cae.</p></div>''',
}

# Ucha Labs: la identidad del estudio (crema, carbón y un punto lima). Cada proyecto mantiene la suya.
LABS = """
body.labs, .labs .hoja { background: #F5EFE2; color: #17191B; }
.labs h1 { color: #17191B; }
.labs .lima { color: #17191B; background: linear-gradient(transparent 62%, #d8f34e 62%); }
.labs .texto { color: #4A4D50; }
.labs .boton { background: #17191B; color: #F5EFE2; }
.labs .panel { background: #EAE1CF; }
.labs .fila + .fila { border-top-color: #D8CCB4; }
.labs .tenue { color: #6B6E71; }
.labsmarca { display: flex; align-items: center; gap: 14px; font-weight: 800; font-size: 34px; letter-spacing: 0.5px; }
.labsmarca i { width: 22px; height: 22px; border-radius: 50%; background: #d8f34e; box-shadow: 0 0 0 4px #17191B; }
"""
def labsmarca(paso=""):
    p = f'<span class="paso" style="color:#6B6E71">{paso}</span>' if paso else ""
    return f'<div class="labsmarca"><i></i>Ucha Labs{p}</div>'

POSTS_LABS = {
  "0-hola-1": f'''{labsmarca("1/3")}<h1>Hola,<br>soy <span class="lima">Ucha</span></h1>
    <p class="texto">Armo apps chiquitas para problemas de todos los días. Y las cuento acá, desde cero: lo que sale, lo que no y lo que aprendo.</p>
    <div class="abajo"><span class="boton">Deslizá →</span></div>''',
  "0-hola-2": f'''{labsmarca("2/3")}<h1 style="font-size:100px">Qué vas a<br>ver <span class="lima">acá</span></h1>
    <div class="abajo panel">
      <div class="fila"><span>Cada proyecto, desde la idea</span></div>
      <div class="fila"><span>Versiones nuevas y qué cambió</span></div>
      <div class="fila"><span>Cómo se hace por dentro</span></div>
      <div class="fila"><span>Betas para probar antes que nadie</span></div></div>''',
  "0-hola-3": f'''{labsmarca("3/3")}<h1 style="font-size:100px">El primero:<br><span class="lima">One</span></h1>
    <p class="texto">Para que nunca te falte uno para el fútbol. Encontrá partidos cerca, pedí tu puesto y armá el tuyo en segundos.</p>
    <div class="abajo"><span class="boton">Probala: link en la bio</span><p class="texto" style="font-size:30px">Beta gratis para Android.</p></div>''',
  # Cierre de año: solo lo que dice el git (sin números de usuarios). Sin número de versión, que cambia seguido.
  "5-cierre-2026": f'''{labsmarca("2026")}<h1 style="font-size:110px">Un año<br>armando <span class="lima">One</span></h1>
    <p class="texto">Con pausas, la verdad. Así fue, sin adornos.</p>
    <div class="abajo panel linea">
      <div class="fila"><span class="tenue">Fines de 2025</span><span>Arranca como una app de iPhone, para aprender Swift.</span></div>
      <div class="fila"><span class="tenue">Mayo</span><span>Empiezo a rehacerla para que ande también en Android.</span></div>
      <div class="fila"><span class="tenue">Diciembre</span><span>Sale la beta para Android.</span></div>
      <div class="fila"><span class="tenue">Lo que sigue</span><span>iPhone y salir en las tiendas.</span></div></div>
    <p class="texto" style="font-size:32px;margin-top:34px">Gracias a los que la están probando.</p>''',
}

SALIDA.mkdir(exist_ok=True)
for nombre, cuerpo in POSTS.items():
    if not nombre.startswith(SOLO): continue
    html = AQUI / f"{nombre}.html"
    html.write_text(f'<!DOCTYPE html><html lang="es"><head><meta charset="utf-8"><style>{ESTILO}</style></head><body><div class="hoja">{cuerpo}</div></body></html>')
    subprocess.run([CHROME, "--headless=new", "--hide-scrollbars", "--force-device-scale-factor=1",
                    f"--screenshot={SALIDA / (nombre + '.png')}", "--window-size=1080,1350", html.as_uri()],
                   check=True, capture_output=True)
    html.unlink()
    print("listo", nombre)

def sacar(nombre, cuerpo, ancho, alto, clase="labs"):
    if not nombre.startswith(SOLO): return
    html = AQUI / f"{nombre}.html"
    html.write_text(f'<!DOCTYPE html><html lang="es"><head><meta charset="utf-8"><style>{ESTILO}{LABS}body{{width:{ancho}px;height:{alto}px}}.hoja{{width:{ancho}px;height:{alto}px}}</style></head><body class="{clase}"><div class="hoja">{cuerpo}</div></body></html>')
    subprocess.run([CHROME, "--headless=new", "--hide-scrollbars", "--force-device-scale-factor=1",
                    f"--screenshot={SALIDA / (nombre + '.png')}", f"--window-size={ancho},{alto}", html.as_uri()],
                   check=True, capture_output=True)
    html.unlink()
    print("listo", nombre)

for nombre, cuerpo in POSTS_LABS.items():
    sacar(nombre, cuerpo, 1080, 1350)
# Foto de perfil: una U carbón con el punto lima, sobre crema. Instagram la recorta en círculo.
sacar("perfil-ucha-labs", '''<div style="position:absolute;inset:0;display:grid;place-items:center">
  <div style="position:relative;font-weight:900;font-size:620px;line-height:1;color:#17191B;letter-spacing:-20px;margin-top:-40px">U
  <i style="position:absolute;right:-70px;top:70px;width:120px;height:120px;border-radius:50%;background:#d8f34e;box-shadow:0 0 0 18px #17191B"></i></div></div>''', 1080, 1080)

# Vista previa del enlace de un partido en WhatsApp (1200x630).
sacar("enlace-partido", f'''<div style="display:flex;flex-direction:column;height:100%;justify-content:center;padding:0 30px">
  {marca()}<h1 style="font-size:120px;margin-top:40px">¿Te sumás<br>al <span class="lima">partido?</span></h1>
  <p class="texto" style="font-size:40px">Tocá el link, mirá qué puesto falta y pedí tu lugar.</p></div>''', 1200, 630, clase="")

# Historias de la versión 18 (1080x1920). Arriba y abajo queda lugar para la barra de Instagram,
# y cada una deja un hueco para el sticker que se pone a mano desde el teléfono (encuesta, link o preguntas).
HISTORIAS = {
  "4-historias-v18-1": f'''{marca()}<h1 style="font-size:150px;margin-top:110px">¿Cuántas<br>veces te<br>faltó <span class="lima">uno</span><br>este mes?</h1>
    <div class="abajo" style="position:relative;height:120px">
      <div class="pin" style="left:610px;top:40px"></div><div class="globo" style="left:660px;top:-16px">Falta 1</div></div>''',
  "4-historias-v18-2": f'''{marca("Versión 18")}<h1 style="font-size:112px;margin-top:70px">El partido,<br>por <span class="lima">WhatsApp</span></h1>
    <p class="texto">Tocás Compartir y el link dice qué puesto falta. Lo abren y piden lugar ahí mismo.</p>
    <div style="margin-top:56px;display:flex;justify-content:center">{pagina()}</div>''',
  "4-historias-v18-3": f'''{marca()}<h1 style="font-size:104px;margin-top:70px">¿Qué le<br>sumarías a<br>tu <span class="lima">tarjeta?</span></h1>
    <div style="display:flex;flex-direction:column;align-items:center;margin-top:56px">{tarjeta(0.42, 3)}
      <p class="tenue" style="font-size:24px;margin-top:26px">Tarjeta de ejemplo</p></div>
    <p class="texto" style="font-size:32px;margin-top:auto">Si ya tenés One: Perfil → Ver mi tarjeta de jugador.</p>''',
  # Placa final del reel.
  "4-reel-v18-cierre": f'''<div style="margin:auto 0;display:flex;flex-direction:column;align-items:center;text-align:center">
    <img src="icono.png" style="width:210px;height:210px;border-radius:48px">
    <h1 style="font-size:180px;margin-top:40px">One</h1>
    <p class="texto" style="margin-top:24px">Para que nunca te falte uno.<br>Beta gratis para Android.</p>
    <span class="boton" style="margin-top:60px">Link en la bio</span>
    <div style="margin-top:90px">{insignia(76)}</div>
    <p class="tenue" style="font-size:32px;margin-top:22px">para los que entran ahora</p></div>''',
  # Historias de las versiones 19 y 20: encuesta (la lista de siempre), avance (falta uno cerca) y pregunta (la zona).
  "6-historias-v20-1": f'''{marca()}<h1 style="font-size:132px;margin-top:100px">¿Quién arma<br>el de todas<br>las <span class="lima">semanas?</span></h1>
    <div class="abajo">{lista_grupo()}</div>''',
  # Avance: primero lo que se prende (captura real) y después el aviso que llega. El sticker de link va abajo del aviso.
  "6-historias-v20-2": f'''{marca("Versión 20")}<h1 style="font-size:112px;margin-top:60px">Te avisamos<br>si falta <span class="lima">uno<br>cerca</span></h1>
    <p class="rotulo" style="margin-top:56px">LO PRENDÉS EN CONFIGURAR</p>{recorte("v20-avisos.png", suelto=True)}
    <p class="rotulo" style="margin-top:40px">Y CUANDO A ALGUIEN DE TU ZONA LE FALTA UNO</p>{noti("Falta 1 arquero cerca", "Fútbol 5 en La Canchita, mar 29/12 21:00. Tocá para pedir tu lugar.", 908)}
    <p class="tenue abajo" style="font-size:30px">Por ahora, solo en Android.</p>''',
  # Pregunta: dónde juegan, para elegir la zona por la que arrancar. La captura tiene partidos de prueba y lo dice.
  "6-historias-v20-3": f'''{marca()}<h1 style="font-size:116px;margin-top:70px">¿Dónde <span class="lima">jugás?</span></h1>
    <p class="texto parejo" style="font-size:36px">Quiero llenar el mapa de a una zona, así siempre hay partido cerca. Contame barrio o ciudad.</p>
    <div class="abajo" style="display:flex;flex-direction:column;align-items:center">{recorte("v20-mapa.png", "440px")}
      <p class="credito">Captura de la app con partidos de prueba<br>Mapa: OpenFreeMap · © OpenStreetMap</p></div>''',
  # Portada del reel "Se bajó el arquero" (lo importante, en el medio: la grilla del perfil la recorta a 3:4).
  "6-reel-v20-portada": f'''<div style="margin:auto 0">{marca()}<h1 style="font-size:150px;margin-top:60px">Se bajó<br>el <span class="lima">arquero</span></h1>
    <p class="texto parejo" style="margin-top:30px">Un toque y les avisás a los que juegan cerca de la cancha.</p>
    <div style="margin-top:64px">{noti("Falta 1 arquero cerca", "Fútbol 5 en La Canchita, mar 5/1 21:00. Tocá para pedir tu lugar.", 908)}</div></div>''',
  # Historia: link a la prueba de Play (el sticker de link va en el hueco de abajo).
  "7-historia-play": f'''{marca("Google Play")}<h1 style="font-size:130px;margin-top:110px">Faltan<br><span class="lima">testers</span><br>en Play</h1>
    <p class="texto parejo">Tenés Android y jugás con amigos: entrá en 3 toques y quedate 14 días.</p>
    <p class="tenue abajo" style="font-size:34px;text-align:center">uchalabs.pages.dev/probar</p>''',
}
for nombre, cuerpo in HISTORIAS.items():
    sacar(nombre, f'<div class="historia">{cuerpo}</div>', 1080, 1920, clase="")

# Post 8: carrusel de la versión 31 (alquilar jugador, calificar compañeros, chats, Google Play).
ESTILO += """
.naranja { display: inline-block; background: #ff8a3d; color: #2a1405; font-weight: 800; font-size: 28px; padding: 8px 22px; border-radius: 99px; }
.nota { display: grid; grid-template-columns: 230px 1fr 90px; align-items: center; gap: 24px; font-size: 34px; padding: 14px 0; }
.barra { height: 18px; border-radius: 99px; background: #0e3b2a; overflow: hidden; }
.barra i { display: block; height: 100%; background: #d8f34e; border-radius: 99px; }
.buscador { background: #0e3b2a; border: 2px solid #3b7259; border-radius: 16px; padding: 18px 24px; font-size: 30px; color: #c9ded3; margin-bottom: 14px; }
.seccion { display: flex; justify-content: space-between; font-size: 36px; font-weight: 800; padding: 20px 0; }
.seccion + .seccion { border-top: 2px solid #3b7259; }
"""
def partido_alquiler():
    return '''<div class="panel"><div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:40px">Fútbol 5 · hoy 21:00</b><span class="naranja">Alquiler</span></div>
      <p class="tenue" style="font-size:30px;margin-top:10px">Falta 1 · El organizador paga $3000</p>
      <span class="boton" style="display:block;text-align:center;margin-top:26px;font-size:34px">Pedir lugar como alquilado</span></div>'''
def notas():
    filas = [("Ataque", 8), ("Defensa", 6.5), ("Pase", 7.5), ("Físico", 7), ("Actitud", 9.5)]
    return '<div class="panel">' + "".join(
        f'<div class="nota"><span>{n}</span><div class="barra"><i style="width:{v*10}%"></i></div><b class="lima" style="text-align:right">{str(v).replace(".", ",")}</b></div>'
        for n, v in filas) + '</div>'
def chats():
    return '''<div class="panel"><div class="buscador">Buscar chats</div>
      <div class="seccion"><span>Partidos</span><span class="tenue">−</span></div>
      <div class="seccion"><span>Grupos</span><span class="tenue">+</span></div>
      <div class="seccion"><span>Amigos</span><span class="tenue">+</span></div></div>'''
POSTS8 = {
  "8-novedades-v31-1": f'''{marca("Versión 31 · 1/5")}<h1 style="font-size:124px;margin-top:90px">¿Te falta<br>uno a último<br><span class="lima">momento?</span></h1>
    <p class="texto parejo">Ahora podés ofrecer un pago para que venga un reemplazo. Y además: calificaciones y chats más ordenados.</p>
    <div class="abajo"><span class="boton">Deslizá →</span></div>''',
  "8-novedades-v31-2": f'''{marca("2/5")}<h1 style="font-size:110px">Alquilá un<br><span class="lima">jugador</span></h1>
    <p class="texto parejo" style="font-size:34px">En las últimas 24 h antes del partido, el organizador ofrece un pago. El jugador pide lugar como alquilado, el organizador acepta y le paga directo.</p>
    <div class="abajo">{partido_alquiler()}<p class="tenue" style="font-size:28px;margin-top:22px">One nunca toca la plata. En Buscar: filtro "Pagan por jugar".</p></div>''',
  "8-novedades-v31-3": f'''{marca("3/5")}<h1 style="font-size:110px">¿Querés<br><span class="lima">cobrar</span> por<br>jugar?</h1>
    <p class="texto parejo">Cargá tu alias y prendé "Disponible para reemplazos".</p>
    <div class="abajo panel"><div class="fila"><span>Configurar → Cobrar alquileres</span></div>
      <div class="fila"><span>Disponible para reemplazos</span><span class="chip si" style="margin:0">Sí</span></div></div>''',
  "8-novedades-v31-4": f'''{marca("4/5")}<h1 style="font-size:104px">Calificá a tus<br><span class="lima">compañeros</span></h1>
    <p class="texto parejo" style="font-size:33px">Hasta 48 h después del partido. Del 1 al 10, anónimo. Tu nota sale en el perfil con 3 calificaciones o más.</p>
    <div class="abajo">{notas()}<div style="margin-top:22px"><span class="chip si">Re buena onda</span><span class="chip">Siempre puntual</span><span class="chip">Crack</span></div></div>''',
  "8-novedades-v31-5": f'''{marca("5/5")}<h1 style="font-size:104px">Chats más<br><span class="lima">ordenados</span></h1>
    <p class="texto parejo" style="font-size:33px">Buscador y secciones que se pliegan.</p>
    <div style="margin-top:36px">{chats()}</div>
    <div class="abajo" style="display:flex;align-items:center;gap:30px"><span class="boton" style="flex:none">Link en la bio</span>
      <p class="tenue parejo" style="font-size:28px;line-height:1.3">Ya está en Google Play, en prueba cerrada. Solo Android.</p></div>''',
}
for nombre, cuerpo in POSTS8.items():
    sacar(nombre, cuerpo, 1080, 1350, clase="")

# Reel 8: láminas verticales (1080x1920) para animar con fuente/reel8.sh.
REEL8 = {
  "8-reel-1": f'''{marca()}<h1 style="font-size:170px;margin-top:180px">¿Te falta<br>uno para<br>el <span class="lima">5?</span></h1>''',
  "8-reel-2": f'''{marca()}<h1 style="font-size:130px;margin-top:120px">Armá el<br><span class="lima">partido</span></h1>
    <p class="texto parejo">Elegí cancha, día y qué puestos faltan.</p><div class="abajo">{cancha(2)}</div>''',
  "8-reel-3": f'''{marca()}<h1 style="font-size:130px;margin-top:120px">O sumate<br>a uno <span class="lima">cerca</span></h1>
    <p class="texto parejo">Buscá en el mapa y pedí tu lugar.</p><div class="abajo">{mapa()}</div>''',
  "8-reel-4": f'''{marca("Nuevo")}<h1 style="font-size:130px;margin-top:120px">¿Último<br>momento?<br><span class="lima">Alquilá</span></h1>
    <p class="texto parejo">Ofrecé un pago y viene un reemplazo. Le pagás directo.</p><div class="abajo">{partido_alquiler()}</div>''',
  "8-reel-5": f'''{marca("Nuevo")}<h1 style="font-size:120px;margin-top:120px">Calificá a tus<br><span class="lima">compañeros</span></h1>
    <p class="texto parejo">Anónimo, después del partido.</p><div class="abajo">{notas()}</div>''',
  "8-reel-6": f'''<div style="margin:auto 0;display:flex;flex-direction:column;align-items:center;text-align:center">
    <img src="icono.png" style="width:220px;height:220px;border-radius:50px"><h1 style="font-size:180px;margin-top:40px">One</h1>
    <p class="texto" style="margin-top:20px">Para que nunca te falte uno.</p>
    <h1 style="font-size:96px;margin-top:70px">Bajala en<br><span class="lima">Google Play</span></h1>
    <span class="boton" style="margin-top:56px">Link en la bio</span></div>''',
}
for nombre, cuerpo in REEL8.items():
    sacar(nombre, f'<div class="historia">{cuerpo}</div>', 1080, 1920, clase="")

# Versión 34: torneos con semis, final y campeón. Equipos y resultados de ejemplo.
def llave(final=True):
    def cruce(etq, a, b, ga, gb, pen=""):
        ca, cb = ("lima", "tenue") if ga > gb or pen.startswith("a") else ("tenue", "lima")
        p = f'<p class="tenue" style="font-size:24px;margin:8px 0 0">Penales {pen[1:]}</p>' if pen else ""
        return (f'<div class="panel" style="padding:22px 28px;margin-bottom:16px"><div class="tenue" style="font-size:24px">{etq}</div>'
                f'<div class="fila"><span class="{ca}">{a}</span><b>{ga}</b></div><div class="fila"><span class="{cb}">{b}</span><b>{gb}</b></div>{p}</div>')
    s = cruce("Semi · 1° vs 4°", "Los Pibes", "La Scaloneta", 3, 1) + cruce("Semi · 2° vs 3°", "Atlético Martes", "Villa Pelota", 2, 2, "a4-3")
    if final:
        s += cruce("Final", "Los Pibes", "Atlético Martes", 1, 2)
    return s
POSTS9 = {
  "9-torneos-v34-1": f'''{marca("Versión 34 · 1/4")}<h1 style="font-size:132px;margin-top:90px">Ahora el<br>torneo tiene<br><span class="lima">campeón</span></h1>
    <p class="texto parejo">Termina la liga y se juegan semis y final. Con los resultados de verdad.</p>
    <div class="abajo"><span class="boton">Deslizá →</span></div>''',
  "9-torneos-v34-2": f'''{marca("2/4")}<h1 style="font-size:110px">Semis:<br>1° vs 4°,<br><span class="lima">2° vs 3°</span></h1>
    <p class="texto parejo" style="font-size:34px">Cuando termina la liga, el organizador arma la fase final. La final se arma sola con los ganadores.</p>
    <div class="abajo">{llave(False)}</div>''',
  "9-torneos-v34-3": f'''{marca("3/4")}<h1 style="font-size:110px">Acá no hay<br><span class="lima">empate</span></h1>
    <p class="texto parejo" style="font-size:34px">En la fase final, si terminan iguales, se cargan los penales y pasa el que ganó.</p>
    <div class="abajo">{llave()}</div>''',
  "9-torneos-v34-4": f'''{marca("4/4")}<h1 style="font-size:110px">El campeón,<br><span class="lima">arriba de todo</span></h1>
    <div class="panel" style="margin-top:50px;text-align:center;padding:50px"><div class="tenue" style="font-size:30px">CAMPEÓN</div>
      <div style="font-size:84px;font-weight:900" class="lima">Atlético Martes</div><p class="tenue" style="font-size:28px">Ganó la final 2 a 1</p></div>
    <div class="abajo" style="display:flex;align-items:center;gap:30px"><span class="boton" style="flex:none">Link en la bio</span>
      <p class="tenue parejo" style="font-size:28px;line-height:1.3">Prueba cerrada en Google Play. Si tenés Android y jugás con amigos, anotate.</p></div>''',
}
for nombre, cuerpo in POSTS9.items():
    sacar(nombre, cuerpo, 1080, 1350, clase="")

# Versión 42: feed de amigos, votación en el chat, jugadores cerca. Capturas del modo demo (-demoNovedades), datos inventados.
POSTS42 = {
  "42-novedades-1": f'''{marca("Versión 42 · 1/4")}<h1 style="font-size:124px;margin-top:90px">One se puso<br><span class="lima">más social</span></h1>
    <p class="texto parejo">Feed de amigos, votar el día en el grupo, fotos del partido y gente cerca cuando falta uno.</p>
    <div class="abajo"><span class="boton">Deslizá →</span></div>''',
  "42-novedades-2": f'''{marca("2/4")}<h1 style="font-size:100px">Mirá qué<br>hacen <span class="lima">tus amigos</span></h1>
    <p class="texto parejo" style="font-size:32px">Quién armó partido, quién se sumó, quién ganó un logro. Y reaccionás.</p>
    <div class="abajo">{recorte("v42-feed.png", "100%", True)}</div>''',
  "42-novedades-3": f'''{marca("3/4")}<h1 style="font-size:100px">¿Qué día<br>jugamos? <span class="lima">Votá</span></h1>
    <p class="texto parejo" style="font-size:32px">La votación queda fija arriba del chat del grupo. Cuando pasa el horario, se cierra sola. El que la armó crea el partido con un toque.</p>
    <div class="abajo">{recorte("v42-votacion.png", "100%", True)}</div>''',
  "42-novedades-4": f'''{marca("4/4")}<h1 style="font-size:100px">¿Falta uno?<br><span class="lima">Hay gente cerca</span></h1>
    <p class="texto parejo" style="font-size:30px">Invitá a los que juegan de lo que te falta. Y después, las fotos del partido quedan en el partido.</p>
    <div class="abajo">{recorte("v42-cerca.png", "88%", True)}
    <p class="tenue parejo" style="font-size:26px;margin-top:20px">Prueba cerrada en Google Play · Link en la bio</p></div>''',
}
for nombre, cuerpo in POSTS42.items():
    sacar(nombre, cuerpo, 1080, 1350, clase="")

# Votación de día y hora en el chat del grupo (capturas del modo demo, datos inventados).
POSTS43 = {
  "43-votacion-1": f'''{marca("1/3")}<h1 style="font-size:120px;margin-top:90px">¿Martes o<br>jueves?<br><span class="lima">Se vota.</span></h1>
    <p class="texto parejo">Se terminó el chat de 200 mensajes para elegir un día.</p>
    <div class="abajo"><span class="boton">Deslizá →</span></div>''',
  "43-votacion-2": f'''{marca("2/3")}<h1 style="font-size:96px">Fija arriba<br>del <span class="lima">chat del grupo</span></h1>
    <p class="texto parejo" style="font-size:32px">Armás la votación con 2 a 4 horarios. Queda arriba de todo, no se pierde entre los mensajes, y cada uno vota.</p>
    <div class="abajo">{recorte("v42-votacion.png", "100%", True)}</div>''',
  "43-votacion-3": f'''{marca("3/3")}<h1 style="font-size:96px">Gana uno.<br><span class="lima">Partido armado.</span></h1>
    <p class="texto parejo" style="font-size:32px">El que la creó arma el partido con el horario ganador en un toque. Cuando la cierra, a todos les llega el aviso con lo que ganó. Y si pasa el horario, se cierra sola.</p>
    <div class="abajo" style="display:flex;align-items:center;gap:30px"><span class="boton" style="flex:none">Link en la bio</span>
      <p class="tenue parejo" style="font-size:28px;line-height:1.3">Prueba cerrada en Google Play. Si tenés Android y jugás con amigos, anotate.</p></div>''',
}
for nombre, cuerpo in POSTS43.items():
    sacar(nombre, cuerpo, 1080, 1350, clase="")

POSTS44 = {
  "44-grupo-1": f'''{marca("1/3")}<h1 style="font-size:116px;margin-top:90px">Tu grupo de<br>WhatsApp,<br><span class="lima">en un link.</span></h1>
    <p class="texto parejo">Nada de agregar a los 10 de a uno.</p>
    <div class="abajo"><span class="boton">Deslizá →</span></div>''',
  "44-grupo-2": f'''{marca("2/3")}<h1 style="font-size:92px">Lo mandás.<br><span class="lima">Entran solos.</span></h1>
    <p class="texto parejo" style="font-size:32px">El que armó el grupo toca <b>Invitar por link</b> y lo pega en el WhatsApp. Cada uno lo toca y queda adentro.</p>
    <div class="abajo"><div style="background:#1f2c34;border-radius:28px;padding:34px;margin-top:20px;font-size:34px;line-height:1.35">
      <div style="color:#8fd18a;font-weight:700;font-size:28px">Fulbito de los martes 👥</div>
      <div style="background:#005c4b;border-radius:20px;padding:24px;margin-top:16px">Sumate a <b>Los Pibes</b> en One:<br><span style="color:#53bdeb">uchalabs.pages.dev/g/K7QW2M9XPA</span></div>
      <div style="color:#8696a0;font-size:26px;margin-top:14px">Nico, Bruno, Lucía y 7 más entraron ✓✓</div></div></div>''',
  "44-grupo-3": f'''{marca("3/3")}<h1 style="font-size:96px">Y ya tienen<br><span class="lima">todo junto.</span></h1>
    <p class="texto parejo" style="font-size:32px">Partidos del grupo, votación del día fija arriba del chat, fotos de cada partido e historial. Si alguno no tiene la app, el link le explica cómo bajarla.</p>
    <div class="abajo" style="display:flex;align-items:center;gap:30px"><span class="boton" style="flex:none">Link en la bio</span>
      <p class="tenue parejo" style="font-size:28px;line-height:1.3">Prueba cerrada en Google Play. Si tenés Android y jugás con amigos, anotate.</p></div>''',
}
for nombre, cuerpo in POSTS44.items():
    sacar(nombre, cuerpo, 1080, 1350, clase="")

# Versión 46: el widget de Android que cambia según el momento.
def widget(fondo, borde, cuerpo):
    return f'''<div style="background:{fondo};border:4px solid {borde};border-radius:44px;padding:40px 44px;width:860px;margin:0 auto;box-shadow:0 30px 80px rgba(0,0,0,.45);font-size:34px">{cuerpo}</div>'''
def puntitos(llenos, total):
    return "".join(f'<i style="display:inline-block;width:38px;height:38px;border-radius:50%;margin-right:12px;background:{"#d8f34e" if i < llenos else "transparent"};border:4px solid #d8f34e"></i>' for i in range(total))
W_PARTIDO = widget("#15503a", "#15503a", f'''<div class="tenue" style="font-size:28px;font-weight:700">ONE · HOY 21:00 · ☀️ 18°</div>
  <div style="font-size:52px;font-weight:900;margin-top:10px">La Canchita</div>
  <div style="font-size:84px;font-weight:900;color:#d8f34e;margin-top:6px">02:14:37</div>
  <div style="margin-top:18px">{puntitos(8, 10)}</div><div class="tenue" style="margin-top:12px">Faltan 2</div>''')
W_URGENTE = widget("#e8792b", "#e8792b", f'''<div style="font-size:28px;font-weight:800">ONE · EN 1 H 40 MIN</div>
  <div style="font-size:52px;font-weight:900;margin-top:10px">Faltan 2 para jugar</div>
  <div style="margin-top:18px">{puntitos(8, 10).replace("#d8f34e", "#fff")}</div>
  <div style="margin-top:26px"><span style="background:#0a2c1f;color:#fff;font-weight:800;padding:18px 32px;border-radius:18px">Pedir refuerzo</span></div>''')
W_DESPUES = widget("#15503a", "#d8f34e", '''<div class="tenue" style="font-size:28px;font-weight:700">ONE · RECIÉN JUGADO</div>
  <div style="font-size:52px;font-weight:900;margin-top:10px">¿Quién fue la figura?</div>
  <div class="tenue" style="margin-top:8px">La Canchita · 10 jugadores</div>
  <div style="margin-top:26px"><span class="boton" style="font-size:32px;padding:18px 32px">Votar figura</span></div>''')
W_VOTA = widget("#15503a", "#15503a", '''<div class="tenue" style="font-size:28px;font-weight:700">ONE · LOS PIBES</div>
  <div style="font-size:48px;font-weight:900;margin-top:10px">¿Cuándo jugamos?</div>
  <div class="fila"><span>Jueves 21 h</span><b class="lima">6 votos</b></div>
  <div class="fila"><span>Viernes 20 h</span><b>3 votos</b></div>
  <div style="margin-top:18px"><span class="boton" style="font-size:32px;padding:18px 32px">Votar</span></div>''')
W_CERCA = widget("#15503a", "#15503a", '''<div class="tenue" style="font-size:28px;font-weight:700">ONE · CERCA TUYO</div>
  <div style="font-size:52px;font-weight:900;margin-top:10px">Mañana 20:00 · a 1,2 km</div>
  <div class="tenue" style="margin-top:8px">Fútbol 5 · falta 1 arquero</div>
  <div style="margin-top:26px"><span class="boton" style="font-size:32px;padding:18px 32px">Ver</span></div>''')
POSTS46 = {
  "46-widget-1": f'''{marca("1/4")}<h1 style="font-size:104px;margin-top:70px">Tu pantalla<br>sabe <span class="lima">cuándo<br>jugás.</span></h1>
    <p class="texto parejo" style="font-size:34px">El widget de One en Android cambia solo según el momento.</p>
    <div class="abajo">{W_PARTIDO}</div>''',
  "46-widget-2": f'''{marca("2/4")}<h1 style="font-size:88px">Si faltan<br><span class="lima">y es ya,</span> avisa.</h1>
    <p class="texto parejo" style="font-size:32px">Cuenta regresiva, un puntito por jugador y, si a menos de 3 horas sigue faltando gente, se pone naranja.</p>
    <div class="abajo">{W_URGENTE}</div>''',
  "46-widget-3": f'''{marca("3/4")}<h1 style="font-size:88px">Después,<br><span class="lima">la figura.</span></h1>
    <p class="texto parejo" style="font-size:32px">Terminó el partido y te pide el voto. Y si el grupo está votando, votás desde ahí.</p>
    <div class="abajo" style="display:flex;flex-direction:column;gap:30px">{W_DESPUES}{W_VOTA}</div>''',
  "46-widget-4": f'''{marca("4/4")}<h1 style="font-size:88px">¿Sin partido?<br><span class="lima">Te busca uno.</span></h1>
    <p class="texto parejo" style="font-size:32px">Si no tenés nada armado, te muestra el partido más cerca que necesita gente.</p>
    <div style="margin-top:50px">{W_CERCA}</div>
    <div class="abajo" style="display:flex;align-items:center;gap:30px"><span class="boton" style="flex:none">Link en la bio</span>
      <p class="tenue parejo" style="font-size:28px;line-height:1.3">Prueba cerrada en Google Play. Si tenés Android, anotate.</p></div>''',
}
for nombre, cuerpo in POSTS46.items():
    sacar(nombre, cuerpo, 1080, 1350, clase="")

# Novedades v47-48: canchas con teléfono y precio, widget con racha y a elección.
def cancha_tarjeta(nombre, precio, cuando):
    return f'''<div style="background:#15503a;border-radius:36px;padding:34px 40px;width:860px;margin:0 auto 26px;font-size:32px;box-shadow:0 20px 60px rgba(0,0,0,.35)">
  <div style="font-size:46px;font-weight:900">{nombre}</div>
  <div style="font-size:54px;font-weight:900;color:#d8f34e;margin-top:6px">{precio}</div>
  <div class="tenue" style="font-size:26px;margin-top:4px">Dato de la comunidad · {cuando}</div>
  <div style="display:flex;gap:16px;margin-top:22px"><span class="boton" style="font-size:30px;padding:16px 28px">WhatsApp</span><span style="border:3px solid #d8f34e;color:#d8f34e;border-radius:22px;font-size:30px;padding:13px 28px;font-weight:800">Llamar</span></div></div>'''
W_RACHA = widget("#15503a", "#15503a", '''<div class="tenue" style="font-size:28px;font-weight:700">🔥 TU RACHA</div>
  <div style="font-size:96px;font-weight:900;color:#d8f34e;margin-top:6px">4 semanas</div>
  <div style="margin-top:6px">Esta semana todavía no jugaste</div><div class="tenue" style="margin-top:8px">Mejor: 6 · 23 partidos</div>
  <div style="margin-top:24px"><span style="background:#ff9f43;color:#0a2c1f;border-radius:22px;font-size:32px;padding:18px 32px;font-weight:800">Buscar partido</span></div>''')
POSTS48 = {
  "48-nov-1": f'''{marca("1/4")}<h1 style="font-size:110px;margin-top:90px">Lo nuevo<br><span class="lima">en One</span> ⚽</h1>
    <p class="texto parejo" style="font-size:36px">Dos cosas que pidieron y ya están en la app. Deslizá 👉</p>
    <div class="abajo" style="display:flex;flex-direction:column;gap:28px">
      <div style="background:#15503a;border-radius:36px;padding:36px 44px;font-size:48px;font-weight:900">📞 Canchas con <span class="lima">precio y WhatsApp</span></div>
      <div style="background:#15503a;border-radius:36px;padding:36px 44px;font-size:48px;font-weight:900">🔥 Tu racha <span class="lima">en el widget</span></div></div>''',
  "48-nov-2": f'''{marca("2/4")}<h1 style="font-size:84px">¿Cuánto sale<br><span class="lima">la cancha?</span></h1>
    <p class="texto parejo" style="font-size:32px">En Canchas ves el precio por hora y escribís por WhatsApp con un toque. ¿Sabés el dato de una? Lo cargás y lo ven todos.</p>
    <div class="abajo">{cancha_tarjeta("La Canchita", "$ 30.000 la hora", "hace 2 días")}{cancha_tarjeta("Complejo Belgrano", "$ 42.000 la hora", "hace 1 semana")}</div>''',
  "48-nov-3": f'''{marca("3/4")}<h1 style="font-size:84px">Tu racha,<br><span class="lima">en la pantalla.</span></h1>
    <p class="texto parejo" style="font-size:32px">Elegí qué muestra el widget: automático, tu racha de semanas jugando o partidos cerca. Si tenés partido en 24 h, aparece igual.</p>
    <div class="abajo">{W_RACHA}</div>''',
  "48-nov-4": f'''{marca("4/4")}<h1 style="font-size:92px">¿Qué le<br><span class="lima">agregarías?</span></h1>
    <p class="texto parejo" style="font-size:34px">One se arma con lo que pide la gente que juega. Contanos en los comentarios 👇</p>
    <div style="margin-top:50px;display:flex;flex-direction:column;gap:22px;font-size:40px;font-weight:800">
      <div style="background:#15503a;border-radius:30px;padding:28px 36px">🏆 Liga del grupo</div><div style="background:#15503a;border-radius:30px;padding:28px 36px">📊 Mis estadísticas</div><div style="background:#15503a;border-radius:30px;padding:28px 36px">💬 Otra cosa: comentala</div></div>
    <div class="abajo" style="display:flex;align-items:center;gap:30px"><span class="boton" style="flex:none">Link en la bio</span>
      <p class="tenue parejo" style="font-size:28px;line-height:1.3">Gratis. Prueba en Google Play: si tenés Android, anotate.</p></div>''',
}
for nombre, cuerpo in POSTS48.items():
    sacar(nombre, cuerpo, 1080, 1350, clase="")

# Día 1: Propósitos futboleros 2027.
def proposito(n, emoji, texto, ayuda):
    return f'''{marca(f"{n}/6")}<div style="font-size:190px;margin-top:60px">{emoji}</div>
    <h1 style="font-size:96px;margin-top:20px">{texto}</h1>
    <div class="abajo" style="background:#15503a;border-radius:36px;padding:34px 44px;font-size:36px"><span class="lima" style="font-weight:900">Con One:</span> {ayuda}</div>'''
POSTSD1 = {
  "d1-prop-1": f'''{marca("1/6")}<h1 style="font-size:120px;margin-top:110px">Propósitos<br><span class="lima">futboleros</span><br>2027 ⚽</h1>
    <p class="texto parejo" style="font-size:38px">Sin humo. ¿Cuál vas a cumplir? Deslizá 👉</p>
    <div class="abajo" style="display:flex;flex-direction:column;gap:20px;font-size:42px;font-weight:800"><div style="background:#15503a;border-radius:28px;padding:24px 34px">⬜ Jugar todas las semanas</div><div style="background:#15503a;border-radius:28px;padding:24px 34px">⬜ No bajarme a último momento</div><div style="background:#15503a;border-radius:28px;padding:24px 34px">⬜ Pagar la cancha el mismo día</div><div style="background:#15503a;border-radius:28px;padding:24px 34px">⬜ Ir al arco un tiempo</div></div>''',
  "d1-prop-2": proposito(2, "🔥", 'Jugar <span class="lima">todas las semanas</span>', "tu racha de semanas seguidas, y un aviso el jueves si todavía no jugaste."),
  "d1-prop-3": proposito(3, "🙅", 'No bajarme a <span class="lima">último momento</span>', "si te bajás, entra solo el primero de la lista de espera. Nadie queda colgado."),
  "d1-prop-4": proposito(4, "💸", 'Pagar la cancha <span class="lima">el mismo día</span>', "el alias para pagar está en el partido y el organizador ve quién debe."),
  "d1-prop-5": proposito(5, "🧤", 'Ir al arco <span class="lima">aunque sea un tiempo</span>', "pedís lugar de arquero y los equipos salen parejos solos."),
  "d1-prop-6": f'''{marca("6/6")}<h1 style="font-size:96px;margin-top:90px">¿Cuál ya sabés<br><span class="lima">que no cumplís?</span> 😂</h1>
    <p class="texto parejo" style="font-size:36px">Etiquetá al que se baja siempre. Y empezá el año jugando.</p>
    <div class="abajo" style="display:flex;align-items:center;gap:30px"><span class="boton" style="flex:none">Link en la bio</span>
      <p class="tenue parejo" style="font-size:28px;line-height:1.3">One es gratis. Prueba en Google Play: si tenés Android, anotate.</p></div>''',
}
for nombre, cuerpo in POSTSD1.items():
    sacar(nombre, cuerpo, 1080, 1350, clase="")
