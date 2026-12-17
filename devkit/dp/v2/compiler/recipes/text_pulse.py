"""text/pulse -> the text layer's alpha times k(t) = 255 - 180 (255 - sin8(40 t)) / 255 (v1 scales the brightness;
over a dark background alpha looks the same). Period 65536 / 40 ms, 16 linear pieces per period."""
from recipes import _util as U


def filter(t, ctx):
    t.gain = U.Curve.periodic(lambda tm: 255 - 180 * (255 - U.sin8(tm * 40)) // 255, 16, 65536, 40)
