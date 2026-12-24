# Arma las imágenes de la ficha de Google Play a partir de capturas reales de la app (modo demo).
# Uso: python3 marketing/fuente/play.py   -> deja todo en docs/play/
#   capturas 1080x1920, imagen destacada 1024x500 e ícono 512x512.
import pathlib, subprocess
from PIL import Image

AQUI = pathlib.Path(__file__).resolve().parent
SALIDA = AQUI.parent.parent / "docs" / "play"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

ESTILO = """
* { box-sizing: border-box; margin: 0; padding: 0; }
body { overflow: hidden; color: #fff; font-family: -apple-system, "SF Pro Display", "Helvetica Neue", sans-serif;
  background: radial-gradient(120% 70% at 50% 0%, #17573e 0%, #0e3b2a 55%, #0a2c1f 100%); }
.lima { color: #d8f34e; }
.hoja { position: relative; width: 1080px; height: 1920px; padding: 110px 90px 0; text-align: center; }
h1 { font-weight: 900; font-size: 96px; line-height: 1.0; letter-spacing: -2px; }
p { font-size: 42px; line-height: 1.3; color: #c9ded3; margin: 30px auto 0; max-width: 860px; }
.tel { position: absolute; left: 110px; top: 560px; width: 860px; height: 1460px; overflow: hidden;
  border-radius: 56px; border: 10px solid #1f2622; background: #0e3b2a; box-shadow: 0 40px 110px rgba(0,0,0,.55); }
.tel img { display: block; width: 100%; }
"""

# nombre, captura, título, texto, desde qué altura de la captura se muestra (px de la captura original).
CAPTURAS = [
  ("1-mapa", "v26-mapa.png", 'Partidos <span class="lima">cerca</span>', "En el mapa: qué falta, a qué hora y a cuántas cuadras.", 0),
  ("2-partido", "v26-partido.png", 'Pedí tu <span class="lima">lugar</span>', "Cancha, horario, nivel y hasta el pronóstico del tiempo.", 0),
  ("3-crear", "v26-crear.png", 'Armá tu <span class="lima">partido</span>', "Publicalo en un minuto y mandalo al grupo de WhatsApp.", 0),
  ("4-carta", "v26-carta.png", 'Tu carta de <span class="lima">jugador</span>', "Con tus partidos, tu nivel y tu reputación. Compartila en historias.", 256),
  ("5-logros", "v26-logros.png", 'Sumá <span class="lima">logros</span>', "Cada partido cuenta: completá los anillos y subí de nivel.", 256),
  ("6-equipo", "v26-ranking.png", 'El equipo de la <span class="lima">semana</span>', "Los que más jugaron en tu barrio, para compartir.", 0),
  ("7-canchas", "v26-canchas.png", 'Las canchas de tu <span class="lima">zona</span>', "Dónde se juega cerca, con los partidos de cada una.", 256),
]

def sacar(nombre, cuerpo, ancho, alto):
    html = AQUI / f"{nombre}.html"
    html.write_text(f'<!DOCTYPE html><html lang="es"><head><meta charset="utf-8"><style>{ESTILO}body{{width:{ancho}px;height:{alto}px}}</style></head><body>{cuerpo}</body></html>')
    destino = SALIDA / f"{nombre}.png"
    subprocess.run([CHROME, "--headless=new", "--hide-scrollbars", "--force-device-scale-factor=1",
                    f"--screenshot={destino}", f"--window-size={ancho},{alto}", html.as_uri()], check=True, capture_output=True)
    html.unlink()
    # Play no acepta transparencia en las capturas ni en la imagen destacada.
    Image.open(destino).convert("RGB").save(destino, optimize=True)
    print("listo", destino.name)

SALIDA.mkdir(parents=True, exist_ok=True)
for nombre, captura, titulo, texto, desde in CAPTURAS:
    escala = 840 / 1080
    sacar(nombre, f'''<div class="hoja"><h1>{titulo}</h1><p>{texto}</p>
      <div class="tel"><img src="capturas/{captura}" style="margin-top:-{desde * escala:.0f}px"></div></div>''', 1080, 1920)

# Imagen destacada: el banner de arriba de la ficha. Play recorta los bordes en algunos lugares: el texto va al centro-izquierda.
sacar("destacada", '''<div style="position:relative;width:1024px;height:500px;padding:78px 0 0 72px">
  <div style="display:flex;align-items:center;gap:20px;font-weight:800;font-size:40px">
    <img src="icono.png" style="width:78px;height:78px;border-radius:18px">One</div>
  <h1 style="font-size:66px;text-align:left;margin-top:40px;line-height:1.02">Que nunca te<br>falte <span class="lima">uno</span></h1>
  <p style="text-align:left;font-size:28px;margin:22px 0 0;max-width:470px">Partidos de fútbol cerca y los jugadores que te faltan.</p>
  <div style="position:absolute;right:70px;top:50px;width:330px;height:560px;overflow:hidden;border-radius:38px;
    border:8px solid #1f2622;transform:rotate(6deg);box-shadow:0 30px 80px rgba(0,0,0,.55)">
    <img src="capturas/v26-mapa.png" style="display:block;width:100%;margin-top:-170px"></div></div>''', 1024, 500)

# Ícono 512x512, cuadrado y sin transparencia (Play le redondea las puntas).
Image.open(AQUI / "icono.png").convert("RGB").resize((512, 512), Image.LANCZOS).save(SALIDA / "icono-512.png", optimize=True)
print("listo icono-512.png")
