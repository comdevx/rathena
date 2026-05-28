# Task 1: Pathfinding Optimization (Part 1-3)

## Description
ปรับปรุง pathfinding ใน rAthena ทั้ง 3 ส่วนตามแผน:
- Part 1: Remove global `g_open_set` → `thread_local static`
- Part 2: LRU Path Cache + Generation Counter invalidation
- Part 3: Smart chase recalculation skip

## Context
- `path_search()` ใช้ global binary heap ไม่ reentrant
- ไม่มี cache — mob pack คำนวณ path ซ้ำทุก AI cycle
- `unit_update_chase()` recalculate ทุกครั้งแม้ target ไม่ขยับ

## Acceptance Criteria
- [x] Part 1: `g_open_set` ถูกย้ายเป็น `thread_local static local_open_set` ใน `path_search()`
- [x] Part 1: `do_init_path()` / `do_final_path()` เป็น no-op (คง declaration ไว้)
- [x] Part 2: `cell_version` field ใน `struct map_data`
- [x] Part 2: `map_setcell()` increment `cell_version`
- [x] Part 2: LRU cache (4096 entries) ใน `path.cpp` — lookup ก่อน A*, insert หลัง A*
- [x] Part 2: Cache ใช้เฉพาะ A* branch (`!(flag&1) && !(flag&2)`)
- [x] Part 3: `chase_last_target_x/y` fields ใน `unit_data`
- [x] Part 3: Skip recalc logic ใน `unit_update_chase()` เมื่อ target ขยับ ≤ 2 cells
- [x] Part 3: Reset `chase_last_target_x/y` เมื่อ switch target ใน `unit_walktobl()`
- [x] Build สำเร็จไม่มี error ใหม่

## Implementation Notes
- Key files: `src/map/path.cpp`, `src/map/map.hpp`, `src/map/map.cpp`, `src/map/unit.hpp`, `src/map/unit.cpp`
- Cache key packing: ใช้ `(uint16_t)` cast ก่อน shift ทุกตัว ป้องกัน sign extension จาก int16
- Cache capacity default: 4096 entries ≈ 200 KB memory
- ดู plan ละเอียดที่: `/Users/x/.claude/plans/source-playful-lovelace.md`

## Testing Checklist
- [x] Build สำเร็จ: `cmake --build build/` — 0 errors, warnings เป็น pre-existing ทั้งหมด
- [x] Manual: mob ไล่ player ได้ปกติ
- [x] Manual: Ice Wall / dynamic obstacle → mob repath ถูกต้อง
- [x] Manual: Fly Wing → mob recalculate path หลัง teleport

## Completion Notes
- Part 1: `thread_local static BHEAP_STRUCT_VAR(node_heap, local_open_set)` ใน A* branch ของ `path_search()` — reuses heap buffer ข้าม calls เหมือนเดิม
- Part 2: LRU cache struct `s_cache_lru` + `s_cache_map` ใน path.cpp — invalidation ผ่าน `cell_version` ใน `map_data` ที่ increment ทุกครั้งที่ `map_setcell()` ถูกเรียก
- Part 3: Skip recalc เมื่อ target ขยับ ≤ 2 cells ใน `unit_update_chase()`; reset fields ใน `unit_walktobl()` เมื่อ switch target
- Remaining Items: None — manual testing ผ่านทั้งหมด (mob chase, dynamic obstacle repath, Fly Wing recalc)
