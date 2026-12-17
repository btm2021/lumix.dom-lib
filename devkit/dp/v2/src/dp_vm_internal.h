/* dp_vm_internal.h: file format and instruction set of the script VM (lmx_dpvm.h, docs/V2_VM.md).
 * tools/dpvm.py reads the opcode and syscall lists below (DPVM_OPS, DPVM_SYS): keep one name per X() line. */
#ifndef DP_VM_INTERNAL_H
#define DP_VM_INTERNAL_H

#include <stdint.h>

#define DPVM_MAGIC 0x5650444Cu /* "LDPV" */
#define DPVM_VERSION 1u
#define DPVM_MAX_REQ 64u /* REQ table: most distinct sys/ numbers one program names */
#define DPVM_STR_MAX 96u   /* bytes of one string value (longer: cut), as rt_script.c RTS_STR_MAX */
#define DPVM_STR_LEVELS 4u /* nested string buffers */
#define DPVM_QUEUE 16u     /* inputs queued between two frames */
#define DPVM_OVERRUN_STOP 3
#define DPVM_INIT_X 8u
#define DPVM_INIT_MAX 200000u
#define DPVM_BUDGET_MAX DPVM_INIT_MAX /* dpvm_check: steps per frame of one script (compiler: <= 50000) */
#define DPVM_NONE 0xFFFFu

/* One instruction = one little-endian u32: op | a << 8 | b << 16 | c << 24. imm16 = bits 16..31 (signed), s8 = signed
 * byte. Registers r[0..255] of the running function; a call gives the callee the window starting at r[a].
 * LIW, CALL-free: the only two-word instructions are LIW (value in the next word) and SYS with an immediate word.
 *   X(name)   operands                  meaning */
#define DPVM_OPS(X)                                                                                                  \
    X(HALT)  /* -                         never executed: end of code guard */                                       \
    X(MOV)   /* a b                       r[a] = r[b] */                                                              \
    X(LI)    /* a imm16                   r[a] = imm16 */                                                             \
    X(LIW)   /* a ; word                  r[a] = next word */                                                         \
    X(ADD) X(SUB) X(MUL) X(AND) X(OR) X(XOR) X(SHL) X(SHR) /* a b c: r[a] = r[b] op r[c] (wrapping, >> arithmetic) */ \
    X(DIV) X(MOD)   /* a b c              C division; r[c] == 0 stops the script (DPVM_R_DIV0) */                     \
    X(MULQ) X(DIVQ) /* a b c              Q16.16 multiply / divide (64-bit intermediate, no 64-bit divide) */         \
    X(ADDI) X(MULI) /* a b s8             r[a] = r[b] op s8 */                                                        \
    X(ANDI) X(SHLI) X(SHRI) /* a b c      r[a] = r[b] op c (c unsigned) */                                            \
    X(NEG) X(NOT) X(BNOT) X(ABS) /* a b */                                                                            \
    X(MIN) X(MAX)   /* a b c */                                                                                       \
    X(EQ) X(NE) X(LT) X(LE) /* a b c      r[a] = r[b] cmp r[c] (0 / 1) */                                             \
    X(EQI) X(NEI) X(LTI) X(LEI) X(GTI) X(GEI) /* a b s8 */                                                            \
    X(JMP)   /* imm16                     pc += imm16 (from the next instruction); backward = 1 step of budget */     \
    X(JZ) X(JNZ) /* a imm16 */                                                                                        \
    X(JEQ) X(JNE) X(JLT) X(JLE) /* a b s8: if (r[a] cmp r[b]) pc += s8 */                                             \
    X(JEQI) X(JNEI) X(JLTI) X(JLEI) X(JGTI) X(JGEI) /* a s8(b) s8(c): if (r[a] cmp b) pc += c */                      \
    X(GLD)   /* a g16                     r[a] = global g */                                                          \
    X(GST)   /* a g16                     global g = r[a] */                                                          \
    X(GSTD)  /* a g16                     the same, dirty bit g set when the value changes (g < n_dirty) */           \
    X(ALDB) X(ALDW) /* a arr(b) c         r[a] = array b [r[c]] (byte / word), index proven in range */               \
    X(ASTB) X(ASTW) /* a arr(b) c         array b [r[c]] = r[a] */                                                    \
    X(ASTBD) X(ASTWD) /*                  the same, the array's dirty bit set when the value changes */               \
    X(CHK)   /* a arr(b)                  r[a] outside array b stops the script (DPVM_R_INDEX) */                     \
    X(PGET)  /* a cell16                  r[a] = property cell */                                                     \
    X(PSET)  /* a cell16                  property cell = clamp(r[a]); its value slot follows */                      \
    X(CALL)  /* a fn16                    call function fn, its r[0] = this r[a]; 1 step */                           \
    X(RET)   /* a                         r[0] = r[a]; return */                                                      \
    X(RET0)  /* -                         return */                                                                   \
    X(RAND)  /* a b                       r[a] = r[b] <= 0 ? 0 : xorshift32 % r[b] */                                 \
    X(SYS)   /* id(a) base(b) c           syscall id, arguments r[b..], result r[b]; some take c or a next word */

enum {
#define X(n) DPVM_OP_##n,
    DPVM_OPS(X)
#undef X
    DPVM_OP_COUNT
};

/* syscalls: arguments in r[b], r[b+1], ...; "-> r" = result in r[b]; "word" = an immediate in the next code word */
#define DPVM_SYS(X)                                                                                                  \
    X(S_OPEN)   /* open a string buffer (at most DPVM_STR_LEVELS nested) */                                           \
    X(S_LIT)    /* c = length; word = offset in the string table: append */                                           \
    X(S_VAR)    /* word = string variable: append */                                                                  \
    X(S_FIELD)  /* word = data field: append */                                                                       \
    X(S_INT)    /* append r[b] in decimal */                                                                          \
    X(S_FIX)    /* append r[b] as Q16.16, up to 3 decimals, trailing zeros dropped */                                 \
    X(S_PAD)    /* append r[b] zero padded to r[b+1] digits (0..12) */                                                \
    X(S_FIXED)  /* append r[b] as Q16.16 with r[b+1] decimals (0..4) */                                               \
    X(S_VND)    /* append r[b] with dots between thousands */                                                         \
    X(S_MARK)   /* -> r: length of the open buffer */                                                                 \
    X(S_CASE)   /* upper (c = 1) / lower (c = 0) case of the bytes from mark r[b] on */                               \
    X(S_SUB)    /* keep r[b+2] characters from character r[b+1] of the bytes from mark r[b] on */                     \
    X(S_SET)    /* word = string variable: assign the open buffer, close it */                                        \
    X(S_TEXT)   /* word = text target: element text = the open buffer, close it */                                    \
    X(S_EQ)     /* -> r: the two innermost buffers are equal; close both */                                           \
    X(S_NUM)    /* -> r: decimal number at the start of the buffer; close it */                                       \
    X(S_SLEN)   /* -> r: characters; close */                                                                         \
    X(S_BYTES)  /* -> r: bytes; close */                                                                              \
    X(S_TWIDTH) /* -> r: pixels in the 5x7 font (6 per byte character); close */                                      \
    X(S_EMIT)   /* host emit(buffer, r[b]); close */                                                                  \
    X(D_CLEAR)  /* buffer layer = palette index r[b] */                                                               \
    X(D_FILL)   /* x y w h index */                                                                                   \
    X(D_PIXEL)  /* x y index */                                                                                       \
    X(D_SPRITE) /* tile x y: next sprite of the pool */                                                               \
    X(D_TEXT)   /* x y colour + the open buffer (closed): next text of the pool */                                    \
    X(D_TILES)  /* c = tile layer of the canvas; x y: place and show it */                                            \
    X(ANIM)     /* word = tween; from to ms flags */                                                                  \
    X(STOP)     /* word = tween */                                                                                    \
    X(DONE)     /* word = tween; -> r */                                                                              \
    X(SETALL)   /* c = array; r[b] = value */                                                                         \
    X(AFTER)    /* word = function; r[b] = ms */                                                                      \
    X(NOW)      /* -> r: ms since load, 31 bits */                                                                    \
    X(SEED)     /* r[b] */                                                                                            \
    X(MULDIV)   /* a b c -> r (64-bit intermediate, clamped) */                                                       \
    X(HIT)      /* 8 values -> r */                                                                                   \
    X(CLAMP)    /* v lo hi -> r */                                                                                    \
    X(LERP)     /* a b t -> r */                                                                                      \
    X(MIX)      /* colour a, colour b, t -> r */                                                                      \
    X(SIN) X(COS) /* degrees Q16.16 -> r */                                                                           \
    X(RGB)      /* r g b -> r */                                                                                      \
    X(NATIVE) X(STALE) X(GO)   /* c = number of int arguments, word = native number | has_string << 16; -> r */

enum {
#define X(n) DPVM_SYS_##n,
    DPVM_SYS(X)
#undef X
    DPVM_SYS_COUNT
};

/* ---------------- file (all little-endian, tables 4-aligned, used in place) ---------------- */
typedef struct {
    uint32_t magic;      /* 0 */
    uint32_t crc32;      /* 4  CRC-32 of bytes [8, file_size) */
    uint16_t version;    /* 8 */
    uint16_t hdr_bytes;  /* 10 */
    uint32_t file_size;  /* 12 */
    uint32_t ram_bytes;  /* 16 exactly what dpvm_open uses */
    uint32_t pdp_crc;    /* 20 crc32 field of the .pdp this program drives (checked once at dpvm_open) */
    uint16_t n_scripts, n_funcs, n_globals, n_dirty;      /* 24 */
    uint16_t n_arrays, n_strs, n_fields, n_events;        /* 32 */
    uint16_t n_binds, n_deps, n_cells, n_tweens;          /* 40 */
    uint16_t n_canvas, n_tiles, n_texts, n_after;         /* 48 */
    uint16_t reg_words, call_depth, n_decls, n_req;       /* 56  n_req: sys/ numbers the program calls (ADR-0156), <= DPVM_MAX_REQ */
    uint32_t n_code, n_strtab;                            /* 64 */
    uint32_t off_scripts, off_funcs, off_code, off_ginit; /* 72 */
    uint32_t off_arrays, off_strs, off_fields, off_events;/* 88 */
    uint32_t off_binds, off_deps, off_cells, off_tweens;  /* 104 */
    uint32_t off_canvas, off_tiles, off_texts, off_strtab;/* 120 */
    uint32_t off_decls, off_req;                          /* 136  off_req: n_req x u16 ascending, >= 64 (0 when n_req = 0) */
} dpvm_hdr_t;                                             /* 144 */

typedef struct {
    uint32_t budget, seed;
    uint16_t f_init, f_update; /* DPVM_NONE = none */
    uint8_t upd_npar, n_after;
    uint16_t after0;           /* first dynamic timer of the script */
    uint16_t canvas;           /* DPVM_NONE = none */
    uint16_t reserved;
} dpvm_script_t;               /* 20 */

typedef struct {
    uint16_t len;
    uint8_t bytes;     /* 1: byte elements, 0: int32 */
    uint8_t buf_slot;  /* 0xFF: in the VM block; else the display processor buffer holding it (tile map) */
    uint16_t dirty;    /* dirty bit, DPVM_NONE = not tracked */
    uint16_t ver_slot; /* value slot bumped when the array changed in a frame (TILEMAP K7), DPVM_NONE = none */
    uint32_t init_off; /* file offset of the initial values, 0 = zeros */
} dpvm_array_t;        /* 12 */

typedef struct { uint8_t cap, init_len; uint16_t dirty; uint32_t init_off; } dpvm_str_t;   /* 8 */
typedef struct { uint32_t hash; uint8_t cap, reserved; uint16_t dirty; } dpvm_field_t;      /* 8 */

enum { DPVM_EV_KEY = 1, DPVM_EV_TAP, DPVM_EV_COMMAND, DPVM_EV_EVERY, DPVM_EV_AFTER, DPVM_EV_CHANGE, DPVM_EV_DECL };
typedef struct {
    uint8_t kind, script, act, npar;
    uint16_t fn, reserved;
    int32_t param;
    int16_t box[4];    /* TAP: x y w h of the element */
    uint16_t cell[5];  /* TAP: property cells of x y w h visible (DPVM_NONE: the constant / visible) */
    uint16_t reserved2;
} dpvm_event_t;        /* 32 */

enum { DPVM_BK_BUF = 1, DPVM_BK_SPRITES = 2, DPVM_BK_TEXTS = 4, DPVM_BK_TILES = 8 }; /* what a draw binding redraws */
typedef struct {
    uint8_t draw;      /* 0: a plain binding (its function writes the property / text); else DPVM_BK_* bits */
    uint8_t script;
    uint16_t fn, dep0, ndep;
    uint16_t canvas, reserved;
} dpvm_bind_t;         /* 12 */

typedef struct { int32_t init; uint8_t prop, reserved; uint16_t slot; } dpvm_cell_t; /* 8; prop: rt.h rt_prop_t */
typedef struct { uint16_t cell, reserved; } dpvm_tween_t;                             /* 4 */

typedef struct {
    uint8_t buf_slot;  /* 0xFF: no buffer layer */
    uint8_t tw, th;    /* tile size (budget of sprite / tiles) */
    uint8_t reserved;
    uint16_t w, h;
    uint16_t alive_slot; /* value slot = 1 while the buffer holds ink (VIS of a transparent buffer layer), DPVM_NONE */
    uint16_t spr_slot0, spr_n, spr_frames; /* sprite pool: value slots x, y, frame per sprite */
    uint16_t txt_tslot0, txt_vslot0, txt_n; /* text pool: text slot + value slots x, y, colour per text */
    uint16_t tile0, tile_n;                /* dynamic tile layers (dpvm_tile_t) */
    uint16_t txt_cap;                      /* bytes kept of a canvas text */
} dpvm_canvas_t;       /* 28 */

typedef struct { uint16_t slot0, reserved; uint32_t cost; } dpvm_tile_t; /* value slots x, y, vis; budget steps */
typedef struct { uint16_t tslot; uint8_t cap, init_len; uint32_t init_off; } dpvm_text_t; /* element text */

/* declared param / data: a global (or a string variable) the host sets by name (dpvm_param_set*, dpvm_data) */
enum { DPVM_D_PARAM = 1, DPVM_D_RANGE = 2, DPVM_D_LOCK = 12, DPVM_D_STR = 16 };
enum { DPVM_T_INT = 1, DPVM_T_FIX, DPVM_T_BOOL, DPVM_T_COLOR, DPVM_T_TIME, DPVM_T_STR, DPVM_T_ENUM = 8 };
typedef struct {
    uint32_t hash;                   /* FNV-1a of the name */
    uint8_t script, type, flags, reserved;
    uint16_t slot;                   /* global, or string variable (DPVM_D_STR): index in the whole program */
    uint16_t cap;                    /* enum: number of values */
    int32_t min, max;                /* DPVM_D_RANGE: the value is clamped */
    uint32_t stale_ms;               /* stale(): not set for longer than this (0: never stale) */
    uint16_t dirty, reserved2;       /* changed bit of the variable */
} dpvm_decl_t;         /* 28 */

#endif
