# Lì'fya — Translation SOP — v1.4 (universal)

> **Lì'fya** (Na'vi: "ภาษา") = ระบบแปลหน้าเว็บของทุกแบรนด์ EYWA · เรียกด้วย `/lifya <หน้า> <ภาษา>` (skill `eywa-lifya`)
> Decision: **DR-087** · แทน DR-009 Tier 2 (ส่วน page) · ต่อยอด Bible Part 28
> Schema: `seo_website_page_master` (`page_language` · `source_translation_fp` · `translations_versions_fps` · `translation_status`) — CHECK `chk_page_master_translation_status` (migration `2026-11-17_translation_status_vocab.sql`)
> คู่กับ: [BROADCAST-2026-11-17-multilingual-rows.md](BROADCAST-2026-11-17-multilingual-rows.md) (ที่มาของข้อตกลง) · [Keyword_Assignment_SOP_v1_0.md](Keyword_Assignment_SOP_v1_0.md) · [Person_Authority_SOP_v1_0.md](Person_Authority_SOP_v1_0.md)
> ต้นแบบ: vth-biodent 2026-11-17 → 26 · 7 หน้า × 9 ภาษา = 63 หน้า Live (homepage, Medical Director, Beyond the Chair hub + 4 stories)

---

## 1. หลักการ

1. **Transcreate ไม่ใช่แปลคำต่อคำ** — เขียนให้คนอ่านภาษานั้น แต่ **ข้อเท็จจริง ข้อจำกัด และลำดับ เหมือนต้นฉบับ** ห้ามเพิ่ม claim ห้ามตัด caveat ("มัก", "บางครั้ง") ห้ามตัดประโยคที่ดูไม่สำคัญ (vth: 8/9 ภาษาตัดท้ายประโยค PNCL lead ทิ้ง — operator สั่งคืนทั้งหมด)
2. **ต้นฉบับ (ไทย) คือความจริง** — คำแปลตามต้นฉบับเสมอ ถ้าต้นฉบับผิด แก้ต้นฉบับก่อน แล้วคำแปลเป็น `stale`
3. **หน้าที่ยังไม่แปล = ไม่มีอยู่** — locale URL ที่ไม่อยู่ในรายการหน้าแปล ต้อง 301 กลับหน้าไทยหรือ noindex และไม่ถูกประกาศใน hreflang (vth เคยโดน `/en/` โครงเปล่าขึ้นเหนือหน้าไทย, GSC 2026-08)
4. **ทีละหน้า ครบทุกภาษาที่ตั้งไว้ ไม่ใช่ทีละภาษาทั้งเว็บ** — หนึ่งรอบ = หนึ่งหน้า (หรือหนึ่งชุดหน้า) × ทุก locale ใน `language_rollout_order` ที่ operator เปิด
5. **ไม่เดา** — ชื่อบุคคล ชื่อคลินิก ตำแหน่ง ใบอนุญาต ที่ไม่มีคำสะกดทางการใน glossary → ถาม operator · คำที่ reviewer ไม่แน่ใจ → คงคำเดิม อย่าสลับเป็นคำที่ไม่แน่ใจอีกคำ
6. **ภาษาของเว็บ เป็นของแบรนด์** — อยู่ใน `brand-config.json` (`active_languages` = build ไว้ · `live_languages` = มีหน้าจริง · `rtl_languages` · `language_rollout_order`) ไม่ใช่ใน spec

## 2. ข้อตกลงข้อมูล (operator เคาะ 2026-11-17 — ใช้ทุกแบรนด์)

| ข้อ | กฎ |
|---|---|
| D1 | **หนึ่งแถว = หนึ่งหน้า หนึ่งภาษา** · กลุ่มเกิดจาก `source_translation_fp` (บนแถวคำแปล ชี้ต้นฉบับ) + `translations_versions_fps` (บนแถวต้นฉบับ) · ไม่มี `translation_group_id` |
| D2 | `page_fingerprint` = `<fp ต้นฉบับ>-<locale>` · `slug` = `<slug ต้นฉบับ>-<locale>` (หน้าซ้อน: `team/dr-amornpong-en`) · **ห้ามเติมหน้า** (`en-vth-1`) เพราะ `LIKE '<brand>-%'` จะมองไม่เห็น |
| D3 | ภาษาจีน = **`zh-cn`** ทั้ง `page_language` · โฟลเดอร์ · URL `/zh-cn/` (`/zh/*` 301 → `/zh-cn/*`) |
| D4 | `translation_status` = `pending` · `in_progress` · `live` · `stale` บนแถวคำแปล · **แถวต้นฉบับ = NULL** |
| D5 | ลงแถวเป็น `status='Planned'` + `translation_status='in_progress'` **ก่อน deploy** → `stamp-live` พลิกเป็น `Live` + `live` เอง · `stamp-live` **ไม่แตะ `stale`** |
| D6 | คีย์เวิร์ด: `uq_page_master_target_keyword_fp` = หนึ่งคำหนึ่งหน้าทั้งระบบ → แถวคำแปลใช้**คำใหม่ของภาษานั้น** (แถวใหม่ในคลัง ป้าย `…::🇬🇧 en – english::…`) ห้าม re-tag แถวไทย · ยังไม่มีคำ = NULL + เหตุผลใน `flag_review` (DR-048 · vth ใช้ `structural-exempt` ที่ `check:plan` บังคับ) |
| D7 | ห้ามคัดลอก: `compliance_max_tier` (generated) · `nav_label` = NULL (unique ต่อแบรนด์) · `sitemap_node_id` = NULL · `target_keyword_fp` / `semantic_keywords_fps` (ของภาษานั้นหรือ NULL) · `parent_page_fp` = `<parent fp>-<locale>` ถ้าแม่มีคำแปล ไม่งั้นชี้แถวไทยของแม่ |
| D8 | คัดลอกจากต้นฉบับ: cluster, entity, schema type, sitemap_section, node_tier, priority, funnel/intent, conversion_event, tier/compliance ทั้งชุด, `og_style` |
| D9 | `page_name` เติม ` [EN]` · `canonical_url` = `https://<domain>/<locale>/<url ต้นฉบับ>/` · `reconciliation_notes` บอก: transcreated, ใครร่าง, ตรวจระดับไหน |
| D10 | **วันที่สามตัว แต่ละตัวมีที่มาเดียว** (operator 2026-11-26): `published_date` = ขึ้นเว็บครั้งแรก (ตั้งครั้งเดียว) · `content_updated_at` = **แก้เนื้อหาครั้งล่าสุด** · `updated_at` = แถวถูกแก้ (audit เท่านั้น ไม่ใช่วันที่เนื้อหา) · deploy ของแบรนด์ (`stamp-live`) hash ข้อความ `<main>` (ข้าม `<time>`) เก็บใน `content_hash` — hash เปลี่ยน = เนื้อหาเปลี่ยน → `content_updated_at` = วันนั้น · **หน้าแปลล้าหลัง = `content_updated_at` ต้นฉบับใหม่กว่าของหน้าแปล** (view `v_translation_freshness`) · หน้าแปลแสดงวันที่ของตัวเอง ไม่ใช่ของไทย |
| D11 | **หน้าเล่าเหตุการณ์ (ข่าว/กิจกรรม): วันที่เกิด ≠ วันที่เผยแพร่** (operator 2026-11-29): `published_date` / `datePublished` = วันที่หน้าขึ้นเว็บนี้จริง **ห้ามย้อนให้ใกล้วันงาน** · วันที่งานเกิด = `event.startDate`–`endDate` ในเนื้อหาของแบรนด์ (vth: YAML `event:`) → schema `contentReferenceTime` + `about: Event { startDate, endDate, location, organizer }` · ยกเว้นเดียว: เรื่องที่เคยลงที่อื่นก่อนจริง → `originalPublicationUrl` (schema `isBasedOn`) แล้วใช้วันที่ต้นฉบับได้ · หน้า: วันงานเป็นบรรทัดหลักใน hero, "เผยแพร่ · อัปเดต" เป็นบรรทัดย่อย · หน้ารวมเรียงตามวันงาน (ไม่มี → วันเผยแพร่) · **ป้ายวันที่ ("เผยแพร่", "อัปเดต") อยู่ใน `<time>` พร้อมตัววันที่** — ป้ายที่โผล่/หายตามเงื่อนไขนอก `<time>` ทำให้ hash เปลี่ยนทั้งที่คำไม่เปลี่ยน (vth 2026-11-29: 36 หน้าแปลได้วันที่ผิด) · `content_updated_at` ไม่ก่อน `published_date` · แถวแปลคัดลอกวันงานจากต้นฉบับ วันเผยแพร่/อัปเดตเป็นของตัวเอง · stamp-live เตือน `datePublished` ที่ไม่ตรงวันขึ้นเว็บ · **เปลี่ยนวิธี hash = ตั้ง `content_hash` เป็น NULL ก่อน deploy** (รอบแรกเก็บวันที่เดิม) |

SQL ต้นแบบ: `brands/eywa-vth-biodent/deployment/supabase-load/64_vth_fireside_locale_rows.sql` (INSERT…SELECT จากแถวไทย + `WHERE NOT EXISTS` = idempotent + UPDATE `translations_versions_fps` + query ตรวจท้ายไฟล์) · **operator รัน SQL เอง** แล้ว Claude ตรวจด้วย read-only query

## 3. ขั้นตอน (หนึ่งรอบ `/lifya`)

### L0 — เตรียม (ครั้งแรกของแบรนด์เท่านั้น)

- `brand-config.json` มี `active_languages` · `live_languages` · `rtl_languages` · `language_rollout_order` · `default_language`
- รายการหน้าแปลไฟล์เดียว (Astro: `web/src/data/translated-pages.json` → `{ "<thai path>": ["en", …] }`) ที่ **hreflang · ตัวสลับภาษา · sitemap · check:indexable · stamp-live อ่านร่วมกัน**
- `check:indexable` แมปแถว `page_language != th` ไปที่ `/<locale>/<url ต้นฉบับ>/` · `stamp-live` stamp แถว locale ด้วย slug เติมท้าย + ตั้ง `translation_status='live'`
- `multilingual/glossary.md` มีหัวข้อครบตาม §5
- ฟอนต์ต่อ locale (§4 F1–F4) ประกาศใน `web/src/data/locale-fonts.json` · `package.json` ต่อเกตกลาง 5 ตัว + snapshot ข้อความไทยของหน้าที่แปลแล้ว (§6) · route `/<locale>/<slug>/` สร้างเฉพาะหน้าที่อยู่ในรายการ

### L1 — เลือกหน้า + เช็กต้นฉบับ

- หน้าไทยต้อง Live และนิ่ง (ไม่มี session อื่นกำลังแก้) · ถ้าเพิ่งแก้ภายใน 14 วัน ถาม operator
- ดูว่าหน้าแม่ (breadcrumb) แปลแล้วหรือยัง · ลิงก์ในเนื้อหาจะชี้หน้าไทยจนกว่าปลายทางจะแปล (ยอมรับได้ — บันทึกไว้)
- มีคีย์เวิร์ดไทยไหม → ถ้ามี ต้องทำ L3b

### L2 — แยกข้อความออกจาก template

- ข้อความต้องอยู่นอกไฟล์หน้า: copy module ต่อภาษา `lib/<page>-copy/<locale>.ts` ที่ type เป็น `typeof th` (key ขาด/เกิน = build ไม่ผ่าน) หรือ content collection ต่อภาษา (`content/<type>/<locale>/<slug>.yaml`)
- **ตรวจว่าหน้าไทยไม่เปลี่ยน**: build ก่อน/หลัง แล้ว diff HTML — ต่างได้แค่ hreflang, ตัวสลับภาษา, `inLanguage`, `data-*`, คลาส logical (`ms-`/`text-start`)
- ข้อความที่ต่อกันข้าม `<br>` / ท่อน → ใช้ `joiner(locale)` ที่ template ไม่ใส่ช่องว่างในข้อความ (T1)

### L3 — Transcreate

- อ่าน glossary ก่อนเขียนทุกครั้ง · ใช้กฎ §1 ข้อ 1 · ปี พ.ศ. → ค.ศ.
- **คงเดิมทุกภาษา**: ชื่อบุคคล (ไม่ถอดเสียง — ใช้ตัวสะกดละตินใน glossary) · CV/คุณวุฒิ/post-nominal (อังกฤษ verbatim) · ชื่อโปรแกรม/เครื่องหมายการค้า · label ที่กำหนดเป็นอังกฤษ · ตัวเลข เวลา เบอร์ ที่อยู่
- ใบอนุญาต/บอร์ด: บอกว่าเป็นของประเทศไทย (vth: ja, ko, zh ทำให้ดูเหมือนใบของประเทศผู้อ่าน)
- Health claim: ห้ามคำที่แรงกว่าต้นฉบับ (vth: "longevity" กลายเป็น anti-ageing ใน zh, ar, mn) · ใช้กฎ compliance ของแบรนด์เดียวกับหน้าไทย
- `seo_title` / `meta_description` / OG tagline เขียนต่อภาษา ไม่แปลตรงจาก SERP ไทย

### L3b — คีย์เวิร์ดรายภาษา (เฉพาะหน้าที่หน้าไทยมีคีย์เวิร์ด)

- หาคำของภาษานั้นจริง (DataForSEO / keyword tool ตาม location + language ของตลาดเป้าหมาย) ตาม Keyword_Assignment_SOP · เพิ่มแถวใหม่พร้อมป้ายภาษา · ไม่มีคำที่มี volume = NULL + structural-exempt
- ⚠️ ยังไม่เคยทดสอบจริง (vth แปลแต่หน้าไม่มีคีย์เวิร์ด) — รอบแรกที่ทำ ให้บันทึกผลกลับมาใน SOP นี้

### L4 — ตรวจ 2 ชั้น

1. **Self-check** ของผู้ร่าง: ทุกตัวเลข/เวลา/เบอร์/ชื่อ/คุณวุฒิ ตรงต้นฉบับ · ไม่มี caveat หาย · glossary ถูกใช้
2. **Reviewer รายภาษา**: subagent หนึ่งตัวต่อภาษา อ่านคู่กับต้นฉบับไทย + glossary · รายงานเป็นรายการ (meaning slip / calque / register / term inconsistency / claim drift) — ไม่แก้เอง
3. **Operator ruling**: ข้อที่ reviewer ไม่ลงตัว → operator ตัดสิน → **บันทึกลง glossary §5.3 ทันที** (ไม่ใช่แค่ใน commit message)
4. ระดับการตรวจ: ทุกแถวคำแปลมีหนึ่งบรรทัดใน `reconciliation_notes` — `REVIEW LEVEL (Lì'fya L4): <ระดับ> — <รายละเอียด>` · ระดับ = `machine-drafted` (self-check อย่างเดียว) · `agent-reviewed` (+ reviewer รายภาษา) · `native-reviewed` (เจ้าของภาษาอ่านแล้ว — ใส่ชื่อ + วันที่) · `check-translation-rows.py` อ่านคำแรกหลัง `:` และสรุปรายภาษา (native review flag) · ไม่มีบรรทัดนี้ = W1

### L5 — ต่อเข้าเว็บ

- เพิ่ม path ในรายการหน้าแปล · route locale · hreflang ครบทุกภาษา + `x-default` และ**ชี้กลับกัน** · canonical self · sitemap
- Schema: `inLanguage` ต่อภาษา · `Person` / `Organization` คง `@id` เดียวข้ามภาษา (DR-083)
- Chrome (header, menu, footer, sticky CTA) ต้องแปลครบทุก locale — ห้ามยืมอังกฤษเงียบ ๆ (vth: 6 ภาษายืม 47 label)
- OG card ต่อภาษา (Ayrel) · ภาพคนผ่าน gated path

### L6 — Engineering ต่อภาษา

ทำตาม §4 ทุกข้อที่เกี่ยวกับภาษาในรอบนี้ · ตรวจด้วยตาทั้ง **320 / 375 / 768 / 1280 px** ทุกภาษา (Safari iOS ด้วย)

### L7 — แถว DB

- เขียน SQL ตาม §2 (ไฟล์ใหม่ใน `deployment/supabase-load/NN_<brand>_<page>_locale_rows.sql`) → operator รัน → ตรวจ `locale_rows = source_lists = parents_found = จำนวนภาษา`
- `check:plan` / `check:indexable` ต้องผ่านก่อน push (ถ้าแถวยังไม่ลง เกตจะ FAIL — ถูกต้องแล้ว อย่า bypass)

### L8 — Deploy + ยืนยัน

- รันเกตทั้งชุด (§6) → push → เฝ้า deploy ด้วย **marker ที่มีเฉพาะใน build ใหม่** ไม่ใช่สถานะ CI รอบตัวเอง (T13)
- `stamp-live` พลิกแถว → ยืนยัน `status='Live'` · `translation_status='live'` · `published_date` · `canonical_url`
- อัปเดต `brand-config.json` `live_languages` เมื่อภาษาแรกของ locale นั้นขึ้นเว็บ

### L9 — หลัง Live

- แก้หน้าไทย → deploy → `stamp-live` เห็น hash เปลี่ยน → `content_updated_at` ไทย = วันนั้น → แถวคำแปลที่วันที่เก่ากว่า **เป็น `stale` เอง** และขึ้นใน `v_translation_freshness` เป็น `behind` (ไม่ต้องมีใครจำ ไม่ต้องรัน SQL)
- แปลตาม → deploy → hash หน้าแปลเปลี่ยน → วันที่หน้าแปล = วันนั้น ≥ ไทย → **กลับเป็น `live` เอง** · แล้ว `npm run gen:translation-dates` + commit ให้หน้าแปลแสดงวันที่ของตัวเอง · `check-translation-freshness.py … --accept <path>` + commit snapshot คู่กับงานแปล
- ข้อจำกัด: วันที่ละเอียดระดับวัน — แก้ไทยกับแปลตามในวันเดียวกันถือว่าทัน · แก้ภาษาเดียวเพื่อเรื่องอื่น (เช่นคำผิด) ก็ทำให้ภาษานั้นกลับ `live` ได้ — snapshot gate (ข้อความไทยตอนแปล vs ตอนนี้) ยังเตือนจนกว่าจะ `--accept`
- แบรนด์ที่ deploy ยังไม่ hash: `check-translation-freshness.py` FAIL เมื่อไทยเปลี่ยนแต่แถวยัง `live` (พิมพ์ SQL ตั้ง stale ให้ operator รัน) · เมื่อ hash แล้วเหลือแค่เตือน เพราะ deploy ตั้ง stale เอง
- รอบตรวจซ้ำใช้ `review_cycle` + `seo_editorial_reviews` ที่มีอยู่ ไม่เพิ่มค่าสถานะใหม่

## 4. กับดักที่เจอแล้ว (T = ข้อความ · F = ฟอนต์ · R = RTL/bidi · L = layout · D = data/deploy)

| # | อาการ | แก้ |
|---|---|---|
| T1 | ข้อความสองท่อนต่อกันที่ `<br>` ซ่อน → "Remote orthodonticmonitoring" (ขึ้นเว็บจริง) · zh/ja มีช่องว่างหลัง `，` | `joiner(locale)` ที่ template |
| T2 | ประโยค/caveat หายตอนแปล | self-check เทียบทีละประโยค + reviewer |
| T3 | ชื่อเฉพาะถูกแปล/ถอดเสียงไม่ตรงกันระหว่างเมนูกับการ์ด | glossary §5.1 never_translate |
| T4 | override object ของบาง locale ตก key → ข้อความเก่ากลับมา | ทุก locale block ถือค่าเต็ม ไม่พึ่ง fallback |
| T5 | ภาษาพม่า: ฟอนต์ไม่มีตัวละติน | tagline/ป้ายพม่าไม่ใส่คำละติน |
| F1 | heading class ผูกฟอนต์ไทย (`font-display-th`) → ภาษาอื่นตกไปฟอนต์เครื่อง | ตรวจ `getComputedStyle(h1).fontFamily` ทุกภาษา |
| F2 | Google Fonts ja = CSS 344 KB บล็อกการวาด · Pretendard ไม่มี unicode-range | self-host subset (`npm run fonts:subset` → `scripts/i18n-gates/subset-locale-fonts.py`) |
| F3 | ja/ko subset ขาดตัวอักษรใหม่ → glyph ตัวเดียวเป็นฟอนต์เครื่อง | `check:fonts` ใน CI · re-subset ทุกครั้งที่เพิ่มข้อความ ja/ko · URL ฟอนต์มี content hash (`?v=<sha1>`) |
| F4 | preload ฟอนต์ locale → FCP 1.9s vs 1.1s | **ไม่ preload** |
| F5 | ฟอนต์ OG ไม่มี umlaut/ß (LINE Seed TH) | de ใช้ Inter |
| R1 | คลาสซ้าย/ขวาตายตัว → RTL พังบน desktop แม้มือถือผ่าน | logical: `ms-` `me-` `start-` `end-` `text-start` `border-s` · ตรวจทั้งสองความกว้าง |
| R2 | ภาพประกอบ hero ที่ออกแบบซ้าย→ขวา ถูกกลับ | กรอบ `dir="ltr"` เฉพาะข้อความเป็น rtl |
| R3 | ลูกศรไม่กลับด้าน / กลับสองครั้งจนตรงเดิม | flip ที่เดียว (global หรือ scoped ไม่ใช่ทั้งคู่) |
| R4 | `®` กระโดดไปหน้าชื่อ · `2M+` เป็น `+2M` · เบอร์สลับกลุ่ม · เวลา `09:00–20:00` กลับ · บ้านเลขที่ไปท้าย | U+200E หลังเครื่องหมาย · `dir="ltr"` บนตัวเลข/เบอร์/ที่อยู่ · U+2066–2069 ในข้อความ |
| R5 | อังกฤษบนการ์ด/overlay RTL จุดย้ายข้าง | `dir="auto"` หรือ `dir="ltr"` บน run อังกฤษ |
| L1 | ญี่ปุ่น/จีนตัดคำกลางคำ | BudouX ใส่ U+200B ระหว่างวลีใน h1–h3 ตอน build + `word-break: keep-all` |
| L2 | เกาหลีตัดกลางคำ | `word-break: keep-all` |
| L3 | พม่าเครื่องหมายชนบรรทัด | line-height ≥ 1.5 บน `/my/` |
| L4 | หัวข้อยาว (ru, mn, my, de) ล้น/ถูก clamp ที่ < 375 px · `nowrap` ดันกล่อง | ลดขนาดใต้ 360 px · ไม่ใช้ nowrap กับวลียาว · ป้าย sticky CTA สั้นแยก key |
| L5 | วลีที่ห้ามตัด ("Rama 3") | NBSP ตอน render |
| D1 | INSERT…SELECT ทุกคอลัมน์ล้มที่ `compliance_max_tier` | เว้นคอลัมน์ generated |
| D2 | ลงแถว Live ก่อนโค้ดขึ้น → `check:indexable` ของทุก session FAIL | ลงเป็น Planned (D5) |
| D3 | `flag_review` คัดลอกจากแถวไทย (NULL เพราะไทยมีคีย์เวิร์ด) → `check:plan` FAIL | เขียน `structural-exempt` เองเมื่อแถวคำแปลไม่มีคำ |
| D4 | `stamp-live` ไม่รู้จัก slug ซ้อน | ลองทั้ง path เป็น slug (`team/dr-amornpong-<locale>`) |
| D5 | deploy ซ้อนกับ session อื่น → CI รอบเรายกเลิก | เฝ้า marker ใน build ใหม่ |
| D6 | `live_languages` ใน brand-config ไม่ถูกอัปเดต (vth ยังเป็น `['th']` ทั้งที่ 10 ภาษา Live) | L8 ข้อสุดท้าย |

## 5. Glossary ต่อแบรนด์ — `multilingual/glossary.md`

ไฟล์เดียว อ่านก่อนเขียน เขียนลงทันทีเมื่อมี ruling

1. **never_translate** — ชื่อบุคคล (ตัวสะกดละตินทางการ) · ชื่อคลินิก · เครื่องหมายการค้า/โปรแกรม · label อังกฤษตายตัว · CV
2. **term table** — `| TH | en | zh-cn | … | หมายเหตุ |` สำหรับศัพท์ที่ต้องตรงกันทั้งเว็บ (ตำแหน่ง, หัตถการ, ชื่อเมนู)
3. **rulings** — `| วันที่ | ภาษา | เรื่อง | คำตัดสิน | ที่มา (commit) |`
4. **uncertain** — คำที่ยังไม่มีคนยืนยัน (คงคำเดิมไว้) · รอเจ้าของภาษา

สถานะการแปลต่อหน้า **ไม่เก็บใน markdown** — query จาก `page_master` (§7) · `multilingual/translation-status.md` ให้ชี้มาที่ query นี้

## 6. เกต (ต้องผ่านก่อน push)

| เกต | จับอะไร | สถานะ |
|---|---|---|
| `astro check` / type copy module | key ขาด/เกิน | vth มี — มาตรฐาน Astro |
| `check:indexable` | locale page indexable แต่ไม่มีแถว / แถว Live แต่หน้า noindex | brand local (vth) |
| `check:plan` | flag_review / structural-exempt | brand local (vth) |
| `check:fonts` → `check-fonts.py` | subset ขาดตัวที่หน้าใช้ · stamp `?v=` ฟอนต์ไม่ตรง | **กลาง** |
| `check:hreflang` → `check-hreflang.py` | ทุกหน้าในกลุ่มชี้กันครบ + ตัวเอง + x-default · ปลายทาง build แล้วและ indexable | **กลาง** |
| `check:translation-rows` → `check-translation-rows.py` | แถวคำแปลผิด §2 · translated-pages ↔ แถว Live ไม่ตรง | **กลาง** |
| `check:translation-freshness` → `check-translation-freshness.py` | หน้าไทยเปลี่ยนหลังแปลแต่แถวคำแปลยัง `live` (L9) — FAIL ถ้า deploy ยังไม่ hash · เตือนถ้า hash แล้ว | **กลาง** |
| `stamp-live` (brand) → `content_hash` / `content_updated_at` | ตั้งวันที่เนื้อหา + `stale`/`live` จากวันที่ (D10) · ดูผลที่ `v_translation_freshness` | brand (vth) |

เกตกลางอยู่ที่ `scripts/i18n-gates/` (README ในนั้น) — แบรนด์ไม่ copy · `package.json` เรียกผ่าน `${EYWA_SPEC:-../../../eywa-protocol-spec}` · ฟอนต์ประกาศใน `web/src/data/locale-fonts.json` (ตัวอย่าง `locale-fonts.example.json`)

## 7. Query สถานะ

```sql
-- ภาพรวมต่อแบรนด์
SELECT page_language, translation_status, status, count(*)
FROM seo_website_page_master
WHERE brand_id = '<brand>' AND source_translation_fp IS NOT NULL
GROUP BY 1,2,3 ORDER BY 1,2,3;

-- คำแปลที่ตามต้นฉบับไม่ทัน (L9, D10)
SELECT source_fp, translation_fp, page_language, translation_status,
       source_content_updated_at, translation_content_updated_at, days_behind
FROM v_translation_freshness
WHERE brand_id = '<brand>' AND freshness = 'behind'
ORDER BY days_behind DESC;
```

`freshness = 'unknown'` = แบรนด์ยังไม่ตั้งวันที่เนื้อหา (deploy ยังไม่ hash) — ห้ามใช้ `updated_at` แทน เพราะขยับกับทุก UPDATE

## 8. ต่าง stack

| stack | รายการหน้าแปล | copy | หมายเหตุ |
|---|---|---|---|
| Astro (vth, ส่วนใหญ่) | `translated-pages.json` | copy module / content collection ต่อ locale | ต้นแบบของ SOP นี้ |
| Astro file-tree (deezy) | อ่านจากโฟลเดอร์ (`availableLocales()`) | ไฟล์ต่อ locale | ต้องเทียบกับ page_master ให้ตรง — ย้ายมาใช้รายการเดียวเมื่อแตะครั้งถัดไป |
| WordPress (tc-smile-wp) | WPML / Polylang | ตาม plugin | ใช้ §1 §2 §3 L3–L4 §5 เหมือนเดิม · §4 ส่วน F/R/L ตรวจบนธีม · ถาม operator ก่อนรอบแรก |

## 9. Changelog

| เวอร์ชัน | วันที่ | อะไร |
|---|---|---|
| 1.4 | 2026-11-29 | D11 หน้าเล่าเหตุการณ์: วันงานแยกจากวันเผยแพร่ (`contentReferenceTime` + `Event`) · ห้ามย้อน `datePublished` · ป้ายวันที่อยู่ใน `<time>` · วันเนื้อหาไม่ก่อนวันเผยแพร่ · เปลี่ยนวิธี hash ต้องล้าง `content_hash` · ต้นแบบ vth 4 เรื่อง |
| 1.3 | 2026-11-26 | D10 วันที่เนื้อหา: `content_updated_at` + `content_hash` (Schema v1.30) · view `v_translation_freshness` · deploy ตั้ง stale/live เอง · หน้าแปลแสดงวันที่ของตัวเอง · L9 + §7 เขียนใหม่ |
| 1.2 | 2026-11-26 | Phase 3: stale detector (`check-translation-freshness.py` + snapshot ข้อความไทย) · `REVIEW LEVEL` มาตรฐาน 3 ระดับ + สรุปรายภาษา (native review flag) · vth ต่อแล้ว |
| 1.1 | 2026-11-26 | Phase 2: เกตกลาง `scripts/i18n-gates/` (hreflang · translation-rows · fonts) · vth ต่อแล้ว · D6 keyword = NULL + `flag_review` |
| 1.0 | 2026-11-26 | ฉบับแรก — รวมข้อตกลง 2026-11-17, งาน vth 63 หน้า, กับดัก 26 ข้อ |
