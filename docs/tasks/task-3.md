# Task 3: Switch to Pre-Renewal Mode (packetver 20130618)

## Description
เปลี่ยน rAthena server จาก Renewal เป็น Pre-Renewal mode และ update roBrowserLegacy client ให้ตรงกัน โดยใช้ packetver 20130618

## Context
- ปัจจุบัน server รัน renewal mode + packetver 20211103
- ต้องการเล่นแบบ pre-renewal (สูตร stat/damage/formula แบบเก่า)
- ต้อง recompile rAthena ด้วย PRERE flag + เปลี่ยน PACKETVER

## Acceptance Criteria
- [x] `src/custom/defines_pre.hpp` มี `#define PRERE` และ `#define PACKETVER 20130618`
- [x] rAthena compile ผ่านไม่มี error ในโหมด pre-renewal
- [x] roBrowserLegacy electron/index.html local server entry: `renewal: false`, `packetver: 20130618`, `version: 25`, `worldMapSettings: { episode: 12 }`
- [x] Server start ได้ (login/char/map)
- [ ] Client เชื่อมต่อ server ได้
- [ ] Criminal system ยังทำงานได้ใน pre-renewal mode

## Implementation Notes
- Key files to modify:
  - `src/custom/defines_pre.hpp` — เพิ่ม `#define PRERE` + `#define PACKETVER 20130618`
  - `applications/electron/index.html` (roBrowserLegacy) — update local server entry
- `#define PRERE` ใน defines_pre.hpp จะทำให้ renewal.hpp comment RENEWAL ออกอัตโนมัติ
- ห้ามแก้ `src/config/packets.hpp` หรือ `src/config/renewal.hpp` โดยตรง
- Criminal system ใช้ basic `karma` + timer — ควรทำงานได้ทั้ง renewal และ pre-renewal

## Testing Checklist
- [ ] `cmake --build build` ผ่านไม่มี error
- [ ] login-server / char-server / map-server start ได้
- [ ] wsproxy ทำงาน + Electron client เชื่อมต่อได้
- [ ] Login ด้วย admin/admin สำเร็จ

## Completion Notes
