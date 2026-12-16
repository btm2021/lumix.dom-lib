/* fxplay: host player for the package tests (packages/TESTS/run.py). Plays one scene frame by frame on the real
 * runtime (rt + rt_script, sources of lumix.compiler-runtime/runtime; nothing here changes them) and prints one line:
 *   status=ok|stop:<code>@line<n>|load:<code> scripts=<n> mem=<bytes> init=<steps of frame 0>
 *   avg=<steps/frame, frames 1..N-1> max=<steps> cut=<budget cutoffs> h<frame>=<canvas hash> ...
 * Usage:
 *   fxplay lsb  bundle.lsb FRAMES [MARK...]   dom/script.py bundle; elements built by tests/script_scene.c, with the
 *                                             deterministic sys/ natives of that file (clock() = 10:00:00 + now)
 *   fxplay pdom scene.pdom FRAMES [MARK...]   .pdom through scene/rt_scene.c (rsc_load: no sys/ natives)
 * One frame every 16 ms (frame i at t = 16 i). MARK: frame numbers whose whole-panel hash (FNV-1a over R, G, B,
 * as ss_hash) is printed; with FXPLAY_PPM=dir also written to dir/f<frame>.ppm. Steps: sum of rts_stats()->steps over all scripts of that frame. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "rt_scene.h"
#include "script_scene.h"

static _Alignas(16) uint8_t arena[1 << 20];

static uint8_t *readf(const char *path, size_t *n)
{
    FILE *f = fopen(path, "rb");
    if (!f) { perror(path); exit(2); }
    fseek(f, 0, SEEK_END);
    *n = (size_t)ftell(f);
    fseek(f, 0, SEEK_SET);
    uint8_t *b = malloc(*n + 1);
    if (!b || fread(b, 1, *n, f) != *n) exit(2);
    fclose(f);
    return b;
}

#define MAXW 256
#define MAXH 128
static _Alignas(16) uint8_t R[MAXW * MAXH], G[MAXW * MAXH], B[MAXW * MAXH];
static uint32_t D[MAXH / 32];
static const uint8_t *get(void *u, const char *name, unsigned kind, unsigned w, unsigned h, size_t *len)
{
    return kind == 2 ? ss_sheet(u, name, w, h, len) : NULL;
}
static const rtl_assets_t assets = {get, NULL};
static void on_emit(void *u, const char *n, int32_t v) { (void)u, (void)n, (void)v; }

/* FXPLAY_PPM=dir: the panel at each mark as dir/f<frame>.ppm (for looking at an effect) */
static void dump(const char *dir, unsigned f, const lmx_planes_t *c)
{
    char path[512];
    snprintf(path, sizeof path, "%s/f%u.ppm", dir, f);
    FILE *o = fopen(path, "wb");
    if (!o) return;
    fprintf(o, "P6\n%u %u\n255\n", c->w, c->h);
    for (unsigned y = 0; y < c->h; y++)
        for (unsigned x = 0; x < c->w; x++) {
            size_t i = y * c->stride + x;
            fputc(c->r[i], o), fputc(c->g[i], o), fputc(c->b[i], o);
        }
    fclose(o);
}

int main(int argc, char **argv)
{
    if (argc < 4) {
        fprintf(stderr, "usage: fxplay lsb|pdom FILE FRAMES [MARK...]\n");
        return 2;
    }
    int pd = !strcmp(argv[1], "pdom");
    unsigned frames = (unsigned)atoi(argv[3]);
    size_t n;
    uint8_t *b = readf(argv[2], &n);
    rts_t *X = NULL;
    ss_t s;
    rsc_t *S = NULL;
    lmx_planes_t cv = {192, 64, 192, R, G, B, D}, *pc;
    unsigned scripts = 0;
    size_t mem = 0;
    if (pd) {
        rsc_info_t in;
        rsc_err_t err;
        uint16_t W = (uint16_t)(b[8] | b[9] << 8), H = (uint16_t)(b[10] | b[11] << 8);
        if (W > MAXW || H > MAXH) {
            printf("status=load:size\n");
            free(b);
            return 1;
        }
        cv.w = W, cv.h = H, cv.stride = (uint16_t)((W + 15) & ~15);
        if (rsc_check(b, n, W, H, &assets, &in, &err)) {
            printf("status=load:rtl%d/rts%d@line%u off=%u\n", err.l.code, err.s.code, err.s.line, (unsigned)err.s.off);
            free(b);
            return 1;
        }
        S = rsc_load(arena, sizeof arena, b, n, W, H, &assets, on_emit, NULL, 0, &err);
        if (!S) {
            printf("status=load:rtl%d/rts%d@line%u off=%u\n", err.l.code, err.s.code, err.s.line, (unsigned)err.s.off);
            free(b);
            return 1;
        }
        X = rsc_rts(S), scripts = in.s.scripts, mem = in.mem, pc = &cv;
    } else {
        rts_err_t err;
        int r = ss_load(&s, b, n, arena, sizeof arena, 0, &err);
        if (r) {
            printf("status=load:%d@line%u off=%u\n", r, err.line, (unsigned)err.off);
            free(b);
            return 1;
        }
        rts_info_t in;
        rts_check(s.S, s.s_len, s.E, s.e_len, &in, NULL);
        X = s.X, scripts = in.scripts, mem = s.used, pc = &s.cv;
    }
    unsigned long long total = 0;
    unsigned maxs = 0, init = 0;
    char marks[512] = "";
    size_t ml = 0;
    for (unsigned f = 0; f < frames; f++) {
        uint32_t t = f * 16u;
        if (pd) rsc_frame(S, t, pc);
        else {
            rts_frame(X, t);
            rt_frame(s.rt, t, pc);
        }
        memset(pc->dirty, 0, (pc->h + 31u) / 32u * 4u);
        unsigned st = 0;
        if (X)
            for (int k = 0; k < RTS_MAX_SCRIPTS; k++) st += rts_stats(X)->steps[k];
        if (f == 0) init = st;
        else {
            total += st;
            if (st > maxs) maxs = st;
        }
        for (int a = 4; a < argc; a++)
            if ((unsigned)atoi(argv[a]) == f && ml < sizeof marks - 32)
            {
                ml += (size_t)snprintf(marks + ml, sizeof marks - ml, " h%u=%08x", f, (unsigned)ss_hash(pc));
                if (getenv("FXPLAY_PPM")) dump(getenv("FXPLAY_PPM"), f, pc);
            }
    }
    /* status of every script */
    char status[64] = "ok";
    for (unsigned k = 0; X && k < scripts; k++) {
        rts_err_t e;
        int c = rts_status(X, (int)k, &e);
        if (c) {
            snprintf(status, sizeof status, "stop:%d@line%u", c, e.line);
            break;
        }
    }
    printf("status=%s scripts=%u mem=%zu init=%u avg=%.0f max=%u cut=%u", status, scripts, mem, init,
           frames > 1 ? (double)total / (frames - 1) : 0.0, maxs, X ? (unsigned)rts_stats(X)->cutoffs : 0);
    printf("%s\n", marks);
    free(b);
    return 0;
}
