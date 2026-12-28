"""Effect recipes: a v1 native effect ("kind/name") lowered to the fixed v2 blocks, one fixed lowering each.

One module per effect, recipes/<kind>_<name with - as _>.py, with either
    filter(t, ctx)   text filter: changes the text it draws (_util.TextFx: the element's GLYPH layer, colour map,
                     wave, curves, gain, layers below/above, or layers drawn instead)
    build(ctx)       box effect: returns a list of _util.LSpec (layers in the effect's box, bottom to top)
Recipes are visually close to the v1 effect of the same name (deff/src/...), not pixel identical. Deterministic:
integers only, seeded with v1's integer hash (deff_hash), no Python hash or set order. Animated parameters are
_util.Curve (const, linear, periodic) on the slide clock; the compiler turns them into timeline pieces. An effect
without a recipe is a compile error naming it (NoRecipe). ctx: _util.Ctx."""
import importlib
import os

HERE = os.path.dirname(os.path.abspath(__file__))


class NoRecipe(Exception):
    pass


def module_name(effect):
    kind, name = effect.split("/", 1)
    return "%s_%s" % (kind, name.replace("-", "_"))


def find(effect):
    mod = module_name(effect)
    if not os.path.exists(os.path.join(HERE, mod + ".py")):
        raise NoRecipe("effect %s has no v2 recipe (v2/compiler/recipes/%s.py)" % (effect, mod))
    return importlib.import_module("recipes." + mod)


def available():
    return sorted(f[:-3] for f in os.listdir(HERE) if f.endswith(".py") and not f.startswith("_"))
