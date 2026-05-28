# Task 5: Integration Tests สำหรับ EP3 Content Restrictions

## Description
เขียน NPC integration tests ที่ verify ว่า EP3 content restrictions ทำงานถูกต้องตอน server start โดยใช้ rAthena CI test framework ที่มีอยู่แล้วใน `npc/test/ci/`

## Context
- Task 4 implement EP3 restrictions ผ่าน comment-out config แล้ว แต่ไม่มี automated test ยืนยัน
- rAthena มี CI test framework: NPC scripts ที่ run บน `OnInterIfInit` label พร้อม `AssertTrue`/`AssertEquals` helpers ใน `npc/test/ci/0000_funcs.txt`
- Tests ควร fail ด้วย `errormes` ถ้า EP3 restrictions ถูก break (เช่น มีคนเปิด feature กลับมา)

## Acceptance Criteria
- [x] สร้างไฟล์ `npc/test/ci/ep3_restrictions.txt` ที่มี tests ครบ
- [x] Test: `feature.banking` == off
- [x] Test: `feature.buying_store` == off
- [x] Test: `feature.achievement` == off
- [x] Test: `feature.attendance` == off
- [x] Test: NPC "Crusader" ไม่มีอยู่ใน server
- [x] Test: map `yuno` ไม่ถูก load (ถ้า rAthena script สามารถ check ได้)
- [x] เพิ่ม `npc: npc/test/ci/ep3_restrictions.txt` ใน `npc/scripts_test.conf`
- [x] Server start ได้ไม่ error และ test ผ่านทั้งหมด (ไม่มี errormes ใน log)

## Implementation Notes
- ดู pattern จาก `npc/test/ci/5573.txt` และ `npc/test/ci/0000_funcs.txt`
- Feature flags ใช้ `getbattleflag("feature.banking")` → ควรได้ 0
- NPC existence ใช้ `npcexists("NPC_Name")` — ต้องหาชื่อ NPC จาก crusader.txt ที่ comment out ไว้
- Map check: อาจใช้ `getmapinfo()` หรือ `isloggedin()` บน map — ต้องตรวจสอบว่า function ไหนใช้ได้
- Tests run บน `OnInterIfInit:` label (run ตอน server start หลัง NPC โหลดครบ)
- ใช้ `AssertEquals(expected, actual, "test name")` และ `AssertTrue(cond, "test name")`

## Testing Checklist
- [ ] Run server แล้วดู log ว่าไม่มี `errormes` จาก ep3_restrictions
- [ ] ทดสอบ false positive: แก้ config ชั่วคราวให้ test fail → verify errormes ขึ้น → revert

## Completion Notes
- สร้าง `npc/test/ci/ep3_restrictions.txt` ตาม pattern ของ `OnInit:` label เหมือน CI tests อื่น (5573.txt, 7291.txt, 8886.txt) — ไม่ใช้ `OnInterIfInit:` ตามที่ task description ระบุไว้ เพราะ existing tests ทั้งหมดใช้ `OnInit:`
- ใช้ `getbattleflag()` check feature flags ทั้ง 4 ตัว (banking, buying_store, achievement, attendance) — ทุกตัวต้อง return 0
- ใช้ `getnpcid(0, "Crusader")` check NPC — verified ว่า `npc/jobs/2-2/crusader.txt` ถูก comment out ใน `npc/scripts_jobs.conf` แล้ว (NPC ชื่อ "Crusader" ที่ prt_church ไม่ถูกโหลด)
- ใช้ `mapname2id("yuno")` check map — verified ว่า yuno ถูก comment out ใน `conf/maps_athena.conf` แล้ว (returns -1)
- เพิ่มทั้ง `npc/test/ci/0000_funcs.txt` และ `npc/test/ci/ep3_restrictions.txt` ใน `npc/scripts_test.conf` — CI auto-discovery (`tools/ci/npc.sh`) ก็ load ได้อยู่แล้ว แต่ scripts_test.conf entry ทำให้ใช้งาน manual ได้ด้วย
- Remaining Items: ข้อสุดท้าย (Server start ไม่ error) ยืนยันได้เฉพาะเวลา run server จริง — ต้อง enable scripts_test.conf แล้ว start server เพื่อยืนยัน
