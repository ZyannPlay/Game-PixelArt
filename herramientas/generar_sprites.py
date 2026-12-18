"""Genera los sprites de marcador de posición del prototipo.

Son originales y muy simples: sirven para probar el juego hasta tener el arte final.
Uso (desde la raíz del repo):  python3 herramientas/generar_sprites.py
Requiere Pillow (pip install pillow). Escribe los PNG en assets/.
"""
import math
import os
import random

from PIL import Image

SALIDA = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets")

PALETA = {
    ".": (0, 0, 0, 0),
    "K": (27, 27, 47, 255),  # contorno
    "S": (242, 199, 155, 255),  # piel
    "H": (58, 95, 205, 255),  # capucha
    "R": (232, 116, 59, 255),  # bufanda
    "T": (58, 157, 93, 255),  # túnica
    "B": (107, 66, 38, 255),  # cinturón
    "P": (74, 59, 107, 255),  # pantalón
    "O": (90, 58, 34, 255),  # botas
    "W": (255, 255, 255, 255),
    "G": (205, 214, 228, 255),  # hoja de la espada
    "Y": (236, 188, 64, 255),  # empuñadura
}
CONTORNO = PALETA["K"]


def desde_texto(filas, ancho):
    img = Image.new("RGBA", (ancho, len(filas)))
    for y, fila in enumerate(filas):
        assert len(fila) <= ancho, f"fila {y} demasiado larga: {fila!r}"
        for x, c in enumerate(fila.ljust(ancho, ".")):
            img.putpixel((x, y), PALETA[c])
    return img


def contornear(img):
    """Añade un contorno oscuro de 1 px alrededor de los píxeles opacos."""
    w, h = img.size
    out = img.copy()
    for y in range(h):
        for x in range(w):
            if img.getpixel((x, y))[3] == 0:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and img.getpixel((nx, ny))[3] > 0:
                        out.putpixel((x, y), CONTORNO)
                        break
    return out


# --- Héroe: 4 cuadros de caminata de 16x16, mirando a la derecha ---------------
CUERPO = [
    "................",
    "......KKKKK.....",
    ".....KHHHHHK....",
    "....KHHHHHHHK...",
    "....KHHSSSSSK...",
    "....KHSSSSKSK...",
    "....KHSSSSSSK...",
    ".....KRRRRRK....",
    "....KRRTTTTRK...",
    "....KTTTTTTTK...",
    "....KTBBBBBTK...",
    ".....KTTTTTK....",
]
PIERNAS_ABIERTAS = [
    "....KPPK.KPPK...",
    "...KPK....KPK...",
    "...KOOK...KOOK..",
    "...KKKK...KKKK..",
]
PIERNAS_JUNTAS = [
    ".....KPPPPK.....",
    ".....KPKKPK.....",
    ".....KOKKOK.....",
    ".....KKKKKK.....",
]


def heroe():
    hoja = Image.new("RGBA", (16 * 4, 16))
    cuadros = [
        CUERPO + PIERNAS_ABIERTAS,
        ["................"] + CUERPO[:-1] + PIERNAS_JUNTAS,  # el cuerpo baja 1 px
        CUERPO + PIERNAS_ABIERTAS[:1] + [f[::-1] for f in PIERNAS_ABIERTAS[1:]],
        ["................"] + CUERPO[:-1] + PIERNAS_JUNTAS,
    ]
    for i, filas in enumerate(cuadros):
        hoja.paste(desde_texto(filas, 16), (i * 16, 0))
    return hoja


# --- Suelo: 4 baldosas de 16x16 ------------------------------------------------
VERDE = (92, 184, 92, 255)
VERDE_OSC = (56, 132, 72, 255)
TIERRA = (150, 98, 60, 255)
TIERRA_OSC = (118, 74, 46, 255)
PIEDRA = (128, 128, 140, 255)


def baldosa(tipo, rng):
    img = Image.new("RGBA", (16, 16), TIERRA)
    for _ in range(10):
        img.putpixel((rng.randrange(16), rng.randrange(16)), TIERRA_OSC)
    if tipo in ("pasto", "flores"):
        for x in range(16):
            alto = 4 + (1 if (x * 7) % 5 == 0 else 0)
            for y in range(alto):
                img.putpixel((x, y), VERDE)
            img.putpixel((x, alto), VERDE_OSC)
        for x in range(0, 16, 3):
            img.putpixel((x, 0), VERDE_OSC)
        if tipo == "flores":
            for x, color in ((3, (250, 230, 90, 255)), (9, (240, 110, 150, 255)), (13, (250, 250, 250, 255))):
                img.putpixel((x, 1), color)
    if tipo == "piedra":
        for y in range(6, 11):
            for x in range(5, 11):
                if (x - 8) ** 2 + (y - 8) ** 2 <= 7:
                    img.putpixel((x, y), PIEDRA)
    return img


def suelo():
    rng = random.Random(7)
    hoja = Image.new("RGBA", (16 * 4, 16))
    for i, tipo in enumerate(("pasto", "flores", "tierra", "piedra")):
        hoja.paste(baldosa(tipo, rng), (i * 16, 0))
    return hoja


# --- Decoración ----------------------------------------------------------------
def circulo(img, cx, cy, r, color):
    for y in range(img.size[1]):
        for x in range(img.size[0]):
            if (x - cx) ** 2 + (y - cy) ** 2 <= r * r:
                img.putpixel((x, y), color)


def arbol():
    img = Image.new("RGBA", (16, 32))
    for y in range(18, 31):
        for x in range(7, 10):
            img.putpixel((x, y), (110, 70, 40, 255))
    circulo(img, 8, 11, 7, (46, 130, 70, 255))
    circulo(img, 6, 9, 3, (78, 168, 88, 255))
    return contornear(img)


def arbusto():
    img = Image.new("RGBA", (16, 16))
    circulo(img, 5, 11, 4, (60, 150, 76, 255))
    circulo(img, 10, 10, 5, (60, 150, 76, 255))
    circulo(img, 9, 8, 2, (96, 186, 100, 255))
    return contornear(img)


def roca():
    img = Image.new("RGBA", (16, 16))
    for y in range(16):
        for x in range(16):
            if ((x - 8) / 6) ** 2 + ((y - 12) / 4) ** 2 <= 1:
                img.putpixel((x, y), (132, 132, 148, 255))
    circulo(img, 6, 10, 1, (178, 178, 192, 255))
    return contornear(img)


# --- Fondos que se repiten en horizontal (240x135) -----------------------------
def fondo(base, amplitudes, color, color_cima=None):
    w, h = 240, 135
    img = Image.new("RGBA", (w, h))
    for x in range(w):
        alto = base + sum(a * math.sin(2 * math.pi * k * x / w + f) for k, a, f in amplitudes)
        cima = int(h - alto)
        for y in range(max(cima, 0), h):
            c = color_cima if color_cima and y < cima + 4 else color
            img.putpixel((x, y), c)
    return img


# --- Iconos de la ventana (9x9) ------------------------------------------------
def icono(filas):
    img = Image.new("RGBA", (9, 9), (27, 27, 47, 170))
    for y, fila in enumerate(filas):
        for x, c in enumerate(fila):
            if c == "W":
                img.putpixel((x, y), PALETA["W"])
    return img


ICONOS = {
    "icono_expandir": [
        ".........",
        ".WWW.WWW.",
        ".W.....W.",
        ".W.....W.",
        ".........",
        ".W.....W.",
        ".W.....W.",
        ".WWW.WWW.",
        ".........",
    ],
    "icono_reducir": [
        ".........",
        "...W.W...",
        "...W.W...",
        ".WWW.WWW.",
        ".........",
        ".WWW.WWW.",
        "...W.W...",
        "...W.W...",
        ".........",
    ],
    "icono_cerrar": [
        ".........",
        ".W.....W.",
        "..W...W..",
        "...W.W...",
        "....W....",
        "...W.W...",
        "..W...W..",
        ".W.....W.",
        ".........",
    ],
}


# --- Héroe atacando: 2 cuadros de 24x16 (preparar y golpear) --------------------
# El cuerpo queda en la misma posición que en heroe.png (alineado a la izquierda).
def heroe_ataque():
    hoja = Image.new("RGBA", (24 * 2, 16))
    cuerpo = CUERPO + PIERNAS_ABIERTAS
    # Cuadro 1: espada levantada detrás de la cabeza.
    prep = desde_texto(cuerpo, 24)
    for y in range(0, 8):
        prep.putpixel((2, y), PALETA["G"])
    prep.putpixel((2, 8), PALETA["Y"])
    prep.putpixel((1, 8), PALETA["Y"])
    prep.putpixel((3, 8), PALETA["Y"])
    prep.putpixel((2, 9), PALETA["S"])
    prep = contornear(prep)
    # Cuadro 2: estocada al frente, con un destello de corte.
    golpe = desde_texto(cuerpo, 24)
    golpe.putpixel((13, 9), PALETA["S"])
    golpe.putpixel((14, 8), PALETA["Y"])
    golpe.putpixel((14, 9), PALETA["Y"])
    golpe.putpixel((14, 10), PALETA["Y"])
    for x in range(15, 22):
        golpe.putpixel((x, 9), PALETA["G"])
    golpe.putpixel((22, 9), (255, 255, 255, 255))
    golpe = contornear(golpe)
    for x, y in ((17, 5), (19, 6), (20, 12), (18, 13)):
        golpe.putpixel((x, y), (255, 255, 255, 200))
    hoja.paste(prep, (0, 0))
    hoja.paste(golpe, (24, 0))
    return hoja


# --- Enemigos del Bosque (miran a la izquierda) ---------------------------------
def elipse(img, cx, cy, rx, ry, color):
    for y in range(img.size[1]):
        for x in range(img.size[0]):
            if ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1:
                img.putpixel((x, y), color)


def ojos(img, xs, y, alto=2):
    for x in xs:
        for dy in range(alto):
            img.putpixel((x, y + dy), (27, 27, 47, 255))
        img.putpixel((x, y), (255, 255, 255, 255))


def slime_cuadro(tam, ancho, alto, color, brillo, corona=False):
    img = Image.new("RGBA", (tam, tam))
    esc = tam // 16
    cx = tam / 2
    elipse(img, cx, tam - alto / 2, ancho / 2, alto / 2, color)
    # brillo arriba a la derecha (mira a la izquierda)
    elipse(img, cx + ancho * 0.18, tam - alto * 0.75, max(1.2, ancho / 10), max(1, alto / 10), brillo)
    # ojos a la izquierda, de 1x2 (2x4 en el jefe)
    ojo_y = int(tam - alto * 0.6)
    for ox in (cx - ancho * 0.30, cx - ancho * 0.10):
        for dx in range(esc):
            for dy in range(2 * esc):
                img.putpixel((int(ox) + dx, ojo_y + dy), (27, 27, 47, 255))
    if corona:
        top = int(tam - alto) - 1
        oro = PALETA["Y"]
        for x in range(int(cx - 6), int(cx + 6)):
            img.putpixel((x, top), oro)
            img.putpixel((x, top - 1), oro)
        for x in (int(cx - 6), int(cx - 1), int(cx + 4)):
            for dy in range(2, 5):
                img.putpixel((x, top - dy), oro)
                img.putpixel((x + 1, top - dy), oro)
        img.putpixel((int(cx - 1), top - 1), (220, 60, 80, 255))
        img.putpixel((int(cx), top - 1), (220, 60, 80, 255))
    return contornear(img)


def slime():
    hoja = Image.new("RGBA", (16 * 2, 16))
    hoja.paste(slime_cuadro(16, 13, 9, (110, 200, 90, 255), (200, 245, 170, 255)), (0, 0))
    hoja.paste(slime_cuadro(16, 15, 7, (110, 200, 90, 255), (200, 245, 170, 255)), (16, 0))
    return hoja


def rey_slime():
    hoja = Image.new("RGBA", (32 * 2, 32))
    hoja.paste(slime_cuadro(32, 26, 19, (150, 90, 200, 255), (220, 190, 245, 255), True), (0, 0))
    hoja.paste(slime_cuadro(32, 29, 16, (150, 90, 200, 255), (220, 190, 245, 255), True), (32, 0))
    return hoja


SETA = [
    "................",
    "................",
    ".....RRRRRR.....",
    "...RRWRRRRWRR...",
    "..RRWWRRRRRRRR..",
    "..RRRRRRRWWRRR..",
    ".RRRRWRRRWWRRRR.",
    ".RRRRRRRRRRRRRR.",
    "....SSSSSSSS....",
    "....SKSSKSSS....",
    "....SKSSKSSS....",
    "....SSSSSSSS....",
    ".....SSSSSS.....",
]
SETA_PIES = [
    [".....OO..OO.....", ".....OO..OO....."],
    ["....OO....OO....", "................"],
]


def seta():
    hoja = Image.new("RGBA", (16 * 2, 16))
    for i, pies in enumerate(SETA_PIES):
        filas = (SETA if i == 0 else SETA[1:] + ["................"]) + pies
        filas = filas[:16]
        filas += ["................"] * (16 - len(filas))
        img = desde_texto([f.replace("R", "H") for f in filas], 16)
        # sombrero rojo
        for y in range(16):
            for x in range(16):
                if img.getpixel((x, y)) == PALETA["H"]:
                    img.putpixel((x, y), (214, 64, 64, 255))
        hoja.paste(contornear(img), (i * 16, 0))
    return hoja


def murcielago():
    hoja = Image.new("RGBA", (16 * 2, 16))
    cuerpo_c = (92, 70, 120, 255)
    ala_c = (122, 96, 156, 255)
    for i in range(2):
        img = Image.new("RGBA", (16, 16))
        elipse(img, 8, 8, 3.5, 3.5, cuerpo_c)
        img.putpixel((6, 4), cuerpo_c)
        img.putpixel((10, 4), cuerpo_c)
        if i == 0:  # alas arriba
            for x in range(0, 6):
                for y in range(3 + x // 2, 8):
                    img.putpixel((x, y), ala_c)
                    img.putpixel((15 - x, y), ala_c)
        else:  # alas abajo
            for x in range(0, 6):
                for y in range(8, 12 - x // 2):
                    img.putpixel((x, y), ala_c)
                    img.putpixel((15 - x, y), ala_c)
        img.putpixel((6, 7), (250, 220, 90, 255))
        img.putpixel((9, 7), (250, 220, 90, 255))
        img.putpixel((7, 10), (255, 255, 255, 255))
        hoja.paste(contornear(img), (i * 16, 0))
    return hoja


# --- Fuente pixel 3x5 (mayúsculas, números y signos) ---------------------------
# Cada carácter ocupa una celda de 4x6 en una fila (3x5 + 1 px de separación).
# El orden debe coincidir con CARACTERES en scripts/interfaz/texto_pixel.gd.
CARACTERES = " 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ/:+-!.%?x(),"
GLIFOS = {
    " ": ["...", "...", "...", "...", "..."],
    "0": ["###", "#.#", "#.#", "#.#", "###"],
    "1": [".#.", "##.", ".#.", ".#.", "###"],
    "2": ["##.", "..#", ".#.", "#..", "###"],
    "3": ["##.", "..#", ".#.", "..#", "##."],
    "4": ["#.#", "#.#", "###", "..#", "..#"],
    "5": ["###", "#..", "##.", "..#", "##."],
    "6": [".##", "#..", "###", "#.#", "###"],
    "7": ["###", "..#", ".#.", ".#.", ".#."],
    "8": ["###", "#.#", "###", "#.#", "###"],
    "9": ["###", "#.#", "###", "..#", "##."],
    "A": [".#.", "#.#", "###", "#.#", "#.#"],
    "B": ["##.", "#.#", "##.", "#.#", "##."],
    "C": [".##", "#..", "#..", "#..", ".##"],
    "D": ["##.", "#.#", "#.#", "#.#", "##."],
    "E": ["###", "#..", "##.", "#..", "###"],
    "F": ["###", "#..", "##.", "#..", "#.."],
    "G": [".##", "#..", "#.#", "#.#", ".##"],
    "H": ["#.#", "#.#", "###", "#.#", "#.#"],
    "I": ["###", ".#.", ".#.", ".#.", "###"],
    "J": ["..#", "..#", "..#", "#.#", ".#."],
    "K": ["#.#", "#.#", "##.", "#.#", "#.#"],
    "L": ["#..", "#..", "#..", "#..", "###"],
    "M": ["#.#", "###", "###", "#.#", "#.#"],
    "N": ["##.", "#.#", "#.#", "#.#", "#.#"],
    "O": [".#.", "#.#", "#.#", "#.#", ".#."],
    "P": ["##.", "#.#", "##.", "#..", "#.."],
    "Q": [".#.", "#.#", "#.#", "##.", ".##"],
    "R": ["##.", "#.#", "##.", "#.#", "#.#"],
    "S": [".##", "#..", ".#.", "..#", "##."],
    "T": ["###", ".#.", ".#.", ".#.", ".#."],
    "U": ["#.#", "#.#", "#.#", "#.#", "###"],
    "V": ["#.#", "#.#", "#.#", "#.#", ".#."],
    "W": ["#.#", "#.#", "###", "###", "#.#"],
    "X": ["#.#", "#.#", ".#.", "#.#", "#.#"],
    "Y": ["#.#", "#.#", ".#.", ".#.", ".#."],
    "Z": ["###", "..#", ".#.", "#..", "###"],
    "/": ["..#", "..#", ".#.", "#..", "#.."],
    ":": ["...", ".#.", "...", ".#.", "..."],
    "+": ["...", ".#.", "###", ".#.", "..."],
    "-": ["...", "...", "###", "...", "..."],
    "!": [".#.", ".#.", ".#.", "...", ".#."],
    ".": ["...", "...", "...", "...", ".#."],
    "%": ["#.#", "..#", ".#.", "#..", "#.#"],
    "?": ["##.", "..#", ".#.", "...", ".#."],
    "x": ["...", "#.#", ".#.", "#.#", "..."],
    "(": [".#.", "#..", "#..", "#..", ".#."],
    ")": [".#.", "..#", "..#", "..#", ".#."],
    ",": ["...", "...", "...", ".#.", "#.."],
}


def fuente():
    img = Image.new("RGBA", (4 * len(CARACTERES), 6))
    for i, c in enumerate(CARACTERES):
        for y, fila in enumerate(GLIFOS[c]):
            for x, p in enumerate(fila):
                if p == "#":
                    img.putpixel((i * 4 + x, y), (255, 255, 255, 255))
    return img


# --- Iconos de la interfaz de combate -------------------------------------------
def icono_dibujo(filas, colores):
    img = Image.new("RGBA", (len(filas[0]), len(filas)))
    for y, fila in enumerate(filas):
        for x, c in enumerate(fila):
            if c != ".":
                img.putpixel((x, y), colores[c])
    return img


COLORES_ICONO = {
    "W": (255, 255, 255, 255),
    "G": (205, 214, 228, 255),
    "Y": (236, 188, 64, 255),
    "O": (178, 120, 30, 255),
    "R": (226, 72, 80, 255),
    "r": (150, 40, 60, 255),
    "V": (120, 220, 120, 255),
    "K": (27, 27, 47, 255),
}

ICONOS_COMBATE = {
    # Habilidad: Golpe triple (tres cortes).
    "hab_golpe_triple": [
        "....W..W..",
        "...GW.GW.W",
        "..GW.GW.GW",
        ".GW.GW.GW.",
        "GW.GW.GW..",
        "W.GW.GW...",
        "..W.GW....",
        "....W.....",
        "..........",
        "..........",
    ],
    # Habilidad: Segundo aliento (corazón con cruz).
    "hab_segundo_aliento": [
        "..........",
        ".RR...RR..",
        "RRRR.RRRR.",
        "RRRRWRRRR.",
        "RRRWWWRRR.",
        ".RRRWRRR..",
        "..RRRRR...",
        "...RRR....",
        "....R.....",
        "..........",
    ],
    # Subir de piso al ganar (flecha arriba) y repetir piso (flechas en círculo).
    "icono_subir": [
        "....V....",
        "...VVV...",
        "..VVVVV..",
        ".VV.V.VV.",
        "....V....",
        "....V....",
        "....V....",
    ],
    "icono_repetir": [
        "..WWWW.W.",
        ".W....WW.",
        "W....WWW.",
        "W........",
        "W.......W",
        ".WW....W.",
        "...WWWW..",
    ],
    # Casillas del menú de pisos.
    "casilla_si": [
        "KKKKKKK",
        "KVVVVVK",
        "KVVVVWK",
        "KWVVWVK",
        "KVWWVVK",
        "KVVVVVK",
        "KKKKKKK",
    ],
    "casilla_no": [
        "GGGGGGG",
        "G.....G",
        "G.....G",
        "G.....G",
        "G.....G",
        "G.....G",
        "GGGGGGG",
    ],
    "moneda": [
        ".YYY.",
        "YYOYY",
        "YYOYY",
        "YYOYY",
        ".YYY.",
    ],
}


def main():
    os.makedirs(SALIDA, exist_ok=True)
    archivos = {
        "heroe": heroe(),
        "suelo": suelo(),
        "arbol": arbol(),
        "arbusto": arbusto(),
        "roca": roca(),
        "fondo_montanas": fondo(70, [(1, 14, 0.0), (3, 7, 1.3), (5, 3, 2.1)], (120, 140, 190, 255), (235, 240, 250, 255)),
        "fondo_colinas": fondo(48, [(2, 6, 0.7), (4, 4, 2.4), (7, 2, 0.2)], (110, 170, 120, 255)),
    }
    for nombre, filas in ICONOS.items():
        archivos[nombre] = icono(filas)
    archivos.update({
        "heroe_ataque": heroe_ataque(),
        "slime": slime(),
        "rey_slime": rey_slime(),
        "seta": seta(),
        "murcielago": murcielago(),
        "fuente": fuente(),
    })
    for nombre, filas in ICONOS_COMBATE.items():
        archivos[nombre] = icono_dibujo(filas, COLORES_ICONO)
    for nombre, img in archivos.items():
        img.save(os.path.join(SALIDA, nombre + ".png"))
        print("ok", nombre)


if __name__ == "__main__":
    main()
