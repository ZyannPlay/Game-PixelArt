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
    for nombre, img in archivos.items():
        img.save(os.path.join(SALIDA, nombre + ".png"))
        print("ok", nombre)


if __name__ == "__main__":
    main()
