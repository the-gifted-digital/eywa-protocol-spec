# 🌿 Tree of Voices — กระดานบทเรียน การตัดสินใจ และการเปลี่ยนแปลงของ EYWA Protocol

> **Utral Aymokriyä** (Na'vi: *Tree of Voices* — ต้นไม้ที่ได้ยินเสียงบรรพบุรุษ) · ทุกบทเรียนที่แบรนด์หนึ่งเจอ แบรนด์อื่นต้องได้ยิน
> **Last Updated:** 2026-12-25 · **Board version:** 1.0
> **คู่กัน:** [`KELUTRAL.md`](KELUTRAL.md) — ทะเบียนระบบ (มีอะไร · ใช้อย่างไร). หน้านี้ตอบ **อะไรเปลี่ยน · ทำไม · แก้อย่างไร · แบรนด์ต้องทำอะไร**. รายละเอียดเต็มอยู่ใน DR / BROADCAST / SOP ที่แต่ละเรื่องชี้

---

## 🔴 กฎของทุก session (ทุกแบรนด์ ทุก agent)

1. **เปิด session ใหม่** → อ่าน §1 "เรื่องใหม่" เฉพาะเรื่องที่ใหม่กว่า `brand-config.json → protocol_boards.voices_last_read` ของแบรนด์ แล้วทำ "แบรนด์ต้องทำ" ที่เกี่ยว
2. **ติดปัญหา / มีข้อสงสัย** → เปิด §3 "ดัชนีอาการ" ก่อนลงมือแก้เอง — อาจมีแบรนด์อื่นแก้ไว้แล้ว
3. **ทำตามเรื่องไหนแล้ว** → แก้ช่องของแบรนด์ใน §2 ตารางรับทราบ (commit ใน protocol repo) และเลื่อน `voices_last_read`
4. **เจอปัญหาใหม่ / สร้างของใหม่ที่แบรนด์อื่นน่าใช้** → เพิ่มเรื่อง 🌱 ที่ §5 (ไม่ต้องรอ DR) — ห้ามเก็บไว้ใน repo แบรนด์เงียบ ๆ
5. **ออก DR หรือ BROADCAST ใหม่** → ต้องเพิ่มเรื่องที่ §1 ในคอมมิตเดียวกัน (อยู่ใน version-bump fan-out แล้ว — ดู `templates/NEW_BRAND_BOOTSTRAP.md`)

**ประเภทเรื่อง**
| ป้าย | ความหมาย |
|---|---|
| 🆕 | ระบบใหม่ หรือระบบขึ้นสถานะ (รายละเอียดวิธีใช้ → การ์ดใน Kelutral) |
| 🔧 | schema / ตาราง / คอลัมน์ / view เปลี่ยน |
| 🩹 | พบปัญหา → สาเหตุ → ทางแก้ |
| ⚖️ | การตัดสินใจ / กฎ / คำศัพท์ |
| 🌱 | บทเรียนหรือของจากแบรนด์ ยังไม่ผ่าน DR (§5) |

**รูปแบบเรื่อง** (เพิ่มเรื่องใหม่ไว้บนสุดของ §1)
```
### TV-NNN · YYYY-MM-DD · <ป้าย> <หัวเรื่อง>
- **จาก:** protocol | <brand>   · **ถึง:** ทุกแบรนด์ | <กลุ่ม>   · **อ้างอิง:** DR-xxx · BROADCAST-… · SOP §…
- **ทำไม:** ปัญหาหรือเหตุผล 1–2 บรรทัด (ถ้าเป็น 🩹: อาการ → สาเหตุ)
- **เปลี่ยนอะไร / แก้อย่างไร:** 1–3 บรรทัด
- **ได้อะไร:** ประโยชน์ต่องาน
- **แบรนด์ต้องทำ:** สิ่งที่ต้องทำใน repo แบรนด์ หรือ "ไม่ต้องทำ (เปลี่ยนที่ DB กลางแล้ว)"
```

---

## §1 เรื่องใหม่ → เก่า

### TV-044 · 2026-12-25 · 🩹 ผลก่อน/หลังแก้หน้า และ conversion ต่อคำค้น ใช้คลิกจริงจาก Google แล้ว
- **จาก:** protocol · **ถึง:** ทุกแบรนด์ที่อ่าน `v_page_change_impact` หรือ `v_tsa_keyword_conversion` · **อ้างอิง:** DR-078 · DR-076 · TV-043 · migration `2026-12-25_w12_05_real_google_clicks.sql`
- **ทำไม:** คลิกรวมต่ำกว่าจริงมาก และบางหน้าแนวโน้มกลับทิศ → `seo_gsc_query_daily` ไม่มีคำค้นที่ Google ซ่อน (คนค้นน้อย) view ที่บวกคลิกจากตารางนี้จึงผิด และยก conversion ของคำที่ซ่อนไปให้คำที่มองเห็น
- **เปลี่ยนอะไร / แก้อย่างไร:** คลิก · impression · CTR มาจาก `seo_gsc_ai_performance.overall_*` · อันดับยังมาจาก `seo_gsc_query_daily` · conversion ต่อคำค้นหารด้วยคลิกทั้งหมดของหน้า · เพิ่ม 2 คอลัมน์ท้าย `v_tsa_keyword_conversion`: `page_google_clicks_28d`, `page_hidden_query_conversions_28d` (ระดับหน้า ห้ามรวมข้ามคำค้น)
- **ได้อะไร:** ตัดสินได้ถูกขึ้นว่าแก้หน้าแล้วดีขึ้นหรือแย่ลง · เห็นว่า conversion มาจากคำที่มองไม่เห็นเท่าไร
- **แบรนด์ต้องทำ:** ไม่ต้องแก้โค้ด (เปลี่ยนที่ DB กลางแล้ว) · conversion ต่อคำค้น**ลดลงเพราะวิธีนับเปลี่ยน ไม่ใช่ผลงานตก** อย่าเทียบกับรายงานก่อน 2026-12-25 · รายงานที่บวกคลิกจาก `seo_gsc_query_daily` เอง → เปลี่ยนไปใช้ `overall_clicks` (`dimension='total'` ระดับแบรนด์, `'page'` ระดับหน้า) · หน้าจอ Kameie ส่วนที่เหลือกำลังแก้แยก

### TV-043 · 2026-12-23 · 🔧 วัดคลิกจาก AI ของ Google ได้แล้ว (AI Overviews + AI Mode) · เข้า DB ทุกวัน ทุกแบรนด์
- **จาก:** protocol · **ถึง:** ทุกแบรนด์ที่มี `brands.gsc_property_url` · **อ้างอิง:** ร่าง DR-088 `proposals/2026-11-30-ai-answer-probing.md` §3.0 · migrations `2026-12-04_dr088_*`, `2026-12-23_dr088b_*` · `scripts/gsc-ai/load.mjs`
- **ทำไม:** Google เปิดข้อมูลนี้ใน Search Console API เมื่อ 2026-12-09 (`scope: generativeAi`) · ก่อนหน้านี้คลิกจาก AI ปนอยู่ใน google / organic แยกไม่ออก ทั้งใน GA4 และ Tsaheylu
- **เปลี่ยนอะไร:** ตาราง `seo_gsc_ai_performance` (รายวัน: ยอดรวม · หน้า · ประเทศ · อุปกรณ์ ตั้งแต่ 2026-05-18) + view `v_gsc_ai_page_share` (สัดส่วนคลิก AI ต่อหน้า 28 วันล่าสุด) · โหลดใน n8n flow เดิมของ DR-076 ทุกวัน 06:00
- **🩹 วิธีอ่านให้ถูก:** ① คลิก AI เป็น**ส่วนหนึ่ง**ของคลิก Web ทั้งหมด ห้ามบวกกัน ② ยอดรวมใช้ `overall_clicks` ในตารางนี้ ห้ามรวมคลิกจาก `seo_gsc_query_daily` เพราะ GSC ซ่อนคำค้นที่คนค้นน้อย ยอดจึงต่ำกว่าจริงมาก ③ แถวหน้าใช้ `share_reliable = true` เท่านั้น ④ ไม่มีข้อมูลคำค้นและอันดับ
- **ได้อะไร:** รู้ว่าหน้าไหนได้คลิกจาก AI ของ Google และแนวโน้มเป็นอย่างไร · ข้อมูลสะสมเกิน 16 เดือนที่ GSC เก็บ
- **แบรนด์ต้องทำ:** ไม่ต้องทำ (เปลี่ยนที่ DB กลาง + n8n แล้ว) · แบรนด์ใหม่: ใส่ `gsc_property_url` และให้สิทธิ์บัญชี GSC ของ n8n แล้วระบบโหลดย้อนหลังเอง · มีรายงานที่รวมคลิกจาก `seo_gsc_query_daily` → ระบุว่าเป็นค่าขั้นต่ำ หรือเปลี่ยนไปใช้ `overall_clicks`

### TV-042 · 2026-12-22 · 🩹 ตรวจข้อมูลหัวข้อทั้งฐานก่อนเขียนเนื้อหา · 23 บทเรียนจากการแก้ 400 แถว + SQL ตรวจ 8 ตัว
- **จาก:** smile-scape · **ถึง:** ทุกแบรนด์ที่ใช้ตารางกลาง (แบรนด์ทันตกรรมอ่าน S-67 ด้วย) · **อ้างอิง:** 🌱 S-60 ถึง S-83 · `scripts/entity-identity/topic-data-checks.sql`
- **ทำไม:** ก่อนสั่งเขียน 623 หน้า ผู้ตรวจอิสระ 3 คนอ่านทุกตาราง เจอ 2,275 ข้อ ทั้งที่ตัวนับช่องว่างของเราขึ้น 0 แล้ว · สาเหตุที่เจอซ้ำ: ตัวนับดูเฉพาะแถวที่มีอยู่ · รวมหัวข้อแล้วตามแก้ไม่ครบทุกคอลัมน์ · คำต้องห้ามอยู่ในช่องที่ไม่มีใครเปิดดู · ความสัมพันธ์ผิดทั้งกลุ่มชนิด · ความเชื่อทางทันตกรรมที่งานวิจัยไม่รองรับ
- **แก้อย่างไร:** แก้ 400 แถว เพิ่ม 8 แถว แบบย้อนกลับได้ (S-63) · วิธีของแต่ละเรื่องอยู่ที่ §5 · SQL อ่านอย่างเดียว 4 ตัวแรก: ① หัวข้อนี้ถูกใช้ที่คอลัมน์ไหนบ้าง ② อะไรยังชี้หัวข้อที่รวมหรือตัดไปแล้ว ③ หัวข้อที่หน้าใช้ ตัวไหนไม่มีข้อมูลหรือมีช่องว่าง ④ ความสัมพันธ์คู่ไหนน่าสงสัย
- **ได้อะไร:** รู้จุดที่ต้องซ่อมก่อนสั่งเขียน ไม่ต้องตามแก้ตอนหน้าขึ้นเว็บแล้ว
- **แบรนด์ต้องทำ:** ทุกแบรนด์: รัน SQL ② ③ ④ แล้วซ่อมของตัวเองก่อนเขียนเนื้อหา · ตัวเลขของแบรนด์ตัวเองดูจากผล SQL (ไม่ลงตัวเลขรายแบรนด์ที่นี่ เพราะ repo นี้เปิดสาธารณะ) · แบรนด์ทันตกรรมที่มีหน้า live: เทียบ S-67 กับหน้า live · VTH, Deezy: gen ใหม่ตาม S-60 · จะรวมหรือเปลี่ยนชื่อหัวข้อ: ใช้ S-64
- **เพิ่ม 2026-12-22 หลังส่งคนตรวจซ้ำ:** แก้เสร็จแล้วส่งผู้ตรวจชุดใหม่อ่านอีกรอบ ยังเจอเรื่องที่รอบแรกมองไม่เห็น (S-72 ถึง S-83) · ก่อนเขียนเนื้อหา: รัน SQL ⑤ (โรคที่ไม่บอกความเร่งด่วน) ⑥ (claim ที่เขียนจากโน้ตย่อ) ⑦ (หัวข้อรองที่คัดลอกมา) ⑧ (หัวข้อหลักที่กว้างเกินไป) แล้วอ่าน S-83 (เรื่องความปลอดภัยที่มักตกยุค)

### TV-041 · 2026-12-21 · 🔧 ตารางคีย์: กันจ่าย DFS/Claude ซ้ำด้วยคอลัมน์ประทับเวลา · ลบคอลัมน์ที่ไม่มีใครเขียน
- **จาก:** smile-scape · **ถึง:** ทุกแบรนด์ (ตารางคีย์ใช้ร่วม) · **อ้างอิง:** Schema Overview v1.34 · Keyword Assignment SOP §6.2
- **ทำไม:** 🩹 DFS Enricher ดึงคีย์ที่ DFS ไม่มีข้อมูลซ้ำทุก 30 นาที และ Analyzer (Claude) รันซ้อนกันได้ (รอบละ ~23 นาที ตั้งเวลา 17 นาที) → จ่ายซ้ำคีย์เดิม · คอลัมน์หลายตัวว่างทุกแบรนด์เพราะ flow ที่เขียนเลิกใช้ไปแล้ว
- **เปลี่ยนอะไร:** `contextual_master` +`dfs_attempted_at` / `serp_attempted_at` / `analyzer_attempted_at`: query คิวของ Enricher / Spyder / Analyzer ประทับเวลาแถวที่หยิบในคำสั่งเดียวกัน และข้ามแถวที่ประทับไม่ถึง 1 วัน · Enricher รอ 7 วันก่อนลองคีย์ที่ได้ผลว่างอีกครั้ง · ลบ `serp_competitors`.`my_onpage_score` `serp_strategy_md` `ai_analysis_json/_case/_date` และ `monthly_market_snapshot`.`serp_features` (สร้าง `v_keyword_market_latest` + `v_seo_keyword_pool` ใหม่) · Enricher เติม `se_results_count` แล้ว (DFS ไม่คิดเงินเพิ่ม) · workflow SEO ที่ใช้ร่วมเปลี่ยนชื่อขึ้นต้น `EYWA-`
- **ได้อะไร:** run ที่ล้มหรือรันซ้อนไม่จ่ายซ้ำ · schema ตรงกับข้อมูลจริง
- **แบรนด์ต้องทำ:** ไม่ต้องทำ (เปลี่ยนที่ DB กลาง + n8n แล้ว) · มีสคริปต์หรือ flow ของแบรนด์ที่อ่านคอลัมน์ที่ลบ → ตัดออก (ใช้ `serp_features_list` แทน `serp_features`) · `ad_intent_score`, `ad_match_type_preferred`, `wpml_code`, `translation_group`, `borrowed_from_fp` ว่างโดยตั้งใจ ห้ามลบ

### TV-040 · 2026-12-04 · 🆕 Decor — overlay ตามเทศกาล เป็น web-kit กลางตัวแรก
- **จาก:** deezy · **ถึง:** แบรนด์ Astro · **อ้างอิง:** DR-089 · `web-kit/decor/README.md` · Kelutral ❄️ Decor
- **ทำไม:** หิมะ + เลื่อนซานต้าของ deezy ทำให้เว็บมีบรรยากาศเทศกาลโดยไม่เสียความเร็ว แต่โค้ดอยู่ใน repo แบรนด์ และ smile-scape มีสำเนาเก่าอีกชุด
- **เปลี่ยนอะไร:** ต้นฉบับย้ายมาที่ `web-kit/decor/files/` · แบรนด์ติดตั้ง/อัปเดตด้วย `sync.mjs --web web` (ไม่ import ข้าม repo) · ค่าเทศกาล + สีหิมะอยู่ใน `decor.config.ts` ของแบรนด์ · CI เตือนเมื่อสำเนาไม่ตรงต้นฉบับ
- **ได้อะไร:** ทุกแบรนด์ Astro เปิด decor ได้ในไม่กี่นาที โดย LCP ไม่ขยับ · เพิ่มเทศกาลใหม่ (สงกรานต์ ตรุษจีน ลอยกระทง) ที่เดียวแล้วทุกแบรนด์ได้
- **แบรนด์ต้องทำ:** ไม่บังคับ · อยากใช้ → ทำตาม README ส่วน Install · smile-scape: เปลี่ยนสำเนาเก่าเป็น web-kit เมื่อแตะ decor ครั้งถัดไป · อย่าเพิ่ม import ใน bootstrap ของ `DecorLayer.astro`

### TV-039 · 2026-11-30 · ⚠️ หน้า Live บอกว่า "แพทย์ตรวจแล้ว" แต่ไม่มีบันทึกอนุมัติ · ตรวจแบรนด์ตัวเองด้วย
- **จาก:** vth-biodent · **ถึง:** ทุกแบรนด์ที่หน้าเว็บส่ง `reviewedBy` / ป้าย "ตรวจโดยแพทย์" · **อ้างอิง:** DR-083 · `v_reviewed_flag_without_record` · vth `web/scripts/stamp-live.mjs` step 6
- **ทำไม:** vth มีหน้า Live 251 หน้าที่ `has_medical_review = true` แต่ 197 หน้าไม่มีแถว `seo_editorial_reviews` ที่ `approved` (176 ค้าง `pending`, 21 ไม่มีแถวเลย) · การอนุมัติถูกเขียนครั้งเดียว (2026-08-07, 54 แถว) แล้วไม่มีสคริปต์ไหนเขียนต่อเมื่อหน้าใหม่ขึ้น Live — schema บอก Google ว่าหมอตรวจแล้ว แต่ระบบไม่มีหลักฐาน · deezy ก็มี 230 หน้าใน view เดียวกัน
- **กติกา (operator 2026-11-30):** หน้าจะ Live ได้ต่อเมื่อแพทย์ตรวจแล้วเท่านั้น → หน้า Live = มี medical review `approved` (`approved_at` = วันขึ้น Live) · ตรวจซ้ำตามรอบหลัง Live: `next_review_due` = อนุมัติ + 1 ปี เพื่อปรับเนื้อหาและหา defect · review ที่คนตัดสินไว้แล้ว (`changes_requested` / `rejected` / `in_progress`) ห้ามเขียนทับ
- **เปลี่ยนอะไร:** vth `stamp-live` step 6 — ทุก deploy: หน้า Live ที่ยังไม่มี approved → แถว `pending` เปลี่ยนเป็น `approved` / ไม่มีแถว → สร้างแถวในชื่อ medical director ของแบรนด์ (จาก `seo_doctor_assignments`) · อ่าน review แบบแบ่งหน้า (PostgREST ตัดที่ 1000 แถวเงียบ ๆ) · backfill: vth `content-plan/etl/sql/2026-11-30-live-pages-medical-review-approved.sql` (applied 2026-11-30: vth Live gap 197 → 0)
- **วันที่ (operator 2026-11-30):** `datePublished` = วัน stamp-live ครั้งแรก ไม่เปลี่ยนอีก · `lastReviewed` / `dateModified` = วัน deploy ที่เนื้อหาเปลี่ยนจริง (`content_updated_at` จาก content hash) · ห้ามพิมพ์วันที่เองใน YAML · review ที่ approved เลื่อนวันตามการแก้เนื้อหา + นับรอบ 1 ปีใหม่ · vth: `gen:translation-dates` ครอบหน้าไทยด้วย (รันใน CI ก่อน build)
- **แบรนด์ต้องทำ:** `select count(*) from v_reviewed_flag_without_record where brand_id = '<brand>' and status = 'Live'` · ไม่ใช่ 0 → ยืนยันกับ operator ว่าหน้า Live ผ่านแพทย์จริง แล้ว backfill + port step 6 เข้า stamp-live ของแบรนด์ · ถ้าหน้าไหนไม่ผ่านแพทย์จริง → ปิด `has_medical_review` / เอา `reviewedBy` ออก ห้าม backfill

### TV-038 · 2026-11-29 · 🆕 reviewer scope ทั้งแบรนด์ (`cluster_slug = '*'`) · ทพ.ดร. อมรพงษ์ = medical director ทั้ง 8 แบรนด์
- **จาก:** vth-biodent · **ถึง:** ทุกแบรนด์ที่มีแพทย์ review เนื้อหา · **อ้างอิง:** DR-083 · `Person_Authority_SOP_v1_0.md` v1.2 §3 · `migrations/2026-11-29_p1c_amornpong_roles_scope.sql`
- **ทำไม:** operator ตัดสินว่าที่ vth หมอตรวจได้ทุกเรื่อง · ถ้าลงทีละ cluster หน้าที่ไม่มี `cluster_id` (vth 50 หน้า) จะไม่มีวันผ่านเกต และ cluster ใหม่ต้องตามลงทุกครั้ง
- **เปลี่ยนอะไร:** `seo_reviewer_scope.cluster_slug = '*'` = ทั้งแบรนด์ · `v_review_scope_violations` เลือกแถว cluster ตรงก่อน แล้วค่อย `'*'` · ทพ.ดร. อมรพงษ์: medical director ทุกแบรนด์ใน brand_scope (vitality-hospital แก้จาก consultant) · vth scope `'*' primary` → violations 688 → 0
- **เพิ่ม (P1d):** `v_person_same_as` เทียบชื่อโดยตัดช่องว่างทิ้ง ("ทพ.ดร.อมรพงษ์" = "ทพ.ดร. อมรพงษ์") · ทะเบียนผู้เชี่ยวชาญราชวิทยาลัยทันตแพทย์ของ ทพ.ดร. อมรพงษ์ เข้า sameAs แล้ว — แบรนด์ที่หมออยู่ re-gen bridge ของตัวเองได้เลย
- **แบรนด์ต้องทำ:** แบรนด์ที่หมอคนนี้อยู่ (the-face, vitality-hospital, vitalsleep, tc-smile, clearisma, hisher, vth-dental-vitality) → ขอ scope ของแบรนด์ตัวเองจาก operator ก่อนแสดงชื่อเป็นผู้ตรวจ (ยังไม่มีแถว = เกตจะฟ้องเมื่อมี review) · แบรนด์อื่นไม่ต้องทำ

### TV-037 · 2026-11-29 · ✅ Person Authority ลง DB แล้ว (P1a + P1b) · sameAs อ่านจาก view
- **จาก:** vth-biodent · **ถึง:** ทุกแบรนด์ที่มีแพทย์ review เนื้อหา · **อ้างอิง:** DR-083 · TV-028 · TV-035 · `migrations/2026-10-30_p1a…` + `p1b…`
- **ทำไม:** P1a/P1b ค้างเป็น draft ตั้งแต่ 2026-10-30 — ตาราง `seo_person_profiles` / `seo_reviewer_scope` / `seo_referral_pathways` ยังไม่มี แบรนด์จึงยังพิมพ์ sameAs ของแพทย์เอง
- **เปลี่ยนอะไร:** operator อนุมัติ apply 2026-11-29 · ตาราง + 4 view ลง DB กลางแล้ว · ทพ.ดร. อมรพงษ์: `authority_program='active'`, brand_scope 8 แบรนด์, assignment 3 แบรนด์, entity home `dr-amornpong.com` (`include_in_same_as=false` จนกว่าเว็บจะตอบ 200), brand_profile ของ vth · vth อ่าน sameAs ผ่าน `scripts/gen-person-same-as.mjs` → `src/data/person-same-as.json` (committed bridge, ตัด URL ของหน้าตัวเองออก) — copy สคริปต์ไปใช้ได้ เปลี่ยนแค่ brand slug
- **สถานะ view วันนี้:** `v_person_same_as` name_mismatches 0 · `v_review_scope_violations` 688 (vth ทั้งหมด — ยังไม่มีแถว scope, รอ matrix จาก operator) · `v_reviewed_flag_without_record` vth 715 / deezy 230 (แจ้งให้รู้ ไม่ใช่เกต)
- **แบรนด์ต้องทำ:** มีแพทย์ review เนื้อหา → ลงทะเบียนตาม SOP §8/§9: แถว `brand_profile` ใน `seo_person_profiles` + `profile_url` ใน `seo_doctor_assignments` · อ่าน sameAs จาก `v_person_same_as` เท่านั้น ห้ามพิมพ์เอง · ติ๊กแถว TV-028

### TV-036 · 2026-11-29 · ⚖️ ข่าว/กิจกรรม: วันงานไม่ใช่วันเผยแพร่ (Lì'fya D11)
- **จาก:** eywa-vth-biodent · **ถึง:** ทุกแบรนด์ที่มีหน้าข่าวหรือกิจกรรม · **อ้างอิง:** DR-087 ข้อ 8 · `Lifya_Translation_SOP_v1_0.md` v1.4 D11
- **ทำไม:** vth ตั้ง `publishedDate` ให้ใกล้วันงาน (ย้อน 5 เดือน) — Google เห็นวันที่ปลอม · และป้าย "อัปเดต" ที่โผล่ตามเงื่อนไขนอก `<time>` ทำให้ 36 หน้าแปลได้วันที่เนื้อหาผิด
- **เปลี่ยนอะไร:** `datePublished` = วันขึ้นเว็บจริง · วันงาน → `contentReferenceTime` + `about: Event` · ยกเว้นเรื่องที่ลงที่อื่นก่อน (`isBasedOn`) · ป้ายวันที่อยู่ใน `<time>` · หน้ารวมเรียงตามวันงาน
- **แบรนด์ต้องทำ:** มีหน้าข่าว → เช็ก `datePublished` เทียบ `page_master.published_date` (stamp-live ของ vth เตือนให้แล้ว) · แยกวันงานเป็นฟิลด์ของตัวเอง · ไม่มีหน้าข่าว → ไม่ต้องทำ

### TV-035 · 2026-11-29 · ⚖️ Person Authority ครอบแพทย์แบรนด์เดียว · entity home ที่ยังไม่ live ห้ามเข้า sameAs
- **จาก:** vth-biodent · **ถึง:** ทุกแบรนด์ที่มีแพทย์ review เนื้อหา · **อ้างอิง:** DR-083 · `Person_Authority_SOP_v1_0.md` v1.1 (§4, §9) · `migrations/2026-10-30_p1b_amornpong_backfill.sql`
- **ทำไม:** SOP v1.0 เขียนแต่แพทย์หลายแบรนด์ แบรนด์ที่มีแพทย์คนเดียวไม่รู้ว่าต้องใช้ระบบนี้ไหม · และ `v_person_same_as` ปล่อย URL ที่ `last_http_status` ว่างผ่าน — P1b เดิมจะใส่ `https://dr-amornpong.com/` (ยังไม่มีเว็บ) ลง `sameAs` ของทุกแบรนด์ทันทีที่ apply
- **เปลี่ยนอะไร:** §9 ใหม่ — แพทย์แบรนด์เดียวใช้ตารางและเกตชุดเดียวกัน (`person_iri` ว่างได้ · ต้องตั้ง `authority_program = 'active'` ไม่งั้นเกต scope ไม่ตรวจ) · §4 + P1b: entity home / โปรไฟล์ที่ยังไม่ live ลงด้วย `include_in_same_as = false` จนกว่าจะตอบ 200 · operator ยืนยัน 2026-11-29: `dr-amornpong.com` จะสร้างจริงเป็น entity home ของ ทพ.ดร. อมรพงษ์
- **ได้อะไร:** ทุกแพทย์ในเครือมีหลักฐานขอบเขตการตรวจแบบเดียวกัน ไม่ว่าอยู่กี่แบรนด์ · schema ไม่ชี้ไปโดเมนที่ไม่มีเว็บ
- **แบรนด์ต้องทำ:** P1a/P1b applied 2026-11-29 (TV-037) · ลงทะเบียนแพทย์ของแบรนด์ตาม SOP §8 (หลายแบรนด์) หรือ §9 (แบรนด์เดียว) — ติ๊กที่แถว TV-028 ใน §2

### TV-034 · 2026-11-26 · 🆕 เปิดกระดาน Kelutral + Tree of Voices
- **จาก:** protocol · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** `KELUTRAL.md` · `TREE_OF_VOICES.md`
- **ทำไม:** ระบบและบทเรียนกระจายอยู่ใน DR 87 ข้อ (6.6k บรรทัด), BROADCAST 20 ไฟล์ และ repo แบรนด์ — ไม่มีใครรู้ว่าแบรนด์ไหนรับทราบอะไร และหลายของที่แบรนด์สร้างไม่เคยขึ้น protocol (สำรวจพบ 20 รายการ — Kelutral §4)
- **เปลี่ยนอะไร:** ทะเบียนระบบ 1 หน้า + กระดานบทเรียน 1 หน้า + ตารางรับทราบรายแบรนด์ + ผูกเข้า Bootstrap และ `brand-config.json → protocol_boards`
- **ได้อะไร:** เปิด session แล้วอ่านแค่เรื่องที่ใหม่กว่าครั้งก่อน · ติดปัญหาแล้วหาบทเรียนเดิมได้จากดัชนีอาการ
- **แบรนด์ต้องทำ:** เพิ่ม `protocol_boards` ใน `brand-config.json` · บล็อก session-start ใส่ใน `CLAUDE.md` ของ repo แบรนด์บนเครื่องแล้ว 2026-11-27 (ยังไม่ commit — commit พร้อมงานถัดไปของแบรนด์; repo ใหม่ใช้ข้อความใน Bootstrap Step 0) · ติ๊กตาราง §2 ของแบรนด์ตัวเอง

### TV-033 · 2026-11-26 · 🆕 Lì'fya — ระบบแปลหน้าเว็บของทุกแบรนด์
- **จาก:** protocol (นำร่อง vth-biodent) · **ถึง:** ทุกแบรนด์ที่จะมีภาษาที่สอง · **อ้างอิง:** DR-087 · `Lifya_Translation_SOP_v1_0.md` · `BROADCAST-2026-11-17-multilingual-rows.md` · Schema v1.30
- **ทำไม:** DR-009 Tier 2 เขียน `translation_group_id` ที่ไม่เคยสร้าง · deezy ลงแถวภาษาอื่นด้วยข้อตกลงของตัวเอง · vth ลง `pending` บนแถวไทยทุกแถว — เอกสารกับข้อมูลไม่ตรงกัน 5 จุด
- **เปลี่ยนอะไร:** หนึ่งแถวหนึ่งภาษา (`<fp>-<locale>`) · คำศัพท์ `translation_status` ล็อกด้วย CHECK · transcreate + ตรวจสองชั้น · glossary ต่อแบรนด์ · i18n gates กลาง (hreflang, translation rows, fonts) · stale detector ใช้วันที่ของเนื้อหาตัดสินความสด (`v_translation_freshness`)
- **ได้อะไร:** ทุกแบรนด์แปลแบบเดียวกัน ตรวจได้ด้วยเกตเดียวกัน และรู้ว่าหน้าแปลไหนตามต้นฉบับไม่ทัน
- **แบรนด์ต้องทำ:** แปลผ่าน `/lifya` เท่านั้น · สร้าง `multilingual/glossary.md` (vth เป็นตัวอย่าง) · ต่อ `scripts/i18n-gates/` เข้า CI

### TV-032 · 2026-11-21 · 🆕 Ayrel — og card · ทะเบียนสื่อ · ภาพที่ต้องมี consent
- **จาก:** eywa-deezy · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** DR-084, DR-085 + Ayrel SOP v1.7 + BROADCAST 2026-11-21 (merge เข้า `main` 2026-11-27)
- **ทำไม:** แต่ละหน้าต้องการภาพหลายขนาดหลายภาษา และภาพบุคคลต้องถอดได้เมื่อ consent หมด
- **เปลี่ยนอะไร:** ภาพเดียวใช้ได้ทุกช่อง · og card 1 หน้า × 1 ภาษา × 1 ภาพ · ทะเบียนสื่อกลางพร้อม alt ต่อภาษา · ภาพบุคคลเสิร์ฟผ่าน media gate + takedown sweep รายวัน · `ayrel:doctor` ตรวจความพร้อม
- **ได้อะไร:** ไม่ต้องทำภาพซ้ำต่อหน้า/ภาษา · ลดความเสี่ยง PDPA เรื่องภาพบุคคล
- **แบรนด์ต้องทำ:** อ่าน `BROADCAST-2026-11-21-ayrel-og-cards-and-media-registry.md` · เริ่ม Ayrel SOP Part 0 (`ayrel:doctor`) เมื่อพร้อมทำภาพ · คอลัมน์ og ว่างได้ ไม่บังคับย้อนหลัง

### TV-031 · 2026-11-20 · 🔧 `citation_tier` บังคับตาม `citation_type` ด้วย trigger
- **จาก:** protocol · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** DR-086 · `BROADCAST-2026-11-21-citation-tier-enforced-on-write.md` · `migrations/2026-11-20d_citation_tier_by_type.sql`
- **ทำไม:** tier ผิดเคยถูกจับได้แค่ใน CI — ข้อมูลผิดเข้าตารางได้ก่อน
- **เปลี่ยนอะไร:** trigger ตั้ง tier ตอนเขียนแถว
- **แบรนด์ต้องทำ:** ไม่ต้องทำ (บังคับที่ DB กลาง · applied 2026-11-20) — แต่ถ้าแบรนด์เขียน `seo_citations` ด้วยสเกลอื่น insert จะ fail: ใช้ `citation_type` ตาม §23.1

### TV-030 · 2026-11-17 · ⚖️ แถวภาษาอื่นใน page_master ใช้ข้อตกลงเดียวกันทุกแบรนด์
- **จาก:** vth-biodent · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** `BROADCAST-2026-11-17-multilingual-rows.md` · `migrations/2026-11-17_translation_status_vocab.sql`
- **ทำไม:** deezy 117 แถว (`published`) · vth 763 แถว (`pending` ทั้งหมด) · แบรนด์อื่น `NULL` — สามข้อตกลงในตารางเดียว
- **เปลี่ยนอะไร:** ปรับข้อมูลในตารางแชร์ให้ตรงกันแล้ว · เป็นฐานของ Lì'fya (TV-033)
- **แบรนด์ต้องทำ:** ไม่ต้องทำ (ปรับข้อมูลแล้ว) · ถ้า repo แบรนด์มีสคริปต์ที่อ่าน `translation_status` ให้เช็คค่าใหม่

### TV-029 · 2026-11-03 · 🩹 VTH: ตรวจ internal links / redirects / JS errors
- **จาก:** vth-biodent · **ถึง:** แบรนด์ Astro · **อ้างอิง:** `BROADCAST-2026-11-03-vth-link-data-audit.md` · Kameie K10a (link tasks)
- **ทำไม:** ข้อมูลลิงก์และ redirect บนเว็บจริงไม่ตรงกับแผน
- **แก้อย่างไร:** audit ลิงก์/redirect/JS error แล้วส่งเป็น link task ใน Kameie
- **แบรนด์ต้องทำ:** อ่าน BROADCAST แล้วรัน audit แบบเดียวกันบนเว็บตัวเอง

### TV-028 · 2026-10-31 · 🆕 Person Authority — แพทย์หนึ่งคน `@id` เดียวทุกแบรนด์
- **จาก:** protocol · **ถึง:** แบรนด์ที่มีแพทย์ review ข้ามแบรนด์ · **อ้างอิง:** DR-083 · `Person_Authority_SOP_v1_0.md`
- **ทำไม:** `seo_authors_reviewers` 184 แถว ใบอนุญาตยืนยันแล้ว 0 · ไม่มีแพทย์คนใดผูกเกิน 1 แบรนด์ ทั้งที่จริงมี — authority ของบุคคลจึงไม่สะสม
- **เปลี่ยนอะไร:** Person `@id` canonical · reviewer scope เป็นเกต · sameAs registry · referral pathway
- **แบรนด์ต้องทำ:** ใช้ `@id` จาก view เท่านั้น ห้ามพิมพ์ sameAs เอง · migration P1a/P1b **applied 2026-11-29** (TV-037)

### TV-027 · 2026-10-28 · 🆕 Kameie — SEO console ของทีม
- **จาก:** operator · **ถึง:** ทีม · **อ้างอิง:** `migrations/2026-10-28_k0a…` ถึง `2026-11-03_k10a…` · repo `eywa-kameie`
- **ทำไม:** ทีมต้องเห็นงาน SEO ทุกแบรนด์ในที่เดียวโดยไม่แตะ PII
- **เปลี่ยนอะไร:** schema `console` + `console_api` (public lockdown + archive ใน K0a)
- **แบรนด์ต้องทำ:** ไม่ต้องทำ · ถ้าสคริปต์แบรนด์อ่าน view ที่ K0a ย้ายไป archive ให้เช็คว่ายังอ่านได้ · ⚠️ ยังไม่มี DR

### TV-026 · 2026-10-24 · ⚖️ Quick-win triage: ทุกหน้า Live ต้องมี target · owner = หน้าที่ Google จัดอันดับอยู่
- **จาก:** protocol (ใช้ครั้งแรก the-face, tc-smile, clearisma, vitalsleep) · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** DR-082 · Keyword SOP §10.2
- **ทำไม:** 4 แบรนด์มีหน้า Live ไม่มี target 446 จาก 681 หน้า
- **เปลี่ยนอะไร:** target-or-reason ทุกหน้า · ถ้าคีย์ติดอยู่หน้าไหน หน้านั้นเป็นเจ้าของ · บันทึก merge ใน page_master แบบเดียวกัน · hold 14 วันก่อนตัดสินผล
- **แบรนด์ต้องทำ:** รัน triage บนหน้า Live ของตัวเองตาม SOP §10.2

### TV-025 · 2026-10-23 · 🔧 Keyword/page → entity links ซ่อม + trigger คัดลอกชื่อ entity
- **จาก:** protocol · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** DR-081 · `BROADCAST-2026-10-23c-keyword-page-entity-links.md`
- **ทำไม:** `primary_entity_fp` ไม่มี FK — มี link ชี้ entity ที่ Merged หรือไม่มีอยู่
- **เปลี่ยนอะไร:** ซ่อม link · trigger `trg_keyword_entity_name` / `trg_entity_name_to_keywords` ดูแล `primary_entity_name` เอง — ห้ามเขียนด้วยมือ
- **แบรนด์ต้องทำ:** ทำ checklist brand-repo ใน BROADCAST (ทุก repo ที่ bind entity ใน YAML)

### TV-024 · 2026-10-23 · 🔧 กฎ `entity_type` · page priority score · MV refresh รายวัน
- **จาก:** protocol · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** DR-080 · `BROADCAST-2026-10-23b-entity-type-and-priority.md`
- **ทำไม:** ~22 entity type ผิด · `v_keyword_near_duplicates` ใช้ ~45 วินาทีต่อการอ่าน
- **เปลี่ยนอะไร:** retype 12 entity · `seo_priority_weights` + `v_page_priority` · `mv_keyword_near_pairs` / `mv_page_priority` refresh ด้วย pg_cron
- **แบรนด์ต้องทำ:** ทำ checklist merge/retype ใน BROADCAST · ใช้ `v_page_priority` จัดลำดับงาน

### TV-023 · 2026-10-23 · 🔧 Knowledge-graph data quality: MeSH · dedupe · edge verification
- **จาก:** protocol · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** DR-079 · `BROADCAST-2026-10-23-knowledge-graph-quality.md`
- **ทำไม:** handover บอก "1 จาก 741 entity มี ICD" — วัดผิดคอลัมน์ (`icd_10_code` ปลดระวางแล้วตาม DR-050) · ตัวเลขจริงสูงกว่ามาก
- **เปลี่ยนอะไร:** `mesh_id` บน procedure/device · `evidence_verified_at/_by` บน edge · CHECK aliases/lifecycle · dedupe
- **แบรนด์ต้องทำ:** อ่านรหัสจาก store ของ DR-050 เท่านั้น ไม่อ่าน `seo_entity_graph.icd_10_code`

### TV-022 · 2026-10-22 · ⚖️ เกณฑ์ citation tier: in vitro, cohort, SR-guideline, unmapped
- **จาก:** protocol · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** DR-077 · Citation SOP §2
- **ทำไม:** หลาย `study_type` ไม่มี tier หรือสองแหล่งให้ tier ไม่ตรงกัน (`in_vitro` T5 ใน SOP แต่ unmapped ในเกต G14)
- **เปลี่ยนอะไร:** ตาราง tier เดียว · ลบ `v_citation_type_mismatch`
- **แบรนด์ต้องทำ:** ไม่ต้องทำ · data fix รอ operator รัน SQL หลัง PubMed review

### TV-021 · 2026-10-22 · 🩹 Data-quality round 1: one intent = one URL บังคับที่ DB · conversion ของคีย์นับ organic เท่านั้น
- **จาก:** protocol · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** DR-076 · `BROADCAST-2026-10-22-data-quality-round-1.md`
- **อาการ:** คีย์ที่มี 1 impression แสดง LINE click 34 ครั้งของหน้าแรก
- **สาเหตุ:** `v_tsa_keyword_conversion` ซ้ำ conversion ของ**หน้า**ลงทุกคีย์ที่ติดหน้านั้น และรวมทุก channel · คำแนะนำในแบรนด์ (DR-EYWA-TSA-003 "SUM หลัง collapse") ไม่ปลอดภัย
- **แก้อย่างไร:** นิยาม view ใหม่ · trigger กันสองหน้าถือ intent เดียว · `v_page_keyword_conflicts`
- **แบรนด์ต้องทำ:** ลบ workaround ที่ SUM conversion เองใน repo แบรนด์ · ใช้ view ใหม่

### TV-020 · 2026-10-21 · 🆕 Page change history — สมุดแล็บของแต่ละหน้า
- **จาก:** protocol · **ถึง:** ทุกแบรนด์ที่มีหน้า live · **อ้างอิง:** DR-078 · `scripts/page-history/README.md`
- **ทำไม:** ไม่มีใครรู้ว่าแก้อะไรไป เมื่อไหร่ และผลดีขึ้นไหม
- **เปลี่ยนอะไร:** crawl หน้า live → `seo_page_live_state` / `seo_page_change_log` · `v_page_change_impact` ดูผลก่อน/หลัง
- **แบรนด์ต้องทำ:** คัดลอก `templates/brand-workflows/page-history.caller.yml` ไปที่ `.github/workflows/page-history.yml` แล้วตั้ง `brand_id` (Bootstrap Step 5.9)

### TV-019 · 2026-09-21 · ⚖️ AI Crawler Policy — อนุญาต answer engine · ปฏิเสธ training corpus
- **จาก:** vth-biodent (จาก DZ-DR-066) · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** `AI_Crawler_Policy_SOP_v1_0.md`
- **แบรนด์ต้องทำ:** ตั้ง robots / edge rule ตาม SOP ตอน deploy

### TV-018 · 2026-09-20 · 🔧 AI-agent retrieval log + `entry_referrer`
- **จาก:** vth-biodent + deezy · **ถึง:** แบรนด์ที่มี Tsaheylu · **อ้างอิง:** DR-074, DR-075 · `BROADCAST-2026-09-20-ai-tables-reconciled.md`
- **ทำไม:** "ให้ AI อ้างเรา" (Pillar 2) แต่ไม่มีอะไรใน stack เห็นว่ามันเกิด · `entry_source` เป็น enum ตอบไม่ได้ว่าเว็บไหนส่งคนมา
- **เปลี่ยนอะไร:** `seo_ai_agent_visits` (Worker เขียน) · `tsa_bond.entry_referrer` (host อย่างเดียว ไม่เก็บ path เพราะ URL กระทู้มีชื่อคนได้) · ตาราง AI ใน protocol ตรงกับ DB แล้ว (1 สร้างจริง · 4 ประกาศเลิก)
- **แบรนด์ต้องทำ:** deploy Worker logger · ส่ง `entry_referrer` ใน payload

### TV-017 · 2026-09-19 · 🆕 AI assistant เป็น acquisition channel
- **จาก:** vth-biodent + deezy · **ถึง:** แบรนด์ที่มี Tsaheylu · **อ้างอิง:** DR-073 · `BROADCAST-2026-09-19-ai-referral-channel.md`
- **อาการ:** ChatGPT ส่งคนมา convert แล้ว 4.3% ของ bond ทั้งหมด แต่ถูกนับเป็น `other_campaign`
- **สาเหตุ:** ChatGPT ต่อ `?utm_source=chatgpt.com` โดยไม่มี medium
- **แก้อย่างไร:** `entry_channel` += `ai_referral` · `entry_source` += chatgpt, perplexity, gemini, copilot, claude · ลำดับ classifier ใหม่
- **แบรนด์ต้องทำ:** อัปเดต classifier · แก้ประวัติย้อนหลัง

### TV-016 · 2026-09-18 · 🩹 ข้อห้ามทางคลินิกที่พิมพ์ใน YAML ไม่เคยถึงฐานข้อมูล
- **จาก:** vth-biodent / smile-scape · **ถึง:** แบรนด์การแพทย์ · **อ้างอิง:** DR-069 · `BROADCAST-2026-09-18-clinical-contraindication-layer.md` · Pamrel P18
- **อาการ:** "ใครห้ามทำ" ของแต่ละหัตถการอยู่ 3 ที่ที่ไม่ผูกกัน
- **แก้อย่างไร:** store เดียวในตารางลูก (`seo_entity_procedures.contraindications` ฯลฯ) · bridge ต่อแบรนด์ · render บนหน้าที่ "เป็น" หัตถการ · `scripts/clinical-gates/`
- **แบรนด์ต้องทำ:** deezy / smile-scape: adopt (ยัง Proposed) · แบรนด์ใหม่: ใช้ตั้งแต่ Phase E

### TV-015 · 2026-09-17 · 🆕 Writer brief เป็นสคริปต์กลาง
- **จาก:** smile-scape · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** DR-068 · `BROADCAST-2026-09-17-writer-brief.md`
- **ทำไม:** แต่ละแบรนด์มี `page-brief.mjs` ของตัวเอง และเริ่มต่างกัน
- **แบรนด์ต้องทำ:** ลบสำเนาในแบรนด์ · ใช้ `scripts/writer-brief/page-brief.mjs` + `brands/<brand>.json`

### TV-014 · 2026-09-17 · 🩹 h1 สองตัว และ CTA id ซ้ำในหน้าเดียว
- **จาก:** vth-biodent · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** DR-067 · `BROADCAST-2026-09-17-one-dom-per-hero.md`
- **อาการ:** หน้า service มี h1 สองตัวมาหลายเดือน และ CTA id ซ้ำ ทำให้ attribution เพี้ยน
- **สาเหตุ:** ทำ "redesign เฉพาะมือถือ" ด้วยการวาง DOM ชุดที่สองซ้อน (`md:hidden` / `hidden md:flex`)
- **แก้อย่างไร:** หนึ่ง DOM ต่อคอมโพเนนต์ (responsive ด้วย CSS) · 1 h1 · 1 `data-cta-id` ต่อหน้า · เกต `scan:headings`, `scan:tracking` · ข้อยกเว้น dual-skin ถูกลบ
- **แบรนด์ต้องทำ:** รันสองเกตนี้บนทุก template

### TV-013 · 2026-09-04 · ⚖️ `content_topic_tier` สำหรับคลินิก · A3 anchor rule ไม่ใช้กับลิงก์นำทาง
- **จาก:** smile-scape · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** DR-065, DR-066 · `BROADCAST-2026-09-04-tier-and-anchor.md`
- **แบรนด์ต้องทำ:** อ่านข้อบกพร่องใน §32.4 ที่ BROADCAST ระบุก่อนใช้ tier

### TV-012 · 2026-08-27 · ⚖️ แท็ก `Review` ไม่ได้บอกว่างานทำอะไร — conduct ชนะ pubtype
- **จาก:** eywa-deezy · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** DR-063 · Citation SOP §2
- **แบรนด์ต้องทำ:** ตั้ง tier จากบทคัดย่อ ไม่ใช่จากแท็ก PubMed อย่างเดียว

### TV-011 · 2026-08-26 · 🩹 เกตเอา volume ไปตัดสินการแยกหน้าราคา · หมวดกลาง `pricing_page`, `insurance_page`
- **จาก:** smile-scape / deezy · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** DR-059, DR-062, DR-064 · `BROADCAST-2026-08-26-keyword-collision-pricing.md`
- **อาการ:** เกต K3w ฟ้องหน้าราคาที่ตั้งใจแยกว่าคีย์ชนกับหน้าหลัก · deezy มี 22 แถวที่ลงหมวดไม่ได้
- **แก้อย่างไร:** หน้าราคาที่แยกไม่ใช่การชน · volume อ่านสองคอลัมน์ · เพิ่มหมวดกลาง
- **แบรนด์ต้องทำ:** ย้ายหน้าราคา/ประกันไปหมวดใหม่

### TV-010 · 2026-08-24 · 🩹 กวาดเอกสารกลางทั้งชุด + กวาดเกต 18 จุดที่ตรวจไม่ได้จริง
- **จาก:** protocol · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** `BROADCAST-2026-08-24-protocol-reconcile.md` · `BROADCAST-2026-08-24b-gate-sweep.md` · `BROADCAST-2026-08-24c-smilescape.md` · DR-060, DR-061 · `BROADCAST-2026-08-25-reply-to-deezy.md`
- **อาการ:** เกตหลายตัว "ผ่าน" ทั้งที่ไม่ได้ตรวจ · organization_type ที่ไม่ได้แมปได้คะแนน 0.0 เงียบ ๆ (ค่าเดียวกับ "ไม่มีอำนาจ")
- **แก้อย่างไร:** เกตย้ายมาอยู่ protocol repo · `regulator` = 1.0 · `references[].label` ใช้ชื่อเรื่องหรือนามสกุล+ปีได้
- **แบรนด์ต้องทำ:** ต่อเกตกลางทั้งหกตัวเข้า CI (Bootstrap Step 5.5)

### TV-009 · 2026-08-23 · ⚖️ 9 คำตัดสินเรื่องคำศัพท์ · ข้อห้าม 31 เส้นเป็น "สัมพัทธ์" ทั้งหมด
- **จาก:** protocol · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** DR-057, DR-058
- **ทำไม:** ตรวจเอกสารเทียบ DB พบ 1,837 จาก 2,317 ข้อไม่ตรง และ 336 กฎยิงไม่ออกเลย · ข้อห้ามจริง 32 ข้อถูก park เป็น `related_to` ทำให้ trigger sign-off ไม่เคยทำงาน
- **แบรนด์ต้องทำ:** อ่าน DR-057 ว่าอะไรที่แบรนด์ต่างกันได้ ก่อนตั้งชื่อหรือหมวดเอง

### TV-008 · 2026-08-16 · 🔧 `seo_website_page_master` มี FK จริงแล้ว (L28)
- **จาก:** protocol · **ถึง:** ทุกแบรนด์ · **อ้างอิง:** `BROADCAST-2026-08-16-page_fp.md`
- **แบรนด์ต้องทำ:** สคริปต์ที่ insert แถวลูกต้องมีแถวแม่ก่อน — ไม่งั้น insert fail

### TV-007 · 2026-08-14 · 🆕 Tsaheylu เป็นระบบวัด conversion ของ federation + CTA attribution
- **จาก:** eywa-deezy · **ถึง:** ทุกแบรนด์ที่มี CTA แปลงผล · **อ้างอิง:** DR-054, DR-055
- **ทำไม:** ลิงก์ที่ ship โดยไม่มี attribution ยัง convert ได้ปกติ — ที่หายไปคือ "ชื่อ" ว่ามาจากปุ่มไหน และไม่มีอะไรดูเสีย
- **เปลี่ยนอะไร:** bond ฝั่ง server · คำศัพท์ปิดสำหรับ `cta_location` · ข้อตกลงเปิดสำหรับ "ปุ่มไหน"
- **แบรนด์ต้องทำ:** ติดตั้งตาม DR-054 §18 (ดู Kelutral §4 K-02, K-05 สำหรับ client/generator ที่ยังไม่มีชุดกลาง)

### TV-006 · 2026-08-14 · ⚖️ Web performance: อ่าน field data ก่อน
- **จาก:** eywa-deezy · **อ้างอิง:** DR-056
- **บทเรียน:** Lighthouse mobile 82 แต่ CrUX ของคนจริงผ่าน Good ทั้งคู่ · ซ่อม paint path ก่อนคิดถอด GTM/GA4 → หน้าแรก 82 → 98 โดยที่แท็กติดครบ

### TV-005 · 2026-08-07 · ⚖️ Entity identity ต้องผ่านสามด่าน · หน้า Merged ตัดลิงก์สองทาง · §3 เป็นเจ้าของหัวบริการ
- **จาก:** vth-biodent · **อ้างอิง:** DR-049, DR-050, DR-051 · `Entity_Identity_SOP_v1_0.md`
- **บทเรียน:** sameAs ที่ผิดแย่กว่าไม่มี · merge ครบทุกขั้นแล้วยังเหลือลิงก์ตาย 968 เส้น — exporter ต้องกรอง status · กฎที่ไม่มีตัวตรวจ = ไม่มีกฎ

### TV-004 · 2026-08-03..06 · ⚖️ Shared-table governance · cluster precedence · relevancy มาก่อน volume
- **อ้างอิง:** DR-046, DR-047, DR-048
- **บทเรียน:** `periodontal-gum` (VTH) กับ `periodontics-gum` (Deezy) คือหัวข้อเดียวกัน — ตารางแชร์ต้องมีกฎว่าใครชนะ · ความหมายของคอลัมน์ต้องอยู่ใน DB (COMMENT) ไม่ใช่แค่ในเอกสาร

### TV-003 · 2026-07-31 · 🆕 PAMREL เป็น universal
- **จาก:** vth-biodent · **อ้างอิง:** DR-045 · `Pamrel_Content_Writing_SOP_v1_0.md`
- **ทำไม:** เขียน 1 หน้าให้ถูกต้องใช้ 3 เอกสาร + 6 สคริปต์ + 8 ตาราง แต่ไม่เคยมีชื่อรวม
- **แบรนด์ต้องทำ:** ตั้งค่า Pamrel ก่อนเขียนหน้าแรก (Bootstrap Step 5.5) · ปรับ brand filter ในสคริปต์ ไม่งั้นมันอ่านข้อมูลแบรนด์อื่นแล้วรายงานว่าผ่าน

### TV-002 · 2026-07-29 · 🔧 Citation locator ต้องยิงกลับต้นทางก่อนรับเข้าสระ
- **อ้างอิง:** DR-044 · `scripts/citation-gates/verify-citation-locators.py`

### TV-001 · 2026-07-28 · ⚖️ Keyword Assignment SOP + 12 บทเรียน · Entity Reuse-First
- **จาก:** vth-biodent (726 หน้า) · **อ้างอิง:** DR-042, DR-043
- **แบรนด์ต้องทำ:** ก่อนสร้าง entity ใหม่ ค้นตารางจริงก่อนทุกครั้ง · อ่าน 12 บทเรียนใน Keyword SOP ก่อนวางคีย์

### ก่อน TV-001 — DR-001..041 (รากฐาน · ดูสรุปหนึ่งบรรทัด)
| DR | เรื่อง | DR | เรื่อง |
|---|---|---|---|
| 001 | Multi-brand federation | 022 | Lean Phase B + two-layer sitemap |
| 002 | Elementor Pro + Hello | 024–025 | Entity extension + local SEO tables |
| 003 | Entity เดียวหลายภาษา | 026–027 | Ads LP track · Campaign master (dormant) |
| 004 | URL subdirectory + ไทยเป็นค่าเริ่มต้น | 028 | Brand Genesis Protocol |
| 005 | GitHub distribution | 029 | Universal Design System |
| 006 | Two-phase hierarchy sync | 030 | Sensitive Topic Compliance Layer |
| 007 | In-place schema upgrade | 031 | Google generative AI search alignment |
| 008 | Two-column identity | 032 | Multi-center hospital (dormant) |
| 009 | Multilingual Two-Tier (Tier 2 ถูกแทนโดย DR-087) | 033 | ICD dual-coding |
| 010 | Brand scope architecture | 034 | PAA × FAQ routing |
| 011 | Entity Uniqueness Guard | 035 | R2 + image transformations |
| 012–013 | Edge vocabulary + policy | 036 | condition / symptom แยก CPT |
| 014 | Concept entity subtype | 037 | `seo_payer_partners` |
| 015 | Brand scope market reconciliation | 038 | `seo_media_assets` DAM (จาก SS-DR-015/016) |
| 016 | Thin page risk gate | 039 | Content tension model + T5 |
| 017–018 | Content brief field · length standards | 040 | R2 per-brand isolation |
| 019 | Schema strategy post-rich-results | 041 | Heading hierarchy standard |
| 020–021 | Content template · internal linking | | |

---

## §2 ตารางรับทราบรายแบรนด์

`✅` ทำแล้ว · `👀` อ่านแล้ว ยังไม่ทำ · `—` ไม่เกี่ยวกับแบรนด์นี้ · `·` ยังไม่ยืนยัน · **ต้นทาง** = แบรนด์ที่เสนอ/นำร่อง

เฉพาะเรื่องที่ "แบรนด์ต้องทำ" (เรื่องที่แก้ที่ DB กลางแล้วไม่อยู่ในตาราง). **ค่าเริ่มต้นเป็น `·` ทั้งหมด** ยกเว้นที่มีหลักฐานในเอกสาร — แต่ละแบรนด์ต้องเข้ามาแก้ช่องของตัวเอง

| เรื่อง | vth | dz | ss | vtx | tfh | vh | esq | msw | clr | tc | vs | amn | ply | rlx | bnt | trin |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| TV-042 ตรวจข้อมูลหัวข้อก่อนเขียน | · | · | ✅ต้นทาง | · | · | · | · | · | · | · | · | · | · | · | · | · |
| TV-040 Decor web-kit (opt-in) | 👀 | ✅ต้นทาง | · | · | · | · | 👀 | · | · | · | · | · | · | · | · | · |
| TV-039 Live ต้องมี review approved | ✅ต้นทาง | · | 👀 | · | · | · | 👀 | · | · | · | · | · | · | · | · | 👀 |
| TV-038 scope ทั้งแบรนด์ `'*'` | ✅ต้นทาง | · | · | · | · | · | — | · | · | · | · | · | · | · | · | — |
| TV-037 Person Authority applied | ✅ต้นทาง | · | · | · | · | · | 👀 | · | · | · | · | · | · | · | · | 👀 |
| TV-036 วันงาน ≠ วันเผยแพร่ | ✅ต้นทาง | · | ✅ | · | · | · | 👀 | · | · | · | · | · | · | · | · | — |
| TV-034 protocol_boards | ✅ | · | ✅ | · | · | · | ✅ | · | · | · | · | · | · | · | · | ✅ |
| TV-033 Lì'fya | ✅ต้นทาง | · | ✅ | · | · | · | 👀 | · | · | · | · | · | · | · | · | 👀 |
| TV-029 link audit | ✅ต้นทาง | · | · | · | · | · | 👀 | · | · | · | · | · | · | · | · | · |
| TV-028 Person Authority | ✅ | · | · | · | · | · | 👀 | · | · | · | · | ✅ต้นทาง | · | · | · | · |
| TV-026 quick-win triage | ✅ | · | · | · | ✅ | · | 👀 | · | ✅ | ✅ | ✅ | · | · | · | · | · |
| TV-025 entity-link checklist | ✅ | · | · | · | · | · | 👀 | · | · | · | · | · | · | · | · | · |
| TV-024 merge/retype checklist | ✅ | · | · | · | · | · | 👀 | · | · | · | · | · | · | · | · | · |
| TV-021 ลบ SUM workaround | ✅ | · | · | · | · | · | 👀 | · | · | · | · | · | · | · | · | · |
| TV-020 page-history caller | 👀 | · | · | · | · | · | 👀 | · | · | · | · | · | · | · | · | · |
| TV-019 AI crawler policy | ✅ | · | · | · | · | · | 👀 | · | · | · | · | · | · | · | · | · |
| TV-018 AI log + entry_referrer | ✅ | ✅ | · | · | · | · | 👀 | · | · | · | · | · | · | · | · | · |
| TV-017 ai_referral classifier | ✅ | ✅ | · | · | · | · | 👀 | · | · | · | · | · | · | · | · | · |
| TV-016 clinical layer | ✅ต้นทาง | · | · | · | · | · | 👀 | · | · | · | · | · | · | · | · | · |
| TV-015 writer brief กลาง | ✅ | · | ✅ต้นทาง | · | · | · | ✅ | · | · | · | · | · | · | · | · | · |
| TV-014 one DOM / h1 / CTA id | ✅ต้นทาง | · | · | · | · | · | 👀 | · | · | · | · | · | · | · | · | · |
| TV-011 pricing/insurance หมวด | ✅ | · | ✅ต้นทาง | · | · | · | 👀 | · | · | · | · | · | · | · | · | · |
| TV-010 เกตกลาง 6 ตัวใน CI | ✅ | · | · | · | · | · | 👀 | · | · | · | · | · | · | · | · | · |
| TV-007 Tsaheylu | ✅ | ✅ต้นทาง | · | ✅ | · | · | 👀 | · | · | · | · | · | · | · | · | · |
| TV-003 Pamrel setup | ✅ต้นทาง | · | · | · | · | · | 👀 | · | · | · | · | · | · | · | · | · |

รหัสแบรนด์: vth = eywa-vth-biodent · dz = eywa-deezy · ss = eywa-smile-scape · vtx = eywa-vertex-clinic · tfh = eywa-the-face-hospital · vh = eywa-vitality-hospital · esq = eywa-estique-clinic · msw = eywa-mousai-wellness · clr = eywa-clearisma · tc = eywa-tc-smile · vs = eywa-vitalsleep-wellness · amn = eywa-dr-amornpong · ply = eywa-polyvex · rlx = eywa-relaxia-dental · bnt = eywa-baanta-clinic. แบรนด์ที่ไม่มีงานเว็บต่อเนื่องไม่ได้อยู่ในตาราง — เพิ่มคอลัมน์เมื่อแบรนด์กลับมาทำงาน

---

## §3 ดัชนีอาการ — เจออะไร ไปดูเรื่องไหน

| อาการ | ดู |
|---|---|
| หน้า Live บอก "แพทย์ตรวจแล้ว" แต่ review ค้าง pending / ไม่มีแถว | TV-039 |
| เกตผ่าน แต่ของบนเว็บผิด / เกตเงียบ | TV-010 · 🌱 S-01, S-02, S-03 |
| คีย์เดียวโผล่หลายหน้า / เกตฟ้องคีย์ชน | TV-021 · TV-011 · TV-026 |
| คีย์ impression น้อยแต่ conversion สูงผิดปกติ | TV-021 |
| อยากรู้คลิกจาก AI Overviews / AI Mode · ยอดคลิกรวมจาก `seo_gsc_query_daily` ต่ำกว่า Search Console | TV-043 |
| conversion ต่อคำค้นลดลงเอง หรือผลก่อน/หลังแก้หน้าเปลี่ยนไป ตั้งแต่ 2026-12-25 | TV-044 |
| traffic จาก ChatGPT/AI ถูกนับเป็น other | TV-017 · TV-018 |
| h1 สองตัว / CTA attribution เพี้ยน | TV-014 |
| entity ซ้ำ / ชื่อ entity ในคีย์ไม่ตรง | TV-001 · TV-024 · TV-025 |
| sameAs / Wikidata / ICD ผิด หรือ coverage ต่ำผิดปกติ | TV-005 · TV-023 · 🌱 S-04 · 🌱 S-69 |
| ข้อห้ามทางคลินิกไม่ขึ้นหน้า หรือไม่ตรงกันระหว่างหน้า | TV-016 · TV-009 |
| citation tier ไม่ตรงกัน / คะแนน authority เป็น 0 | TV-012 · TV-022 · TV-031 · TV-010 |
| insert แถวลูก page_master fail | TV-008 |
| error `column ... does not exist` (`serp_features`, `ai_analysis_*`, `my_onpage_score`, `serp_strategy_md`) · DFS/Claude ถูกเรียกซ้ำคีย์เดิม | TV-041 |
| สคริปต์รายงานผ่าน แต่จำนวนหน้าไม่ตรงกับแบรนด์ | TV-003 (brand filter) |
| ลิงก์ตายหลัง merge หน้า | TV-005 · TV-029 |
| หน้าแปลล้าหลังต้นฉบับ / translation_status แปลก | TV-030 · TV-033 |
| ปุ่มเปลี่ยนภาษาสร้าง 404 | 🌱 S-05 |
| Lighthouse ต่ำ อยากถอด GTM | TV-006 |
| เว็บ staging ถูก index | 🌱 S-09 |
| event ใน GTM หายเงียบ | 🌱 S-06 |
| Cloudflare cron ไม่พอ / Workers Builds deploy พัง | 🌱 S-07, S-10 |
| token หลุดใน chat / argv | 🌱 S-08 |
| lead ซ้ำ / หายตอนย้าย CRM | 🌱 S-11 |
| แก้ snapshot แล้วไม่หาย | 🌱 S-12 |
| จะใช้ภาพก่อน/หลัง หรือรีวิว | 🌱 S-13 |
| `sameAs` ของแพทย์ชี้โดเมนที่ยังไม่มีเว็บ / แพทย์อยู่แบรนด์เดียวไม่รู้ว่าต้องลงระบบไหม | TV-035 · TV-028 |
| หน้า prerender / sitemap / robots ของ Astro ได้ 404 หลังติด EmDash | 🌱 S-31 |
| ย้ายโดเมน admin EmDash แล้ว passkey ใช้ไม่ได้ | 🌱 S-32 |
| จะเอา template / content collection เข้า EmDash · D1 เกิน 100 คอลัมน์ | 🌱 S-33 |
| จะย้ายโดเมนหลักจาก WordPress มา Worker · LP ผูก CRM กับ subdomain | 🌱 S-34 · 🌱 S-09 |
| เมลจากโดเมนคลินิกเข้า spam / จะยกเลิก hosting เก่า | 🌱 S-35 |
| จะสร้าง DR ใหม่ ไม่แน่ใจเลข | Kelutral §6 ข้อ 5 · TV-032 |
| ปุ่มจองกดแล้วไม่ไปไหน / hreflang ชี้ 404 / schema อ้าง `@id` ที่ไม่มี | 🌱 S-43 |
| จะตรวจ template ทั้งชุดก่อนเปิดใช้ | 🌱 S-42 |
| footer ขึ้น © 1970 · หน้า CMS ไม่อยู่ใน sitemap · `astro check` หน่วยความจำเต็ม | 🌱 S-44 |
| block จากหน้า Home แน่นหรือล้นเมื่ออยู่ในบทความ | 🌱 S-45 |
| ภาพ AI กายวิภาคกลับด้าน · การ์ด og บน CDN ค้าง 404 · insert ทะเบียนสื่อซ้ำหลัง worker restart | 🌱 S-47 |
| จะรีวิว/ปรับ sitemap ทั้งเว็บ · หน้าซ้อนข้ามหมวด | 🌱 S-48 · 🌱 S-37 |
| หน้าเทคนิคซ้ำกับหน้าบริการหรือหน้าเครื่อง | 🌱 S-49 · 🌱 S-38 |
| จะทำหน้าตามย่าน / คำ "ใกล้ฉัน" | 🌱 S-50 |
| byline ไม่มีที่ลิงก์ไป · red flag ปนกันระหว่างไปโรงพยาบาลกับมาคลินิก | 🌱 S-51 |
| จะทำหน้าเคส/รีวิว · จัดหมวดติดต่อ | 🌱 S-52 · 🌱 S-13 |
| entity ของหน้าไม่ตรงชนิดหน้า · หน้ารวมใช้ entity ของหน้าลูก | 🌱 S-53 |
| จะเขียนแผน sitemap/คีย์ลง DB · คีย์ย้ายหน้าแล้ว trigger ฟ้องซ้ำ | 🌱 S-54 |
| หน้าพี่น้องตอบซ้ำกัน · title ไม่ตรงเนื้อหา · จะตั้งชื่อเมนู | 🌱 S-55 · 🌱 S-54 |
| จะเขียน title/meta · ข้อมูล SERP เก่าหรือไม่มี | 🌱 S-56 |
| จะแสดงข้อห้ามทางการแพทย์จากตารางกลาง | 🌱 S-57 · TV-016 · TV-039 |
| ลิงก์ภายในไปผิดหน้า · ลิงก์ไปหน้าที่ยังไม่ live | 🌱 S-58 |
| GTM ไม่เห็น lead / กด LINE / โทร ทั้งที่ lead เข้า CRM | 🌱 S-59 |
| ข้อความแพทย์เปลี่ยนหลังรัน `gen:entity-*` · ข้อความบนเว็บไม่ตรงกับตารางกลาง | 🌱 S-60 · S-57 |
| ข้อมูลหัวข้อดูครบ แต่ brief หรือหน้าเว็บยังมีช่องว่าง | TV-042 · 🌱 S-61 |
| จะตรวจข้อมูลทั้งฐาน · ผู้ตรวจหลายคนเห็นไม่ตรงกัน | 🌱 S-62 · 🌱 S-54 |
| จะแก้ตารางกลางหลายแถวให้ย้อนกลับได้ · แก้แล้ว `updated_at` ไม่ขยับ | 🌱 S-63 |
| รวมหรือเปลี่ยนชื่อหัวข้อแล้ว ราคา สาขา คีย์ หรือหน้ายังชี้ของเก่า | TV-042 · 🌱 S-64 · TV-024 |
| คำต้องห้ามยังโผล่ ทั้งที่ title กับ meta สะอาดแล้ว | 🌱 S-65 |
| ความสัมพันธ์ของหัวข้อผิดความหมาย (รักษา / สาเหตุ / เป็นชนิดของ) | 🌱 S-66 |
| คำอธิบายทางทันตกรรมที่ได้ยินบ่อย ไม่แน่ใจว่างานวิจัยรองรับไหม | 🌱 S-67 |
| งานวิจัยที่ผูกไว้ไม่ตรงกับเรื่องของหน้า | 🌱 S-68 |
| กล่องข้อมูลสำคัญ (Quick facts) ล้น หรือคนไข้อ่านไม่เข้าใจ | 🌱 S-70 |
| กด publish ใน EmDash แล้วข้อความเก่ากลับมา | 🌱 S-71 |
| หน้าโรคหรืออาการไม่บอกว่าเมื่อไรต้องไปโรงพยาบาล | 🌱 S-72 |
| claim ของงานวิจัยสั่งห้ามเขียนเรื่องที่งานนั้นพูดจริง · ไม่รู้ว่า claim ในตารางเชื่อได้แค่ไหน | 🌱 S-73 · 🌱 S-74 |
| จะเขียนหน้าขายเทคนิค ไม่แน่ใจว่าแนวทางเวชปฏิบัติว่าอย่างไร | 🌱 S-75 |
| ราคาบนหน้าต่ำกว่าจริง เพราะหยิบยอดงวดมาเป็นราคาเต็ม | 🌱 S-76 |
| หัวข้อรองของหน้าไม่เกี่ยวกับเรื่องของหน้า | 🌱 S-77 |
| ข้อห้ามของหัตถการคล้ายกันเขียนไม่เท่ากัน | 🌱 S-78 |
| brief ขึ้นว่ายังไม่มี claim ทั้งที่ในตารางมี | 🌱 S-79 |
| ไม่แน่ใจว่างานวิจัยที่อ้างเก่าไปหรือยัง | 🌱 S-80 |
| title หรือ meta ถามเรื่องที่งานวิจัยของหน้านั้นไม่ได้ตอบ | 🌱 S-81 |
| หลายหน้าใช้หัวข้อหลักเดียวกัน · brief ไม่มีคำเตือนเฉพาะของเรื่องนั้น | 🌱 S-82 |
| จะเขียนเรื่องยา คนท้อง โรคประจำตัว หรือการดูแลรากเทียมที่บ้าน | 🌱 S-83 |

---

## §4 วิธีเพิ่มเรื่อง (สำหรับ agent)

1. เลข TV ถัดไป = เลขสูงสุดใน §1 + 1 · วางไว้บนสุดของ §1
2. ถ้ามาจาก DR/BROADCAST → ใส่ในคอมมิตเดียวกับ DR · ถ้าเป็นระบบใหม่ → แก้การ์ดใน `KELUTRAL.md` ด้วย
3. ถ้า "แบรนด์ต้องทำ" ไม่ใช่ "ไม่ต้องทำ" → เพิ่มแถวใน §2 (ช่องต้นทางเป็น ✅ต้นทาง ที่เหลือ `·`)
4. ถ้ามีอาการที่คนจะค้นหา → เพิ่มแถวใน §3
5. เรื่อง 🌱 ที่ promote เป็น DR แล้ว → ย้ายจาก §5 ขึ้น §1 เป็นเรื่องใหม่ แล้วขีดฆ่าแถวเดิมใน §5 พร้อมเลข TV ใหม่

---

## §5 🌱 บทเรียนจากแบรนด์ที่ยังไม่ผ่าน DR

พบตอนสำรวจ repo แบรนด์ 2026-11-26. ใช้ได้เลยเป็นคำเตือน · ถ้าจะบังคับทุกแบรนด์ต้องออก DR. ของ/ระบบที่ควรขึ้นบ้านอยู่ที่ Kelutral §4

| # | บทเรียน | จาก | ที่มา |
|---|---|---|---|
| S-01 | **กฎที่ไม่มีตัวบังคับ = ไม่มีกฎ** · `check-keyword-rules` อ่านแค่ `target_keyword_fp` ทำให้ 12 semantic keyword (~1,400/เดือน) หลุด B11 ตั้งแต่ 2026-08-02 → บังคับกับ semantic ด้วย | tc-smile | `brands/eywa-tc-smile-gates/web/scripts/check-keyword-rules.mjs` (หัวไฟล์) |
| S-02 | **เช็คที่รันไม่ได้ หน้าตาเหมือนเช็คที่ผ่าน** · ชั้นตรวจที่เงียบถูกเข้าใจผิดว่าข้อมูลหาย → ทุกเกตต้องพิมพ์ว่าตรวจกี่แถว และมี fixture test | deezy | DZ-DR-057, DZ-DR-058/059 · `brands/eywa-deezy/docs/decision-records.md` |
| S-03 | **เกตอ่านไฟล์ที่ยังไม่ commit** · `check:sync` นับได้ 155 บนเครื่อง vs 56 บน CI → เกตพิมพ์ provenance ของตัวเอง · พิสูจน์ด้วย `git worktree` ใหม่ + `npm ci` | deezy | `brands/eywa-deezy/docs/changelog.md` 2026-08-08 |
| S-04 | **sameAs ต้องตรงชนิดของ node ไม่ใช่แค่ชื่อ** · ลบ URI ผิด 17 ตัว | deezy | DZ-DR-046 |
| S-05 | **ปุ่มเปลี่ยนภาษาผลิต 404** บนทุกหน้าที่มีแค่ภาษาไทย → แสดงเฉพาะภาษาที่มีแถวจริง | deezy | DZ-DR-065 |
| S-06 | **GTM import ใช้ `eventSettingsTable` ไม่ใช่ `configSettingsTable`** ไม่งั้นชื่อ event custom หายเงียบ | vitalsleep | `brands/eywa-vitalsleep-wellness/tools/gen-gtm-container.py` |
| S-07 | **Workers Free มี cron ได้ 5 ตัว** → รวมงานเป็น tick `*/15` เดียว | vitalsleep | `brands/eywa-vitalsleep-wellness/tools/clarity/worker.js` |
| S-08 | **secret ห้ามอยู่ใน argv หรือ chat** · ใช้ hidden prompt · token ที่หลุดใน chat ต้อง rotate | vitalsleep · vth | `tools/clarity/first-deploy.sh` · `brands/eywa-vth-biodent/docs/changelog.md` 2026-06-12 |
| S-09 | **เปิดเว็บใหม่คู่เว็บเก่า: noindex ทุก host ที่ไม่ใช่ apex** แล้วให้ตัวกันปิดเองตอน cutover | vth · smile-scape | Kelutral K-08 · SS-DR-017 |
| S-10 | **Cloudflare Workers Builds:** ลบบรรทัด `routes` เมื่อใช้ dashboard CI | vth | `brands/eywa-vth-biodent/docs/changelog.md` 2026-06-12 |
| S-11 | **"No lead travels two ways"** · ตอน cutover ให้ rollback Worker ได้ แต่ outbox ใช้แค่ระบายของค้าง | smile-scape | `brands/eywa-smile-scape/CLAUDE.md` |
| S-12 | **subagent ที่แก้ snapshot = ยังไม่ได้แก้อะไร** · แผนอยู่ใน Supabase และ generator เป็นเจ้าของ output → แก้ที่ต้นทางแล้ว regenerate | deezy | DZ-DR-070 |
| S-13 | **ภาพก่อน/หลัง และรีวิว ใช้ได้เมื่อมี consent เป็นเอกสาร** | estique | ESQ-DR-009 · Kelutral K-12 |
| S-14 | **คลิก LINE/โทร ห้าม redirect** · ใช้ `sendBeacon` ให้ปุ่มยังทำงานแบบ native และรอด ad-blocker | vitalsleep | `tools/tsa/client.js` |
| S-15 | **WP: backup ก่อนเขียนทุกครั้ง · pre-check ทุก edit · ห้าม insert ซ้ำ** | vertex | `brands/eywa-vertex-clinic/scripts/` |
| S-16 | **gate นับ 88% ของ citation binding ที่จริงเป็น template string เดียว** → นับ unique | deezy | DZ-DR-050 |
| S-17 | **หน้าไม่ได้ขาดแหล่งอ้างอิง แค่ไม่เคยถามสระ** · 7 หน้าให้เครดิตนักวิจัยผิดคน | deezy | DZ-DR-052/053 |
| S-18 | **8 ใน 9 blocker อธิบายงานที่ทำเสร็จไปแล้ว** → ตรวจสถานะจริงก่อนรายงาน | deezy | DZ-DR-064 |
| S-19 | **~¼ ของ impression ตกบน key ที่ daily log จับคู่ไม่ได้** | deezy | DZ-DR-068 |
| S-20 | **Stage 1 planning อยู่ในไฟล์ · ลง DB หลัง sitemap นิ่งแล้ว** | mousai | MSW-DR-010 |
| S-21 | **Stemcell PF-1..PF-9** — paired-isolated sites, YMYL case/evidence rules, negative scope, citation anti-padding (ขึ้นมาแล้วแค่ PF-2) | stemcell | `brands/eywa-stemcell-web/docs/protocol-feedback.md` |
| S-22 | **เลข DR ในร่างของแบรนด์ชนกับ protocol** (042–045, 057, 038) → ร่างใช้เลขชั่วคราว `{BRAND}-PROPOSED-n` จนกว่า protocol จะให้เลข | deezy | `brands/eywa-deezy/docs/proposed-protocol-changes/` |
| S-23 | **ตัวจำลองหน้าตาที่ทำในเบราว์เซอร์ = ไม่ติด PDPA และไม่ใช่รูป before/after** · ดัดภาพด้วย Gaussian displacement บน canvas แทน AI after-photo ที่ต้องส่งรูปออก · ติดป้าย "ทิศทาง ไม่ใช่ผลการรักษา" · ภาพตัวอย่างใช้หน้า AI ไม่ใช่ดารา/คนไข้ | vertex | Kelutral K-21 · `brands/eywa-vertex-clinic/web/src/lib/assessment/profile-sim.ts` |
| S-24 | **EmDash + Ayrel: รูปอยู่ที่ Ayrel ไม่ใช่ media library ของ EmDash** · entry เก็บแค่ key (`hero_image_key` + `hero_image_gated`) → ทะเบียนเดียว ระบบปลดรูปตาม consent ยังทำงาน · ประตู `/media` ต้องตอบ Range (206) ไม่งั้นวิดีโอรีวิวเล่นไม่ได้บน Safari · หน้าเดิมทั้งหมด `prerender = true` แล้วให้ worker วิ่ง route เดิม → EmDash → noindex belt | smile-scape | SS-DR-018 · `brands/eywa-smile-scape/web/src/worker.ts` · `web/worker/media-gate.ts` |
| S-25 | **WP หน้า Elementor: แก้ `_elementor_data` เฉพาะจุดด้วย wpvibe `content/edit` (target meta)** · post_content ของหน้า Elementor ไม่ได้ถูก render แก้ REST content ไม่มีผล · ข้อความไทยเก็บเป็น `\uXXXX` และ `/` เป็น `\/` → `content/search` ดูรูปที่เก็บจริงก่อน · backup `post meta get` ก่อน · ไม่ต้องส่ง JSON ทั้งก้อน (หน้าใหญ่ 200KB+) | vertex | `brands/eywa-vertex-clinic/reports/changelog.md` 2026-11-29 (15053) |
| S-26 | **อย่าดัน anchor คำหลักไปหน้าที่ Google ไม่เลือก** · ก่อนวาง hub/spoke เช็ก GSC ว่าหน้าไหนได้ impression คำหลักอยู่แล้ว (vertex: 'รากฟันเทียม' Google เลือกหน้าโปรโมชันไม่ใช่หน้าบริการ) → ให้หน้านั้นถือคำหลัก หน้าบริการถือคำรอง ('…มีกี่แบบ') กันแย่งอันดับหน้าที่ทำคลิก | vertex | `brands/eywa-vertex-clinic/reports/seo-robot-implant-summary-1129.md` |
| S-27 | **section แพทย์ใช้ชิ้นเดียวกันได้ทุกแบรนด์** · `.glass` (glassmorphism + fallback ทึบ) และ `<DoctorProfile>` (รูป cut-out บนแผงโค้ง · ป้ายชื่อกระจก · แถว credential) ปรับสีด้วย CSS var ไม่ต้องแก้โครง · ใส่ mask โค้งที่ `::before` ไม่ใช่ที่รูป จึงไม่ตัดหัว | vertex | Kelutral K-23 · `brands/eywa-vertex-clinic/web/src/components/DoctorProfile.astro` |
| S-28 | **FAQ schema บน WordPress หายเงียบ 2 แบบ** · (1) UAGB FAQ block ไม่มี schema จนกว่าจะเปิด `enableSchemaSupport` → ตัวกรองที่ 'ข้ามหน้า UAGB' ทำให้ทั้งหน้าไม่มี FAQPage (2) โค้ดที่ตั้ง `@type` ของ WebPage ใหม่ (เช่น MedicalWebPage) ลบ `FAQPage` ที่ Yoast FAQ block ใส่ไว้ → merge type เดิมเสมอ · FAQ ที่มีแต่คำถามไม่มีคำตอบ ใส่ schema ไม่ได้ | vertex | WPCode #16882 · `brands/eywa-vertex-clinic/reports/changelog.md` 2026-12-01 |
| S-29 | **GTM import ปฏิเสธ Custom JavaScript variable ที่ยาวเกิน ~20 KB** · ขึ้นแค่ "File format is invalid" ไม่บอกว่าตัวไหน (ทดสอบ: 19,000 ตัวอักษรผ่าน, 20,500 ไม่ผ่าน) · Custom HTML tag รับได้ 100 KB+ → แผนที่ Layer A ของเว็บหลายร้อยหน้าให้อยู่ใน html tag แล้วเก็บไว้ที่ `window.__tsaPage` ให้ variable อ่าน · หาตัวผิดเร็ว: ยิงไฟล์เล็กทีละส่วนเข้าช่อง import (ยังไม่กดยืนยัน ไม่มีอะไรเปลี่ยน) | vertex | `brands/eywa-vertex-clinic/tools/gen-gtm-container.py` · changelog 2026-12-02 |
| S-30 | **ติด Tsaheylu ใน container ที่มีของเดิม: Merge + Rename, workspace ใหม่, จำกัด Page Hostname** · ไฟล์ import มีแค่ของ TSA ไม่ใส่ Google/Ads tag (ซ้ำ = นับสองที) · ตรวจหน้า preview ของ import ต้องขึ้น Deleted 0 ก่อนกดทุกครั้ง (เลือก Overwrite ผิดครั้งเดียว ลบ tag เดิม 84 ตัว) · ก่อน pause Google tag ที่ดูเหมือนซ้ำ ดู trigger ก่อน (vertex: G-NJ… ที่คิดว่าเกิน คือ property ของหน้า dental) · re-import เพื่อแก้ของ TSA เอง ใช้ Merge + Overwrite conflicting | vertex | `brands/eywa-vertex-clinic/content/analytics/gtm-import-steps.md` |
| S-31 | **EmDash บน Cloudflare Workers: route SSR ของ EmDash บังไฟล์ที่ prerender ไว้** · catch-all `[...path]` แย่งหน้า dynamic ที่ prerender (เช่น `/preview/<template>/`) และ route `sitemap-[collection].xml` / `robots.txt` ของ EmDash ทับ `sitemap-index.xml` ของ Astro กับ robots ของเรา (robots ของ EmDash ชี้ sitemap ไปที่ host ของ `siteUrl`) → 404 ทั้งที่ไฟล์อยู่ใน `dist/client` · แก้: worker ลอง `env.ASSETS.fetch` ก่อนสำหรับ GET/HEAD นอก `/_emdash` `/api` `/media` แล้วค่อยส่งให้ EmDash · ใส่ `public/robots.txt` เอง | smile-scape | `brands/eywa-smile-scape/web/src/worker.ts` (`staticFirst`) · SS-DR-019 |
| S-32 | **ย้ายโดเมน admin ของ EmDash: passkey ผูกกับ host** (rpId = host ของ `siteUrl`) · ห้ามปิด host เดิมก่อนมี passkey บน host ใหม่ · ลำดับ: ตั้ง `siteUrl` ใน `emdash({...})` → deploy โดยยังเปิด `/_emdash` บน host เดิม → ใน session เดิมเข้า Settings (General) กด "Continue on <host ใหม่>" (ลิงก์ handover ใช้ครั้งเดียว 5 นาที) → Add passkey → logout/login ทดสอบ → ค่อย redirect `/_emdash` ของ host เดิม · admin ใช้ header `X-EmDash-Request` กัน CSRF จึงไม่ติดข้าม host · "email link" ใช้ไม่ได้ถ้ายังไม่ตั้งระบบส่งเมลของ EmDash | smile-scape | SS-DR-019 · `emdash/src/astro/routes/api/auth/handover.ts` |
| S-33 | **template ใน EmDash = collection ต่อ template, SSR จาก D1** · map Zod schema → field ด้วยฟังก์ชันเดียวที่ทั้ง seed generator และ runtime ใช้ · D1 จำกัด 100 คอลัมน์/ตาราง EmDash ใช้ไป 15 → field ผู้ใช้ ≤ 80 (flatten object เท่าที่งบพอ ที่เหลือเป็น JSON) · slug ที่ชนคอลัมน์ระบบ (`updated_at`, `locale`…) ต้องเติม prefix · `emdash seed` CLI ใช้ได้แค่ SQLite → apply D1 จริงด้วย `applySeed` ผ่าน `D1RestDialect` · `seed.json` ถูก bundle เข้า worker ให้แยก demo content เป็นอีกไฟล์ · validate entry ด้วย Zod ก่อน render (แถวพัง = 404 ไม่ใช่ 500) · escape `<` ใน JSON-LD และกรอง `javascript:` href จากข้อมูล CMS | smile-scape | `brands/eywa-smile-scape/docs/EMDASH-TEMPLATES.md` · `web/src/lib/emdash-fields.ts` · `web/scripts/emdash/apply-seed-remote.ts` |
| S-34 | **Cutover: Worker เดียว แบ่ง host ตามหน้าที่** · apex = เว็บหลัก (index) · `www` → apex · `go.` = LP โฆษณาเท่านั้น (ฟอร์ม CRM + Turnstile ผูก origin นี้ ย้ายทันทีไม่ได้) · `preview.` = admin + draft + harness (noindex) · route `custom_domain` สร้างไม่ได้ถ้า host มี DNS record อยู่แล้วหรือผูก worker อื่น → backup DNS เป็น JSON · ลบ A/CNAME เดิม + ถอด domain จาก worker เก่า แล้ว deploy ทันที (apex ดับ ~40 วิ) · หลังเปิด index ให้ UI ของ editor (เช่นกล่อง content gap) ผูกกับสถานะ publish หรือ host ไม่ใช่ `noindex` เพราะ host ที่ noindex ก็มีคนจริงเข้า | smile-scape | `brands/eywa-smile-scape/web/worker/hosts.ts` · SS-DR-019 (มีขั้น rollback) |
| S-35 | **ก่อน cutover ตรวจ SPF / DKIM / DMARC ของโดเมนด้วย** · smile-scape พบ SPF ไม่มี `include:_spf.google.com` และไม่มี DKIM ของ Google แต่ DMARC เป็น `p=quarantine` แบบ strict → เมลจาก Gmail ของคลินิกเสี่ยงเข้า spam มานานก่อนย้าย · SPF `+a` ผูกกับ IP ของ hosting เก่า เปลี่ยนความหมายทันทีเมื่อ apex ชี้ Worker · โดเมนที่ซื้อผ่าน hosting (เช่น PDR ผ่าน hostatom) ยกเลิก hosting ได้ แต่ห้ามยกเลิกโดเมน | smile-scape | DNS zone `smilescapeclinic.com` 2026-12-03 |
| S-36 | **ของตกแต่งห้ามโหลดก่อน LCP · และวัดบนหน้าที่มันอยู่จริง** · bootstrap ของ decor ที่มี `import()` ถูก Vite แยกเป็น module ภายนอก 1.5KB (ติด preload helper มาด้วย) → Lighthouse มือถือ LCP ช้าลง ~140 ms แม้ตัว runtime จะโหลดหลัง `load` แล้ว · แก้: build runtime เป็น bundle แยกด้วย `?worker&url` ให้ bootstrap ไม่มี import → Astro inline ให้เอง แล้ว inject `<script>` หลัง `load` + 4 วิ → ส่วนต่างหาย · อย่าใช้ `?worker&url` ใน frontmatter ของ `.astro` (build ฝั่ง server ไม่ emit ไฟล์) ต้องอยู่ใน `<script>` · เคยรายงานว่า "ไม่กระทบ" จากการวัดหน้าแรกที่ปิด decor ไว้ = การวัดเปล่า → A/B ต้องเทียบหน้าเดียวกัน เปิด vs ปิด มือถือ 5 รอบ | deezy | commit `70ba1343` · ขึ้นบ้านแล้ว → DR-089 · TV-040 |
| S-37 | **§5 Concern vs §6 Knowledge แยกด้วยคำถามเดียว: คนพูดถึงร่างกายตัวเอง หรืออยากเข้าใจเรื่องหนึ่ง** · §5 เหลือแค่คำหลักอาการภาษาชาวบ้าน · มุมย่อยของอาการ → §6.3 Insights (ลิงก์กลับหัวอาการ) · เครื่อง/ยา/การตรวจ/หัตถการ → §6.4 เสมอ (รวม "X ดีไหม / อันตรายไหม") · โรค → §6.2 · Knowledge เป็นของกลางแบบ Technology: ใบเดียว `/knowledge/{slug}/` ติดแท็ก `primary_center` + `centers[]` ศูนย์มีแค่หน้า listing · ตัดหน้า = บิดมุมก่อน รวมหน้า (เก็บเนื้อหา) เป็นทางสุดท้าย | vitality | `proposals/2026-12-07-concern-knowledge-rubric.md` · `brands/eywa-vitality-hospital/content-plan/sitemap-knowledge.md` |
| S-38 | **Technology Footprint Rubric (TFR): ชื่อเครื่องเป็นชื่อหน้าได้ที่ §6.4 ที่เดียว** · §3 ตั้งชื่อตามผลที่คนไข้ได้ · §4 ตั้งชื่อตามประเภทเทคโนโลยี (ชื่อเครื่องอยู่ในเนื้อหา) · เครื่องที่ยืนยันแล้วได้ชุดหน้ามาตรฐานไม่ว่ายอดค้นหาเท่าไร (T: คืออะไร · ดีไหม · อันตรายไหม · vs · ก่อนและหลังทำ / D: คืออะไร-เตรียมตัว · อ่านผล / M ชื่อสามัญ: ทำงานอย่างไร · ผลข้างเคียง · ใช้-หยุดยาอย่างปลอดภัย) · ทุกหน้าในชุดลิงก์ไปกลับกับ §3/§4 ทุกศูนย์ → bidirectional internal link · ⚠️ ต่างจาก vth-biodent ที่ให้ §4 ถือชื่อเครื่อง — แบรนด์หลายศูนย์ใช้ TFR · แบรนด์ศูนย์เดียวเลือกได้จนกว่าจะออก DR | vitality | `proposals/2026-12-07-technology-footprint-rubric.md` |
| S-39 | **EmDash hook ที่ต้อง "กั้น" ต้องตั้ง `errorPolicy: 'abort'`** (และ capability ของ hook นั้น เช่น `media:write` สำหรับ `media:beforeUpload`) · ไม่งั้น throw แค่ลง log แล้ว upload ผ่านต่อ | smile-scape | `brands/eywa-smile-scape/web/src/ayrel/plugin.ts` |
| S-40 | **Browser Rendering ใน Worker: เรนเดอร์ทีละใบผ่านคิว** · เปิด 2 session ติดกันได้ error 1101 → คิว D1 + cron ทุกนาที claim แบบ atomic (`UPDATE … RETURNING`) + backoff · `import('@cloudflare/puppeteer')` แบบ dynamic ใน cron เท่านั้น (ไม่งั้น ~750 KB ติดทุกหน้า) | smile-scape | `brands/eywa-smile-scape/web/src/ayrel/og.ts` |
| S-41 | **ให้ลูกค้าแก้ข้อความหน้า static ใน CMS: ทำ schema เฉพาะข้อความจาก schema เดิม แล้ววางทับ YAML** · รูป/ลิงก์/ไอคอนอยู่ใน git · list ที่จำนวนแถวไม่ตรง YAML ต้องทิ้งทั้ง list (ไม่งั้นข้อความไปผูกลิงก์/เบอร์ของแถวอื่น) · ผลรวมต้องผ่าน schema เดิม ไม่ผ่านใช้ YAML | smile-scape | `brands/eywa-smile-scape/web/src/lib/home-text.ts` |
| S-42 | **ตรวจ template ต้องมี 4 ชั้น และชั้นแรกต้องขวาง deploy** · (1) audit HTML + JSON-LD หลัง build (`postbuild`, error = build พัง) · (2) audit ตัวเดียวกันกับหน้า CMS ที่ publish ใน DB ทดสอบในเครื่อง · (3) axe + overflow ในเบราว์เซอร์จริง ทุกภาษา มือถือ/เดสก์ท็อป · (4) ดูภาพเต็มหน้าด้วยตา · smile-scape 20 template × 3 ภาษา: 1,799 error → 0 · ชั้น 4 เจอของที่เครื่องมือไม่เห็น: หัวตารางเทียบเลื่อนไปหนึ่งช่อง, เงา drawer ที่ปิดอยู่รั่วขอบจอมือถือ, list ไม่มีจุดนำ · กฎ h1 เดียว (TV-014) มีมานานแต่ไม่มีเกตใน repo จึงยังผิดอยู่ | smile-scape | `brands/eywa-smile-scape/docs/TEMPLATE-QA.md` · `web/scripts/audit/` |
| S-43 | **ของที่มีอยู่แค่บางหน้า: anchor, `@id`, ภาษา, เมนู** · `#booking` มีแค่หน้า Home → ปุ่มจองทุก template กดแล้วไม่ไปไหน ต้องใช้ `/<locale>/#booking` และแก้ href ที่ editor พิมพ์ด้วย · `#organization` / `#website` ถูกอ้างทุกหน้าแต่ไม่เคยถูกประกาศ → ใส่ site graph ใน layout กลาง · hreflang + ปุ่มภาษาแสดงเฉพาะภาษาที่ publish (จับคู่ด้วย `translationGroup`) · ลิงก์โปรไฟล์แพทย์และ `Person.url` ใส่เมื่อหน้านั้น publish แล้วเท่านั้น · เมนูตัวอย่างห้ามขึ้น live | smile-scape | `brands/eywa-smile-scape/docs/TEMPLATE-QA.md` |
| S-44 | **EmDash + Astro บน Workers: sitemap และกับดักเล็ก** · `@astrojs/sitemap` ไม่เห็นหน้า SSR → route `/sitemap-cms.xml` + บรรทัดใน robots · หน้า admin ที่ EmDash prerender (`/_emdash/...`) หลุดเข้า sitemap ต้อง filter · `new Date()` ระดับ module บน Workers = 1970 (footer ขึ้น © 1970) · class Tailwind ที่มี quote escape (`before:content-['✓']` ใน string) ไม่ออก CSS · ไฟล์ JS ย่อแล้วใน `public/` ทำ `astro check` หน่วยความจำเต็ม และ swap กินดิสก์จนเต็ม | smile-scape | `brands/eywa-smile-scape/docs/TEMPLATE-QA.md` · `web/src/pages/sitemap-cms.xml.ts` |
| S-45 | **block ที่ทำมาให้หน้า Home พังเมื่ออยู่ในคอลัมน์อ่าน** · breakpoint วัดจอ ไม่ได้วัดช่อง → 5 คอลัมน์อัดในช่อง 700px · ใช้ container query กับ block ร่วม และให้ section เต็มจอกลายเป็นการ์ดเมื่ออยู่ใน `data-embed` · LocalBusiness/Dentist ต้องมี address → องค์กรแม่ใช้ `MedicalOrganization` สาขาเป็น `Dentist` · เครื่องมือที่คลินิกใช้ = `MedicalDevice` ไม่ใช่ `Product` (Google นับ Product ที่ไม่มี offers เป็น error) | smile-scape | `brands/eywa-smile-scape/docs/TEMPLATE-QA.md` |
| S-46 | **ภาพสำหรับ Google ต้องไม่มีข้อความ: schema ใช้ภาพ hero เปล่า ส่วน og:image ใช้การ์ดที่มีข้อความ** · page node มี `primaryImageOfPage` (ImageObject ของ hero) + `image` 3 สัดส่วน 16:9 / 4:3 / 1:1 ครอปรอบจุดโฟกัสของภาพ (Cloudflare `fit=cover,gravity=X×Y`) · `max-image-preview:large` ทุกหน้าที่ index (vth เดิมมีแค่หน้าแรก) · จุดโฟกัสเก็บต่อภาพ (`hero.image.focus` "X% Y%") แบบเดียวกับ focal picker ของ EmDash (K-26) → ย้ายไป EmDash ทีหลังเปลี่ยนแค่ตัวแก้ · ภาพ hero concern ต้องวางจุดเด่นเหนือแถบกระจก (y ≤ ~0.46) ไม่งั้นการ์ด og ตัดหน้าผาก/ทับภาพโปร่งแสง · ข้อเสนอ: คอลัมน์ focus ใน `seo_media_assets` (ต้องมี DR) | vth (จาก smile-scape) | `brands/eywa-vth-biodent/web/src/lib/schema.ts` · `web/src/lib/cdn.ts` (`schemaImageSet`) · `design/hero-slots.json` |
| S-47 | **งานภาพ concern ทีละหน้า (vth ทำครบ 6 หน้า 2026-12-12..13): กับดักที่เจอซ้ำ** · (1) **ตรวจกายวิภาคทุกภาพก่อนส่ง** · ฟันบนรากชี้ขึ้น กระดูกต้องอยู่ "เหนือ" สันกระดูก · ภาพแรกออกมากลับด้าน 2 ครั้งใน 6 หน้า (กระดูกไปอยู่ฝั่งตัวฟัน · ฟันโยกแต่กระดูกยังเต็มคอฟัน) → เขียน prompt บอกทิศทางตรง ๆ ("crowns at the bottom, roots and bone going up") และดูภาพเองทุกใบ · (2) **ใช้ภาพเดิมในคลังก่อนทำใหม่** · 1 ภาพใหม่ + ≤2 ภาพเดิม ต่อหน้า ลง `seo_media_asset_usages` แถวใหม่ (ไม่ copy ไฟล์) · ภาพเดิมที่ตรงกับนิยามพอดีให้แทนภาพนิยามได้ แล้วทำภาพใหม่ไว้หัวข้ออื่น · ภาพเก่าสไตล์ glow/กะโหลกไม่ใช้ซ้ำ · (3) **ห้ามเปิด URL การ์ด og บน CDN ก่อนอัปโหลด** · Cloudflare เก็บ 404 ไว้ 31 วัน → ถ้าพลาดต้อง purge ด้วย `files` list · (4) **หลัง worker/agent restart ตรวจทะเบียนด้วย count statement เดียวก่อน insert** · คำสั่งที่ "ไม่รู้ว่ารันหรือยัง" อาจรันไปแล้ว · ทำ registry insert เป็น CTE เดียวที่คืน t/u/ru ให้ตรวจได้ทันที · (5) **scratchpad ใช้ร่วมหลาย session** · `mkdir -p` ลงโฟลเดอร์ชื่อซ้ำทำให้เขียนทับงานคนอื่น → `ls -d` ก่อน แล้วใช้ `mkdir` เฉย ๆ ให้ล้มถ้ามีอยู่แล้ว · (6) **job สร้างภาพค้างเกิน ~5 นาที** ส่งใบสำรองคู่ ใช้ใบที่เสร็จก่อน · (7) **ก่อน push ดู run deploy ล่าสุดว่าจบแล้ว** · push ใหม่ยกเลิก deploy ที่กำลังรัน | vth | commits `185a0d6` `c35110e` `08de21d` `f2b5f43` `6d32fab` `f3dfef7` (eywa-vth-biodent) · Ayrel SOP v1.7 · K-01 |
| S-48 | **รีวิว sitemap ทีละหมวดกับเจ้าของแบรนด์ แล้วปิดด้วยรีวิวทั้งเล่มอีกรอบ** · ลำดับตัดสิน: โครงเพื่อ strategy → คีย์ที่ตรงความหมาย → ยอดค้น → บิดมุมกัน thin/cannibalize → ยุบเป็นทางสุดท้าย · ทุกหมวด: เสนอเป็นข้อมีเลข + ยอดค้น → เจ้าของตอบ "แก้ตามนี้" → แก้ + เผยแพร่ร่างใหม่ทันที (ไม่สะสม) · รอบสุดท้ายอ่านทั้งเล่มเจอสิ่งที่รีวิวรายหมวดมองไม่เห็น: หน้าซ้อนข้ามหมวด 9 หน้า (เครื่องใน §4 = เทคนิคใน §6, บริการ GBR = หน้าเทคนิค GBR) · smile-scape 720 → 625 หน้า, คีย์ซ้ำ 0 · ⚠️ ยุบหน้าแล้วต้องตามแก้ทุกที่ที่ชี้หน้านั้น (merge ที่เคยรวมเข้ามา, ตาราง cluster) ไม่งั้น merge ต่อกันเป็นโซ่ | smile-scape | `brands/eywa-smile-scape/content-plan/sitemap-v4-review.html` · memory `sitemap-v4-review` |
| S-49 | **หน้าเทคนิคมีหน้าเต็มที่เดียว (หมวดความรู้ "รู้จักเทคนิคและเครื่องมือ")** · หน้าบริการพูดถึงสั้น ๆ แล้วลิงก์ไป · ยกเว้นเทคนิคที่เป็นบริการจองได้เอง (smile-scape: Sausage) · ถ้าเครื่องคือเทคนิค (Piezo, PRF, Densah) หน้าเทคโนโลยีเหลือหน้ารวมที่ลิงก์ไป ไม่ทำหน้าซ้ำ · ต่อยอด S-38 | smile-scape | `brands/eywa-smile-scape/content-plan/sitemap-v4-review.html` · memory `sitemap-v4-review` |
| S-50 | **คีย์ย่าน: ดึงยอดจริงก่อนทำหน้าตามย่าน** · DataForSEO 141 คำรอบ 2 สาขา: ยอดอยู่ที่ "คลินิกทันตกรรม + ย่าน" (สูงสุด ~480/เดือน) ส่วน "บริการ + ย่าน" แทบเป็นศูนย์ (ประกันสังคม + ย่าน = 0 ทุกย่าน) → คำย่านไปอยู่หน้าสาขา (หัวข้อ "เดินทางจากย่านไหน") · หน้าบริการ × สาขาเก็บแค่บริการหลัก · ไม่ทำหน้าแยกตามย่าน (หน้าบาง / doorway) · คำ "ใกล้ฉัน" = Google Business Profile · เช็กที่อยู่จริงก่อนใช้คำจังหวัด (สาขา "ศรีนครินทร์" อยู่ประเวศ กทม. ไม่ใช่สมุทรปราการ) · ตัดย่านยอดสูงที่ไกลสาขา | smile-scape | `brands/eywa-smile-scape/content-plan/sitemap-v4-review.html` · memory `sitemap-v4-review` · `vol.json` ใน scratch |
| S-51 | **หน้ามาตรฐานเนื้อหา (Clinical Knowledge Framework) อยู่ต้นหมวดความรู้** · นโยบายบรรณาธิการ · มาตรฐานหลักฐาน · ผลประโยชน์ทับซ้อน · disclaimer · red flags · ไม่ใส่คีย์ ทุก byline ลิงก์มา · แยก red flag 2 ระดับ: "ต้องไปโรงพยาบาลทันที" (บวมลามตา/คอ กลืนหายใจลำบาก) ≠ "ต้องมาคลินิกทันที" (หน้าทำฟันฉุกเฉิน) หน้าอาการทุกหน้าลิงก์ไปทั้งคู่ | smile-scape | `brands/eywa-smile-scape/content-plan/sitemap-v4-review.html` · memory `sitemap-v4-review` |
| S-52 | **ผลงาน: แกลเลอรีหน้าเดียว + Case Study หน้าละคนไข้ · รีวิวเป็นอีกหน้า** · Case Study = มุมหมอ (ปัญหาเดิม แผน เทคนิค ระยะเวลา ผล หมอผู้รักษา) เปิดทีละหน้าเมื่อ consent ผ่าน Ayrel + ผ่านตรวจถ้อยคำโฆษณา · รีวิว = มุมคนไข้ (รีวิวสั้น คลิป คะแนน) หน้าเดียว ยกคำพูดแล้วลิงก์ไปเคส → คนไข้หนึ่งคนมีหน้าเดียว · หมวดติดต่อ = Contact & Support: ติดต่อ+สาขา · ราคาและโปรโมชั่น (แบ่งจ่ายอยู่ที่นี่) · สิทธิ์ประกันสังคม · แบบประเมินตัวเอง · PDPA · ผู้ป่วยต่างชาติ · รับ refer · ร่วมงาน | smile-scape | `brands/eywa-smile-scape/content-plan/sitemap-v4-review.html` · memory `sitemap-v4-review` |
| S-53 | **กติกาวาง entity ต่อหน้า (4 ข้อ)** · ① ชนิด entity ตรงชนิดหน้า: T1 = condition/symptom · T5/T2 = procedure/treatment · T4 = device/technology · T7 = entity "X-vs-Y" ถ้ามี (implant-vs-bridge, veneer-vs-crown) · T9 = person · T11 = organization/concept · ข้อยกเว้น: บริการที่คนไข้จองตัวชิ้นงาน (ครอบฟันแต่ละวัสดุ ฟันปลอม รีเทนเนอร์ เฝือก) ใช้ device ได้ ② หน้ารวมใช้ entity ที่ครอบหน้าลูก ห้ามยืม entity ของลูก (เช่น ทันตกรรมทั่วไป ≠ scaling-polishing) ③ หลายหน้าใช้ entity เดียวได้ถ้าตอบคำถามต่างกัน (กลิ่นปาก 6 หน้า = halitosis) · แยก entity เมื่อเป็นสิ่งที่มีชื่อเฉพาะ (Le Fort, BSSO, FGG, ฝ้าขาวที่ลิ้น) ④ ใช้ของใน graph ก่อน (เจอใช้ได้ 18 จาก 45) · สร้างใหม่ต้องมี parent · treatment ผูก parent = condition ของมัน (peri-implantitis-treatment → peri-implantitis) · แก้ cluster ของ entity กลางได้เฉพาะตัวที่แบรนด์เดียวใช้ (เช็ค page_master ทุกแบรนด์ก่อน) · วัดผล: smile-scape 57 หน้าชนิดไม่ตรง + 28 หน้ารวมยืม entity ลูก → แก้ 70 หน้า, entity ใหม่ 27 ตัว (`load_source` มี `r6`) | smile-scape | operator 2026-12-13 · `brands/eywa-smile-scape` memory `sitemap-v4-review` · สคริปต์วัด `tmp/sitemap-audit/r6/` บน SSD |
| S-54 | **รีวิว sitemap ก่อนเขียนจริง: ให้ผู้ตรวจอิสระอ่านทุกบรรทัด แล้วตรวจซ้ำกับ DB ก่อนเชื่อ** · 3 agent อ่าน 628 หน้าเจอ slip จริง ~120 จุด (slug พูดถึงบริการที่คลินิกไม่มี เช่น sedation · slug คำว่า lifetime · ชื่อเทคนิคผิดทางคลินิก · คีย์ขยะ DIY) แต่ก็เตือนผิดด้วย (volume 0 มาจากไฟล์รีวิวที่ join ผิด ไม่ใช่ข้อมูลจริง) · เทคนิคเขียน: trigger กันคีย์ซ้ำทำให้การย้ายคีย์ต้อง 2 รอบ (ถอดออกจากหน้าเก่าก่อน แล้วค่อยใส่หน้าใหม่) · `sitemap_node_id` ไม่ unique (หน้า Merged/Dropped ใช้เลขซ้ำ) → จับคู่ด้วย `page_fingerprint` เสมอ · ซ้อมด้วย `do $$ … raise exception` แล้วรอบจริงใส่เกตให้ abort ถ้าเช็คไม่เป็นศูนย์ | smile-scape | 2026-12-13 · `tmp/sitemap-audit/r6/` (`rules.md`, `fix8.py`, `write_r6.sql`) |
| S-55 | **เขียน intent ของหน้าให้จบก่อนตั้งชื่อเมนู title และเนื้อหา** · ตั้งชื่อจาก `page_name` อย่างเดียวทำให้หน้าเพี้ยน: smile-scape ตรวจ 625 หน้า เจอ 129 หน้าที่ขัดกัน (หน้าพี่น้องตอบซ้ำ 53 · title สัญญาเรื่องของหน้าอื่น 31 · ถ้อยคำต้องห้าม 24) · 5 ส่วนต่อหน้า: ใครมา · คำถามหลัก · หน้านี้ให้อะไร · ไปไหนต่อ · ไม่ตอบอะไรและหน้าไหนตอบ · intent ต้องตรงหน้าที่ของหมวด · ตรวจหน้ารวมพร้อมหน้าลูก ขีดเส้นแบ่งก่อน ยุบเป็นทางสุดท้าย · ช่อง "ไม่ตอบอะไร" ต้องใส่เลขหน้าที่มีจริง (ตรวจด้วยสคริปต์ 2026-12-22: ของเราเหลือ 18 จุดที่ชี้แค่เลขหมวด ไม่ใช่หน้า) · คอลัมน์ `page_intent` มีแล้วในตารางกลาง แบรนด์อื่นเป็น null ไม่กระทบอะไร | smile-scape | `proposals/2026-12-14-page-intent-contract.md` (Proposed ยังไม่เป็น DR) |
| S-56 | **ดูคู่แข่ง 5–10 รายก่อนเขียน title/meta แล้วเขียนให้ตอบดีกว่า** · นับเฉพาะผลที่ตอบคำถามเดียวกับหน้าเรา · ข้อมูล SERP มีอายุ (smile-scape ใช้ 30 วันสำหรับราคา/สิทธิ์/Tier A · 90 วันหน้าอื่น) เก่าหรือไม่ถึง 5 รายให้ดึงสด · `seo_x_ads_keyword_serp_competitors`: **เพิ่มแถวใหม่ ห้ามทับ** (ไม่มี unique ที่ fingerprint, อ่านแถวล่าสุดจาก `snapshot_date`) · คีย์ที่ไม่มีใน keyword master บันทึกไม่ได้ (FK) ห้ามเอาผลของคำอื่นไปใส่ชื่อคีย์นั้น · การดูคู่แข่งจับคีย์ผิดหน้าได้ด้วย: "ฟันฝังในเหงือก" มีแค่ 2 จาก 10 ที่พูดเรื่องดึงฟันขึ้น ที่เหลือคือผ่าออก · ห้ามใช้ตัวเลขของคู่แข่ง · title ห้ามสัญญาสิ่งที่เนื้อหาไม่ตอบ · คะแนนให้เอง ใช้เทียบร่างเก่ากับใหม่ ยังไม่มีผลอันดับจริงยืนยัน | smile-scape | operator 2026-12-15 · `brands/eywa-smile-scape/docs/TITLE-META-RUBRIC.md` (branch `web-skeleton`) |
| S-57 | ⚠️ **ข้อห้ามทางการแพทย์ 365 ข้อเข้าตารางกลางแล้ว แต่หมอยังไม่ได้ตรวจ** · smile-scape เติม 48 entity (`seo_entity_procedures` 44 · `seo_entity_devices` 4) เมื่อ 2026-12-15 เฉพาะรายการที่ว่าง ไม่ทับของเดิม · แบรนด์ทันตกรรมที่ใช้ entity เดียวกันจะเห็นข้อมูลนี้ด้วย · ข้อระดับ 3 เทียบหลักฐานสองทางอิสระแล้ว · ข้อที่เหลือเทียบแหล่งสากลครบแล้ว 2026-12-17 (หัตถการ 110 + เครื่องมือ 36 หัวข้อ จาก 846 เป็น 1,076 ข้อ) · **ห้ามแสดงว่า "แพทย์ตรวจแล้ว"** และให้หมอของแบรนด์อ่านก่อนใช้ (ดู TV-039) · หาแถวได้จาก `load_source` ที่มี `smile-scape-clinic:contraindication-backfill 2026-12-15` | smile-scape | DR-069 · `brands/eywa-smile-scape/content-plan/contraindications-review.html` |
| S-58 | **ลิงก์ภายในต้องชี้ด้วย slug ของหน้า ไม่ใช่ entity** · index ที่ใช้ entity เป็นคีย์ให้หน้าหลังทับหน้าก่อน ลิงก์จึงไปผิดหน้าแบบเงียบ: วันที่ตรวจ (2026-12-11) 606 จาก 693 หน้าในแผนใช้ entity ร่วมกับหน้าอื่น · แก้: จับด้วย slug ก่อน entity เป็นทางสำรองที่เลือกหน้าเดียวตามชนิด template · ปลายทางที่อยู่ในแผนแต่ยังไม่ live แสดงเป็นข้อความธรรมดา แล้วเป็นลิงก์เองเมื่อหน้าเปิด · slug ที่ไม่รู้จักให้ log · รายชื่อ slug ในแผนเป็นไฟล์สำเนา เปลี่ยน slug แล้วต้องสร้างใหม่ | smile-scape | `brands/eywa-smile-scape/web/src/lib/links.ts` + `getPublishedIndex` ใน `pages.ts` (branch `web-skeleton`) |
| S-59 | ⚠️ **Partytown กลืน event ก่อนถึง GTM: lead เข้า CRM ปกติ แต่ตัวเลขวัดผลหาย** · เงื่อนไข: `@astrojs/partytown` ตั้ง `forward: ['dataLayer.push']` แต่หน้านั้นโหลด GTM บน main thread · snippet ของ Partytown แทน `dataLayer.push` ด้วยตัวที่ส่งเข้า worker GTM จึงไม่เห็น `lead_submit` / `line_click` / `call_click` และไม่มี error · แก้: ก่อนเริ่ม GTM ล้าง `window.partytown.forward = []` แล้ว `delete window.dataLayer.push` (ใช้ได้เมื่อหน้านั้นไม่มีอะไรรันใน Partytown) · ตรวจ: กดปุ่มจริงแล้วดูใน GTM Preview อย่าดูแค่ `dataLayer` หรือ CRM · smile-scape แก้แล้วในหน้าแคมเปญ ส่วนหน้า LP ที่รันโฆษณาอยู่ยังไม่แตะตามคำสั่ง operator | smile-scape | `brands/eywa-smile-scape/web/src/layouts/CampaignShell.astro` · `docs/LANDING-PAGES.md` (branch `web-skeleton`) |
| S-60 | ⚠️ **ข้อมูลแพทย์ในตารางกลางถูกแก้เมื่อ 2026-12-22 หน้า live ที่ใช้ข้อมูลนี้ต้อง gen ใหม่** · smile-scape ให้ผู้ตรวจอิสระ 3 คนอ่านทุกตารางเทียบแหล่งสากล แล้วแก้ตามที่ operator อนุมัติ: หัวข้อ 38 · แถวแพทย์ 23 (หัตถการ 14 โรค 6 เครื่องมือ 2 ยา 1) · ความสัมพันธ์ที่ทุกแบรนด์เห็น 48 · ความสัมพันธ์เฉพาะแบรนด์ 31 (เลิกใช้ 16) · หน้า live ไม่เปลี่ยนเอง แบรนด์ต้องรันเอง: VTH `gen:entity-schema` `gen:entity-clinical` `gen:entity-labels` · Deezy `gen:entity-codes` `gen:entity-clinical` แล้วอ่าน diff ก่อน deploy · VTH: แถวกลาง `dental-anxiety-adult` ไม่เอ่ยคำว่า sedation แล้ว (เหลือ "วิธีทางยา เช่น การดมยาสลบ" และ "วิธีที่มีให้ขึ้นกับแต่ละคลินิก") ถ้ามีบริการให้เขียนบนหน้าของแบรนด์ · ยังไม่แตะ รอ VTH ตัดสิน: แถว "โรค broader_than การรักษา" และ `erel_6086C5EEC9AD4240` · **ทันตแพทย์ยังไม่ได้ตรวจ ห้ามแสดงว่า "แพทย์ตรวจแล้ว"** · บทเรียน: ข้อความที่แก้ตามผู้ตรวจ ให้คนใหม่อ่านอีกรอบ รอบนี้อ่าน 115 จุดเจอเพิ่ม 16 เรื่อง · รายการทีละแถว รายชื่อหัวข้อ และไฟล์ย้อนกลับอยู่ใน log | smile-scape | `brands/eywa-smile-scape/deployment/supabase-load/2026-12-22_final_audit_fixes.md` · ต่อจาก S-57 |
| S-61 | **นับช่องว่างจากหัวข้อที่หน้าใช้จริง ไม่ใช่จากแถวที่มีอยู่** · ตัวนับของเราอ่านเฉพาะแถวที่มีในตารางแพทย์ จึงมองไม่เห็น 6 หัวข้อที่ไม่มีแถวเลย แล้วรายงานว่าครบ · เริ่มจากหัวข้อหลักกับหัวข้อรองของทุกหน้า แล้วถามสองข้อ: มีแถวไหม · ช่องที่ brief ใช้ว่างไหม · รันก่อนและหลังทุกรอบที่แก้ · "เสร็จ" = เหลือ 0 หรือทุกช่องที่ว่างมีเหตุผลกำกับ · ไม่มีหลักฐานให้ปล่อยว่าง ดีกว่าเดา · รอบสุดท้ายของเราเติม 49 หัวข้อ 159 ช่อง ผูกราคา 38 แถว | smile-scape | `scripts/entity-identity/topic-data-checks.sql` ข้อ 3 · `brands/eywa-smile-scape/deployment/supabase-load/2026-12-22_medical_fill_and_prices.md` |
| S-62 | **ตรวจข้อมูลทั้งฐานด้วยผู้ตรวจอิสระ 3 คน โจทย์เดียวกัน แล้วยังไม่เชื่อใครทันที** · ชี้แถวเดียวกันไม่ได้แปลว่าเรื่องเดียวกัน: ข้อสำคัญ 367 ข้อ ตรงกันถึงระดับคอลัมน์แค่ 154 · ข้อสำคัญที่มีคนเดียวชี้ 80 ข้อ ให้คนที่ 4 เปิดแถวจริงกับแหล่งอ้างอิง: เก็บ 50 · ลดเป็นเล็ก 20 · ตัดทิ้ง 10 · ผู้ตรวจผิดได้ (อ่าน fingerprint เป็นเลขหน้า · ทักรหัสที่ถูกอยู่แล้ว) · ข้อความที่แก้ตามคำทักต้องมีคนใหม่อ่านอีกรอบ: 115 จุด เจอเพิ่ม 16 (สำคัญ 3) · ใส่เรื่องที่เจ้าของตัดสินแล้วไว้ในโจทย์ จะได้ไม่ทักซ้ำ · ต่อยอด S-54 | smile-scape | `brands/eywa-smile-scape/deployment/supabase-load/2026-12-22_final_audit_report.md` |
| S-63 | **แก้ตารางกลางหลายแถวแบบย้อนกลับได้** · ลำดับ: สำรองทั้งแถว · เขียนเฉพาะแถวที่ค่าเดิมและ `updated_at` ยังตรง · ต้องโดนแถวเดียว · อ่านกลับทุกช่อง · เทียบทั้งตารางก่อนกับหลัง · ลองเดินไฟล์ undo ย้อนแล้วต้องได้ของเดิม · กับดักที่เจอ: `updated_at` ขยับเองแค่ `seo_entity_graph` กับ `seo_website_page_master` ตารางอื่นต้องใส่เอง · `aliases` เป็นข้อความคั่นด้วยจุลภาค ไม่ใช่ array · PostgREST ตัดที่ 1,000 แถวเงียบ ๆ · trigger เปลี่ยน `fingerprint_display_name` ตามชื่อหน้า · ก่อนกับหลังต้องใช้ตัวกรองเดียวกัน ไม่งั้นเห็นผลต่างปลอม · ปิดด้วยสถานะ (`deprecated` / `removed`) ไม่ลบแถว · แก้ `ai_entity_summary` แล้วต้องทำ embedding ใหม่ · แถวที่ `brand_scope` = `*` เขียนให้เป็นกลาง ไม่ใส่กฎของแบรนด์ตัวเอง | smile-scape | `brands/eywa-smile-scape/deployment/supabase-load/2026-12-22_final_audit_fixes.md` + `_undo.sql` |
| S-64 | **รวมหรือเปลี่ยนชื่อหัวข้อ: ให้ฐานบอกเองว่าใช้ที่ไหน อย่าใช้รายการที่จดมือ** · คอลัมน์ที่ลงท้าย `_fp` / `_fps` มี 105 คอลัมน์ใน 44 ตาราง · เราตามแก้หน้ากับความสัมพันธ์ครบ แต่ราคา 6 แถวและรายการบริการของทั้งสองสาขายังชี้หัวข้อเก่า · SQL ข้อ 1 นับให้ทุกคอลัมน์ รันก่อนและหลัง หลังรวมต้องได้ 0 · อย่าลืมหัวข้อแม่ (`parent_entity_fp`) และลบ embedding ของหัวข้อเก่า ไม่งั้นโผล่เป็นของซ้ำ · เปลี่ยน tier / template / slug / ชื่อหน้า ต้องคำนวณคอลัมน์ที่ตามมาในคำสั่งเดียวกัน (จำนวนคำ · priority · รอบตรวจ · ขั้นต่ำของลิงก์ · `page_type` · `canonical_url` · `parent_page_name`): เราเจอ 495 หน้าที่ค้างค่าเก่า · ต่อจาก checklist ใน TV-024 | smile-scape | `scripts/entity-identity/topic-data-checks.sql` ข้อ 1, 2 · `brands/eywa-smile-scape/deployment/supabase-load/2026-12-16_page_master_fill.md` |
| S-65 | **คำต้องห้ามไม่ได้อยู่แค่ title กับ meta** · คนเขียนเห็นทุกช่องที่ brief หยิบไป จึงต้องกวาดให้ครบ: หัวข้อรองของหน้า · ชื่ออื่นของหัวข้อ · หมายเหตุความสัมพันธ์ · ข้อความลิงก์ · คีย์รอง · ข้ออ้างของงานวิจัย · ชื่อหน้าแม่ · ค้นตามความหมาย ทั้งไทยและอังกฤษ ไม่ใช่คำเดียว · บริการที่คลินิกไม่มี ห้ามเป็นหัวข้อรองของหน้าขาย (เจอหัวข้อเดียวกันติดอยู่ราว 26 หน้า) · คำ 3 กลุ่มของเรา ก่อนและหลัง: 24 เหลือ 0 · 25 เหลือ 2 · 78 เหลือ 48 (ที่เหลือเป็นคำเตือนคนเขียน ชื่องานวิจัย และนิยาม) · อ่านที่เหลือทุกจุดก่อนบอกว่าเสร็จ อย่าดูแค่จำนวน | smile-scape | `brands/eywa-smile-scape/deployment/supabase-load/2026-12-22_final_audit_fixes.md` |
| S-66 | **ความสัมพันธ์ระหว่างหัวข้อผิดเป็นกลุ่ม ไม่ได้ผิดทีละเส้น** · แก้ 103 เส้น (เปลี่ยนชนิด 28 · เปลี่ยนสถานะ 43 · สลับหรือย้ายปลาย 11) · ดูคู่ชนิดก่อน แล้วค่อยอ่านทีละเส้น: โรค "กว้างกว่า" การรักษา (การรักษาไม่ใช่ชนิดหนึ่งของโรค) · "ต้องใช้" ที่จริงคือ "แนะนำ" (CBCT, ปลูกกระดูก) · "รักษา" ที่จริงคือ "ช่วยจัดการ" หรือ "ป้องกัน" (เฝือกสบฟันกับฟันสึก · รีเทนเนอร์กับฟันล้มกลับ) · "สาเหตุ" ที่จริงคือพบร่วมกัน · ชนิดสาเหตุและข้อห้ามที่ความแรงตั้งแต่ 2 ต้องมีแหล่งอ้างอิง (trigger บังคับ) · ไม่มีชนิดที่ตรง ใช้ `related_to` แล้วเขียนความหมายพร้อมแหล่งในหมายเหตุ · เส้นที่ `brand_scope` เป็นของแบรนด์อื่น แจ้งเจ้าของก่อนแก้ | smile-scape | `scripts/entity-identity/topic-data-checks.sql` ข้อ 4 · `brands/eywa-smile-scape/deployment/supabase-load/2026-12-22_final_audit_fixes.md` |
| S-67 | ⚠️ **ความเชื่อทางทันตกรรมที่งานวิจัยไม่รองรับ: เทียบกับหน้า live ของแบรนด์** (เลข = PMID เปิดอ่านบทคัดย่อแล้ว 2026-12-22 · ยังไม่ผ่านทันตแพทย์) · การสบฟันไม่ใช่สาเหตุของเหงือกร่น (29926937) และไม่พบว่าเกี่ยวกับโรคข้อต่อขากรรไกรอย่างมีความหมาย (28600812) · รากเทียมอักเสบเป็นโรคที่สัมพันธ์กับคราบจุลินทรีย์ ไม่ใช่ผลของตัวราก (29926955) · ฝังรากทันทีหลังถอน: อัตรารอดใกล้กับฝังภายหลัง แต่ภาวะแทรกซ้อนมากกว่า (35044012) · All-on-X: "ใส่ฟันเร็ว" ในงานวิจัยคือภายใน 1 สัปดาห์ (23543525) และเฉพาะเคสที่รากยึดแน่น อย่าเหมาว่าทุกคนได้ฟันในวันเดียว · เฝือกสบฟัน: หลักฐานว่าลดฟันสึกยังจำกัด (17943862) · เบาหวาน: อย่าใส่ค่า HbA1c เป็นเส้นตัดสินว่าทำรากเทียมได้หรือไม่ (34391557) · ยากระดูกพรุน: ความเสี่ยงขึ้นกับขนาดยาและวิธีให้ ไม่ใช่ห้ามทุกคน (35300956) · ลิ้นติด: ผลต่อการพูดยังสรุปไม่ได้ (33501864) งานรวมปี 2024 ที่ว่าดีขึ้นมาจากกลุ่มเล็ก (38444142) · CBCT ก่อนฝังราก: แนะนำ ไม่ใช่บังคับ (22668710) · Sausage technique: เพิ่มความกว้างของสันกระดูก (23593623) ส่วนความสูงมีแค่กลุ่มเล็ก (37087707) · ฟันซ้อนทำให้ผุ: ยังไม่มีงานคุณภาพสูงยืนยัน (22999666) · ตรวจทุก 6 เดือน: ในผู้ใหญ่ นัดตามความเสี่ยงได้ผลไม่ต่างกัน (33053198) · ฟอกสีฟัน: แสงไม่ได้ช่วยให้ขาวขึ้น (29289725) · ฟันคุดที่ไม่มีอาการ: หลักฐานไม่พอจะบอกว่าต้องผ่าทุกซี่ (32368796) · ฟันแท้หลุดใส่กลับทันที (32460393) ฟันน้ำนมไม่ใส่กลับ (32458553) · สิทธิทำฟันประกันสังคมเปลี่ยน 1 พ.ค. 2026: อ่านหน้า sso.go.th ก่อนเขียน · sedation ภาษาไทยไม่ใช่ "ยาระงับความรู้สึก" (คำนั้นรวมยาชาและดมยาสลบ) | smile-scape | PubMed ตามเลข · `brands/eywa-smile-scape/deployment/supabase-load/2026-12-22_final_audit_fixes.md` |
| S-68 | **งานวิจัยต้องผ่านสองคำถาม: งานนี้พูดแบบนั้นจริงไหม และหน้านี้ต้องใช้งานนี้ไหม** · อาการที่พบบ่อยคือข้อสอง: งานจริง สรุปถูก แต่เป็นเรื่องของหน้าอื่น · ตรวจ 1,882 ลิงก์: แกนของหน้า 1,042 · พื้นหลัง 420 · ถอด 420 · เพิ่ม 310 (งานใหม่ 218) · หน้าที่ตั้งชื่อตามงานวิจัยต้องผูกงานนั้นจริง (เจอ 3 หน้าที่ชื่อกับงานไม่ตรงกัน) · อย่าเติมงานที่ไม่ตรงเพื่อให้ครบขั้นต่ำ ปล่อยขาดแล้วจดไว้ · ห้ามใช้เลข PMID จากความจำ ต้องเปิดดูชื่อเรื่องทุกครั้ง: วันนี้ 2 เลขที่จำมาชี้ไปงานคนละเรื่อง | smile-scape | `brands/eywa-smile-scape/deployment/supabase-load/2026-12-18_citation_fit_check.md` |
| S-69 | **รหัสทางการแพทย์: ตรวจ 3 ทาง แล้วให้สคริปต์ดึงชื่อทางการมาเทียบ** · คนที่ 1 แปลงรหัสเป็นความหมาย · คนที่ 2 เลือกรหัสจากความหมายโดยไม่เห็นของเดิม · คนที่ 3 พยายามหักล้างทีละค่า · คนเดียวทักก็เปิดแหล่งทางการ · ของเรา 538 ค่า โดนทัก 44 · ค่าที่มีแค่แบรนด์อื่นใช้ 625 ค่า โดนทัก 79 · แก้ในตารางกลางแล้ว 2026-12-17 แบรนด์ที่แสดงรหัสให้ gen ใหม่ (S-60) · ผิดบ่อย: รหัสฉบับสหรัฐอยู่ในช่อง WHO · Wikidata ชื่อพ้อง (สะพานฟันกลายเป็นสะพานข้ามถนน) · รหัสสาขาแทนรหัสหัตถการ · รหัสหัวข้อที่ใช้เบิกไม่ได้ · ไม่มีตัวที่ตรง ปล่อยว่าง | smile-scape | `brands/eywa-smile-scape/deployment/supabase-load/2026-12-16_entity_code_check.md` · TV-023 |
| S-70 | **กล่องข้อมูลสำคัญ (Quick facts): ล็อก 4 คำถามไว้ในโค้ด หน้าเก็บแค่คำตอบ** · ปัญหาของ B02 แบบเดิม: ข้อความยาวจนการ์ดล้น และ toggle รหัสแพทย์ที่คนไข้อ่านไม่เข้าใจ · คำถามต่อ template: อาการ = อาการเด่น / ใครเสี่ยง / ตรวจรู้ได้อย่างไร / รักษาได้อย่างไร · บริการ = เหมาะกับใคร / มากี่ครั้ง / ใช้ยาชาแบบไหน / พักฟื้น · เครื่องมือ = คืออะไร / ช่วยคุณอย่างไร / ใช้ตอนไหน / ปลอดภัยไหม · template อื่นไม่มีการ์ด · คำตอบไม่เกิน ไทย 40 / อังกฤษ 30 / จีน 18 ตัวอักษร (วัดที่จอ 390px ให้อยู่ใน 2 บรรทัด) · chip ใน hero ไม่เกิน 2 อัน · "Good to know" = ย่อหน้าเดียวพับไว้ ไม่เกิน 300 ตัวอักษร ลูกศรเด้ง 3 ครั้งแล้วหยุด · รหัสแพทย์ไม่ขึ้นหน้า ย้ายไป JSON-LD (ส่วนนี้ยังไม่ได้ทำ) · คุมด้วยด่าน publish กับ build audit ไม่ใช่คำแนะนำในคู่มือ · ทำตัวอย่างให้เจ้าของดูก่อนเขียนโค้ด · EmDash: object ที่เหลือช่องน้อยลงทำให้คอลัมน์ D1 อื่นเปลี่ยนชนิดตาม ต้องตรึงโควตาเดิม และ sync field ก่อน deploy · เช็คก่อนใช้ว่าข้อมูลพอตอบไหม (ของเรา จำนวนครั้งที่มามีแค่ 16 จาก 136 หัตถการ) · ทำเสร็จแล้ว ยังไม่ขึ้นเว็บ | smile-scape | Kelutral K-27 · `Content_Templates_EYWA_v1_0.md` B02 |
| S-71 | **EmDash: `publish()` เอา revision มาทับคอลัมน์** · อาการ: กด publish แล้วข้อความเก่ากลับมาบนหน้า live · สาเหตุ: เขียนคอลัมน์ด้วยสคริปต์หรือ SQL แต่แถวยังชี้ `live_revision_id` / `draft_revision_id` เดิม · แก้: ตั้งสองช่องนี้เป็น NULL ก่อน publish · เก็บหน้า live ไว้ก่อน แล้วเทียบหลัง publish ทุกครั้ง · อย่ากู้ revision เก่าจากหน้า admin · เกิดกับเราจริง 2026-12-21 นาน 3 นาที | smile-scape | `brands/eywa-smile-scape/CLAUDE.md` (2026-12-21) |
| S-72 | ⚠️ **ทุกโรคต้องบอก 3 อย่าง: สัญญาณอันตราย · ต้องทำอะไร · เร็วแค่ไหน** · ตารางอาการ (`seo_entity_symptom`) มีช่อง `red_flag_indicators` กับ `when_to_see_doctor` แต่ตารางโรค (`seo_entity_condition`) ไม่มีช่องนี้ จึงไม่มีใครเติม แล้วคนเขียนต้องเดาเอง · โรคที่เป็นหัวข้อหลักของหน้าและไม่มีคำบอกความเร่งด่วนเลย (2026-12-22): ของเรา 44 จาก 54 แบรนด์อื่นดูจาก SQL · ไม่ใช่ทุกโรคต้องมี (เช่น ฟันห่าง) ให้ไล่อ่านทีละหัวข้อ · ตัวอย่างที่ขาดไม่ได้: เหงือกอักเสบรอบฟันคุด หายใจหรือกลืนลำบาก = โรงพยาบาลทันที (SDCEP) · ปวดกรามร่วมกับแน่นหน้าอก หรือปวดกรามเวลาเคี้ยวร่วมกับตามัว (MedlinePlus: หัวใจ · หลอดเลือดขมับอักเสบ) · เลือดออกตามไรฟันหลังไข้ลด (WHO: ไข้เลือดออกรุนแรง) · แบรนด์ที่มีฟิลเลอร์: เติม `filler-complications` ก่อนเขียน (หลอดเลือดอุดตันหลังฉีดเป็นเหตุฉุกเฉิน) · แถวกลาง `gum-bleeding` ก็ต้องเติม · ยังไม่มีช่อง ให้ใส่ท้าย `patient_explanation_th` ก่อน · ข้อเสนอเพิ่มคอลัมน์ในตารางโรค รอคุยรวมทุกแบรนด์ | smile-scape | `scripts/entity-identity/topic-data-checks.sql` ข้อ 5 |
| S-73 | **ขอบเขตของแหล่งอ้างอิงต้องเขียนจากตัวงาน ไม่ใช่จากโน้ตย่อ (`key_findings`)** · อาการ: `supports_claim` บอกว่า "โน้ตไม่ได้ระบุ จึงห้ามเขียนว่า..." ทั้งที่ตัวงานพูดเรื่องนั้นตรง ๆ · เราเทียบ 26 จุดแบบนี้กับบทคัดย่อหรือฉบับเต็ม ผิดอย่างน้อย 13 · ตัวอย่าง: งานที่ทั้งเรื่องคือปัจจัยเสี่ยง (PMID 40489307) ถูกสั่งห้ามใช้อ้างปัจจัยเสี่ยง · แนวทางที่แนะนำ CBCT ตอนวางแผนผ่าตัดฝังรากเทียม (PMID 41500761) ถูกสั่งห้ามบอกว่าแนะนำ · ผลเสียคือหน้าเงียบในเรื่องที่คนไข้ถาม · กติกา: จะเขียนว่า "งานนี้ไม่ได้พูด" ต้องเปิดฉบับเต็มก่อน เปิดไม่ได้ให้เขียนว่ายังไม่ได้เปิด · ของแบรนด์ตัวเองดูจาก SQL | smile-scape | `scripts/entity-identity/topic-data-checks.sql` ข้อ 6 |
| S-74 | **ตรวจ claim กับตัวงานจริง: หน้าสำคัญตรวจครบ ที่เหลือสุ่ม แล้วบอกอัตราผิดตรง ๆ** · ผ่านการตรวจว่างานตรงกับหน้ามาแล้ว (S-68) ก็ยังผิดได้ · เราเปิดงานเทียบ 312 จาก 1,800: กลุ่มหน้าสำคัญสุดครบ 72 ผิดสำคัญ 1 · สุ่มจากที่เหลือ 240 ผิดสำคัญ 7 (ราว 3% ช่วงความเชื่อมั่น 1.4-5.9%) เล็กน้อย 44 (ราว 18%) · จากอัตรานี้ เปิดงานของแต่ละหน้าอีกครั้งตอนเริ่มเขียนหน้านั้น (เฉลี่ยหน้าละ 3 งาน) คุ้มกว่าไล่ทั้งตารางรวดเดียว · claim ที่เป็นแค่ชื่อเรื่อง ("การดูแลช่องปากระหว่างตั้งครรภ์") ไม่ใช่ขอบเขต คนเขียนไม่ได้ข้อเท็จจริงไปเลย เราเจอ 204 จุดที่สั้นกว่า 90 ตัวอักษร บน 109 หน้า · ตัวเลขพาดหัวในบทสรุปอาจขัดกับตารางในเล่มเดียวกัน ดูช่วงความเชื่อมั่นกับจำนวนคนก่อนหยิบมาใช้ | smile-scape | `brands/eywa-smile-scape/deployment/supabase-load/2026-12-22_recheck_report.md` |
| S-75 | ⚠️ **หน้าที่ขายเทคนิคไหน ให้หาแนวทางเวชปฏิบัติของเทคนิคนั้นก่อน บางฉบับแนะนำว่าไม่ควรใช้** (เปิดอ่านแล้ว 2026-12-22 · ยังไม่ผ่านทันตแพทย์) · เลเซอร์กับรากเทียมอักเสบ: EFP S3 2023 แนะนำไม่ให้ใช้เสริมการรักษาแบบไม่ผ่าตัด และไม่ให้ใช้ Er:YAG หรือ air-polishing ทำความสะอาดผิวรากตอนผ่าตัด (37271498) · โบทูลินัมท็อกซิน ไฮยาลูรอนิก และสเตียรอยด์ฉีด กับข้อต่อขากรรไกรที่ปวดเรื้อรัง: แนะนำแบบมีเงื่อนไขว่าไม่ให้ใช้ (38101929) · โบทูลินัมท็อกซินเป็นการใช้นอกฉลากและเป็นทางเลือกลำดับสอง (42910774) · เสื้อตะกั่วตอนเอกซเรย์ฟัน รวมคนท้อง: แนะนำให้เลิกใช้ (37530694) · ผูกแนวทางนั้นกับหน้าเสมอ แม้คำตอบไม่เข้าข้างบริการ แล้วบอกคนไข้ตามจริง | smile-scape | PMID ในข้อความ |
| S-76 | **ราคา: งวดหรือค่าส่วนหนึ่ง ห้ามติดป้ายเป็นราคาเต็ม** · อาการ: "พิมพ์ครอบฟัน" กับ "ใส่ครอบฟัน" เป็นคนละครึ่งของราคาเดียวกัน แต่ `price_kind` เป็น `standalone` ทั้งคู่ คนเขียนจะเอาครึ่งราคาไปลงเว็บ · วิธีจับ: บวกรายการย่อยในแพ็กเกจเดียวกัน ถ้าได้เท่าราคาเต็ม แปลว่าเป็นงวด · ชื่อที่ต้องสงสัย: พิมพ์ · ใส่ · ฝัง · pick-up · ครั้งที่ · เราเจอ 46 แถว · ใช้ `installment` คู่กับ `price_note` ว่าเป็นส่วนหนึ่งของราคาไหน และต้องมีแถวราคาเต็มให้คนเขียนหยิบ · หน้าราคาแบบหน้ารวม ราคามักไม่ได้ผูกกับหัวข้อหลักของหน้า แต่อยู่ที่หัวข้อย่อย ถ้าดึงเฉพาะหัวข้อหลักจะไม่เห็นราคา: ของเรา 47 หน้าพูดเรื่องราคา 18 หน้าไม่มีราคาที่หัวข้อหลัก ทั้งที่ 11 หน้าในนั้นมีที่หัวข้อรอง · ไล่ดูราคาที่คนเขียนจะเห็นจริงของหน้าราคาทุกหน้าก่อนเริ่มเขียน | smile-scape | `seo_service_prices.price_kind` · `entity_fp` |
| S-77 | **หัวข้อรองของหน้า (`related_entities_fps`) ถูกคัดลอกจากหน้าอื่นทั้งชุด** · อาการ: หน้าอาหารกับฟันมีหัวข้อรองเป็นรากเทียมทั้งชุด · ตรวจ: หน้าที่ใช้ชุดเดียวกับหน้าอื่น และหัวข้อหลักไม่มีความสัมพันธ์กับชุดนั้นเลยสักตัว (2026-12-22): ของเรา 105 หน้า แบรนด์อื่นก็มี ดูจาก SQL · ปล่อยว่างดีกว่าใส่ผิด | smile-scape | `scripts/entity-identity/topic-data-checks.sql` ข้อ 7 |
| S-78 | **คำเตือนก่อนผ่าตัดต้องเท่ากันระหว่างหัตถการพี่น้อง** · ตรวจทีละแถวแล้วผ่านหมด แต่พอวางเทียบกันจึงเห็นว่าผ่าเล็กเตือนเรื่องตั้งครรภ์ ส่วนผ่าตัดขากรรไกรภายใต้ดมยาสลบไม่เตือน · 88 หัตถการที่ผ่าตัดหรือใช้ยาชา: ไม่พูดถึงตั้งครรภ์ 60 · แพ้ยา 52 · ยากระดูกหรือเคยฉายรังสี 41 · ยาละลายลิ่มเลือด 38 (ไม่ใช่ทุกแถวต้องมีครบทุกเรื่อง) · วิธี: ทำตารางหัตถการคูณเรื่องที่ต้องแจ้ง ดูช่องว่างรายกลุ่ม แล้วใช้ประโยคมาตรฐานเดียวกันทั้งกลุ่ม | smile-scape | `seo_entity_procedures.contraindications` |
| S-79 | **สคริปต์ brief ซ่อน claim จริงเพราะตัดสินจากคำขึ้นต้น** · `scripts/writer-brief/page-brief.mjs` ถือว่า claim ที่ขึ้นต้นด้วย `wave16` ตามด้วยตัวอักษร = ยังไม่มี claim · ตั้งใจจับโน้ต `wave16e` แต่ไปโดน `wave16ce / cf / cg` ที่ตรวจแล้ว · ของเราหายจาก brief 645 จาก 1,800 จุด ในนั้น 218 จุดเป็นคำเตือนหรือข้อห้าม · แบรนด์อื่นยังไม่โดน เพราะไม่ใช้คำขึ้นต้นนี้ · บทเรียน: สถานะของแถวต้องมีคอลัมน์ของตัวเอง อย่าฝากไว้ในข้อความ · ทางแก้ที่เสนอ: `/^wave16e\b/i` ยังไม่ได้แก้ไฟล์กลาง · อีกเรื่อง: สคริปต์กลางพิมพ์แค่ชื่อช่องแพทย์ที่มีเนื้อ คนเขียนต้องเปิดตารางเอง ถ้าแบรนด์ไหนจะพิมพ์เนื้อลง brief ห้ามตัดความยาว: เราลองตัดที่ 500 ตัวอักษร ข้อห้ามกับสัญญาณอันตรายหาย 1,237 จาก 2,901 ข้อ ใน 355 จาก 623 หน้า โดยไม่มีอะไรเตือน | smile-scape | `scripts/writer-brief/page-brief.mjs` ตัวแปร `isPlaceholder` |
| S-80 | **โน้ต "ยังไม่มีงานใหม่กว่านี้" หมดอายุได้ และต้องบอกวิธีค้น** · ในตารางงานวิจัยกลาง (`seo_citations.abstract`) มีโน้ต `[FRESHNESS 2026-07-29] ... no newer systematic review` ทำให้คนเขียนเชื่อว่างานปี 2007-2020 ยังดีที่สุด · เราค้นซ้ำ 25 งาน พบงานทบทวนใหม่กว่าในคำถามเดียวกันอย่างน้อย 9 · ตัวอย่าง: อัตราสำเร็จของการรักษารากฟันครั้งแรก (17931389) มีฉบับปรับปรุงแล้ว (35334111 ปี 2022: 82.0% เกณฑ์เข้ม · 92.6% เกณฑ์หลวม และดีขึ้นตามเวลา) ขณะที่โน้ตของเรายังบอกว่าไม่ดีขึ้น · วิธีค้นที่จับได้: PubMed elink `pubmed_pubmed` (งานคล้ายกัน) กรอง systematic review หรือ meta-analysis ที่ปีใหม่กว่า 25 งานใช้เวลาไม่ถึง 1 นาที · ค้นซ้ำตอนเริ่มเขียนแต่ละหน้า · กฎหมายก็หมดอายุได้: ยาสีฟันฟลูออไรด์ 5,000 ppm เป็น "ยาอันตราย" ตั้งแต่ 19 ส.ค. 2569 (ประกาศ สธ. เรื่อง ยาอันตราย ฉบับที่ 37) แต่แถวกลาง `fluoride` ใน `seo_entity_drug` ยังเขียนว่าซื้อเองได้ (`otc`) ทุกความเข้มข้น · ทุกแบรนด์ที่เขียนเรื่องยาสีฟันต้องระวัง | smile-scape | `seo_citations.abstract` · `seo_entity_drug.thai_fda_status` |
| S-81 | **title, meta และคำถามของหน้า สัญญาเรื่องที่งานวิจัยของหน้านั้นไม่ได้ตอบ** · อาการ: หน้าถามว่า "ต้องเว้นกี่สัปดาห์" "บ่อยแค่ไหน" "รังสีมากแค่ไหน" แต่ไม่มีงานไหนของหน้าให้ตัวเลข คนเขียนจึงไปหยิบจากคู่แข่งหรือคำตอบ AI ของ Google · เราเจอราว 65 จาก 623 หน้า ทั้งที่ทุกงานตรงเรื่องกับหน้า (S-68) · วิธีตรวจก่อนออก brief: แยกคำถามกับ meta เป็นข้อ ๆ แล้วชี้ให้ได้ว่าข้อไหนตอบจากงานไหน ข้อที่ชี้ไม่ได้ ให้หางานเพิ่มหรือตัดคำสัญญาออก · ค้นในคลังก่อน: หลายครั้งงานที่ตอบได้มีอยู่แล้ว แค่ผูกไว้กับหน้าอื่น | smile-scape | `page_intent` · `seo_meta_description` เทียบ `seo_page_citations` |
| S-82 | **หัวข้อหลักของหน้ากว้างเกินไป ทั้งที่มีหัวข้อที่ตรงกว่าอยู่แล้ว** · อาการ: หน้ารากเทียมขนาดเล็กใช้หัวข้อหลัก `dental-implant` คนเขียนจึงไม่ได้คำเตือนของ `mini-implant` (ล้มเหลวในขากรรไกรบน 31.7% ขากรรไกรล่าง 4.9% PMID 27888049) · หัวข้อที่เป็นหัวข้อหลักของ 10 หน้าขึ้นไป (2026-12-22): ของเรา 6 หัวข้อ 125 หน้า (`dental-implant` 53) แบรนด์อื่นดูจาก SQL · ไม่ได้ผิดทุกหน้า ให้ไล่ดูว่ามีหัวข้อที่ตรงกว่าไหม · หัวข้อที่มักถูกลืม: `implant-failure` `mini-implant` `titanium-allergy` `pulp-necrosis` `orthodontic-relapse` `vertical-bone-deficiency` | smile-scape | `scripts/entity-identity/topic-data-checks.sql` ข้อ 8 |
| S-83 | ⚠️ **เรื่องความปลอดภัยที่มักเขียนตกยุค** (เปิดแหล่งแล้ว 2026-12-22 · ยังไม่ผ่านทันตแพทย์) · คนท้องกับยาแก้ปวดกลุ่ม NSAIDs: US FDA ให้เลี่ยงตั้งแต่สัปดาห์ที่ 20 ไม่ใช่แค่ไตรมาส 3 · ยาปฏิชีวนะเรื่องปวดฟัน: "กินให้ครบ" ตกยุค แนวทาง ADA ให้หมอนัดดูใน 3 วันและหยุดได้ 24 ชั่วโมงหลังอาการหาย (31668170) · ตรวจแพ้ไทเทเนียม (patch test, LTT) ก่อนฝังราก: แนวทางเยอรมัน S3 ว่าไม่ช่วย (36329297) แต่แถวกลาง `titanium-allergy` ยังแนะนำให้ตรวจ · ออกซิเจนแรงดันสูงเพื่อป้องกันกระดูกตายหลังฉายแสง: หลักฐานยังไม่พอ (38691821) · ไหมขัดฟันกับรากเทียม: เศษไหมติดผิวรากได้ (26261052) · ถอนฟันก่อนฉายแสงหรือคีโม: เผื่อเวลาให้แผลหายราว 2 สัปดาห์ โดยไม่ทำให้การรักษามะเร็งช้า (38691821 · 25189149) · โรคหัวใจที่ต้องกินยาฆ่าเชื้อก่อนทำฟัน: แจกชื่อกลุ่มให้ครบ เทียบอเมริกา ยุโรป และอังกฤษ (42881897) · ยาละลายลิ่มเลือด: ห้ามบอกให้คนไข้หยุดเอง (SDCEP 2022) · เจ็บหน้าอกระหว่างทำฟันที่พักแล้วไม่หาย = โทร 1669 ไม่ใช่แค่เลื่อนนัด | smile-scape | PMID ในข้อความ |
