# -*- coding: utf-8 -*-
"""Dibuja las imágenes de los artículos del blog: img/blog/<slug>.svg (1200x630, ilustración sin texto)
y img/blog/<slug>.jpg (para redes: la misma ilustración con el título y el logo).
Uso:  python tools/blog-imagenes.py            (necesita playwright solo para los .jpg)
Si se agrega un artículo en tools/blog.pl, agregar aquí su escena en ESCENAS (misma clave = slug)."""
import os, re, sys, math, html, base64

RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
OUT = os.path.join(RAIZ, 'img', 'blog')
os.makedirs(OUT, exist_ok=True)

NAVY, BLUE, SKY, RED, INK = '#0A2A66', '#1565C0', '#E7F1FF', '#E2231A', '#0B1B3A'
GOLD, AMBER, GREEN, WHITE = '#F2B705', '#D9A21B', '#2E9E5B', '#FFFFFF'

def g(x, y, s, body):
    return f'<g transform="translate({x} {y}) scale({s})">{body}</g>'

# ---------------- piezas (dibujadas alrededor de 0,0, tamaño ~200) ----------------
def drop(x, y, s=1, c=AMBER):
    return g(x, y, s, f'<path d="M0-100C30-55 70-20 70 25a70 70 0 0 1-140 0C-70-20-30-55 0-100z" fill="{c}"/>'
                      '<path d="M-30 20a35 35 0 0 0 28 38" stroke="#fff" stroke-opacity=".55" stroke-width="12" fill="none" stroke-linecap="round"/>')

def bottle(x, y, s=1, c=RED, lab=WHITE, liq=AMBER):
    return g(x, y, s, f'<rect x="-15" y="-125" width="44" height="30" rx="6" fill="{INK}"/>'
             f'<path d="M-60-95h110l20 35v150a15 15 0 0 1-15 15H-65a15 15 0 0 1-15-15V-60z" fill="{c}"/>'
             f'<path d="M50-95l20 35v40h-30z" fill="#000" opacity=".12"/>'
             f'<rect x="-60" y="-30" width="100" height="80" rx="10" fill="{lab}"/>'
             f'<path d="M-10-15c10 14 20 24 20 36a20 20 0 0 1-40 0c0-12 10-22 20-36z" fill="{liq}"/>'
             f'<rect x="-48" y="35" width="76" height="7" rx="3" fill="{c}" opacity=".5"/>')

def gallon(x, y, s=1, c=BLUE):
    return g(x, y, s, f'<path d="M-80-90h120l40 40v150a15 15 0 0 1-15 15H-85a15 15 0 0 1-15-15V-70z" fill="{c}"/>'
             f'<rect x="-40" y="-120" width="40" height="32" rx="6" fill="{INK}"/>'
             f'<path d="M20-110h40a20 20 0 0 1 20 20v30h-20v-28H20z" fill="{c}"/>'
             f'<rect x="-75" y="-20" width="130" height="80" rx="10" fill="#fff"/>'
             f'<path d="M-10-8c10 14 20 24 20 36a20 20 0 0 1-40 0c0-12 10-22 20-36z" fill="{AMBER}"/>')

def wheel(x, y, r=34):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{INK}"/><circle cx="{x}" cy="{y}" r="{r*0.5}" fill="#C9D6EC"/><circle cx="{x}" cy="{y}" r="{r*0.15}" fill="{INK}"/>'

def car(x, y, s=1, c=RED, roof=None):
    body = (f'<path d="M-200 20c0-28 14-40 40-46l50-10 52-48c12-10 24-14 40-14h86c18 0 30 6 42 18l46 46 34 8c22 6 32 18 32 40v26a12 12 0 0 1-12 12H-188a12 12 0 0 1-12-12z" fill="{c}"/>'
            f'<path d="M-92-36l40-40c8-7 16-10 28-10h40v50z" fill="#CFE3FF"/><path d="M28-86h50c12 0 20 4 28 12l38 38H28z" fill="#CFE3FF"/>'
            f'<rect x="-180" y="0" width="30" height="12" rx="5" fill="{GOLD}"/><rect x="180" y="6" width="22" height="12" rx="5" fill="{RED if c != RED else "#9d130d"}"/>'
            + wheel(-110, 60, 38) + wheel(120, 60, 38))
    if roof:
        body += roof
    return g(x, y, s, body)

def taxi(x, y, s=1):
    roof = (f'<rect x="-10" y="-125" width="70" height="28" rx="6" fill="{INK}"/><rect x="0" y="-119" width="50" height="16" rx="3" fill="{GOLD}"/>'
            f'<rect x="-190" y="-4" width="370" height="16" fill="{INK}" opacity=".85"/>'
            + ''.join(f'<rect x="{-190 + i*20}" y="{-4 + (i % 2)*8}" width="10" height="8" fill="#fff"/>' for i in range(19)))
    return car(x, y, s, GOLD, roof)

def truck(x, y, s=1, c=BLUE):
    return g(x, y, s, f'<rect x="-230" y="-120" width="270" height="160" rx="10" fill="#fff"/><rect x="-230" y="-120" width="270" height="22" fill="{c}" opacity=".25"/>'
             f'<path d="M50-90h90c14 0 24 6 32 18l42 60c8 10 10 18 10 30v24a12 12 0 0 1-12 12H50z" fill="{c}"/>'
             f'<path d="M70-72h64c8 0 14 4 18 10l30 44H70z" fill="#CFE3FF"/><rect x="-240" y="40" width="470" height="18" rx="6" fill="{INK}"/>'
             + wheel(-170, 70, 36) + wheel(-90, 70, 36) + wheel(150, 70, 36))

def moto(x, y, s=1, c=RED):
    return g(x, y, s, f'<circle cx="-110" cy="40" r="56" fill="none" stroke="{INK}" stroke-width="18"/><circle cx="120" cy="40" r="56" fill="none" stroke="{INK}" stroke-width="18"/>'
             f'<circle cx="-110" cy="40" r="10" fill="{INK}"/><circle cx="120" cy="40" r="10" fill="{INK}"/>'
             f'<path d="M-110 40l70-80h90l70 80" fill="none" stroke="{INK}" stroke-width="12" stroke-linejoin="round"/>'
             f'<path d="M-60-60c20-26 60-34 100-26l20 26-30 30h-70z" fill="{c}"/><path d="M-80-62h70l-6-20h-56z" fill="{INK}"/>'
             f'<rect x="-30" y="-30" width="70" height="50" rx="10" fill="#8796B0"/><path d="M60-60l40-50h30" fill="none" stroke="{INK}" stroke-width="12" stroke-linecap="round"/>'
             f'<circle cx="112" cy="-100" r="14" fill="{GOLD}"/><path d="M20 20h110" stroke="#C9D6EC" stroke-width="10" stroke-linecap="round"/>')

def filtro_aceite(x, y, s=1, c=BLUE):
    rib = ''.join(f'<rect x="-70" y="{-60 + i*26}" width="140" height="8" rx="4" fill="#000" opacity=".12"/>' for i in range(5))
    return g(x, y, s, f'<rect x="-75" y="-95" width="150" height="190" rx="22" fill="{c}"/>{rib}'
             f'<rect x="-55" y="-35" width="110" height="60" rx="8" fill="#fff"/><path d="M0-25c8 11 16 19 16 28a16 16 0 0 1-32 0c0-9 8-17 16-28z" fill="{AMBER}"/>'
             f'<ellipse cx="0" cy="-95" rx="75" ry="16" fill="#C9D6EC"/><ellipse cx="0" cy="-95" rx="30" ry="7" fill="{INK}"/>')

def filtro_aire(x, y, s=1):
    pl = ''.join(f'<path d="M{-130 + i*20} -70l10 140" stroke="#C9B98A" stroke-width="3"/>' for i in range(14))
    return g(x, y, s, f'<rect x="-150" y="-90" width="300" height="180" rx="18" fill="{RED}"/><rect x="-135" y="-75" width="270" height="150" rx="8" fill="#F3E7C4"/>{pl}'
             f'<path d="M-135 30c40-20 80 10 120-5s80-20 135 5v45h-255z" fill="#8a7d63" opacity=".45"/>')

def filtro_comb(x, y, s=1):
    return g(x, y, s, f'<rect x="-120" y="-40" width="60" height="22" rx="8" fill="#8796B0"/><rect x="60" y="-40" width="60" height="22" rx="8" fill="#8796B0"/>'
             f'<rect x="-65" y="-110" width="130" height="150" rx="18" fill="{GREEN}"/><rect x="-65" y="-110" width="130" height="20" fill="#000" opacity=".12"/>'
             f'<path d="M-55 40h110l-12 70a14 14 0 0 1-14 12h-58a14 14 0 0 1-14-12z" fill="#CFE3FF" stroke="#fff" stroke-width="6"/>'
             f'<path d="M-46 80h92l-6 30a10 10 0 0 1-10 8h-60a10 10 0 0 1-10-8z" fill="#5BA8F5"/>'
             f'<circle cx="-20" cy="96" r="6" fill="#fff" opacity=".8"/><circle cx="12" cy="104" r="4" fill="#fff" opacity=".8"/><rect x="-8" y="122" width="16" height="16" rx="3" fill="{INK}"/>')

def gauge(x, y, s=1, ang=40):
    t = ''.join(f'<line x1="{math.cos(math.radians(a))*92:.1f}" y1="{-math.sin(math.radians(a))*92:.1f}" x2="{math.cos(math.radians(a))*110:.1f}" y2="{-math.sin(math.radians(a))*110:.1f}" stroke="{INK}" stroke-width="8" stroke-linecap="round"/>' for a in range(-20, 201, 30))
    a = math.radians(ang)
    return g(x, y, s, f'<circle r="140" fill="#fff"/><circle r="140" fill="none" stroke="{INK}" stroke-width="14"/>'
             f'<path d="M-110 30A115 115 0 0 1 -50-102" stroke="{GREEN}" stroke-width="16" fill="none"/><path d="M60-98A115 115 0 0 1 110 30" stroke="{RED}" stroke-width="16" fill="none"/>{t}'
             f'<line x1="0" y1="0" x2="{math.cos(a)*95:.1f}" y2="{-math.sin(a)*95:.1f}" stroke="{RED}" stroke-width="10" stroke-linecap="round"/><circle r="16" fill="{INK}"/>'
             f'<rect x="-55" y="45" width="110" height="36" rx="6" fill="{INK}"/>'
             + ''.join(f'<rect x="{-48 + i*20}" y="52" width="14" height="22" rx="2" fill="#fff"/>' for i in range(5)))

def calendario(x, y, s=1):
    cells = ''.join(f'<rect x="{-80 + (i % 4)*42}" y="{-20 + (i // 4)*36}" width="32" height="26" rx="5" fill="{"#F8C9C6" if i == 6 else SKY}"/>' for i in range(12))
    return g(x, y, s, f'<rect x="-100" y="-90" width="200" height="200" rx="18" fill="#fff"/><rect x="-100" y="-90" width="200" height="50" rx="18" fill="{RED}"/><rect x="-100" y="-60" width="200" height="20" fill="{RED}"/>'
             f'<rect x="-60" y="-110" width="14" height="40" rx="7" fill="{INK}"/><rect x="46" y="-110" width="14" height="40" rx="7" fill="{INK}"/>{cells}'
             f'<path d="M-6 60l10 10 20-24" stroke="{RED}" stroke-width="7" fill="none" stroke-linecap="round" transform="translate(-30 -30)"/>')

def aceitera(x, y, s=1, c=RED):
    return g(x, y, s, f'<path d="M-120 10h40l20-30h90l40 20 70-30 20 10-70 70H-60l-20-40h-40z" fill="{c}"/><rect x="-40" y="-48" width="40" height="22" rx="4" fill="{c}"/>'
             f'<path d="M140 30c8 12 14 20 14 28a14 14 0 0 1-28 0c0-8 6-16 14-28z" fill="{c}"/>')

def varilla(x, y, s=1):
    return g(x, y, s, f'<circle cx="-230" cy="0" r="34" fill="{GOLD}"/><circle cx="-230" cy="0" r="14" fill="{BLUE}"/>'
             f'<rect x="-200" y="-8" width="430" height="16" rx="8" fill="#C9D6EC"/><rect x="90" y="-14" width="120" height="28" rx="6" fill="{AMBER}"/>'
             f'<line x1="110" y1="-34" x2="110" y2="34" stroke="#fff" stroke-width="6"/><line x1="190" y1="-34" x2="190" y2="34" stroke="#fff" stroke-width="6"/>')

def motor(x, y, s=1, c='#8796B0'):
    return g(x, y, s, f'<rect x="-130" y="-60" width="260" height="140" rx="16" fill="{c}"/><rect x="-110" y="-110" width="220" height="56" rx="12" fill="{INK}"/>'
             + ''.join(f'<rect x="{-95 + i*50}" y="-100" width="36" height="36" rx="6" fill="#4F5F7C"/>' for i in range(4))
             + f'<rect x="-170" y="-20" width="40" height="70" rx="8" fill="{c}"/><rect x="130" y="-30" width="50" height="40" rx="8" fill="{c}"/>'
             f'<circle cx="0" cy="20" r="34" fill="#C9D6EC"/><circle cx="0" cy="20" r="12" fill="{INK}"/>'
             f'<rect x="-100" y="80" width="200" height="30" rx="8" fill="#4F5F7C"/>')

def engranaje(x, y, r=80, c=GOLD, n=10):
    pts = []
    for i in range(n * 2):
        a = math.pi * i / n
        rr = r if i % 2 == 0 else r * 0.78
        for d in (-0.13, 0.13):
            pts.append(f'{math.cos(a + d)*rr:.1f},{math.sin(a + d)*rr:.1f}')
    return f'<g transform="translate({x} {y})"><polygon points="{" ".join(pts)}" fill="{c}"/><circle r="{r*0.32}" fill="{NAVY}"/></g>'

def termometro(x, y, s=1, nivel=0.8):
    h = 170 * nivel
    return g(x, y, s, f'<rect x="-22" y="-110" width="44" height="190" rx="22" fill="#fff"/><circle cy="90" r="40" fill="#fff"/><circle cy="90" r="28" fill="{RED}"/>'
             f'<rect x="-10" y="{80 - h:.0f}" width="20" height="{h:.0f}" rx="10" fill="{RED}"/>'
             + ''.join(f'<line x1="26" y1="{-80 + i*30}" x2="44" y2="{-80 + i*30}" stroke="#fff" stroke-width="6" stroke-linecap="round"/>' for i in range(5)))

def radiador(x, y, s=1):
    return g(x, y, s, f'<rect x="-140" y="-100" width="280" height="200" rx="14" fill="#8796B0"/>'
             + ''.join(f'<rect x="{-120 + i*24}" y="-80" width="12" height="160" rx="4" fill="#C9D6EC"/>' for i in range(11))
             + f'<rect x="90" y="-140" width="40" height="44" rx="8" fill="{INK}"/><circle cx="110" cy="-140" r="26" fill="{GOLD}"/>')

def freno(x, y, s=1):
    holes = ''.join(f'<circle cx="{math.cos(i*math.pi/4)*80:.1f}" cy="{math.sin(i*math.pi/4)*80:.1f}" r="7" fill="#8796B0"/>' for i in range(8))
    return g(x, y, s, f'<circle r="130" fill="#C9D6EC"/><circle r="130" fill="none" stroke="#8796B0" stroke-width="10"/>{holes}<circle r="45" fill="#8796B0"/>'
             + ''.join(f'<circle cx="{math.cos(i*2*math.pi/5)*24:.1f}" cy="{math.sin(i*2*math.pi/5)*24:.1f}" r="7" fill="{INK}"/>' for i in range(5))
             + f'<path d="M60-120a135 135 0 0 1 72 110l-40 4a95 95 0 0 0-48-78z" fill="{RED}"/><rect x="98" y="-58" width="20" height="40" rx="5" fill="#fff" opacity=".7"/>')

def timon(x, y, s=1):
    return g(x, y, s, f'<circle r="140" fill="none" stroke="{INK}" stroke-width="34"/><circle r="140" fill="none" stroke="#4F5F7C" stroke-width="10"/>'
             f'<circle r="42" fill="{INK}"/><circle r="22" fill="{RED}"/><rect x="-140" y="-14" width="100" height="28" fill="{INK}"/><rect x="40" y="-14" width="100" height="28" fill="{INK}"/>'
             f'<path d="M-14 40h28l10 100h-48z" fill="{INK}"/>')

def tambor(x, y, s=1, c=BLUE):
    return g(x, y, s, f'<rect x="-100" y="-130" width="200" height="260" rx="20" fill="{c}"/><ellipse cy="-130" rx="100" ry="22" fill="#5BA8F5"/>'
             f'<rect x="-100" y="-50" width="200" height="12" fill="#000" opacity=".18"/><rect x="-100" y="40" width="200" height="12" fill="#000" opacity=".18"/>'
             f'<rect x="100" y="70" width="40" height="22" rx="5" fill="{INK}"/><rect x="128" y="88" width="14" height="20" fill="{INK}"/>'
             f'<path d="M135 115c6 9 10 15 10 21a10 10 0 0 1-20 0c0-6 4-12 10-21z" fill="{AMBER}"/>')

def tarjeta(x, y, s=1):
    st = ''.join(f'<circle cx="{-140 + i*56}" cy="20" r="22" fill="{RED if i < 5 else GOLD}"/>' + (f'<path d="M{-150 + i*56} 20l8 8 14-16" stroke="#fff" stroke-width="5" fill="none"/>' if i < 5 else '') for i in range(6))
    return g(x, y, s, f'<rect x="-190" y="-110" width="380" height="230" rx="22" fill="#fff"/><rect x="-190" y="-110" width="380" height="60" rx="22" fill="{NAVY}"/><rect x="-190" y="-70" width="380" height="20" fill="{NAVY}"/>'
             f'<rect x="-160" y="-92" width="140" height="22" rx="6" fill="#fff" opacity=".8"/>{st}<rect x="-160" y="70" width="200" height="14" rx="7" fill="#C9D6EC"/>'
             f'<rect x="110" y="55" width="60" height="50" rx="6" fill="{INK}"/><rect x="118" y="63" width="16" height="16" fill="#fff"/><rect x="146" y="63" width="16" height="16" fill="#fff"/><rect x="118" y="81" width="16" height="16" fill="#fff"/>')

def celular(x, y, s=1):
    return g(x, y, s, f'<rect x="-75" y="-140" width="150" height="280" rx="24" fill="{INK}"/><rect x="-62" y="-118" width="124" height="230" rx="10" fill="#fff"/>'
             f'<rect x="-50" y="-100" width="100" height="30" rx="6" fill="{NAVY}"/>'
             + ''.join(f'<circle cx="{-36 + (i % 3)*36}" cy="{-40 + (i // 3)*40}" r="13" fill="{RED if i < 5 else "#C9D6EC"}"/>' for i in range(6))
             + f'<rect x="-40" y="60" width="80" height="26" rx="13" fill="{GREEN}"/>')

def burbuja(x, y, s=1, txt='?', c=RED):
    return g(x, y, s, f'<path d="M-70-60h140a20 20 0 0 1 20 20v70a20 20 0 0 1-20 20H-10l-34 30 6-30h-32a20 20 0 0 1-20-20v-70a20 20 0 0 1 20-20z" fill="#fff"/>'
             f'<text x="0" y="22" text-anchor="middle" font-family="Arial Black,Arial" font-weight="900" font-size="80" fill="{c}">{txt}</text>')

def montanas(op=0.18):
    return (f'<path d="M0 630V470l120-90 110 70 140-150 150 130 120-80 160 120 130-110 180 140 90-50v180z" fill="#fff" opacity="{op}"/>'
            f'<path d="M0 630V520l160-60 200 70 220-80 240 90 200-60 180 50v110z" fill="#fff" opacity="{op*0.7:.2f}"/>')

def chispas(pts):
    return ''.join(f'<path d="M{x} {y-14}l4 10 10 4-10 4-4 10-4-10-10-4 10-4z" fill="#fff" opacity=".75"/>' for x, y in pts)

def gotas(pts, c=AMBER):
    return ''.join(drop(x, y, s, c) for x, y, s in pts)

def pin(x, y, s=1, c=RED):
    return g(x, y, s, f'<path d="M0 120C-60 40-90 0-90-40a90 90 0 0 1 180 0c0 40-30 80-90 160z" fill="{c}"/><circle cy="-40" r="38" fill="#fff"/>' + drop(0, -36, .3))

def portapapeles(x, y, s=1):
    lines = ''.join(f'<rect x="-60" y="{-60 + i*44}" width="26" height="26" rx="6" fill="{GREEN if i < 3 else "#C9D6EC"}"/><rect x="-22" y="{-52 + i*44}" width="{110 - (i % 2)*30}" height="12" rx="6" fill="#C9D6EC"/>' for i in range(5))
    checks = ''.join(f'<path d="M-55 {-48 + i*44}l7 8 12-14" stroke="#fff" stroke-width="5" fill="none"/>' for i in range(3))
    return g(x, y, s, f'<rect x="-100" y="-120" width="200" height="270" rx="18" fill="#fff"/><rect x="-45" y="-138" width="90" height="36" rx="10" fill="{INK}"/>{lines}{checks}')

def turbo(x, y, s=1):
    sp = ''.join(f'<path d="M0 0 L{math.cos(i*math.pi/4)*80:.0f} {math.sin(i*math.pi/4)*80:.0f}" stroke="#4F5F7C" stroke-width="10"/>' for i in range(8))
    return g(x, y, s, f'<path d="M0-130a130 130 0 1 1-130 130h60a70 70 0 1 0 70-70z" fill="#8796B0"/><circle r="95" fill="#C9D6EC"/>{sp}<circle r="26" fill="{INK}"/>'
             f'<rect x="90" y="-150" width="110" height="60" rx="12" fill="#8796B0"/><path d="M-200 60c40 0 60-30 80-10" stroke="{RED}" stroke-width="16" fill="none" stroke-linecap="round" opacity=".8"/>')

def cilindro_gas(x, y, s=1, c=GREEN):
    return g(x, y, s, f'<rect x="-60" y="-110" width="120" height="230" rx="56" fill="{c}"/><rect x="-22" y="-150" width="44" height="46" rx="8" fill="#8796B0"/><rect x="-36" y="-162" width="72" height="16" rx="6" fill="{INK}"/>'
             f'<rect x="-40" y="-20" width="80" height="50" rx="8" fill="#fff"/><text y="16" text-anchor="middle" font-family="Arial Black,Arial" font-size="30" font-weight="900" fill="{c}">GNV</text>')

def rayo(x, y, s=1, c=GOLD):
    return g(x, y, s, f'<path d="M20-120L-60 20h50l-20 100 90-150h-55z" fill="{c}"/>')

def lupa(x, y, s=1):
    return g(x, y, s, '<circle r="80" fill="#CFE3FF" fill-opacity=".5" stroke="#fff" stroke-width="18"/><rect x="50" y="62" width="110" height="34" rx="17" fill="#fff" transform="rotate(45 50 62)"/>')

def mancha(x, y, s=1, c=INK):
    return g(x, y, s, f'<path d="M-120 0c0-40 60-60 110-50s130-10 130 40-70 60-130 50-110 0-110-40z" fill="{c}" opacity=".85"/>')

def carretera():
    return '<path d="M480 630L580 380h40l100 250z" fill="#061A44" opacity=".55"/><path d="M598 400h4l10 60h-24zM596 500h8l14 80h-36z" fill="#F2B705"/>'

def etiqueta(x, y, txt, c=NAVY, w=240):
    return f'<g transform="translate({x} {y})"><rect x="{-w/2}" y="-46" width="{w}" height="92" rx="24" fill="#fff"/><text y="20" text-anchor="middle" font-family="Arial Black,Arial" font-weight="900" font-size="54" fill="{c}">{txt}</text></g>'

# ---------------- escenas (una por artículo) ----------------
ESCENAS = {
 'cada-cuanto-cambiar-el-aceite': lambda: gauge(470, 330, 1.25, 70) + calendario(820, 340, 1.15) + drop(1040, 200, .55),
 'aceite-mineral-semisintetico-o-sintetico': lambda: bottle(380, 360, 1.25, '#D9A21B') + bottle(600, 330, 1.45, BLUE) + bottle(820, 360, 1.25, RED) + chispas([(260, 160), (960, 150), (1040, 420)]),
 'que-significa-la-viscosidad-del-aceite': lambda: drop(420, 330, 1.5, '#E9C46A') + drop(760, 360, 1.75, AMBER) + termometro(1000, 320, 1.1, .75) + '<path d="M540 330h90" stroke="#fff" stroke-width="12" stroke-linecap="round"/><path d="M610 300l30 30-30 30" stroke="#fff" stroke-width="12" fill="none" stroke-linecap="round"/>',
 'aceite-sellado-o-a-granel': lambda: bottle(380, 360, 1.5, RED) + '<circle cx="600" cy="330" r="46" fill="#fff"/><text x="600" y="350" text-anchor="middle" font-family="Arial Black,Arial" font-weight="900" font-size="46" fill="#0A2A66">VS</text>' + tambor(820, 340, 1.2),
 'aceite-para-moto-4t-y-2t': lambda: moto(520, 380, 1.45) + bottle(940, 360, 1.05, NAVY),
 'aceite-para-camionetas-y-camiones-diesel': lambda: truck(560, 380, 1.3) + drop(1040, 230, .6, INK) + gallon(1000, 430, .7, RED),
 'filtro-de-aceite-cuando-cambiarlo': lambda: filtro_aceite(480, 340, 1.5, BLUE) + filtro_aceite(760, 360, 1.25, RED) + gotas([(980, 230, .5), (1050, 380, .35)]),
 'filtro-de-aire-del-motor': lambda: filtro_aire(600, 330, 1.45) + chispas([(300, 180), (900, 140), (980, 470)]) + '<path d="M180 300c40-20 80 20 120 0M170 360c40-20 80 20 120 0M190 420c40-20 80 20 120 0" stroke="#fff" stroke-opacity=".6" stroke-width="10" fill="none" stroke-linecap="round"/>',
 'filtro-de-combustible-y-trampa-de-agua': lambda: filtro_comb(600, 300, 1.45) + drop(900, 420, .55, '#5BA8F5') + drop(320, 400, .45, '#5BA8F5'),
 'senales-de-que-necesitas-cambio-de-aceite': lambda: '<rect x="290" y="150" width="620" height="330" rx="40" fill="#061A44"/>' + aceitera(600, 320, 1.35, RED) + '<circle cx="600" cy="320" r="210" fill="#E2231A" opacity=".12"/>' + burbuja(1000, 170, .7, '!'),
 'cuantos-cuartos-de-aceite-lleva-mi-carro': lambda: gallon(380, 360, 1.2, BLUE) + '<text x="530" y="380" text-anchor="middle" font-family="Arial Black,Arial" font-weight="900" font-size="80" fill="#fff">=</text>' + ''.join(bottle(640 + i*120, 380, .8, RED) for i in range(4)),
 'que-pasa-si-no-cambio-el-aceite': lambda: motor(560, 350, 1.4) + '<path d="M450 160c-30-30 30-50 0-80M560 150c-30-30 30-50 0-80M670 160c-30-30 30-50 0-80" stroke="#fff" stroke-opacity=".7" stroke-width="14" fill="none" stroke-linecap="round"/>' + burbuja(930, 230, .75, '!'),
 'como-revisar-el-nivel-de-aceite': lambda: varilla(600, 330, 1.45) + drop(820, 470, .4) + chispas([(300, 180), (980, 170)]),
 'cambio-de-aceite-para-taxis-en-bogota': lambda: montanas() + taxi(580, 380, 1.4) + drop(1020, 190, .55),
 'cada-cuanto-cambiar-la-valvulina': lambda: engranaje(480, 300, 140, GOLD, 12) + engranaje(690, 400, 100, '#C9D6EC', 9) + engranaje(830, 250, 70, RED, 8) + drop(1010, 420, .55),
 'cambio-de-liquido-de-frenos': lambda: freno(520, 330, 1.35) + bottle(880, 360, 1.05, '#F2F2F2', '#fff', '#D9A21B'),
 'refrigerante-del-carro-en-bogota': lambda: montanas(.22) + radiador(540, 320, 1.15) + termometro(900, 300, 1.2, .6) + drop(1040, 180, .45, '#3CCB8C'),
 'liquido-hidraulico-de-la-direccion': lambda: timon(560, 320, 1.3) + drop(880, 300, .7, '#E05A6A') + chispas([(300, 160), (1000, 470)]),
 'mitos-del-cambio-de-aceite': lambda: burbuja(420, 270, 1.3, '?') + burbuja(780, 230, 1.0, '!', NAVY) + drop(640, 450, .7) + chispas([(950, 430), (250, 470)]),
 'tarjeta-de-cambio-de-aceite-virtual': lambda: tarjeta(520, 330, 1.3) + celular(940, 340, 1.0),
 'importancia-del-cambio-de-aceite': lambda: motor(470, 360, 1.15) + drop(800, 320, 1.1) + chispas([(950, 170), (300, 170), (1000, 450)]) + '<path d="M660 330h50" stroke="#fff" stroke-width="12" stroke-linecap="round"/>',
 'aceite-para-carro-de-alto-kilometraje': lambda: gauge(430, 330, 1.15, 160) + car(830, 400, .9, BLUE) + bottle(1030, 220, .55, RED),
 'que-aceite-usar-segun-el-kilometraje': lambda: gauge(360, 330, 1.0, 100) + bottle(640, 360, 1.0, '#D9A21B') + bottle(820, 360, 1.0, BLUE) + bottle(1000, 360, 1.0, RED),
 'cuanto-cuesta-un-cambio-de-aceite-en-bogota': lambda: bottle(450, 360, 1.3, RED) + '<circle cx="780" cy="320" r="130" fill="#F2B705"/><circle cx="780" cy="320" r="100" fill="none" stroke="#fff" stroke-width="10"/><text x="780" y="358" text-anchor="middle" font-family="Arial Black,Arial" font-weight="900" font-size="110" fill="#fff">$</text>' + chispas([(960, 180), (620, 160)]),
 'cambio-de-aceite-en-el-sur-de-bogota': lambda: montanas(.22) + pin(560, 260, 1.15) + car(850, 430, .7, RED),
 'aceite-para-carro-nuevo-y-garantia': lambda: car(520, 380, 1.25, '#2F6FD0') + '<path d="M900 170l90 30v70c0 70-40 110-90 130-50-20-90-60-90-130v-70z" fill="#2E9E5B"/><path d="M860 280l30 30 50-60" stroke="#fff" stroke-width="16" fill="none" stroke-linecap="round"/>' + chispas([(300, 170), (720, 150)]),
 'aceite-para-motor-turbo': lambda: turbo(520, 330, 1.25) + drop(900, 360, .9) + chispas([(1000, 170), (300, 470)]),
 'aceite-para-carros-hibridos': lambda: car(540, 400, 1.2, '#2E9E5B') + rayo(900, 220, 1.0) + drop(1030, 380, .55),
 'aceite-para-carros-a-gas-gnv': lambda: cilindro_gas(420, 330, 1.25) + taxi(820, 420, .85),
 'aceite-para-carros-viejos-y-carburados': lambda: car(560, 390, 1.3, '#C58A12') + bottle(960, 360, .9, RED) + chispas([(300, 160), (760, 150)]),
 'aceite-para-moto-de-alto-cilindraje': lambda: moto(520, 380, 1.5, NAVY) + bottle(960, 360, 1.0, RED) + '<path d="M180 340h120M200 380h90M220 420h60" stroke="#fff" stroke-width="10" stroke-linecap="round" opacity=".6"/>',
 'aceite-para-scooter-y-motos-automaticas': lambda: moto(500, 390, 1.35, '#2E9E5B') + bottle(860, 360, .9, BLUE) + bottle(1010, 400, .6, GOLD),
 'aceite-para-motos-de-trabajo-y-domicilios': lambda: moto(520, 390, 1.35, RED) + '<rect x="380" y="170" width="130" height="110" rx="14" fill="#F2B705"/><rect x="380" y="170" width="130" height="24" rx="10" fill="#C58A12"/>' + gauge(950, 330, .7, 120),
 'mantenimiento-de-flotas-y-vehiculos-de-carga': lambda: truck(420, 400, .9) + truck(820, 330, .7, RED) + portapapeles(1060, 330, .6),
 'aceite-15w40-para-que-sirve': lambda: gallon(440, 370, 1.25, BLUE) + etiqueta(820, 300, '15W40') + truck(860, 490, .45),
 'normas-api-acea-jaso-que-significan': lambda: bottle(420, 370, 1.3, BLUE) + etiqueta(780, 200, 'API') + etiqueta(780, 320, 'ACEA', RED) + etiqueta(780, 440, 'JASO', '#2E9E5B'),
 'por-que-mi-motor-consume-aceite': lambda: motor(520, 360, 1.2) + '<path d="M820 250c40-30 90-10 100 30M840 330c40-20 80 0 90 30" stroke="#9FB6E8" stroke-width="22" fill="none" stroke-linecap="round" opacity=".8"/>' + burbuja(980, 170, .6, '?'),
 'fuga-de-aceite-del-motor-que-hacer': lambda: car(560, 330, 1.15, BLUE) + mancha(560, 510, .9) + gotas([(470, 455, .3), (640, 470, .25)], INK) + lupa(950, 420, .8),
 'cambio-de-aceite-con-maquina-de-succion': lambda: tambor(420, 360, 1.0, RED) + '<path d="M520 260c120-120 260-60 300 40" stroke="#0B1B3A" stroke-width="22" fill="none" stroke-linecap="round"/>' + motor(860, 400, .8) + drop(650, 200, .5),
 'manejar-en-bogota-y-el-aceite-del-motor': lambda: montanas(.25) + car(380, 420, .75, RED) + taxi(720, 420, .75) + car(1050, 420, .75, '#2F6FD0') + termometro(560, 200, .6, .3),
 'revision-antes-de-un-viaje-largo': lambda: montanas(.22) + carretera() + portapapeles(380, 320, 1.0) + car(880, 420, .8, RED),
 'que-incluye-un-cambio-de-aceite-completo': lambda: bottle(380, 360, 1.05, RED) + '<text x="520" y="385" text-anchor="middle" font-family="Arial Black,Arial" font-weight="900" font-size="80" fill="#fff">+</text>' + filtro_aceite(650, 360, .95, BLUE) + '<text x="790" y="385" text-anchor="middle" font-family="Arial Black,Arial" font-weight="900" font-size="80" fill="#fff">+</text>' + filtro_aire(970, 360, .7),
 'errores-comunes-al-cambiar-el-aceite': lambda: bottle(480, 370, 1.3, RED) + '<circle cx="820" cy="320" r="130" fill="#fff"/><path d="M760 260l120 120M880 260L760 380" stroke="#E2231A" stroke-width="30" stroke-linecap="round"/>',
 'aceite-5w30-para-que-carros-sirve': lambda: bottle(420, 360, 1.3, BLUE) + etiqueta(780, 290, '5W30') + car(860, 480, .5, RED),
 'aceite-20w50-cuando-usarlo': lambda: bottle(420, 360, 1.3, '#D9A21B') + etiqueta(780, 290, '20W50', RED) + moto(860, 480, .5),
 'aceite-10w30-o-10w40-diferencias': lambda: etiqueta(430, 230, '10W30') + etiqueta(770, 230, '10W40', RED) + drop(430, 440, .9, '#E9C46A') + drop(770, 440, 1.0, AMBER),
 'marcas-de-aceite-de-motor-en-colombia': lambda: ''.join(bottle(260 + i*130, 380 - (i % 2)*40, .8, c) for i, c in enumerate([RED, BLUE, '#D9A21B', '#2E9E5B', NAVY, '#8796B0', RED])),
 'color-del-aceite-que-significa': lambda: drop(360, 330, .9, '#E9C46A') + drop(560, 330, .9, AMBER) + drop(760, 330, .9, '#4A2E12') + drop(960, 330, .9, '#D8CBB5'),
 'lavado-de-motor-flushing-sirve': lambda: motor(520, 370, 1.15) + ''.join(f'<circle cx="{c[0]}" cy="{c[1]}" r="{c[2]}" fill="#fff" opacity=".55"/>' for c in [(820,220,30),(880,300,18),(780,160,14),(900,180,22),(840,380,12)]) + bottle(1020, 380, .6, BLUE),
 'mantenimiento-preventivo-por-kilometraje': lambda: portapapeles(440, 330, 1.2) + gauge(820, 330, .9, 60),
}

FONDOS = [(NAVY, BLUE), ('#0B2E73', '#1E7BD6'), ('#0A2A66', '#2F6FD0'), ('#08245A', '#1565C0')]

def svg(slug, i):
    a, b = FONDOS[i % len(FONDOS)]
    dots = ''.join(f'<circle cx="{40 + c*40}" cy="{40 + r*40}" r="3" fill="#fff" opacity=".12"/>' for r in range(4) for c in range(6))
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 630" width="1200" height="630">'
            f'<defs><linearGradient id="f" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient>'
            f'<radialGradient id="l" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#fff" stop-opacity=".22"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient></defs>'
            f'<rect width="1200" height="630" fill="url(#f)"/><circle cx="620" cy="330" r="330" fill="url(#l)"/>'
            f'<circle cx="1120" cy="60" r="160" fill="#fff" opacity=".06"/><circle cx="80" cy="600" r="200" fill="{RED}" opacity=".18"/>{dots}'
            f'<g transform="translate(1040 520)">{dots}</g>'
            f'<rect x="0" y="600" width="1200" height="30" fill="{RED}"/><rect x="0" y="592" width="1200" height="8" fill="{GOLD}"/>'
            f'{ESCENAS[slug]()}</svg>')

def slugs_blog():
    import glob
    t = ''.join(open(f, encoding='utf-8').read() for f in sorted(glob.glob(os.path.join(RAIZ, 'tools', 'blog*.pl')), key=lambda f: int((re.findall(r'(\d+)', os.path.basename(f)) or ['1'])[0])))
    arts = []
    for m in re.finditer(r"slug => '([^']+)'.*?\n\s*title => '((?:[^'\\]|\\.)*)'", t, re.S):
        arts.append((m.group(1), m.group(2).replace("\\'", "'")))
    return arts

if __name__ == '__main__':
    arts = slugs_blog()
    arts = [(s, ti) for s, ti in arts if not os.path.exists(os.path.join(OUT, s + '.webp'))]   # los que tienen foto de Bolt (.webp) no se dibujan
    falta = [s for s, _ in arts if s not in ESCENAS]
    if falta: sys.exit('Falta la escena de: ' + ', '.join(falta))
    for i, (s, _) in enumerate(arts):
        open(os.path.join(OUT, s + '.svg'), 'w', encoding='utf-8').write(svg(s, i))
    print('svg:', len(arts))
    if '--sin-jpg' in sys.argv: sys.exit()
    from playwright.sync_api import sync_playwright
    logo64 = 'data:image/webp;base64,' + base64.b64encode(open(os.path.join(RAIZ, 'img', 'tienda', 'logomultijrg.webp'), 'rb').read()).decode()
    with sync_playwright() as p:
        b = p.chromium.launch(); pg = b.new_page(viewport={'width': 1200, 'height': 630})
        for i, (s, t) in enumerate(arts):
            src = 'data:image/svg+xml;base64,' + base64.b64encode(open(os.path.join(OUT, s + '.svg'), 'rb').read()).decode()
            pg.set_content(f'''<html><body style="margin:0;width:1200px;height:630px;position:relative;overflow:hidden;font-family:Arial,sans-serif;background:#0A2A66">
<img src="{src}" style="position:absolute;left:300px;top:25px;width:1100px;height:578px">
<div style="position:absolute;left:0;top:0;bottom:0;width:640px;background:linear-gradient(90deg,#061A44 0,#061A44 78%,rgba(6,26,68,0))"></div>
<div style="position:absolute;left:56px;top:56px;background:#fff;border-radius:16px;padding:8px 14px"><img src="{logo64}" style="height:64px;display:block"></div>
<div style="position:absolute;left:56px;width:500px;top:170px;bottom:70px;display:flex;align-items:center;color:#fff;font:900 46px/1.1 'Arial Black',Arial">{html.escape(t)}</div>
<div style="position:absolute;left:56px;bottom:56px;color:#F2B705;font:700 22px Arial">multiserviciosjrg.com/blog</div>
</body></html>''')
            pg.wait_for_timeout(150)
            pg.screenshot(path=os.path.join(OUT, s + '.jpg'), type='jpeg', quality=82)
        b.close()
    print('jpg:', len(arts))
