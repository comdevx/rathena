# Task 2: Criminal (หัวแดง) System

## Description
ระบบ PvP แบบ open-world ที่ทำงานทุกแมพ โดยไม่ต้องมี map flag PvP ผู้เล่นที่เริ่มโจมตีคนอื่นจะติดสถานะ "หัวแดง" (criminal) ถูกมองเหมือน monster ใครก็โจมตีได้ เมื่อตายของในตัวจะตกแบบสุ่ม

## Context
- ผู้เล่นต้องการระบบ PvP ที่ยืดหยุ่น ไม่ต้องมีโซน PvP เฉพาะ
- ผู้เล่นที่โดนตีต้องโต้ตอบกลับได้ทันทีโดยไม่ต้องเปิดโหมดพิเศษ
- มี toggle button ที่ชัดเจนสำหรับการเปิดโหมดโจมตีทั้ง desktop และ mobile
- ไม่เกี่ยวข้องกับระบบ pk_mode / MF_PVP เดิมเลย

## Acceptance Criteria
- [ ] ผู้เล่นที่ตีคนอื่นติดสถานะหัวแดง (karma > 0) ทันที
- [ ] สถานะหัวแดงหายหลัง N วินาที (config: criminal_timeout)
- [ ] หัวแดงถูกโจมตีได้โดยทุกคนทุกแมพ (ไม่ต้องมี PvP flag)
- [ ] Party/guild ไม่คุ้มครอง criminal จากการโจมตี
- [ ] เมื่อ criminal ตาย: ของตกแบบสุ่ม N ชิ้น (config: criminal_drop_count)
- [ ] ฆ่า criminal ไม่ติดหัวแดง ไม่มีโทษ
- [ ] ฆ่าคนบริสุทธิ์ (non-criminal) → ผู้ฆ่าติดหัวแดง
- [ ] สถานะหัวแดงคง persist ข้าม relog (criminal_until timestamp ใน DB)
- [ ] Client แสดงชื่อสีแดงตลอดเวลาสำหรับ criminal (ไม่ต้องเอาเมาส์ชี้)
- [ ] Toggle button "Attack Mode" แสดงบน desktop และ mobile
- [ ] เมื่อ Attack Mode OFF: โจมตีได้เฉพาะ criminal
- [ ] เมื่อ Attack Mode ON: โจมตี player ใดก็ได้ (innocent → ผู้โจมตีติดหัวแดง)

## Implementation Notes

### Server (rAthena — /Users/x/Projects/rathena)

**`src/common/mmo.hpp`**
- เพิ่ม `time_t criminal_until;` ใน `mmo_charstatus` struct หลัง karma field

**`src/map/battle.hpp` + `conf/battle/player.conf`**
- เพิ่ม config: `criminal_system`, `criminal_timeout` (วินาที), `criminal_drop_count`

**`src/map/battle.cpp` — `battle_check_target()`**
- BL_PC target section (~line 8009): ถ้า `karma > 0` → `state |= BCT_ENEMY; strip_enemy = 0`
- non-PvP else branch (~line 8182): ถ้า `criminal_system` เปิด → allow PC-to-PC globally

**`src/map/pc.hpp`**
- เพิ่ม `int32 criminal_timer;` ใน `map_session_data`

**`src/map/pc.cpp`**
- `TIMER_FUNC(pc_criminal_timer)` — callback clear karma หลังหมดเวลา
- `pc_set_criminal(sd)` — set karma=1, บันทึก criminal_until, start/reset timer, notify client
- `pc_clear_criminal(sd)` — clear karma, cancel timer, notify client
- `pc_criminal_drop_items(sd)` — สุ่ม drop N items (อ้างอิง nightmare drop pattern lines 10059-10111)
- `pc_damage()` — เมื่อ PC ตี PC ให้ call `pc_set_criminal(attacker)`
- `pc_dead()` — ถ้า dead player มี karma>0: call `pc_criminal_drop_items()`, ไม่ติด criminal ให้ killer; ถ้า karma==0: call `pc_set_criminal(killer)`
- `pc_authok()` — check `criminal_until` timestamp: ถ้าหมด → clear karma; ถ้ายังไม่หมด → restart timer

**Char Server + SQL**
- เพิ่ม save/load `criminal_until` ใน char server
- Migration: `ALTER TABLE char ADD COLUMN criminal_until INT UNSIGNED NOT NULL DEFAULT 0;`

### Client (roBrowserLegacy — /Users/x/Projects/roBrowserLegacy)

**`src/UI/Components/AttackMode/` (ใหม่)**
- `AttackMode.js`, `AttackMode.html`, `AttackMode.css` — GUIComponent toggle button
- State เก็บใน `Session.attackMode` + Preferences (persist ข้าม session)

**`src/UI/Components/MobileUI/MobileUI.js` + `.html`**
- เพิ่มปุ่ม attack mode ใน `#rightBar`

**`src/Controls/EntityControl.js` — `canAttackEntity()`**
- criminal (`isPKModeON=true`) → return true เสมอ
- innocent player → return `Session.attackMode === true`

**`src/Renderer/Entity/EntityDisplay.js`**
- เพิ่ม `CRIMINAL: 5` ใน STYLE constants
- เพิ่ม color `#ff0000` สำหรับ CRIMINAL style

**`src/Engine/MapEngine/Entity.js`**
- `updateEntityStyle()`: ถ้า `isPKModeON` → return `STYLE.CRIMINAL`
- `renderGUI()`: force show name เมื่อ `isPKModeON`
- packet update: เมื่อ `isPKModeON` เปลี่ยน → call updateEntityStyle + refresh display

## Testing Checklist
- [ ] Compile rAthena ผ่านไม่มี error
- [ ] SQL migration รันผ่าน
- [ ] PC A ตี PC B บน field map → A ติดหัวแดง, ชื่อแดง, แสดงตลอดเวลา
- [ ] PC B (หรือ C) โจมตี A ได้ทันทีโดยไม่ต้องเปิด attack mode
- [ ] PC B ฆ่า A → ของ A ตก, B ไม่ผิด ไม่ติดหัวแดง
- [ ] PC A ฆ่า PC B (innocent) → A ได้หัวแดง
- [ ] รอ timeout วินาที → หัวแดงหาย
- [ ] Relog ก่อนหมดเวลา → หัวแดงยังอยู่
- [ ] Relog หลังหมดเวลา → หัวแดงหาย
- [ ] Toggle button desktop แสดงและ toggle ได้
- [ ] Toggle button mobile แสดงและ touch ได้
- [ ] Attack Mode OFF: คลิก innocent player ไม่ได้ผล
- [ ] Attack Mode ON: คลิก innocent player โจมตีได้ → ติดหัวแดง

## Completion Notes
(กรอกเมื่อ task เสร็จ)
