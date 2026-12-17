// clock/s4f-network-sync-civil · Network Sync Civil · reads the native firmware wall clock
import { clock, date, weekday } from "sys/util";
let target: el = none;
let last=-2;

export function s4f_network_sync_civil_setup(e: el) { target=e; last=-2; s4f_network_sync_civil_tick(); }
export function s4f_network_sync_civil_tick() {
 let c=clock();
 if(c==last || target==none) { return; }
 last=c;
 if(c<0) { target.text="--:--"; return; }
 let s=c%60;
 
 target.text="L "+pad(c/3600,2)+"-"+pad(c/60%60,2)+"-"+pad(s,2);
}
