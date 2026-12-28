// lumix/board 1.0.0: what the card says about itself (sys/board) and the display commands (sys/control).
// No state. A number the card does not have is NA (b_ok false), its text "--".
// Name, IP, MAC and Wi-Fi name come late into a data field that the CALLER declares (a module cannot declare data).
import { get, text as board_text } from "sys/board";
import { brightness as ctl_brightness, screen as ctl_screen, next as ctl_next, hold as ctl_hold } from "sys/control";

export function b_ok(v: int): bool { return v != -2147483647 - 1; }

export function b_brightness(): int { return get(brightness); }
export function b_temp(): int { return get(temp_c); }
export function b_uptime(): int { return get(uptime_s); }
export function b_rssi(): int { return get(rssi); }
export function b_fps(): int { return get(fps); }
export function b_ram(): int { return get(free_ram); }
export function b_width(): int { return get(panel_w); }
export function b_height(): int { return get(panel_h); }
export function b_bits(): int { return get(color_bits); }
export function b_hz(): int { return get(refresh_hz); }
/** 0 none, 1 its own access point only, 2 uplink. */
export function b_net(): int { return get(net); }
/** major * 10000 + minor * 100 + patch. */
export function b_fw(): int { return get(fw); }

// ---- late texts: the answer lands in d about a frame later. 0 = asked, < 0 = refused (ADR-0156). At most 1 / s.
export function b_ask_name(d: data): int { return board_text(d, name); }
export function b_ask_ip(d: data): int { return board_text(d, ip); }
export function b_ask_mac4(d: data): int { return board_text(d, mac4); }
export function b_ask_wifi(d: data): int { return board_text(d, ssid); }

// ---- commands: 0 = queued, < 0 = refused
/** Caps the brightness at pct % while the scene plays (only lowers; 100 removes the cap). */
export function b_brightness_cap(pct: int): int { return ctl_brightness(pct); }
export function b_screen(on: bool): int { return ctl_screen(on); }
/** Next item of the playlist. flux 1.7.4 answers -1 (not on the card yet). */
export function b_next(): int { return ctl_next(); }
/** Keeps the current item. flux 1.7.4 answers -1 (not on the card yet). */
export function b_hold(on: bool): int { return ctl_hold(on); }
