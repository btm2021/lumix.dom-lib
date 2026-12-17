"""Built-in particle skins (ADR-0157 section 8): drawn here in code, no image files. A skin is a dict size -> list of
frames; a COV8 frame is a list of rows of '0'..'9' (coverage 0..255 in ninths), an RGBA frame a list of rows of palette
letters ('.' transparent). Sizes are the frame's larger side in px; the runtime never scales (the compiler picks a
size). 'dot' and 'plus' are the runtime's own shapes (0: 1 px, 1: plus), no sheet.

Frames of one size have one bounding box; particles.py pads every frame of a sheet to the largest one, centred."""

SHAPES = {"dot": 0, "plus": 1}  # runtime shapes, no sheet

COV8 = {
    "flake": {
        2: [["79", "97"]],
        3: [["505", "090", "505"]],
        5: [["50605", "05950", "69996", "05950", "50605"]],
    },
    "drop": {
        2: [["4", "9"]],
        3: [["3", "6", "9"]],
        4: [["2", "4", "7", "9"]],
    },
    "rect": {  # confetti: flat, edge-on, flat across (a flipping piece when looped)
        2: [["99", "00"], ["90", "90"], ["99", "99"]],
        3: [["999", "999", "000"], ["990", "990", "990"], ["999", "999", "999"]],
    },
    "heart": {
        3: [["909", "999", "090"]],
        5: [["09090", "99999", "99999", "09990", "00900"]],
        7: [["0990990", "9999999", "9999999", "0999990", "0099900", "0009000"]],
    },
    "petal": {  # a petal turning over (4 frames)
        3: [["970", "797", "079"], ["090", "595", "090"], ["079", "797", "970"], ["050", "999", "050"]],
    },
    "blossom": {  # five-petal flower (hoa mai), two turns
        5: [["00900", "99699", "09990", "09090", "00000"], ["00000", "09090", "09990", "99699", "00900"]],
    },
    "leaf": {  # a leaf turning in the wind (4 frames)
        4: [["0079", "0990", "9700"], ["0770", "9999", "0770"], ["9700", "0990", "0079"], ["0990", "9999", "0990"]],
    },
    "spark": {
        3: [["040", "494", "040"]],
        5: [["00400", "00700", "47974", "00700", "00400"]],
    },
    "ring": {  # bubble
        3: [["595", "909", "595"]],
        5: [["05950", "50005", "90009", "50005", "05950"]],
    },
    "streak": {  # meteor: head bottom-left, tail up-right (moving down-left)
        8: [["00000013", "00013576", "99975300"]],
    },
}

PAL = {
    ".": (0, 0, 0, 0),
    "R": (225, 30, 25, 255), "r": (150, 15, 10, 255), "Y": (255, 205, 60, 255), "y": (200, 145, 20, 255),
    "O": (255, 140, 40, 255), "W": (255, 250, 210, 255), "G": (255, 215, 90, 255),
}

RGBA = {
    "lantern": {  # red lantern, the glow flickers (2 frames)
        7: [["..Y..", ".RRR.", "RRYRR", "RYYYR", "RRYRR", ".RRR.", "..Y.."],
            ["..Y..", ".RRR.", "RROrR", "ROYOR", "RrORR", ".RRR.", "..y.."]],
    },
    "coin": {  # gold coin spinning (4 frames)
        5: [[".YYY.", "YWYYY", "YYyYY", "YYYyY", ".YYY."],
            ["..Y..", ".WYy.", ".YyY.", ".yYy.", "..Y.."],
            ["..Y..", "..W..", "..y..", "..Y..", "..y.."],
            ["..Y..", ".yYW.", ".YyY.", ".yYy.", "..Y.."]],
    },
    "envelope": {  # li xi: red envelope with a gold band, turning (2 frames)
        7: [["rRRRr", "RRRRR", "GGGGG", "RRGRR", "RRRRR", "RRRRR", "rRRRr"],
            [".rRr.", ".RRR.", ".GGG.", ".RGR.", ".RRR.", ".RRR.", ".rRr."]],
    },
}

NAMES = sorted(list(SHAPES) + list(COV8) + list(RGBA))


def frames(name, size):
    """-> (kind 'cov8' | 'rgba', w, h, [frame]) of a built-in skin at a size (None: its smallest); COV8 frame = w*h
    coverage, RGBA frame = w*h (r, g, b, a) straight alpha. KeyError when the skin or size does not exist."""
    kind, tab = ("cov8", COV8) if name in COV8 else ("rgba", RGBA)
    by = tab[name]
    rows = by[min(by) if size is None else size]
    h, w = len(rows[0]), len(rows[0][0])
    out = []
    for fr in rows:
        if kind == "cov8":
            out.append([min(255, int(c) * 255 // 9) for r in fr for c in r])
        else:
            out.append([PAL[c] for r in fr for c in r])
    return kind, w, h, out


def sizes(name):
    return sorted((COV8.get(name) or RGBA.get(name) or {}).keys())
