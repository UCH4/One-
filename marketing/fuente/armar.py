# Arma los posts de Instagram de One: HTML con los colores de la app -> PNG de 1080x1350.
# Uso: python3 marketing/fuente/armar.py
import os, subprocess, pathlib
AQUI = pathlib.Path(__file__).resolve().parent
SALIDA = AQUI.parent / "posts"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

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
}

SALIDA.mkdir(exist_ok=True)
for nombre, cuerpo in POSTS.items():
    html = AQUI / f"{nombre}.html"
    html.write_text(f'<!DOCTYPE html><html lang="es"><head><meta charset="utf-8"><style>{ESTILO}</style></head><body><div class="hoja">{cuerpo}</div></body></html>')
    subprocess.run([CHROME, "--headless=new", "--hide-scrollbars", "--force-device-scale-factor=1",
                    f"--screenshot={SALIDA / (nombre + '.png')}", "--window-size=1080,1350", html.as_uri()],
                   check=True, capture_output=True)
    html.unlink()
    print("listo", nombre)

def sacar(nombre, cuerpo, ancho, alto, clase="labs"):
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
