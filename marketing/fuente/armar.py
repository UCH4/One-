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
        <div class="rep">Siempre cumple</div><div class="pie">One · @uchalabs</div></div></div>'''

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
}
for nombre, cuerpo in HISTORIAS.items():
    sacar(nombre, f'<div class="historia">{cuerpo}</div>', 1080, 1920, clase="")
