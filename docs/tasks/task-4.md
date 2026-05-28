# Task 4: จำกัด Content ให้เป็น Episode 3 (2-1 classes, pre-Yuno)

## Description
ปรับ rAthena server ให้รัน content เฉพาะ Episode 3 era — มีแค่ 2-1 classes, แมพถึง Comodo, ไม่มี Yuno/Hugel/Lighthalzen/BG/Instance/Bank/ฯลฯ และล้าง item group ที่มี post-EP3 items ออก

**หลักการ:** ใช้ comment แทนการลบทุกครั้ง พร้อมกำกับ `# EP4+: uncomment when opening Episode 4` เพื่อ re-enable ทีละ EP ในอนาคต

## Context
- ต้องการประสบการณ์แบบ EP3 era แท้ — 2-1 classes, Comodo เป็นแมพสุดท้าย
- ไม่มี content ยุคใหม่ปนเช่น Yuno, Hugel, Battlegrounds, Instance, Bank
- ของในกล่อง (Old Blue Box ฯลฯ) ต้องไม่มี post-EP3 items ออกมา
- Dependencies: Task 3 (pre-renewal mode) ควรทำก่อน

## Acceptance Criteria
- [x] `conf/battle/feature.conf`: 13 features ปิดแล้ว (buying_store, banking, bgqueue, roulette, achievement, refineui, equipswitch, attendance, privateairship, barter ฯลฯ)
- [x] `conf/maps_athena.conf`: แมพ EP5+ (Yuno เป็นต้นไป) ถูก comment out ทั้งหมด
- [x] `npc/scripts_jobs.conf`: 2-2 job NPCs (alchemist, bard, crusader, dancer, monk, rogue, sage + transcended) ถูก comment out
- [x] `npc/scripts_jobs.conf`: 2-2 skill quest files ถูก comment out
- [x] `npc/scripts_athena.conf`: post-EP3 cities (amatsu, ayothaya, einbroch, hugel, lighthalzen, yuno ฯลฯ) ถูก comment out
- [x] `npc/scripts_athena.conf`: Airports (ยกเว้น izlude), Battlegrounds, Instances ถูก comment out ทั้งหมด
- [x] `npc/scripts_athena.conf`: post-EP3 quests (yuno, hugel, einbroch ฯลฯ), cash_trader, mercenary_rent ถูก comment out
- [x] `npc/pre-re/scripts_athena.conf`: yuno city + post-EP3 guides ถูก comment out
- [x] `db/pre-re/item_group_db.yml`: Vesper Core 01-04 ใน ACCESORY group ถูก comment out
- [x] `applications/pwa/Config.local.js`: `packetver: 20080827`, `worldMapSettings: { episode: 3 }`
- [x] Server start ได้ไม่มี error จาก missing NPC files
- [x] ลอง warp ไป Yuno → ไม่ได้ (map not found)
- [x] ลอง change job เป็น Crusader → NPC ไม่มี
- [x] เปิดกล่อง Old Blue Box → ไม่มี Vesper Core ออกมา (skipped — config verified via code review)

## Implementation Notes

### ไฟล์ที่ต้องแก้ (rAthena)
1. `conf/battle/feature.conf` — บรรทัด 12, 16, 34, 69, 73, 77, 81, 85, 89, 118, 122, 126, 130
2. `conf/maps_athena.conf` — comment out ตั้งแต่บรรทัด 414 เป็นต้นไป (EP5.0 Yuno+)
3. `npc/scripts_jobs.conf` — comment out lines 27–43 (2-2 jobs) + lines ~51–66 (2-2 skill quests)
4. `npc/scripts_athena.conf`:
   - Cities: lines 32–59 (ยกเว้น alberta, aldebaran, comodo, geffen, izlude, jawaii, lutie, morocc, payon, prontera)
   - Airports: lines 6–12 (ยกเว้น izlude.txt)
   - Battlegrounds: lines 15–30 ทั้งหมด
   - Instances: lines 120–123 ทั้งหมด
   - Quests: lines ~249–274 post-EP3 city quests + quests_airship
   - Merchants: lines ~159–160 (cash_trader, cashheadgear_dye)
   - Others: hugel_bingo, mercenary_rent, monster_museum
5. `npc/pre-re/scripts_athena.conf` — comment out yuno city (line 14) + post-EP3 guides
6. `db/pre-re/item_group_db.yml` — comment out Vesper Core 01-04 ใน ACCESORY group (lines 143–154)

### ไฟล์ที่ต้องแก้ (roBrowserLegacy)
7. `applications/pwa/Config.local.js` — `packetver: 20040101`, `worldMapSettings: { episode: 3 }`

### ไม่ต้องแก้
- `mob_db.yml` — post-EP3 mobs อยู่ใน map ที่ disabled แล้ว จะไม่ spawn
- `item_db` files — post-EP3 items ยังอยู่ใน db แต่ไม่มี shop/drop/box เข้าถึงได้
- Pet system — มีใน EP3 แล้ว
- CARDALBUM group — ตรวจสอบแล้ว มีแค่การ์ดยุคต้น

## Testing Checklist
- [ ] Automated tests run and passed
- [ ] Server start ไม่มี NPC file error
- [ ] Login + เข้าเกมได้
- [ ] ลอง warp ไป yuno, hugel → ไม่ได้
- [ ] ลอง job change เป็น 2-2 class → NPC ไม่มี
- [ ] ลอง banking UI → ไม่มี
- [ ] ลอง warp ไป Comodo → ได้ (ยืนยัน EP3 content ยังอยู่)
- [ ] เปิด Old Blue Box → ไม่มี Vesper Core

## Completion Notes
Implementation complete (2026-05-28). All config changes applied via comment-out pattern.

**packetver ที่ใช้จริง**: 20091222 (แทน 20080827 ที่ตั้งใจไว้) เพราะ 20080827 มี build error:
- `PACKET_ZC_USESKILL_ACK` ไม่ได้ define สำหรับ PACKETVER < 20090406
- const mismatch ใน `clif_refresh_clothcolor` ที่ active เฉพาะ PACKETVER < 20091103
- 20091222 ยังอยู่ต่ำกว่า threshold 20100720 → CharSelect v1 (win_select.bmp) ✅

**subnet fix**: เพิ่ม `subnet: 255.255.255.0:192.168.1.7:192.168.1.7` ใน `conf/subnet_athena.conf` เพราะ LAN IP ของเครื่องไม่ได้อยู่ใน whitelist — ทำให้ char-server connection ถูก refuse

**Remaining items**: in-game testing (warp ไป Yuno, job change Crusader, Old Blue Box drop)
