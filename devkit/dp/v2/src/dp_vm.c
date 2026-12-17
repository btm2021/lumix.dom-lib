/* dp_vm.c: script VM of the display processor (lmx_dpvm.h, dp_vm_internal.h, docs/V2_VM.md).
 * Semantics of numbers, strings, events, bindings and timers follow runtime/src/rt_script.c (the tree interpreter this
 * replaces) so that the same script gives the same frames; drawing goes to display processor registers instead of
 * pixels. Dispatch: computed goto by default where the compiler has it, a switch with -DDPVM_SWITCH. */
#include <string.h>

#include "lmx_dpvm.h"
#include "dp_vm_internal.h"

#define AL4(x) (((x) + 3u) & ~3u)
#define AL8(x) (((x) + 7u) & ~7u)
#define CUT 1 /* run(): out of budget */

typedef struct { int32_t from, to; uint32_t t0, dur; uint8_t flags, active, folded, pad; } tween_t; /* 20 */
typedef struct { uint32_t at; uint16_t fn, pad; } after_t;                                          /* 8 */
typedef struct { uint32_t pc, base; } frame_t;                                                      /* 8 */
typedef struct { int32_t steps; uint32_t rnd, err_pc; int16_t err; uint8_t cut, over; } scr_t;      /* 16 */
typedef struct { uint16_t spr_used, spr_high, txt_used, txt_high; } cvs_t;                          /* 8 */
typedef struct { uint8_t type; int32_t a, b; uint32_t h; } qev_t;
typedef union { uint8_t *p; uint64_t pad; } aptr_t;                                                 /* 8 on every target */

struct dpvm {
    const uint8_t *file;
    const dpvm_hdr_t *h;
    dp_t *dp;
    dpvm_host_t host;
    const uint32_t *code, *funcs;
    const dpvm_script_t *scripts;
    const dpvm_array_t *arrays;
    const dpvm_str_t *strs;
    const dpvm_field_t *fields;
    const dpvm_event_t *events;
    const dpvm_bind_t *binds;
    const uint16_t *deps;
    const dpvm_cell_t *cells;
    const dpvm_tween_t *tweens;
    const dpvm_canvas_t *canvas;
    const dpvm_tile_t *tiles;
    const dpvm_text_t *texts;
    const char *strtab;
    /* RAM */
    int32_t *g, *cell, *regs;
    uint32_t *dirty, *due;
    aptr_t *arr;
    tween_t *tw;
    after_t *aft;
    uint8_t *done, *tshown;
    scr_t *sc;
    frame_t *cs;
    cvs_t *cv;
    uint8_t *cvbuf[8];   /* buffer plane of canvas i (i < 8) */
    uint16_t cvstride[8];
    uint8_t cvink[8];    /* draw() painted something into the buffer of canvas i */
    uint8_t *cvdraw[8];  /* what draw() is painting (w * h, in the VM block): shown only if it differs */
    const dpvm_decl_t *decls;
    uint32_t *dupd, *dchg; /* per declared param / data: time of the last set; changed since the last frame (bits) */
    uint16_t go_pending;   /* go(n) of this frame: n + 1 */
    uint8_t *strs_ram, *fields_ram; /* per entry: len byte, cap + 1 bytes, padded to 4 */
    char *sbuf;          /* DPVM_STR_LEVELS x (DPVM_STR_MAX + 4) */
    uint8_t slen[DPVM_STR_LEVELS], sfull[DPVM_STR_LEVELS];
    int slev;
    qev_t q[DPVM_QUEUE];
    uint8_t nq, started;
    uint32_t t0, last, now;
    dpvm_stats_t st;
};
_Static_assert(sizeof(struct dpvm) <= DPVM_CTX_BYTES, "DPVM_CTX_BYTES too small");

/* ---------------- small helpers ---------------- */
static int32_t wrap(uint32_t v) { return (int32_t)v; }
static int32_t clampi(int64_t v) { return v > INT32_MAX ? INT32_MAX : v < INT32_MIN ? INT32_MIN : (int32_t)v; }
static int c16(int32_t v) { return v < -32768 ? -32768 : v > 32767 ? 32767 : v; }
static int s16(int32_t v) { return v < 0 ? 0 : v > 32767 ? 32767 : v; }
static uint32_t px_cost(int32_t w, int32_t h)
{
    w = w < 0 ? 0 : w > 4096 ? 4096 : w;
    h = h < 0 ? 0 : h > 4096 ? 4096 : h;
    return 1 + (uint32_t)(w * h) / 16u;
}

/* n / d for a 64-bit n and a 32-bit d != 0 with 32-bit divides only (the ESP32-S3 has no 64-bit divide) */
static uint64_t udiv64_32(uint64_t n, uint32_t d)
{
    uint32_t hi = (uint32_t)(n >> 32), lo = (uint32_t)n, qh = hi / d, r = hi % d, ql = 0;
    for (int i = 31; i >= 0; i--) {
        uint32_t top = r >> 31;
        r = (r << 1) | ((lo >> i) & 1u);
        if (top || r >= d) { r -= d; ql |= 1u << i; }
    }
    return (uint64_t)qh << 32 | ql;
}
/* trunc(n / d) for signed values, |n| < 2^63 */
static int64_t sdiv64_32(int64_t n, int32_t d)
{
    uint64_t un = n < 0 ? 0u - (uint64_t)n : (uint64_t)n;
    uint32_t ud = d < 0 ? 0u - (uint32_t)d : (uint32_t)d;
    uint64_t q = udiv64_32(un, ud);
    return (int64_t)(((n < 0) != (d < 0)) ? 0u - q : q);
}

static const int32_t SIN_Q[91] = {
    0, 1144, 2287, 3430, 4572, 5712, 6850, 7987, 9121, 10252, 11380, 12505, 13626, 14742, 15855, 16962, 18064, 19161,
    20252, 21336, 22415, 23486, 24550, 25607, 26656, 27697, 28729, 29753, 30767, 31772, 32768, 33754, 34729, 35693,
    36647, 37590, 38521, 39441, 40348, 41243, 42126, 42995, 43852, 44695, 45525, 46341, 47143, 47930, 48703, 49461,
    50203, 50931, 51643, 52339, 53020, 53684, 54332, 54963, 55578, 56175, 56756, 57319, 57865, 58393, 58903, 59396,
    59870, 60326, 60764, 61183, 61584, 61966, 62328, 62672, 62997, 63303, 63589, 63856, 64104, 64332, 64540, 64729,
    64898, 65048, 65177, 65287, 65376, 65446, 65496, 65526, 65536,
};
#define DEG360 (360 << 16)
static int32_t sin_a(int32_t a) /* a in [0, 360 deg) Q16.16 */
{
    unsigned d = (unsigned)(a >> 16), q = d / 90, r = d % 90;
    int32_t f = a & 0xFFFF, y0, y1;
    if (q & 1) y0 = SIN_Q[90 - r], y1 = SIN_Q[89 - r];
    else y0 = SIN_Q[r], y1 = SIN_Q[r + 1];
    int32_t y = y0 + (y1 - y0) * f / 65536;
    return q >= 2 ? -y : y;
}
static int32_t sin_q(int32_t deg, int cosine)
{
    int32_t a = deg % DEG360;
    if (a < 0) a += DEG360;
    if (cosine) a = (a + (90 << 16)) % DEG360;
    return sin_a(a);
}
static int32_t lerp_q(int32_t a, int32_t b, int32_t t)
{
    t = t < 0 ? 0 : t > 65536 ? 65536 : t;
    return clampi(a + ((int64_t)b - a) * t / 65536);
}

/* rt.c clampv: value range of an element property */
static int32_t clampv(unsigned p, int32_t v)
{
    int32_t lo = -32768, hi = 32767;
    switch (p) {
    case 2: case 3: case 11: case 12: lo = 0; break; /* w h clip_w clip_h */
    case 7: lo = 0; hi = 255; break;                  /* alpha */
    case 8: return v & 0xFFFFFF;                      /* color */
    case 13: return v != 0;                           /* visible */
    default: break;
    }
    return v < lo ? lo : v > hi ? hi : v;
}
static void cell_set(dpvm_t *V, unsigned c, int32_t v)
{
    const dpvm_cell_t *C = &V->cells[c];
    v = clampv(C->prop, v);
    if (V->cell[c] == v) return;
    V->cell[c] = v;
    if (C->slot != DPVM_NONE) dp_set_value(V->dp, C->slot, v);
}

/* ---------------- strings: bounded buffers, one per nesting level (rt_script.c sb_*) ---------------- */
#define SB(V) ((V)->sbuf + (size_t)((V)->slev - 1) * (DPVM_STR_MAX + 4u))
static unsigned u8cut(const char *s, unsigned len, unsigned cap)
{
    if (len <= cap) return len;
    while (cap > 0 && ((uint8_t)s[cap] & 0xC0) == 0x80) cap--;
    return cap;
}
static void sb_put(dpvm_t *V, const char *s, unsigned n)
{
    int l = V->slev - 1;
    if (V->sfull[l]) return;
    unsigned len = V->slen[l];
    if (n > DPVM_STR_MAX - len) n = u8cut(s, n, DPVM_STR_MAX - len), V->sfull[l] = 1;
    char *p = SB(V);
    memmove(p + len, s, n);
    V->slen[l] = (uint8_t)(len + n);
    p[len + n] = 0;
}
static void sb_int(dpvm_t *V, int32_t v, int width)
{
    char t[16];
    int k = 0;
    uint32_t u = v < 0 ? 0u - (uint32_t)v : (uint32_t)v;
    do t[k++] = (char)('0' + u % 10); while ((u /= 10) && k < 16);
    while (k < width && k < 16) t[k++] = '0';
    if (v < 0) sb_put(V, "-", 1);
    while (k) sb_put(V, &t[--k], 1);
}
static void sb_fix(dpvm_t *V, int32_t v, int d)
{
    int trim = d < 0;
    if (trim) d = 3;
    uint32_t u = v < 0 ? 0u - (uint32_t)v : (uint32_t)v, ip = u >> 16, pw = 1;
    for (int i = 0; i < d; i++) pw *= 10;
    uint32_t fp = (uint32_t)(((uint64_t)(u & 0xFFFF) * pw + 32768) >> 16);
    if (fp >= pw) ip++, fp -= pw;
    if (v < 0 && (ip || fp)) sb_put(V, "-", 1);
    sb_int(V, (int32_t)ip, 0);
    if (trim) while (d && fp % 10 == 0) fp /= 10, d--;
    if (d) {
        sb_put(V, ".", 1);
        sb_int(V, (int32_t)fp, d);
    }
}
static void sb_vnd(dpvm_t *V, int32_t v)
{
    char t[16];
    int k = 0, g = 0;
    uint32_t u = v < 0 ? 0u - (uint32_t)v : (uint32_t)v;
    do {
        if (g == 3) t[k++] = '.', g = 0;
        t[k++] = (char)('0' + u % 10), g++;
    } while ((u /= 10) && k < 15);
    if (v < 0) sb_put(V, "-", 1);
    while (k) sb_put(V, &t[--k], 1);
}
/* upper/lower case in place: ASCII and the Vietnamese letters (rt_script.c recase) */
static void recase(char *p, unsigned len, int up)
{
    uint8_t *s = (uint8_t *)p;
    for (unsigned i = 0; i < len; i++) {
        uint8_t c = s[i];
        if (c < 0x80) {
            if (up && c >= 'a' && c <= 'z') s[i] = (uint8_t)(c - 32);
            if (!up && c >= 'A' && c <= 'Z') s[i] = (uint8_t)(c + 32);
        } else if (c == 0xC3 && i + 1 < len) {
            uint8_t d = s[i + 1];
            if (up && d >= 0xA0 && d <= 0xBE && d != 0xB7) s[i + 1] = (uint8_t)(d - 0x20);
            if (!up && d >= 0x80 && d <= 0x9E && d != 0x97) s[i + 1] = (uint8_t)(d + 0x20);
            i++;
        } else if ((c == 0xC4 || c == 0xC5 || c == 0xC6) && i + 1 < len) {
            unsigned cp = ((unsigned)(c & 0x1F) << 6 | (s[i + 1] & 0x3Fu)) & ~1u;
            if (cp == 0x102 || cp == 0x110 || cp == 0x128 || cp == 0x168 || cp == 0x1A0)
                s[i + 1] = (uint8_t)(up ? s[i + 1] & ~1u : s[i + 1] | 1u);
            else if (cp == 0x1AE || cp == 0x1B0) {
                unsigned x = (unsigned)(c & 0x1F) << 6 | (s[i + 1] & 0x3Fu);
                if (up && x == 0x1B0) s[i + 1] = (uint8_t)(s[i + 1] - 1);
                if (!up && x == 0x1AF) s[i + 1] = (uint8_t)(s[i + 1] + 1);
            }
            i++;
        } else if (c == 0xE1 && i + 2 < len && (s[i + 1] == 0xBA || s[i + 1] == 0xBB)) {
            unsigned cp = 0x1000u | (unsigned)(s[i + 1] & 0x3F) << 6 | (s[i + 2] & 0x3Fu);
            if (cp >= 0x1EA0 && cp <= 0x1EF9) s[i + 2] = (uint8_t)(up ? s[i + 2] & ~1u : s[i + 2] | 1u);
            i += 2;
        } else if (c >= 0xC0)
            while (i + 1 < len && (s[i + 1] & 0xC0) == 0x80) i++;
    }
}

/* string variable / field i: [len][cap + 1 bytes], entries padded to 4 */
static uint8_t *str_at(const dpvm_t *V, unsigned i)
{
    uint8_t *p = V->strs_ram;
    for (unsigned k = 0; k < i; k++) p += AL4(V->strs[k].cap + 2u);
    return p;
}
static uint8_t *field_at(const dpvm_t *V, unsigned i)
{
    uint8_t *p = V->fields_ram;
    for (unsigned k = 0; k < i; k++) p += AL4(V->fields[k].cap + 2u);
    return p;
}
static void touch(dpvm_t *V, unsigned bit)
{
    if (bit != DPVM_NONE) V->dirty[bit >> 5] |= 1u << (bit & 31);
}

/* ---------------- canvas ---------------- */
static void cv_fill(dpvm_t *V, unsigned ci, int x, int y, int w, int h, int32_t idx)
{
    const dpvm_canvas_t *C = &V->canvas[ci];
    if (C->buf_slot == 0xFF || ci >= 8) return;
    if (x < 0) { w += x; x = 0; }
    if (y < 0) { h += y; y = 0; }
    if (x + w > C->w) w = C->w - x;
    if (y + h > C->h) h = C->h - y;
    if (w <= 0 || h <= 0) return;
    V->cvink[ci] = 1;
    uint8_t *p = V->cvdraw[ci] + (size_t)y * C->w + (size_t)x;
    for (int j = 0; j < h; j++, p += C->w) memset(p, idx, (size_t)w);
}
/* the painted buffer becomes the shown one; the layer is redrawn only when a pixel changed */
static void cv_commit(dpvm_t *V, unsigned ci)
{
    const dpvm_canvas_t *C = &V->canvas[ci];
    if (C->buf_slot == 0xFF || ci >= 8) return;
    int changed = 0;
    const uint8_t *s = V->cvdraw[ci];
    uint8_t *d = V->cvbuf[ci];
    for (unsigned y = 0; y < C->h; y++, s += C->w, d += V->cvstride[ci])
        if (memcmp(d, s, C->w)) { memcpy(d, s, C->w); changed = 1; }
    if (changed) dp_buffer_touch(V->dp, C->buf_slot);
    if (C->alive_slot != DPVM_NONE) dp_set_value(V->dp, C->alive_slot, V->cvink[ci]); /* an empty buffer is not composed */
}
static void cv_hide(dpvm_t *V, unsigned ci, unsigned what)
{
    const dpvm_canvas_t *C = &V->canvas[ci];
    cvs_t *S = &V->cv[ci];
    if (what & DPVM_BK_SPRITES) {
        for (unsigned i = S->spr_used; i < S->spr_high; i++) dp_set_value(V->dp, C->spr_slot0 + 3u * i + 2u, -1);
        S->spr_high = S->spr_used;
    }
    if (what & DPVM_BK_TEXTS) {
        for (unsigned i = S->txt_used; i < S->txt_high; i++) dp_set_text(V->dp, C->txt_tslot0 + i, "", 0);
        S->txt_high = S->txt_used;
    }
    if (what & DPVM_BK_TILES)
        for (unsigned i = 0; i < C->tile_n; i++)
            dp_set_value(V->dp, V->tiles[C->tile0 + i].slot0 + 2u, V->tshown[C->tile0 + i]);
}

/* ---------------- interpreter ---------------- */
/* string buffers a syscall needs open (S_OPEN opens one, the closing ones close what they read) */
static const uint8_t SNEED[DPVM_SYS_COUNT] = {
    [DPVM_SYS_S_LIT] = 1, [DPVM_SYS_S_VAR] = 1, [DPVM_SYS_S_FIELD] = 1, [DPVM_SYS_S_INT] = 1, [DPVM_SYS_S_FIX] = 1,
    [DPVM_SYS_S_PAD] = 1, [DPVM_SYS_S_FIXED] = 1, [DPVM_SYS_S_VND] = 1, [DPVM_SYS_S_MARK] = 1, [DPVM_SYS_S_CASE] = 1,
    [DPVM_SYS_S_SUB] = 1, [DPVM_SYS_S_SET] = 1, [DPVM_SYS_S_TEXT] = 1, [DPVM_SYS_S_EQ] = 2, [DPVM_SYS_S_NUM] = 1,
    [DPVM_SYS_S_SLEN] = 1, [DPVM_SYS_S_BYTES] = 1, [DPVM_SYS_S_TWIDTH] = 1, [DPVM_SYS_S_EMIT] = 1, [DPVM_SYS_D_TEXT] = 1,
};

#if defined(__GNUC__) && !defined(DPVM_SWITCH)
#define THREADED 1
#else
#define THREADED 0
#endif
#ifdef DPVM_STATS
#define COUNT() (V->st.insns++)
#else
#define COUNT() ((void)0)
#endif

#define A ((w >> 8) & 255u)
#define B ((w >> 16) & 255u)
#define C (w >> 24)
#define SB8 ((int32_t)(int8_t)(w >> 16))
#define SC8 ((int32_t)(int8_t)(w >> 24))
#define I16 ((int32_t)(int16_t)(w >> 16))
#define U16 (w >> 16)

/* Run function fn of script si with na arguments (npar registers are zeroed first). 0: done, CUT: out of budget,
 * else the DPVM_R_* code (the script is then stopped by the caller). */
static int run(dpvm_t *V, unsigned si, unsigned fn, const int32_t *args, unsigned na, unsigned npar)
{
    scr_t *S = &V->sc[si];
    const uint32_t *const code = V->code;
    const uint32_t *pc = code + V->funcs[fn];
    int32_t *r = V->regs;
    int32_t *const g = V->g;
    int32_t steps = S->steps;
    unsigned depth = 0;
    int fault = 0;
    uint32_t w;
    V->slev = 0;
    for (unsigned i = 0; i < npar; i++) r[i] = i < na ? args[i] : 0;
#if THREADED
    static const void *const tab[256] = {
#define X(n) [DPVM_OP_##n] = &&L_##n,
        DPVM_OPS(X)
#undef X
    };
#define OP(n) L_##n
#define NEXT do { COUNT(); w = *pc++; goto *tab[w & 255u]; } while (0)
    NEXT;
#else
#define OP(n) case DPVM_OP_##n
#define NEXT continue
    for (;;) {
        COUNT();
        w = *pc++;
        switch (w & 255u) {
#endif
#define BACK(off) do { if ((off) < 0 && --steps < 0) goto cut; pc += (off); } while (0)
#define BIN(n, e) OP(n): { const int32_t x = r[B], y = r[C]; (void)x; (void)y; r[A] = (e); } NEXT
#define JCC(n, e) OP(n): if (e) { const int32_t o = SC8; BACK(o); } NEXT
    OP(HALT): fault = DPVM_R_INDEX; goto out;
    OP(MOV): r[A] = r[B]; NEXT;
    OP(LI): r[A] = I16; NEXT;
    OP(LIW): r[A] = (int32_t)*pc++; NEXT;
    BIN(ADD, wrap((uint32_t)x + (uint32_t)y));
    BIN(SUB, wrap((uint32_t)x - (uint32_t)y));
    BIN(MUL, wrap((uint32_t)x * (uint32_t)y));
    BIN(AND, x & y);
    BIN(OR, x | y);
    BIN(XOR, x ^ y);
    BIN(SHL, wrap((uint32_t)x << (y & 31)));
    BIN(SHR, x >> (y & 31));
    OP(DIV): {
        const int32_t x = r[B], y = r[C];
        if (!y) { fault = DPVM_R_DIV0; goto out; }
        r[A] = y == -1 ? wrap(0u - (uint32_t)x) : x / y;
    } NEXT;
    OP(MOD): {
        const int32_t x = r[B], y = r[C];
        if (!y) { fault = DPVM_R_DIV0; goto out; }
        r[A] = y == -1 ? 0 : x % y;
    } NEXT;
    BIN(MULQ, wrap((uint32_t)(uint64_t)(((int64_t)x * y) >> 16)));
    OP(DIVQ): {
        const int32_t x = r[B], y = r[C];
        if (!y) { fault = DPVM_R_DIV0; goto out; }
        r[A] = wrap((uint32_t)(uint64_t)sdiv64_32((int64_t)x * 65536, y));
    } NEXT;
    OP(ADDI): r[A] = wrap((uint32_t)r[B] + (uint32_t)SC8); NEXT;
    OP(MULI): r[A] = wrap((uint32_t)r[B] * (uint32_t)SC8); NEXT;
    OP(ANDI): r[A] = r[B] & (int32_t)C; NEXT;
    OP(SHLI): r[A] = wrap((uint32_t)r[B] << (C & 31u)); NEXT;
    OP(SHRI): r[A] = r[B] >> (C & 31u); NEXT;
    OP(NEG): r[A] = wrap(0u - (uint32_t)r[B]); NEXT;
    OP(NOT): r[A] = !r[B]; NEXT;
    OP(BNOT): r[A] = ~r[B]; NEXT;
    OP(ABS): { const int32_t x = r[B]; r[A] = x < 0 ? wrap(0u - (uint32_t)x) : x; } NEXT;
    BIN(MIN, x < y ? x : y);
    BIN(MAX, x > y ? x : y);
    BIN(EQ, x == y);
    BIN(NE, x != y);
    BIN(LT, x < y);
    BIN(LE, x <= y);
    OP(EQI): r[A] = r[B] == SC8; NEXT;
    OP(NEI): r[A] = r[B] != SC8; NEXT;
    OP(LTI): r[A] = r[B] < SC8; NEXT;
    OP(LEI): r[A] = r[B] <= SC8; NEXT;
    OP(GTI): r[A] = r[B] > SC8; NEXT;
    OP(GEI): r[A] = r[B] >= SC8; NEXT;
    OP(JMP): { const int32_t o = I16; BACK(o); } NEXT;
    OP(JZ): if (!r[A]) { const int32_t o = I16; BACK(o); } NEXT;
    OP(JNZ): if (r[A]) { const int32_t o = I16; BACK(o); } NEXT;
    JCC(JEQ, r[A] == r[B]);
    JCC(JNE, r[A] != r[B]);
    JCC(JLT, r[A] < r[B]);
    JCC(JLE, r[A] <= r[B]);
    JCC(JEQI, r[A] == SB8);
    JCC(JNEI, r[A] != SB8);
    JCC(JLTI, r[A] < SB8);
    JCC(JLEI, r[A] <= SB8);
    JCC(JGTI, r[A] > SB8);
    JCC(JGEI, r[A] >= SB8);
    OP(GLD): r[A] = g[U16]; NEXT;
    OP(GST): g[U16] = r[A]; NEXT;
    OP(GSTD): {
        const unsigned k = U16;
        const int32_t v = r[A];
        if (g[k] != v) { g[k] = v; V->dirty[k >> 5] |= 1u << (k & 31); }
    } NEXT;
    /* array index: one compare (dpvm_check proves the array and its element size, not the index; the compiler's
     * range proofs are not carried in the file). Out of range: DPVM_R_INDEX, as CHK. */
#define AIDX(i) const uint32_t i = (uint32_t)r[C]; if (i >= V->arrays[B].len) { fault = DPVM_R_INDEX; goto out; }
    OP(ALDB): { AIDX(i); r[A] = V->arr[B].p[i]; } NEXT;
    OP(ALDW): { AIDX(i); r[A] = ((const int32_t *)(const void *)V->arr[B].p)[i]; } NEXT;
    OP(ASTB): { AIDX(i); V->arr[B].p[i] = (uint8_t)r[A]; } NEXT;
    OP(ASTW): { AIDX(i); ((int32_t *)(void *)V->arr[B].p)[i] = r[A]; } NEXT;
    OP(ASTBD): {
        AIDX(i);
        uint8_t *p = &V->arr[B].p[i];
        const uint8_t v = (uint8_t)r[A];
        if (*p != v) { *p = v; touch(V, V->arrays[B].dirty); }
    } NEXT;
    OP(ASTWD): {
        AIDX(i);
        int32_t *p = &((int32_t *)(void *)V->arr[B].p)[i];
        if (*p != r[A]) { *p = r[A]; touch(V, V->arrays[B].dirty); }
    } NEXT;
    OP(CHK): if ((uint32_t)r[A] >= V->arrays[B].len) { fault = DPVM_R_INDEX; goto out; } NEXT;
    OP(PGET): r[A] = V->cell[U16]; NEXT;
    OP(PSET): cell_set(V, U16, r[A]); NEXT;
    OP(CALL):
        if (--steps < 0) goto cut;
        V->cs[depth].pc = (uint32_t)(pc - code);
        V->cs[depth].base = (uint32_t)(r - V->regs);
        depth++;
        r += A;
        pc = code + V->funcs[U16];
        NEXT;
    OP(RET): r[0] = r[A]; /* fall through */
    OP(RET0):
        if (!depth) goto out;
        depth--;
        pc = code + V->cs[depth].pc;
        r = V->regs + V->cs[depth].base;
        NEXT;
    OP(RAND): {
        const int32_t n = r[B];
        uint32_t x = S->rnd;
        if (n <= 0) r[A] = 0;
        else {
            x ^= x << 13, x ^= x >> 17, x ^= x << 5;
            S->rnd = x;
            r[A] = (int32_t)(x % (uint32_t)n);
        }
    } NEXT;
    OP(SYS): {
        int32_t *a = r + B;
        const unsigned ci = V->scripts[si].canvas;
        if (--steps < 0) goto cut;
        /* open string buffers the syscall needs (the nesting is not proved by dpvm_check: one compare here) */
        if (V->slev < (int)(A < DPVM_SYS_COUNT ? SNEED[A] : 0u) || (A == DPVM_SYS_NATIVE && (*pc >> 16) && V->slev < 1)) {
            fault = DPVM_R_DEPTH;
            goto out;
        }
#define CHARGE(c) do { uint32_t c_ = (c); if (c_ > 0x40000000u) c_ = 0x40000000u; steps -= (int32_t)c_; if (steps < 0) goto cut; } while (0)
        switch (A) {
        case DPVM_SYS_S_OPEN:
            if (V->slev >= (int)DPVM_STR_LEVELS) { fault = DPVM_R_DEPTH; goto out; }
            V->slen[V->slev] = 0, V->sfull[V->slev] = 0;
            V->slev++;
            SB(V)[0] = 0;
            break;
        case DPVM_SYS_S_LIT: sb_put(V, V->strtab + *pc++, C); break;
        case DPVM_SYS_S_VAR: { const uint8_t *s = str_at(V, *pc++); sb_put(V, (const char *)s + 1, s[0]); break; }
        case DPVM_SYS_S_FIELD: { const uint8_t *s = field_at(V, *pc++); sb_put(V, (const char *)s + 1, s[0]); break; }
        case DPVM_SYS_S_INT: sb_int(V, a[0], 0); break;
        case DPVM_SYS_S_FIX: sb_fix(V, a[0], -1); break;
        case DPVM_SYS_S_PAD: sb_int(V, a[0], a[1] < 0 ? 0 : a[1] > 12 ? 12 : a[1]); break;
        case DPVM_SYS_S_FIXED: sb_fix(V, a[0], a[1] < 0 ? 0 : a[1] > 4 ? 4 : a[1]); break;
        case DPVM_SYS_S_VND: sb_vnd(V, a[0]); break;
        case DPVM_SYS_S_MARK: a[0] = V->slen[V->slev - 1]; break;
        case DPVM_SYS_S_CASE:
            if ((uint32_t)a[0] > V->slen[V->slev - 1]) { fault = DPVM_R_INDEX; goto out; } /* a mark of this buffer */
            recase(SB(V) + a[0], V->slen[V->slev - 1] - (unsigned)a[0], (int)C);
            break;
        case DPVM_SYS_S_SUB: {
            if ((uint32_t)a[0] > V->slen[V->slev - 1]) { fault = DPVM_R_INDEX; goto out; }
            const unsigned at = (unsigned)a[0];
            char *p = SB(V) + at;
            unsigned len = V->slen[V->slev - 1] - at, i = 0, s0, e0;
            const int32_t st = a[1] < 0 ? 0 : a[1], cn = a[2] < 0 ? 0 : a[2];
            for (int32_t j = 0; i < len && j < st; j++)
                for (i++; i < len && ((uint8_t)p[i] & 0xC0) == 0x80; i++) {}
            s0 = i;
            for (int32_t j = 0; i < len && j < cn; j++)
                for (i++; i < len && ((uint8_t)p[i] & 0xC0) == 0x80; i++) {}
            e0 = i;
            memmove(p, p + s0, e0 - s0);
            V->slen[V->slev - 1] = (uint8_t)(at + (e0 - s0));
            p[e0 - s0] = 0;
            break;
        }
        case DPVM_SYS_S_SET: {
            const unsigned vi = *pc++;
            uint8_t *s = str_at(V, vi);
            const char *b = SB(V);
            const unsigned len = u8cut(b, V->slen[V->slev - 1], V->strs[vi].cap);
            if (len != s[0] || memcmp(s + 1, b, len)) {
                memcpy(s + 1, b, len);
                s[1 + len] = 0;
                s[0] = (uint8_t)len;
                touch(V, V->strs[vi].dirty);
            }
            V->slev--;
            break;
        }
        case DPVM_SYS_S_TEXT: {
            const dpvm_text_t *T = &V->texts[*pc++];
            const char *b = SB(V);
            unsigned n = 0;
            while (n < T->cap && b[n]) n++; /* rt.c rt_text_set: cut at the capacity, whole characters */
            if (n == T->cap && b[n])
                while (n > 0 && ((uint8_t)b[n] & 0xC0) == 0x80) n--;
            dp_set_text(V->dp, T->tslot, b, n);
            V->slev--;
            break;
        }
        case DPVM_SYS_S_EQ: {
            const int l = V->slev - 1;
            const char *y = SB(V), *x = y - (DPVM_STR_MAX + 4u);
            a[0] = V->slen[l] == V->slen[l - 1] && !memcmp(x, y, V->slen[l]);
            V->slev -= 2;
            break;
        }
        case DPVM_SYS_S_NUM: {
            const char *p = SB(V);
            while (*p == ' ') p++;
            const int neg = *p == '-';
            if (*p == '-' || *p == '+') p++;
            int64_t v = 0;
            while (*p >= '0' && *p <= '9' && v < 0x80000000LL) v = v * 10 + (*p++ - '0');
            a[0] = clampi(neg ? -v : v);
            V->slev--;
            break;
        }
        case DPVM_SYS_S_SLEN: {
            const char *p = SB(V);
            int32_t n = 0;
            for (unsigned i = 0; i < V->slen[V->slev - 1]; i++) n += ((uint8_t)p[i] & 0xC0) != 0x80;
            a[0] = n;
            V->slev--;
            break;
        }
        case DPVM_SYS_S_BYTES: a[0] = V->slen[V->slev - 1]; V->slev--; break;
        case DPVM_SYS_S_TWIDTH: { /* 5x7 font: 6 px per character (rt.c run_width; every character has a glyph) */
            const char *p = SB(V);
            int32_t n = 0;
            for (unsigned i = 0; i < V->slen[V->slev - 1]; i++) n += ((uint8_t)p[i] & 0xC0) != 0x80;
            a[0] = n * 6;
            V->slev--;
            break;
        }
        case DPVM_SYS_S_EMIT:
            if (V->host.emit) V->host.emit(V->host.user, SB(V), a[0]);
            V->slev--;
            break;
        case DPVM_SYS_D_CLEAR:
            if (ci == DPVM_NONE) break;
            CHARGE(px_cost(V->canvas[ci].w, V->canvas[ci].h) - 1u);
            cv_fill(V, ci, 0, 0, 32767, 32767, a[0]);
            break;
        case DPVM_SYS_D_FILL:
            if (ci == DPVM_NONE) break;
            CHARGE(px_cost(a[2], a[3]) - 1u);
            cv_fill(V, ci, c16(a[0]), c16(a[1]), s16(a[2]), s16(a[3]), a[4]);
            break;
        case DPVM_SYS_D_PIXEL:
            if (ci != DPVM_NONE) cv_fill(V, ci, c16(a[0]), c16(a[1]), 1, 1, a[2]);
            break;
        case DPVM_SYS_D_SPRITE: {
            if (ci == DPVM_NONE) break;
            const dpvm_canvas_t *Cv = &V->canvas[ci];
            cvs_t *St = &V->cv[ci];
            CHARGE(px_cost(Cv->tw, Cv->th) - 1u);
            if (St->spr_used >= Cv->spr_n) break; /* more sprites than the compiler's bound: not drawn */
            const unsigned s0 = Cv->spr_slot0 + 3u * St->spr_used++;
            dp_set_value(V->dp, s0, c16(a[1]));
            dp_set_value(V->dp, s0 + 1u, c16(a[2]));
            dp_set_value(V->dp, s0 + 2u, a[0] >= 0 && a[0] < Cv->spr_frames ? a[0] : -1);
            break;
        }
        case DPVM_SYS_D_TEXT: {
            char *p = SB(V);
            unsigned n = V->slen[V->slev - 1];
            V->slev--;
            if (ci == DPVM_NONE) break;
            const dpvm_canvas_t *Cv = &V->canvas[ci];
            cvs_t *St = &V->cv[ci];
            CHARGE(n * 3u);
            if (St->txt_used >= Cv->txt_n) break;
            if (n > Cv->txt_cap) n = Cv->txt_cap;
            for (unsigned i = 0; i < n; i++) /* rt.c rt_draw_text: one 5x7 cell per byte, '?' outside ASCII */
                if ((uint8_t)p[i] < 0x20 || (uint8_t)p[i] > 0x7E) p[i] = '?';
            const unsigned k = St->txt_used++;
            dp_set_value(V->dp, Cv->txt_vslot0 + 3u * k, c16(a[0]));
            dp_set_value(V->dp, Cv->txt_vslot0 + 3u * k + 1u, c16(a[1]));
            dp_set_value(V->dp, Cv->txt_vslot0 + 3u * k + 2u, a[2] & 0xFFFFFF);
            dp_set_text(V->dp, Cv->txt_tslot0 + k, p, n);
            break;
        }
        case DPVM_SYS_D_TILES: {
            if (ci == DPVM_NONE) break;
            if (C >= V->canvas[ci].tile_n) { fault = DPVM_R_INDEX; goto out; } /* tile layer of the running script's canvas */
            const unsigned t = V->canvas[ci].tile0 + C;
            CHARGE(V->tiles[t].cost);
            dp_set_value(V->dp, V->tiles[t].slot0, c16(a[0]));
            dp_set_value(V->dp, V->tiles[t].slot0 + 1u, c16(a[1]));
            V->tshown[t] = 1;
            break;
        }
        case DPVM_SYS_ANIM: {
            const unsigned ti = *pc++;
            const unsigned p = V->cells[V->tweens[ti].cell].prop;
            if (a[2] < 0) a[2] = 0;
            V->tw[ti] = (tween_t){clampv(p, a[0]), clampv(p, a[1]), V->now, (uint32_t)a[2], (uint8_t)(a[3] & 7), 1, 0, 0};
            break;
        }
        case DPVM_SYS_STOP: V->tw[*pc++].active = 0; break;
        case DPVM_SYS_DONE: a[0] = !V->tw[*pc++].active; break;
        case DPVM_SYS_SETALL: {
            const dpvm_array_t *Ar = &V->arrays[C];
            CHARGE(Ar->len / 16u);
            if (Ar->bytes) memset(V->arr[C].p, a[0] & 0xFF, Ar->len);
            else
                for (unsigned i = 0; i < Ar->len; i++) ((int32_t *)(void *)V->arr[C].p)[i] = a[0];
            touch(V, Ar->dirty);
            break;
        }
        case DPVM_SYS_AFTER: {
            const dpvm_script_t *Sc = &V->scripts[si];
            const unsigned fnid = *pc++;
            unsigned i = 0;
            while (i < Sc->n_after && V->aft[Sc->after0 + i].fn != DPVM_NONE) i++;
            if (i == Sc->n_after) { fault = DPVM_R_TIMERS; goto out; }
            V->aft[Sc->after0 + i] = (after_t){V->now + (uint32_t)(a[0] < 0 ? 0 : a[0]), (uint16_t)fnid, 0};
            break;
        }
        case DPVM_SYS_STALE: {
            const unsigned di = *pc++;
            a[0] = V->decls[di].stale_ms && V->now - V->dupd[di] > V->decls[di].stale_ms;
            break;
        }
        case DPVM_SYS_GO: if (a[0] >= 0 && a[0] < 255) V->go_pending = (uint16_t)(a[0] + 1); break; /* next frame */
        case DPVM_SYS_NOW: a[0] = (int32_t)((V->now - V->t0) & 0x7FFFFFFFu); break;
        case DPVM_SYS_SEED: S->rnd = a[0] ? (uint32_t)a[0] : 1u; break;
        case DPVM_SYS_MULDIV:
            if (!a[2]) { fault = DPVM_R_DIV0; goto out; }
            a[0] = clampi(sdiv64_32((int64_t)a[0] * a[1], a[2]));
            break;
        case DPVM_SYS_HIT:
            a[0] = a[0] < (int64_t)a[4] + a[6] && a[4] < (int64_t)a[0] + a[2] && a[1] < (int64_t)a[5] + a[7] &&
                   a[5] < (int64_t)a[1] + a[3];
            break;
        case DPVM_SYS_CLAMP: a[0] = a[0] < a[1] ? a[1] : a[0] > a[2] ? a[2] : a[0]; break;
        case DPVM_SYS_LERP: a[0] = lerp_q(a[0], a[1], a[2]); break;
        case DPVM_SYS_MIX: {
            int32_t v = 0;
            for (int sh = 0; sh < 24; sh += 8) v |= lerp_q((a[0] >> sh) & 0xFF, (a[1] >> sh) & 0xFF, a[2]) << sh;
            a[0] = v;
            break;
        }
        case DPVM_SYS_SIN: a[0] = sin_q(a[0], 0); break;
        case DPVM_SYS_COS: a[0] = sin_q(a[0], 1); break;
        case DPVM_SYS_RGB: {
            int32_t v = 0;
            for (int j = 0; j < 3; j++) v = v << 8 | (a[j] < 0 ? 0 : a[j] > 255 ? 255 : a[j]);
            a[0] = v;
            break;
        }
        case DPVM_SYS_NATIVE: {
            const uint32_t im = *pc++;
            const char *s = (im >> 16) ? SB(V) : NULL;
            int32_t v[4] = {0, 0, 0, 0};
            for (unsigned i = 0; i < C && i < 4; i++) v[i] = a[i];
            a[0] = V->host.native ? V->host.native(V->host.user, im & 0xFFFFu, v, s, (V->now - V->t0) & 0x7FFFFFFFu) : 0;
            if (s) V->slev--;
            break;
        }
        default: fault = DPVM_R_INDEX; goto out;
        }
    } NEXT;
#if !THREADED
        default: fault = DPVM_R_INDEX; goto out;
        }
    }
#endif
cut:
    S->steps = -1;
    S->err_pc = (uint32_t)(pc - code);
    return CUT;
out:
    S->steps = steps;
    if (fault) S->err_pc = (uint32_t)(pc - code) - 1u;
    return fault;
}

/* ---------------- running ---------------- */
static void stop(dpvm_t *V, unsigned si, int code)
{
    V->sc[si].err = (int16_t)code;
    const unsigned ci = V->scripts[si].canvas;
    if (ci == DPVM_NONE) return;
    const dpvm_canvas_t *Cv = &V->canvas[ci];
    cvs_t *St = &V->cv[ci];
    /* the canvas shows its background (rt_script.c stop() fills it with the fallback colour): every layer empty */
    if (Cv->buf_slot != 0xFF && ci < 8) {
        memset(V->cvdraw[ci], 0, (size_t)Cv->w * Cv->h);
        V->cvink[ci] = 0;
        cv_commit(V, ci);
    }
    St->spr_used = St->txt_used = 0;
    memset(V->tshown + Cv->tile0, 0, Cv->tile_n);
    cv_hide(V, ci, DPVM_BK_SPRITES | DPVM_BK_TEXTS | DPVM_BK_TILES);
}

/* false if the script was cut or stopped */
static int run_fn(dpvm_t *V, unsigned si, unsigned fn, const int32_t *a, unsigned na, unsigned npar)
{
    scr_t *S = &V->sc[si];
    if (S->err || S->cut) return 0;
    const int rc = run(V, si, fn, a, na, npar);
    if (!rc) return 1;
    if (rc == CUT) {
        S->cut = 1;
        V->st.cutoffs++;
    } else
        stop(V, si, rc);
    return 0;
}

static void dispatch(dpvm_t *V, const dpvm_event_t *e, const int32_t *a, unsigned na)
{
    static const char *const ACTION[] = {"", "next", "prev", "pause", "resume", "screen_off"};
    scr_t *S = &V->sc[e->script];
    if (S->err || S->cut) return;
    if (e->act) {
        if (V->host.emit) V->host.emit(V->host.user, ACTION[e->act < 6 ? e->act : 0], 0);
        return;
    }
    run_fn(V, e->script, e->fn, a, e->npar <= na ? e->npar : 0, e->npar);
}

void dpvm_key(dpvm_t *V, int code)
{
    if (V->nq < DPVM_QUEUE) V->q[V->nq++] = (qev_t){DPVM_EV_KEY, code, 0, 0};
    else V->st.dropped++;
}
void dpvm_tap(dpvm_t *V, int x, int y)
{
    if (V->nq < DPVM_QUEUE) V->q[V->nq++] = (qev_t){DPVM_EV_TAP, x, y, 0};
    else V->st.dropped++;
}
void dpvm_command(dpvm_t *V, const char *name, int32_t arg)
{
    if (!name) return;
    if (V->nq < DPVM_QUEUE) V->q[V->nq++] = (qev_t){DPVM_EV_COMMAND, arg, 0, dp_name_hash(name)};
    else V->st.dropped++;
}
/* ---- declared param / data (rt_script.c rts_param_set*, rt_scene.c declared / text_num) ---- */
static int decl_of(const dpvm_t *V, uint32_t h)
{
    for (unsigned i = 0; i < V->h->n_decls; i++)
        if (V->decls[i].hash == h) return (int)i;
    return -1;
}
static void decl_changed(dpvm_t *V, int i)
{
    touch(V, V->decls[i].dirty);
    V->dchg[i >> 5] |= 1u << (i & 31);
}
int dpvm_param_set(dpvm_t *V, uint32_t name_hash, int32_t v)
{
    const int i = V ? decl_of(V, name_hash) : -1;
    if (i < 0) return DPVM_P_NAME;
    const dpvm_decl_t *d = &V->decls[i];
    if (d->type == DPVM_T_STR) return DPVM_P_TYPE;
    if (d->type == DPVM_T_BOOL) v = v != 0; /* the loader's rule (rt_load.c rtl_param_set); rts_param_set refuses 2 */
    if ((d->type == DPVM_T_ENUM && (v < 0 || v >= d->cap)) || (d->type == DPVM_T_COLOR && (v & ~0xFFFFFF))) return DPVM_P_RANGE;
    if (d->flags & DPVM_D_RANGE) v = v < d->min ? d->min : v > d->max ? d->max : v;
    V->dupd[i] = V->now;
    if (V->g[d->slot] != v) {
        V->g[d->slot] = v;
        decl_changed(V, i);
    }
    return DPVM_OK;
}
int dpvm_param_set_str(dpvm_t *V, uint32_t name_hash, const char *value)
{
    const int i = V ? decl_of(V, name_hash) : -1;
    if (i < 0) return DPVM_P_NAME;
    const dpvm_decl_t *d = &V->decls[i];
    if (d->type != DPVM_T_STR || !value) return DPVM_P_TYPE;
    uint8_t *s = str_at(V, d->slot);
    unsigned n = 0;
    while (n < V->strs[d->slot].cap && value[n]) n++;
    if (value[n]) n = u8cut(value, n + 1, n);
    V->dupd[i] = V->now;
    if (n != s[0] || memcmp(s + 1, value, n)) {
        memcpy(s + 1, value, n);
        s[1 + n] = 0;
        s[0] = (uint8_t)n;
        decl_changed(V, i);
    }
    return DPVM_OK;
}
/* a host text as a number of a declared type; 0: not a value of that type. No 64-bit divide: the fraction of a fix
 * is accumulated digit by digit in 1/2^32 units, rounded half away from zero as rt_scene.c text_num. */
static int text_num(unsigned ty, const char *s, int32_t *out)
{
    if (ty == DPVM_T_BOOL) {
        const int t = !strcmp(s, "1") || !strcmp(s, "true");
        if (!t && strcmp(s, "0") && strcmp(s, "false")) return 0;
        *out = t;
        return 1;
    }
    if (ty == DPVM_T_COLOR && s[0] == '#') {
        uint32_t c = 0;
        for (int i = 1; i <= 6; i++) {
            const char h = s[i];
            const unsigned d = h >= '0' && h <= '9' ? (unsigned)(h - '0') : h >= 'a' && h <= 'f' ? (unsigned)(h - 'a' + 10)
                             : h >= 'A' && h <= 'F' ? (unsigned)(h - 'A' + 10) : 16u;
            if (d > 15) return 0;
            c = c << 4 | d;
        }
        if (s[7]) return 0;
        *out = (int32_t)c;
        return 1;
    }
    if (ty != DPVM_T_INT && ty != DPVM_T_FIX && ty != DPVM_T_COLOR && ty != DPVM_T_TIME && ty != DPVM_T_ENUM) return 0;
    const int neg = *s == '-';
    if (*s == '-' || *s == '+') s++;
    uint64_t ip = 0;
    uint32_t fn = 0, fd = 1;
    int nd = 0;
    for (; *s >= '0' && *s <= '9'; s++, nd++) {
        if (nd == 10) return 0;
        ip = ip * 10 + (unsigned)(*s - '0');
    }
    if (!nd) return 0;
    if (ty == DPVM_T_FIX && *s == '.') {
        int nf = 0;
        for (s++; *s >= '0' && *s <= '9'; s++, nf++) {
            if (nf == 9) return 0;
            fn = fn * 10 + (unsigned)(*s - '0');
            fd *= 10;
        }
        if (!nf) return 0;
    }
    if (*s) return 0;
    /* fix: ip * 65536 + (fn * 131072 + fd) / (2 * fd); fn < fd <= 1e9, so the quotient is below 65537 */
    uint64_t v = ty == DPVM_T_FIX ? ip * 65536u + udiv64_32((uint64_t)fn * 131072u + fd, 2u * fd) : ip;
    if (v > (neg ? 2147483648ull : 2147483647ull)) return 0;
    *out = neg ? (int32_t)(0u - (uint32_t)v) : (int32_t)v;
    return 1;
}
static int declared(dpvm_t *V, uint32_t h, const char *value)
{
    const int i = decl_of(V, h);
    if (i < 0 || (V->decls[i].flags & DPVM_D_LOCK)) return 0; /* a locked param is not reached by a data push */
    if (V->decls[i].type == DPVM_T_STR) return dpvm_param_set_str(V, h, value) == DPVM_OK;
    int32_t v;
    return text_num(V->decls[i].type, value, &v) && dpvm_param_set(V, h, v) == DPVM_OK;
}

int dpvm_data(dpvm_t *V, const char *field, const char *value)
{
    if (!field || !value) return 0;
    const uint32_t h = dp_name_hash(field);
    for (unsigned f = 0; f < V->h->n_fields; f++) {
        if (V->fields[f].hash != h) continue;
        uint8_t *s = field_at(V, f);
        unsigned n = 0;
        while (n < V->fields[f].cap && value[n]) n++;
        if (value[n]) n = u8cut(value, n + 1, n);
        if (n != s[0] || memcmp(s + 1, value, n)) {
            memcpy(s + 1, value, n);
            s[1 + n] = 0;
            s[0] = (uint8_t)n;
            touch(V, V->fields[f].dirty);
        }
        return 1 + declared(V, h, value);
    }
    return declared(V, h, value);
}

static int is_dirty(const dpvm_t *V, unsigned bit)
{
    return bit != DPVM_NONE && (V->dirty[bit >> 5] >> (bit & 31) & 1u);
}
static int32_t tap_v(const dpvm_t *V, const dpvm_event_t *e, int k)
{
    return e->cell[k] != DPVM_NONE ? V->cell[e->cell[k]] : k < 4 ? e->box[k] : 1;
}

static int32_t lerp15(int32_t a, int32_t b, uint32_t e)
{
    return a + (int32_t)((int64_t)wrap((uint32_t)b - (uint32_t)a) * (int64_t)e / 32768);
}
/* rt.c anim_apply for rt_anim() animations: value of every running tween at now */
static void tweens(dpvm_t *V, uint32_t now)
{
    for (unsigned i = 0; i < V->h->n_tweens; i++) {
        tween_t *T = &V->tw[i];
        if (!T->active) continue;
        const unsigned rep = T->flags & 6u;
        if (now - T->t0 >= 0x40000000u && (T->folded || (int32_t)(now - T->t0) >= 0)) {
            const uint32_t per = (T->flags & 4u) ? 2u * T->dur : (T->flags & 2u) ? T->dur : 0u;
            T->t0 += (per ? (now - T->t0) / per : 0u) * per;
            T->folded = 1;
        }
        const uint32_t el = now - T->t0;
        uint32_t q = 0, p;
        int done = 0;
        if (!T->folded && (int32_t)el < 0) q = 0;
        else if (T->dur == 0 || (!rep && el >= T->dur)) done = 1;
        else if (T->flags & 4u) {
            const uint32_t ph = el % (2u * T->dur);
            q = ph <= T->dur ? ph : 2u * T->dur - ph;
        } else q = el % T->dur;
        p = done ? 32768u : (uint32_t)udiv64_32((uint64_t)q << 15, T->dur ? T->dur : 1u);
        if (T->flags & 1u) {
            const uint32_t p2 = (p * p) >> 15;
            p = (p2 * (3u * 32768u - 2u * p)) >> 15;
        }
        const unsigned c = V->tweens[i].cell;
        int32_t v;
        if (V->cells[c].prop != 8) v = lerp15(T->from, T->to, p);
        else {
            v = 0;
            for (int s = 16; s >= 0; s -= 8) v |= lerp15((T->from >> s) & 255, (T->to >> s) & 255, p) << s;
        }
        cell_set(V, c, v);
        if (done) T->active = 0;
    }
}

void dpvm_frame(dpvm_t *V, uint32_t now)
{
    const dpvm_hdr_t *H = V->h;
    const int first = !V->started;
    int32_t dt = first ? 0 : (int32_t)(now - V->last);
    V->now = now;
    V->st.binds = V->st.draws = 0;
    /* stale(): an age past stale_ms is held just past it, so it never comes around 2^32 ms (flux 1.6.3, 24/7) */
    for (unsigned i = 0; i < H->n_decls; i++)
        if (V->decls[i].stale_ms && now - V->dupd[i] > V->decls[i].stale_ms) V->dupd[i] = now - V->decls[i].stale_ms - 1u;
    for (unsigned i = 0; i < H->n_scripts; i++) V->sc[i].steps = (int32_t)V->scripts[i].budget, V->sc[i].cut = 0;
    if (V->go_pending) { /* go() of the last frame takes effect now (the last call won) */
        if (V->host.go) V->host.go(V->host.user, V->go_pending, now);
        V->go_pending = 0;
    }
    for (unsigned i = 0; first && i < H->n_scripts; i++) { /* init(): own budget, not retried */
        const dpvm_script_t *Sc = &V->scripts[i];
        scr_t *S = &V->sc[i];
        if (Sc->f_init == DPVM_NONE) continue;
        S->steps = (int32_t)(Sc->budget * DPVM_INIT_X < DPVM_INIT_MAX ? Sc->budget * DPVM_INIT_X : DPVM_INIT_MAX);
        if (!run_fn(V, i, Sc->f_init, NULL, 0, 0) && !S->err) stop(V, i, DPVM_R_BUDGET);
        S->steps = (int32_t)Sc->budget;
        S->cut = 0;
    }
    /* 1. inputs in arrival order */
    for (unsigned q = 0; q < V->nq; q++) {
        const qev_t *in = &V->q[q];
        for (unsigned i = 0; i < H->n_events; i++) {
            const dpvm_event_t *e = &V->events[i];
            if (e->kind != in->type) continue;
            if (e->kind == DPVM_EV_KEY && e->param == in->a) {
                int32_t a = in->a;
                dispatch(V, e, &a, 1);
            } else if (e->kind == DPVM_EV_COMMAND && (uint32_t)e->param == in->h) {
                int32_t a = in->a;
                dispatch(V, e, &a, 1);
            } else if (e->kind == DPVM_EV_TAP) {
                const int32_t x0 = tap_v(V, e, 0), y0 = tap_v(V, e, 1);
                if (tap_v(V, e, 4) && in->a >= x0 && in->b >= y0 && in->a < x0 + tap_v(V, e, 2) &&
                    in->b < y0 + tap_v(V, e, 3)) {
                    int32_t a[2] = {in->a - x0, in->b - y0};
                    dispatch(V, e, a, 2);
                }
            }
        }
    }
    V->nq = 0;
    /* 2. data changed, 3. timers */
    for (unsigned i = 0; i < H->n_events; i++) {
        const dpvm_event_t *e = &V->events[i];
        if (e->kind == DPVM_EV_CHANGE && is_dirty(V, V->fields[e->param].dirty)) dispatch(V, e, NULL, 0);
        else if (e->kind == DPVM_EV_DECL && (V->dchg[e->param >> 5] >> (e->param & 31) & 1)) dispatch(V, e, NULL, 0);
        else if (e->kind == DPVM_EV_EVERY && (int32_t)(now - V->due[i]) >= 0) {
            V->due[i] += (uint32_t)e->param; /* no drift; a late frame fires once, missed periods are dropped */
            if ((int32_t)(now - V->due[i]) >= 0) V->due[i] = now + (uint32_t)e->param;
            dispatch(V, e, NULL, 0);
        } else if (e->kind == DPVM_EV_AFTER && !V->done[i] && (int32_t)(now - V->due[i]) >= 0) {
            V->done[i] = 1;
            dispatch(V, e, NULL, 0);
        }
    }
    for (unsigned s = 0; s < H->n_scripts; s++) {
        const dpvm_script_t *Sc = &V->scripts[s];
        for (unsigned i = 0; i < Sc->n_after; i++) {
            after_t *T = &V->aft[Sc->after0 + i];
            if (T->fn != DPVM_NONE && (int32_t)(now - T->at) >= 0) {
                const unsigned fn = T->fn;
                T->fn = DPVM_NONE;
                run_fn(V, s, fn, NULL, 0, 0);
            }
        }
        if (Sc->f_update != DPVM_NONE) run_fn(V, s, Sc->f_update, &dt, Sc->upd_npar, Sc->upd_npar); /* 4. update(dt) */
    }
    /* 5. bindings and draw functions whose inputs changed */
    for (unsigned i = 0; i < H->n_binds; i++) {
        const dpvm_bind_t *b = &V->binds[i];
        int go = first;
        for (unsigned j = 0; j < b->ndep && !go; j++) go = V->deps[b->dep0 + j] == DPVM_NONE || is_dirty(V, V->deps[b->dep0 + j]);
        if (!go || V->sc[b->script].err || V->sc[b->script].cut) continue;
        if (!b->draw) {
            if (run_fn(V, b->script, b->fn, NULL, 0, 0)) V->st.binds++;
            continue;
        }
        const unsigned ci = b->canvas;
        const dpvm_canvas_t *Cv = &V->canvas[ci];
        cvs_t *St = &V->cv[ci];
        if ((b->draw & DPVM_BK_BUF) && ci < 8 && Cv->buf_slot != 0xFF)
            memset(V->cvdraw[ci], 0, (size_t)Cv->w * Cv->h), V->cvink[ci] = 0; /* a draw starts from an empty buffer */
        if (b->draw & DPVM_BK_SPRITES) St->spr_used = 0;
        if (b->draw & DPVM_BK_TEXTS) St->txt_used = 0;
        if (b->draw & DPVM_BK_TILES) memset(V->tshown + Cv->tile0, 0, Cv->tile_n);
        if (b->fn != DPVM_NONE && !run_fn(V, b->script, b->fn, NULL, 0, 0)) {
            /* cut or stopped half way: keep what the registers hold, except a half drawn buffer is still shown */
            if (b->draw & DPVM_BK_BUF) cv_commit(V, ci);
            if (St->spr_used > St->spr_high) St->spr_high = St->spr_used;
            if (St->txt_used > St->txt_high) St->txt_high = St->txt_used;
            continue;
        }
        V->st.draws++;
        if (b->draw & DPVM_BK_BUF) cv_commit(V, ci);
        cv_hide(V, ci, b->draw);
        if (St->spr_used > St->spr_high) St->spr_high = St->spr_used;
        if (St->txt_used > St->txt_high) St->txt_high = St->txt_used;
    }
    /* 6. overruns; arrays that are tile maps tell their layer; dirty bits cleared */
    for (unsigned s = 0; s < H->n_scripts; s++) {
        scr_t *S = &V->sc[s];
        V->st.steps[s] = V->scripts[s].budget - (uint32_t)(S->steps < 0 ? 0 : S->steps);
        if (S->cut && !S->err && ++S->over >= DPVM_OVERRUN_STOP) stop(V, s, DPVM_R_BUDGET);
        else if (!S->cut) S->over = 0;
    }
    for (unsigned i = 0; i < H->n_arrays; i++) {
        const dpvm_array_t *Ar = &V->arrays[i];
        if (Ar->ver_slot != DPVM_NONE && (first || is_dirty(V, Ar->dirty))) {
            dp_set_value(V->dp, Ar->ver_slot, (int32_t)(++V->due[H->n_events + i] & 0x7FFFFFFFu));
            if (Ar->buf_slot != 0xFF) dp_buffer_touch(V->dp, Ar->buf_slot);
        }
    }
    memset(V->dirty, 0, ((H->n_dirty + 31u) / 32u) * 4u);
    memset(V->dchg, 0, ((H->n_decls + 31u) / 32u) * 4u);
    tweens(V, now);
    V->started = 1;
    V->last = now;
}

/* ---------------- open ---------------- */
uint32_t dpvm_ram_needed(const uint8_t *prog) { return ((const dpvm_hdr_t *)(const void *)prog)->ram_bytes; }
int dpvm_crc_ok(const uint8_t *prog, uint32_t len)
{
    const dpvm_hdr_t *h = (const dpvm_hdr_t *)(const void *)prog;
    return len >= sizeof *h && h->magic == DPVM_MAGIC && h->file_size == len && dp_crc32(0, prog + 8, len - 8) == h->crc32;
}

/* The RAM block (mirrored by tools/dpvm.py ram_bytes): its size; with V, also every pointer of the context into m.
 * Arrays held by a display processor buffer (tile maps) take no RAM here; dpvm_open points them at the buffer. */
static uint64_t layout(dpvm_t *V, uint8_t *m, const dpvm_hdr_t *h, const uint8_t *prog)
{
    uint64_t off = DPVM_CTX_BYTES;
#define AL8Q(x) (((x) + 7u) & ~(uint64_t)7)
#define TAKE(dst, n) do { if (V) (dst) = (void *)(m + off); off += AL8Q((uint64_t)(n)); } while (0)
    TAKE(V->g, h->n_globals * 4u);
    TAKE(V->cell, h->n_cells * 4u);
    TAKE(V->regs, h->reg_words * 4u);
    TAKE(V->dirty, ((h->n_dirty + 31u) / 32u) * 4u);
    TAKE(V->due, (h->n_events + h->n_arrays) * 4u); /* timers; then the version counter of each array */
    TAKE(V->arr, h->n_arrays * 8u);
    TAKE(V->tw, h->n_tweens * (uint32_t)sizeof(tween_t));
    TAKE(V->aft, h->n_after * (uint32_t)sizeof(after_t));
    TAKE(V->sc, h->n_scripts * (uint32_t)sizeof(scr_t));
    TAKE(V->cs, h->call_depth * (uint32_t)sizeof(frame_t));
    TAKE(V->cv, h->n_canvas * (uint32_t)sizeof(cvs_t));
    TAKE(V->done, h->n_events);
    TAKE(V->tshown, h->n_tiles);
    TAKE(V->sbuf, DPVM_STR_LEVELS * (DPVM_STR_MAX + 4u));
    TAKE(V->dupd, h->n_decls * 4u);
    TAKE(V->dchg, ((h->n_decls + 31u) / 32u) * 4u);
    const dpvm_array_t *ar = (const dpvm_array_t *)(const void *)(prog + h->off_arrays);
    for (unsigned i = 0; i < h->n_arrays; i++)
        if (ar[i].buf_slot == 0xFF) TAKE(V->arr[i].p, ar[i].len * (ar[i].bytes ? 1u : 4u));
    const dpvm_canvas_t *cv = (const dpvm_canvas_t *)(const void *)(prog + h->off_canvas);
    for (unsigned i = 0; i < h->n_canvas && i < 8; i++)
        if (cv[i].buf_slot != 0xFF) TAKE(V->cvdraw[i], (uint32_t)cv[i].w * cv[i].h);
#undef TAKE
    if (V) V->strs_ram = m + off;
    const dpvm_str_t *st = (const dpvm_str_t *)(const void *)(prog + h->off_strs);
    for (unsigned i = 0; i < h->n_strs; i++) off += AL4(st[i].cap + 2u);
    off = AL8Q(off);
    if (V) V->fields_ram = m + off;
    const dpvm_field_t *fd = (const dpvm_field_t *)(const void *)(prog + h->off_fields);
    for (unsigned i = 0; i < h->n_fields; i++) off += AL4(fd[i].cap + 2u);
    return AL8Q(off);
}

dpvm_t *dpvm_open(void *ram, uint32_t ram_size, const uint8_t *prog, uint32_t len, dp_t *dp, const dpvm_host_t *host,
                  uint32_t now, int *err)
{
    int e_ = 0;
    if (!err) err = &e_;
    const dpvm_hdr_t *h = (const dpvm_hdr_t *)(const void *)prog;
    if (!ram || !prog || !dp || len < sizeof *h || ((uintptr_t)prog & 3u) || ((uintptr_t)ram & 7u)) { *err = DPVM_E_ARG; return NULL; }
    if (h->magic != DPVM_MAGIC) { *err = DPVM_E_MAGIC; return NULL; }
    if (h->version != DPVM_VERSION || h->hdr_bytes != sizeof *h) { *err = DPVM_E_VERSION; return NULL; }
    if (h->pdp_crc != dp_header(dp)->crc32) { *err = DPVM_E_PDP; return NULL; }
    /* compiler and runtime agree on the layout: checked before the first write */
    if (ram_size < h->ram_bytes || layout(NULL, NULL, h, prog) != h->ram_bytes) { *err = DPVM_E_RAM; return NULL; }
    memset(ram, 0, h->ram_bytes);
    dpvm_t *V = ram;
    V->file = prog, V->h = h, V->dp = dp;
    if (host) V->host = *host;
#define TAB(T, o) ((const T *)(const void *)(prog + h->o))
    V->scripts = TAB(dpvm_script_t, off_scripts), V->funcs = TAB(uint32_t, off_funcs), V->code = TAB(uint32_t, off_code);
    V->arrays = TAB(dpvm_array_t, off_arrays), V->strs = TAB(dpvm_str_t, off_strs), V->fields = TAB(dpvm_field_t, off_fields);
    V->events = TAB(dpvm_event_t, off_events), V->binds = TAB(dpvm_bind_t, off_binds), V->deps = TAB(uint16_t, off_deps);
    V->cells = TAB(dpvm_cell_t, off_cells), V->tweens = TAB(dpvm_tween_t, off_tweens), V->canvas = TAB(dpvm_canvas_t, off_canvas);
    V->tiles = TAB(dpvm_tile_t, off_tiles), V->texts = TAB(dpvm_text_t, off_texts), V->strtab = TAB(char, off_strtab);
    V->decls = TAB(dpvm_decl_t, off_decls);
    layout(V, ram, h, prog);
    for (unsigned i = 0; i < h->n_decls; i++) V->dupd[i] = now;
    for (unsigned i = 0; i < h->n_arrays; i++) {
        const dpvm_array_t *A_ = &V->arrays[i];
        const uint32_t bytes = A_->len * (A_->bytes ? 1u : 4u);
        if (A_->buf_slot != 0xFF) {
            dp_buffer_t b;
            if (dp_buffer(dp, A_->buf_slot, &b) != DP_OK || (uint32_t)b.stride * b.h < bytes) { *err = DPVM_E_PDP; return NULL; }
            V->arr[i].p = b.r;
        }
        if (A_->init_off) memcpy(V->arr[i].p, prog + A_->init_off, bytes);
        else memset(V->arr[i].p, 0, bytes);
    }
    for (unsigned i = 0; i < h->n_strs; i++) {
        uint8_t *s = str_at(V, i);
        s[0] = V->strs[i].init_len;
        memcpy(s + 1, prog + V->strs[i].init_off, s[0]);
    }
    for (unsigned i = 0; i < h->n_globals; i++) V->g[i] = TAB(int32_t, off_ginit)[i];
    for (unsigned i = 0; i < h->n_cells; i++) {
        V->cell[i] = V->cells[i].init;
        if (V->cells[i].slot != DPVM_NONE) dp_set_value(dp, V->cells[i].slot, V->cell[i]);
    }
    for (unsigned i = 0; i < h->n_after; i++) V->aft[i].fn = DPVM_NONE;
    for (unsigned i = 0; i < h->n_scripts; i++) V->sc[i].rnd = V->scripts[i].seed ? V->scripts[i].seed : 1u;
    for (unsigned i = 0; i < h->n_events; i++)
        if (V->events[i].kind == DPVM_EV_EVERY || V->events[i].kind == DPVM_EV_AFTER) V->due[i] = now + (uint32_t)V->events[i].param;
    for (unsigned i = 0; i < h->n_texts; i++)
        dp_set_text(dp, V->texts[i].tslot, (const char *)prog + V->texts[i].init_off, V->texts[i].init_len);
    for (unsigned i = 0; i < h->n_canvas; i++) {
        const dpvm_canvas_t *Cv = &V->canvas[i];
        if (Cv->buf_slot != 0xFF && i < 8) {
            dp_buffer_t b;
            if (dp_buffer(dp, Cv->buf_slot, &b) != DP_OK || b.w != Cv->w || b.h != Cv->h) { *err = DPVM_E_PDP; return NULL; }
            V->cvbuf[i] = b.r, V->cvstride[i] = b.stride;
            memset(b.r, 0, (size_t)b.stride * b.h);
        }
        for (unsigned k = 0; k < Cv->spr_n; k++) dp_set_value(dp, Cv->spr_slot0 + 3u * k + 2u, -1);
    }
    V->t0 = V->last = V->now = now;
    *err = DPVM_OK;
    return V;
}

/* ---------------- dpvm_check: structure of a .dpv against its .pdp ---------------- */
#define NEED(c) do { if (!(c)) return __LINE__; } while (0)
#define CK_DEPTH 32u        /* call nesting followed (the compiler's call_depth: 1 for every sample game) */
#define CK_WORK (1u << 22)  /* instruction visits */

typedef struct {
    const dpvm_hdr_t *h;
    const uint32_t *code, *funcs;
    const dpvm_array_t *arrays;
    const dpvm_canvas_t *canvas;
    const uint16_t *req;
    uint32_t work;
} vck_t;

/* REQ: is native number num in the program's table (ascending, so a binary search) */
static int req_has(const vck_t *k, unsigned num)
{
    unsigned lo = 0, hi = k->h->n_req;
    while (lo < hi) {
        const unsigned mid = (lo + hi) >> 1;
        if (k->req[mid] == num) return 1;
        if (k->req[mid] < num) lo = mid + 1; else hi = mid;
    }
    return 0;
}

/* registers r[b ..] a syscall reads or writes (the compiler reserves max(1, its arguments) at the end of the frame) */
static const uint8_t SYS_REGS[DPVM_SYS_COUNT] = {
    [DPVM_SYS_S_INT] = 1, [DPVM_SYS_S_FIX] = 1, [DPVM_SYS_S_PAD] = 2, [DPVM_SYS_S_FIXED] = 2, [DPVM_SYS_S_VND] = 1,
    [DPVM_SYS_S_MARK] = 1, [DPVM_SYS_S_CASE] = 1, [DPVM_SYS_S_SUB] = 3, [DPVM_SYS_S_EQ] = 1, [DPVM_SYS_S_NUM] = 1,
    [DPVM_SYS_S_SLEN] = 1, [DPVM_SYS_S_BYTES] = 1, [DPVM_SYS_S_TWIDTH] = 1, [DPVM_SYS_S_EMIT] = 1, [DPVM_SYS_D_CLEAR] = 1,
    [DPVM_SYS_D_FILL] = 5, [DPVM_SYS_D_PIXEL] = 3, [DPVM_SYS_D_SPRITE] = 3, [DPVM_SYS_D_TEXT] = 3, [DPVM_SYS_D_TILES] = 2,
    [DPVM_SYS_ANIM] = 4, [DPVM_SYS_DONE] = 1, [DPVM_SYS_SETALL] = 1, [DPVM_SYS_AFTER] = 1, [DPVM_SYS_NOW] = 1,
    [DPVM_SYS_SEED] = 1, [DPVM_SYS_MULDIV] = 3, [DPVM_SYS_HIT] = 8, [DPVM_SYS_CLAMP] = 3, [DPVM_SYS_LERP] = 3,
    [DPVM_SYS_MIX] = 3, [DPVM_SYS_SIN] = 1, [DPVM_SYS_COS] = 1, [DPVM_SYS_RGB] = 3, [DPVM_SYS_STALE] = 1, [DPVM_SYS_GO] = 1,
};
static int sys_word(unsigned id)
{
    switch (id) {
    case DPVM_SYS_S_LIT: case DPVM_SYS_S_VAR: case DPVM_SYS_S_FIELD: case DPVM_SYS_S_SET: case DPVM_SYS_S_TEXT:
    case DPVM_SYS_ANIM: case DPVM_SYS_STOP: case DPVM_SYS_DONE: case DPVM_SYS_AFTER: case DPVM_SYS_STALE:
    case DPVM_SYS_NATIVE: return 1;
    default: return 0;
    }
}
static unsigned ins_len(uint32_t w)
{
    const unsigned op = w & 255u, a = (w >> 8) & 255u;
    return op == DPVM_OP_LIW || (op == DPVM_OP_SYS && sys_word(a)) ? 2u : 1u;
}
/* 1 + the highest register of the frame one instruction reads or writes (0: none; CALL: the callee's frame) */
static unsigned ins_regs(uint32_t w)
{
    const unsigned op = w & 255u, a = (w >> 8) & 255u, b = (w >> 16) & 255u, c = w >> 24;
    switch (op) {
    case DPVM_OP_HALT: case DPVM_OP_JMP: case DPVM_OP_RET0: case DPVM_OP_CALL: return 0;
    case DPVM_OP_LI: case DPVM_OP_LIW: case DPVM_OP_JZ: case DPVM_OP_JNZ: case DPVM_OP_JEQI: case DPVM_OP_JNEI:
    case DPVM_OP_JLTI: case DPVM_OP_JLEI: case DPVM_OP_JGTI: case DPVM_OP_JGEI: case DPVM_OP_GLD: case DPVM_OP_GST:
    case DPVM_OP_GSTD: case DPVM_OP_CHK: case DPVM_OP_PGET: case DPVM_OP_PSET: case DPVM_OP_RET: return a + 1u;
    case DPVM_OP_MOV: case DPVM_OP_ADDI: case DPVM_OP_MULI: case DPVM_OP_ANDI: case DPVM_OP_SHLI: case DPVM_OP_SHRI:
    case DPVM_OP_NEG: case DPVM_OP_NOT: case DPVM_OP_BNOT: case DPVM_OP_ABS: case DPVM_OP_EQI: case DPVM_OP_NEI:
    case DPVM_OP_LTI: case DPVM_OP_LEI: case DPVM_OP_GTI: case DPVM_OP_GEI: case DPVM_OP_JEQ: case DPVM_OP_JNE:
    case DPVM_OP_JLT: case DPVM_OP_JLE: case DPVM_OP_RAND: return (a > b ? a : b) + 1u;
    case DPVM_OP_ALDB: case DPVM_OP_ALDW: case DPVM_OP_ASTB: case DPVM_OP_ASTW: case DPVM_OP_ASTBD: case DPVM_OP_ASTWD:
        return (a > c ? a : c) + 1u;
    case DPVM_OP_SYS: {
        const unsigned n = a == DPVM_SYS_NATIVE ? (c < 1u ? 1u : c > 4u ? 4u : c) : SYS_REGS[a];
        return n ? b + n : 0;
    }
    default: { const unsigned m = a > b ? a : b; return (m > c ? m : c) + 1u; } /* a b c */
    }
}
/* end of function fi's code: the next function's start, or the end of the code */
static uint32_t fn_end(vck_t *k, uint32_t start)
{
    uint32_t e = k->h->n_code;
    for (unsigned i = 0; i < k->h->n_funcs; i++)
        if (k->funcs[i] > start && k->funcs[i] < e) e = k->funcs[i];
    k->work += k->h->n_funcs;
    return e;
}
/* t is the first word of an instruction of the function starting at start. A word whose previous word cannot start a
 * two-word instruction is always an instruction (after a one-word one, or after an immediate word), so decoding
 * starts from the nearest such word before t, not from the function start. */
static int at_insn(vck_t *k, uint32_t start, uint32_t t)
{
    uint32_t p = t;
    while (p > start && ins_len(k->code[p - 1]) == 2u) p--, k->work++;
    while (p < t) p += ins_len(k->code[p]), k->work++;
    return p == t;
}

/* every instruction of function fi: opcode, operands (globals, arrays and their element size, cells, functions,
 * syscalls and their immediate words), jumps onto an instruction of the same function, a last instruction that does
 * not fall through */
static int ck_fn(vck_t *k, unsigned fi)
{
    const dpvm_hdr_t *h = k->h;
    const uint32_t start = k->funcs[fi];
    NEED(start < h->n_code);
    const uint32_t end = fn_end(k, start);
    unsigned last = DPVM_OP_HALT;
    for (uint32_t pc = start; pc < end;) {
        const uint32_t w = k->code[pc], op = w & 255u, a = (w >> 8) & 255u, b = (w >> 16) & 255u, c = w >> 24, u16 = w >> 16;
        NEED(op < DPVM_OP_COUNT && (op != DPVM_OP_SYS || a < DPVM_SYS_COUNT));
        const uint32_t n = ins_len(w), imm = n == 2 && pc + 1u < end ? k->code[pc + 1] : 0;
        NEED(pc + n <= end && ++k->work <= CK_WORK);
        NEED(ins_regs(w) <= h->reg_words);
        int32_t jo = 0;
        int jump = 0;
        switch (op) {
        case DPVM_OP_GLD: case DPVM_OP_GST: NEED(u16 < h->n_globals); break;
        case DPVM_OP_GSTD: NEED(u16 < h->n_globals && u16 < h->n_dirty); break;
        case DPVM_OP_ALDB: case DPVM_OP_ASTB: case DPVM_OP_ASTBD: NEED(b < h->n_arrays && k->arrays[b].bytes); break;
        case DPVM_OP_ALDW: case DPVM_OP_ASTW: case DPVM_OP_ASTWD: NEED(b < h->n_arrays && !k->arrays[b].bytes); break;
        case DPVM_OP_CHK: NEED(b < h->n_arrays); break;
        case DPVM_OP_PGET: case DPVM_OP_PSET: NEED(u16 < h->n_cells); break;
        case DPVM_OP_CALL: NEED(u16 < h->n_funcs); break;
        case DPVM_OP_JMP: case DPVM_OP_JZ: case DPVM_OP_JNZ: jo = (int16_t)u16; jump = 1; break;
        case DPVM_OP_JEQ: case DPVM_OP_JNE: case DPVM_OP_JLT: case DPVM_OP_JLE: case DPVM_OP_JEQI: case DPVM_OP_JNEI:
        case DPVM_OP_JLTI: case DPVM_OP_JLEI: case DPVM_OP_JGTI: case DPVM_OP_JGEI: jo = (int8_t)c; jump = 1; break;
        case DPVM_OP_SYS:
            switch (a) {
            case DPVM_SYS_S_LIT: NEED((uint64_t)imm + c <= h->n_strtab); break;
            case DPVM_SYS_S_VAR: case DPVM_SYS_S_SET: NEED(imm < h->n_strs); break;
            case DPVM_SYS_S_FIELD: NEED(imm < h->n_fields); break;
            case DPVM_SYS_S_TEXT: NEED(imm < h->n_texts); break;
            case DPVM_SYS_ANIM: case DPVM_SYS_STOP: case DPVM_SYS_DONE: NEED(imm < h->n_tweens); break;
            case DPVM_SYS_AFTER: NEED(imm < h->n_funcs); break;
            case DPVM_SYS_STALE: NEED(imm < h->n_decls); break;
            case DPVM_SYS_NATIVE: NEED((imm >> 16) <= 1u && req_has(k, imm & 0xFFFFu)); break; /* declared in REQ, so >= 64 */
            case DPVM_SYS_SETALL: NEED(c < h->n_arrays); break;
            default: break;
            }
            break;
        default: break;
        }
        if (jump) {
            const int64_t t = (int64_t)pc + 1 + jo;
            NEED(t >= start && t < end && at_insn(k, start, (uint32_t)t));
        }
        last = op;
        pc += n;
    }
    NEED(last == DPVM_OP_JMP || last == DPVM_OP_RET || last == DPVM_OP_RET0 || last == DPVM_OP_HALT);
    return 0;
}

/* every call path from fi (as a root, base 0): the register window of each instruction inside reg_words, the
 * nesting inside call_depth. ponytail: walks the paths one by one (no memo, no allocation), bounded by CK_WORK: a
 * program with very many call paths is refused, not checked slowly; a memo per function if a compiler ever needs it. */
static int ck_calls(vck_t *k, unsigned fi)
{
    struct { uint32_t pc, end, base; } st[CK_DEPTH];
    unsigned d = 0;
    st[0].pc = k->funcs[fi], st[0].end = fn_end(k, st[0].pc), st[0].base = 0;
    for (;;) {
        if (st[d].pc >= st[d].end) {
            if (!d) return 0;
            d--;
            continue;
        }
        const uint32_t w = k->code[st[d].pc];
        NEED(++k->work <= CK_WORK && st[d].base + ins_regs(w) <= k->h->reg_words);
        st[d].pc += ins_len(w);
        if ((w & 255u) == DPVM_OP_CALL) {
            NEED(d < k->h->call_depth && d + 1u < CK_DEPTH);
            const uint32_t s = k->funcs[w >> 16];
            st[d + 1].pc = s, st[d + 1].end = fn_end(k, s), st[d + 1].base = st[d].base + ((w >> 8) & 255u);
            d++;
        }
    }
}

int dpvm_check(const uint8_t *prog, uint32_t len, const uint8_t *pdp)
{
    const dpvm_hdr_t *h = (const dpvm_hdr_t *)(const void *)prog;
    const dp_header_t *ph = (const dp_header_t *)(const void *)pdp;
    NEED(prog && pdp && ((uintptr_t)prog & 3u) == 0 && ((uintptr_t)pdp & 3u) == 0 && len >= sizeof *h);
    NEED(h->magic == DPVM_MAGIC && h->version == DPVM_VERSION && h->hdr_bytes == sizeof *h && h->file_size == len);
    NEED(ph->magic == DP_MAGIC && ph->version == DP_VERSION && h->pdp_crc == ph->crc32);
    NEED(h->n_scripts <= DPVM_MAX_SCRIPTS && h->n_code >= 1 && h->reg_words >= 1);
    NEED(h->call_depth >= 1 && h->call_depth <= CK_DEPTH);
#define TABLE(o, n, T, al) NEED(!(n) || (((o) & ((al) - 1u)) == 0 && (o) >= sizeof *h && (uint64_t)(o) + (uint64_t)(n) * sizeof(T) <= len))
    TABLE(h->off_scripts, h->n_scripts, dpvm_script_t, 4u);
    TABLE(h->off_funcs, h->n_funcs, uint32_t, 4u);
    TABLE(h->off_code, h->n_code, uint32_t, 4u);
    TABLE(h->off_ginit, h->n_globals, int32_t, 4u);
    TABLE(h->off_arrays, h->n_arrays, dpvm_array_t, 4u);
    TABLE(h->off_strs, h->n_strs, dpvm_str_t, 4u);
    TABLE(h->off_fields, h->n_fields, dpvm_field_t, 4u);
    TABLE(h->off_events, h->n_events, dpvm_event_t, 4u);
    TABLE(h->off_binds, h->n_binds, dpvm_bind_t, 4u);
    TABLE(h->off_deps, h->n_deps, uint16_t, 2u);
    TABLE(h->off_cells, h->n_cells, dpvm_cell_t, 4u);
    TABLE(h->off_tweens, h->n_tweens, dpvm_tween_t, 4u);
    TABLE(h->off_canvas, h->n_canvas, dpvm_canvas_t, 4u);
    TABLE(h->off_tiles, h->n_tiles, dpvm_tile_t, 4u);
    TABLE(h->off_texts, h->n_texts, dpvm_text_t, 4u);
    TABLE(h->off_strtab, h->n_strtab, char, 1u);
    TABLE(h->off_decls, h->n_decls, dpvm_decl_t, 4u);
    NEED(h->n_req <= DPVM_MAX_REQ && (h->n_req ? 1 : h->off_req == 0));
    TABLE(h->off_req, h->n_req, uint16_t, 4u);
#undef TABLE
#define T(Ty, o) ((const Ty *)(const void *)(prog + h->o))
#define DIRTY(bit) ((bit) == DPVM_NONE || (bit) < h->n_dirty)
#define FN(f) ((f) < h->n_funcs)
    const dp_buffer_dir_t *bd = (const dp_buffer_dir_t *)(const void *)(pdp + ph->buffer_dir_off); /* pdp: dp_check'ed */
    for (unsigned i = 0; i < h->n_scripts; i++) {
        const dpvm_script_t *s = &T(dpvm_script_t, off_scripts)[i];
        NEED(s->budget <= DPVM_BUDGET_MAX && (s->f_init == DPVM_NONE || FN(s->f_init)) && (s->f_update == DPVM_NONE || FN(s->f_update)));
        NEED(s->upd_npar <= 1u && (s->canvas == DPVM_NONE || s->canvas < h->n_canvas) && (uint32_t)s->after0 + s->n_after <= h->n_after);
    }
    for (unsigned i = 0; i < h->n_arrays; i++) {
        const dpvm_array_t *a = &T(dpvm_array_t, off_arrays)[i];
        const uint32_t bytes = a->len * (a->bytes ? 1u : 4u);
        NEED(DIRTY(a->dirty) && (!a->init_off || (uint64_t)a->init_off + bytes <= len));
        if (a->buf_slot != 0xFF) NEED(a->buf_slot < ph->n_buffers && (uint32_t)bd[a->buf_slot].stride * bd[a->buf_slot].h >= bytes);
    }
    for (unsigned i = 0; i < h->n_strs; i++) {
        const dpvm_str_t *s = &T(dpvm_str_t, off_strs)[i];
        NEED(s->init_len <= s->cap && (uint64_t)s->init_off + s->init_len <= len && DIRTY(s->dirty));
    }
    for (unsigned i = 0; i < h->n_fields; i++) NEED(DIRTY(T(dpvm_field_t, off_fields)[i].dirty));
    for (unsigned i = 0; i < h->n_events; i++) {
        const dpvm_event_t *e = &T(dpvm_event_t, off_events)[i];
        NEED(e->script < h->n_scripts && (e->act || FN(e->fn)) && e->npar <= h->reg_words);
        if (e->kind == DPVM_EV_CHANGE) NEED((uint32_t)e->param < h->n_fields);
        if (e->kind == DPVM_EV_DECL) NEED((uint32_t)e->param < h->n_decls);
        if (e->kind == DPVM_EV_TAP)
            for (unsigned j = 0; j < 5; j++) NEED(e->cell[j] == DPVM_NONE || e->cell[j] < h->n_cells);
    }
    for (unsigned i = 0; i < h->n_binds; i++) {
        const dpvm_bind_t *b = &T(dpvm_bind_t, off_binds)[i];
        NEED(b->script < h->n_scripts && (FN(b->fn) || (b->draw && b->fn == DPVM_NONE)) && (uint32_t)b->dep0 + b->ndep <= h->n_deps);
        if (b->draw) NEED(b->canvas < h->n_canvas);
    }
    for (unsigned i = 0; i < h->n_deps; i++) NEED(DIRTY(T(uint16_t, off_deps)[i]));
    for (unsigned i = 0; i < h->n_tweens; i++) NEED(T(dpvm_tween_t, off_tweens)[i].cell < h->n_cells);
    for (unsigned i = 0; i < h->n_canvas; i++) {
        const dpvm_canvas_t *c = &T(dpvm_canvas_t, off_canvas)[i];
        NEED((uint32_t)c->tile0 + c->tile_n <= h->n_tiles);
        if (i < 8 && c->buf_slot != 0xFF) NEED(c->buf_slot < ph->n_buffers && bd[c->buf_slot].w == c->w && bd[c->buf_slot].h == c->h);
    }
    for (unsigned i = 0; i < h->n_texts; i++) {
        const dpvm_text_t *t = &T(dpvm_text_t, off_texts)[i];
        NEED((uint64_t)t->init_off + t->init_len <= len);
    }
    for (unsigned i = 0; i < h->n_decls; i++) {
        const dpvm_decl_t *d = &T(dpvm_decl_t, off_decls)[i];
        NEED(DIRTY(d->dirty) && d->slot < (d->type == DPVM_T_STR ? h->n_strs : h->n_globals));
    }
    for (unsigned i = 0; i < h->n_req; i++) {
        const uint16_t n = T(uint16_t, off_req)[i];
        NEED(n >= 64u && (!i || n > T(uint16_t, off_req)[i - 1])); /* 1..63 are the VM's own functions; ascending, no repeats */
    }
    NEED(layout(NULL, NULL, h, prog) == h->ram_bytes);
    vck_t k = {h, T(uint32_t, off_code), T(uint32_t, off_funcs), T(dpvm_array_t, off_arrays), T(dpvm_canvas_t, off_canvas),
               h->n_req ? T(uint16_t, off_req) : NULL, 0};
    for (unsigned i = 0; i < h->n_funcs; i++) {
        const int e = ck_fn(&k, i);
        if (e) return e;
    }
    for (unsigned i = 0; i < h->n_funcs; i++) {
        const int e = ck_calls(&k, i);
        if (e) return e;
    }
#undef T
#undef DIRTY
#undef FN
    return 0;
}
#undef NEED

const uint16_t *dpvm_req(const uint8_t *prog, unsigned *n)
{
    const dpvm_hdr_t *h = (const dpvm_hdr_t *)(const void *)prog;
    *n = 0;
    if (!h->n_req || h->n_req > DPVM_MAX_REQ || (h->off_req & 3u) || (uint64_t)h->off_req + 2u * h->n_req > h->file_size) return NULL;
    *n = h->n_req;
    return (const uint16_t *)(const void *)(prog + h->off_req);
}

int dpvm_status(const dpvm_t *V, int script, dpvm_err_t *err)
{
    if (script < 0 || script >= V->h->n_scripts) return DPVM_E_ARG;
    if (err) *err = (dpvm_err_t){V->sc[script].err, script, V->sc[script].err_pc};
    return V->sc[script].err;
}
const dpvm_stats_t *dpvm_stats(const dpvm_t *V) { return &V->st; }
int32_t dpvm_peek_global(const dpvm_t *V, unsigned gi) { return gi < V->h->n_globals ? V->g[gi] : 0; }
int32_t dpvm_peek_array(const dpvm_t *V, unsigned ai, unsigned i)
{
    if (ai >= V->h->n_arrays || i >= V->arrays[ai].len) return 0;
    return V->arrays[ai].bytes ? V->arr[ai].p[i] : ((const int32_t *)(const void *)V->arr[ai].p)[i];
}
