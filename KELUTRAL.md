# 🌳 Kelutral — ทะเบียนระบบทางการของ EYWA Protocol

> **Kelutral** (Na'vi: *Hometree* — บ้านของเผ่า) · ทุกระบบที่แบรนด์ใช้ได้ อยู่บ้านหลังนี้
> **Last Updated:** 2026-12-22 · **Registry version:** 1.0
> **คู่กัน:** [`TREE_OF_VOICES.md`](TREE_OF_VOICES.md) — กระดานบทเรียน การตัดสินใจ และการเปลี่ยนแปลง (อะไรเปลี่ยน · ทำไม). หน้านี้ตอบ **มีระบบอะไร · ใช้อย่างไร · ต่อกันอย่างไร**

---

## วิธีใช้หน้านี้

| เมื่อไหร่ | ทำอะไร |
|---|---|
| เปิดแบรนด์ใหม่ | อ่าน §1 แผนภาพ + §5 "เปิดใช้ระบบไหนเมื่อไหร่" แล้วติ๊กใน `brand-config.json → kelutral_systems` |
| เริ่มงานระบบใด | อ่านการ์ดของระบบนั้น → ไปที่ SOP/DR ที่การ์ดชี้ (การ์ดไม่ใช่สเปก มันคือป้ายบอกทาง) |
| แบรนด์สร้างของใหม่ที่แบรนด์อื่นน่าใช้ | ลงที่ §4 "รอขึ้นบ้าน" + เปิดเรื่อง 🌱 ใน Tree of Voices — **ห้ามเก็บไว้ใน repo แบรนด์เงียบ ๆ** |
| ระบบได้รับการรับรอง | ย้ายการ์ดจาก §4 ขึ้น §2/§3 + DR + เรื่อง 🆕 ใน Tree of Voices |

**สถานะ**
- 🟢 **Official** — มี SOP/DR สถานะ Locked หรือ Accepted · ใช้ได้ทุกแบรนด์
- 🟡 **Pilot** — ใช้จริงอย่างน้อย 1 แบรนด์ ยังไม่ครบเงื่อนไขรับรอง หรือยังไม่ merge เข้า `main`
- 🔵 **Designed** — มีในเอกสาร ยังไม่ได้สร้าง
- ⚪ **Dormant** — ตัดสินแล้วแต่พักไว้
- 🌱 **Candidate** — พบใน repo แบรนด์ ยังไม่ส่งขึ้น protocol (§4)

**กติกาตั้งชื่อ:** ระบบที่แบรนด์ใช้เป็นชุดและมีวงจรของตัวเอง ใช้ชื่อ Na'vi (Tsaheylu, Pamrel, Lì'fya, Ayrel, Kameie). ส่วนชั้นข้อมูล/กฎใช้ชื่อบอกหน้าที่ตรง ๆ. ทุกชื่อใหม่ต้องลงทะเบียนที่นี่ก่อนใช้ในเอกสารอื่น

---

## §1 แผนภาพ — ระบบเชื่อมกันอย่างไร

```mermaid
flowchart LR
  subgraph Genesis["เริ่มแบรนด์"]
    BGP[Brand Genesis Protocol] --> DS[Design System]
    BGP --> DNAi[DNAi Diagnostic]
  end

  subgraph Knowledge["ชั้นความรู้ (ตารางแชร์ทุกแบรนด์)"]
    FED[Federation / brand_scope] --> EG[Entity Graph<br/>EGP · EUG · Identity]
    EG --> CLIN[Clinical contraindication]
    EG --> KW[Keyword Assignment]
    CP[Citation Pool + tiers] --> SCORE[Authority Scoring]
    PA[Person Authority] --> SCORE
    EG --> SCORE
  end

  subgraph Pages["ชั้นหน้าเว็บ"]
    KW --> PS[Page System<br/>page_master]
    PS --> PAM[Pamrel<br/>เขียนคอนเทนต์]
    CP --> PAM
    CLIN --> PAM
    SENS[Sensitive Topic Layer] --> PAM
    PAM --> GATES[Gates<br/>citation · clinical · i18n]
    PS --> LIF[Lì'fya<br/>แปล]
    LIF --> AYR[Ayrel<br/>ภาพ · og card]
    PS --> AYR
    DS --> AYR
  end

  subgraph Measure["ชั้นวัดผล"]
    PS --> PCH[Page change history]
    TSA[Tsaheylu<br/>conversion bond] --> KAM[Kameie<br/>SEO console]
    AIR[AI referral + crawler policy] --> TSA
    PCH --> KAM
    SCORE --> KAM
    KGQ[KG quality views<br/>v_page_priority] --> KAM
  end

  PS -.page_fingerprint.-> TSA
```

**กุญแจที่ร้อยทุกระบบ:** `page_fingerprint` (Page System) · `entity_fingerprint` (Entity Graph) · `brand_id` + `brand_scope` (Federation). ระบบใดอ่านหรือเขียนข้อมูลแบรนด์อื่น ต้องผ่านกฎ DR-046 (shared-table governance)

---

## §2 ระบบหลัก (ชื่อ Na'vi)

### 🤝 Tsaheylu — การวัด conversion ของทั้ง federation · 🟢 Official
- **ทำอะไร:** ผูกคลิก LINE/โทร/ฟอร์มกับ session และหน้า ด้วย `bond` ฝั่ง server — ไม่ใช่ติดแท็กรายแบรนด์. รวม AI referral (DR-073/074/075) และ CTA attribution (DR-055)
- **มาจาก:** eywa-deezy (live 2026-07-27) · **สถานะ:** DR-054 Locked 2026-08-14 · live: deezy, vth-biodent · แบรนด์อื่นยังไม่ติดตั้ง
- **ใช้เมื่อ:** แบรนด์มี CTA ที่แปลงผล — ติดตั้งตาม DR-054 §18 checklist
- **เอกสาร:** `DECISION_RECORDS.md` DR-054, DR-055, DR-073–075 · `BROADCAST-2026-09-19-ai-referral-channel.md`
- **ตาราง:** `tsa_bond` · `tsa_param` · `tsa_event` · `tsa_product_map` · `tsa_product_value` · `tsa_bond_valued` · `brands.tsa_phase`
- **ต่อกับ:** ป้อน Kameie (conversions) · อ่าน `page_fingerprint` · DR-076 แก้ `v_tsa_keyword_conversion`
- **หมายเหตุ:** client tag (`tools/tsa/client.js`) และ call matcher อยู่ใน repo แบรนด์ ยังไม่มีชุดกลาง — ดู §4

### ✍️ Pamrel — ระบบเขียนคอนเทนต์ · 🟢 Official
- **ทำอะไร:** เขียน 1 หน้าให้ถูก: 6 ขั้น · กฎ P-rules · keyword veto · สัญญาของเกต (สเปก = กฎ · เอกสารแบรนด์ = วิธีทำ · สคริปต์ = ตัวบังคับ)
- **มาจาก:** vth-biodent (4 รอบทดสอบ) · **สถานะ:** DR-045 Locked 2026-07-31
- **ใช้เมื่อ:** ก่อนเขียนหน้าแรก (Bootstrap Step 5.5)
- **เอกสาร:** `Pamrel_Content_Writing_SOP_v1_0.md` · writer brief กลาง `scripts/writer-brief/` (DR-068)
- **ตาราง:** `seo_website_page_master` · `seo_x_ads_keywords_contextual_master` · `seo_citations`
- **ต่อกับ:** อ่าน Keyword Assignment, Citation Pool, Clinical layer, Sensitive Topic · ส่งต่อ Gates

### 🗣️ Lì'fya — ระบบแปลหน้าเว็บ · 🟢 Official
- **ทำอะไร:** หนึ่งแถวหนึ่งภาษาใน page_master (`<fp>-<locale>`) · transcreate ไม่ใช่แปลตรง · ตรวจสองชั้น · glossary ต่อแบรนด์ · stale detector จากวันที่ของเนื้อหา
- **มาจาก:** protocol, นำร่อง vth-biodent (63 หน้า × 10 ภาษา) · **สถานะ:** DR-087 Accepted 2026-11-26 · ค้าง: native review, L3b keyword testing
- **ใช้เมื่อ:** แบรนด์จะเปิดภาษาที่สอง — ใช้ `/lifya <page> [locales]` เท่านั้น
- **เอกสาร:** `Lifya_Translation_SOP_v1_0.md` · `scripts/i18n-gates/README.md` · skill `~/.claude/skills/eywa-lifya` · `BROADCAST-2026-11-17-multilingual-rows.md`
- **ตาราง:** แถว locale ใน `seo_website_page_master` · CHECK `chk_page_master_translation_status` · `v_translation_freshness`
- **ต่อกับ:** hreflang · Person Authority (`@id` ต่อภาษา) · Ayrel (og card ต่อภาษา)

### 🖼️ Ayrel — ภาพ AI · og card · ทะเบียนสื่อ · 🟢 Official (นำร่อง vth; merge เข้า main 2026-11-27)
- **ทำอะไร:** ภาพเดียวใช้ได้ทุกช่อง · og card 1 หน้า × 1 ภาษา × 1 ภาพ · ทะเบียนภาพ/วิดีโอกลางพร้อม alt ต่อภาษา · ภาพบุคคลที่ต้องมี consent อยู่ใน bucket ส่วนตัว เสิร์ฟผ่าน media gate + daily takedown sweep · `ayrel:doctor` ตรวจความพร้อมก่อนใช้
- **มาจาก:** eywa-deezy (+ vth-biodent) · **สถานะ:** DR-084, DR-085 (+DR-086 citation_tier trigger) และ Ayrel SOP v1.7 อยู่บน `main` แล้ว (merge 2026-11-27) · migrations applied 2026-11-20 · แบรนด์อื่นเริ่มจาก SOP Part 0 (`ayrel:doctor`)
- **เอกสาร:** `Ayrel_Image_System_SOP_v1_0.md` · `templates/folder-skeleton/design/ayrel.json` · `migrations/2026-11-20b…d` · BROADCAST 2026-11-21
- **โค้ดอ้างอิง:** `brands/eywa-deezy/web/scripts/ayrel/` · `web/worker/media-gate.ts` · `.github/workflows/media-sweep.yml`
- **ต่อกับ:** Design System (imagery) · Lì'fya · Media/R2 (DR-035/038/040)

### ❄️ Decor — overlay ตามเทศกาลของเว็บ · 🟢 Official (web-kit แรก, 2026-12-04)
- **ทำอะไร:** หิมะ + ตัวละครวิ่งข้ามจอทั้งเว็บ ตามช่วงวันที่ที่ตั้งไว้ (ซ้ำทุกปีได้ · เวลา Asia/Bangkok) · เลื่อนซานต้า = sprite กวาง/เลื่อนแยกชิ้น + เชือก SVG ฟิสิกส์สปริง · `?decor=<key>` ดูล่วงหน้า · `?decor=off` ปิด · หายเองเมื่อผู้ใช้ลดภาพเคลื่อนไหว · ปิดรายหน้าด้วย `decor={false}` · **ไม่กระทบ CWV** (runtime inject หลัง `load` + 4 วิ · deezy A/B LCP มือถือ 3,754 vs 3,755 ms)
- **มาจาก:** eywa-deezy (`515193eb`, `70ba1343`) · ต้นแบบหิมะจาก smile-scape · **สถานะ:** DR-089 · deezy ใช้สำเนาจาก web-kit แล้ว · smile-scape ยังเป็นสำเนาเก่า
- **เอกสาร:** `web-kit/decor/README.md` · DR-089
- **โค้ด:** `web-kit/decor/files/` (ต้นฉบับ) · `sync.mjs --web <web> [--check]` · ค่าของแบรนด์ `src/lib/decor/decor.config.ts`
- **ต่อกับ:** Web performance method (วัด A/B หน้าเดียวกัน) · Design System (สีหิมะจาก token แบรนด์)

### 🧭 Kameie — SEO console ของทีม · 🟡 Pilot
- **ทำอะไร:** command center: action center · alerts · keyword explorer · conversions · link tasks. อ่านจาก `console_api` เท่านั้น ไม่มี PII
- **มาจาก:** operator (อนุมัติแผน 2026-10-28) · repo `eywa-kameie` (React + Vite + Supabase + Cloudflare Pages)
- **สถานะ:** migrations K0a–K10a (บางไฟล์ยังเป็น DRAFT) · **ยังไม่มี DR** — ควรออก DR เพื่อล็อก contract ของ `console_api`
- **เอกสาร:** `migrations/2026-10-28_k0a_*` … `2026-11-03_k10a_*` · `eywa-kameie/docs/HANDOVER.md`
- **ตาราง:** schema `console`, `console_api`
- **ต่อกับ:** อ่าน `seo_*`, `tsa_*`, `v_page_priority`, page change history

### 🧬 DNAi Diagnostic — ตรวจความเป็นแบรนด์ด้วย AI · 🔵 Designed
- **ทำอะไร:** ตรวจสองจุด (ตอนร่าง · ก่อน publish) ว่าเนื้อหาตรง DNA Graph ของแบรนด์
- **สถานะ:** นิยามใน Bible Part 30 · DR-028 ระบุว่า n8n flow "needs build" → ยังไม่มีของจริง. ตอนนี้ operator review หลัง DNAi เป็นขั้นในกระบวนการ แต่ใช้มือ
- **เอกสาร:** `EYWA_PROTOCOL_v3_33.md` Part 30 (~บรรทัด 27222) · `docs/brand-genesis/eywa-dna-graph.md` ในแบรนด์

### 🌱 Brand Genesis Protocol (BGP) · 🟢 Official
- **ทำอะไร:** Phase A ของแบรนด์ใหม่: discovery → DNA Graph → Journey Map → Intent Roots → TRUST rubric → alignment map
- **สถานะ:** DR-028 Locked 2026-05-17 · Bible Part 30
- **เอกสาร:** `templates/folder-skeleton/docs/brand-genesis/*.template.md`
- **ต่อกับ:** Design System · DNAi

---

## §3 ชั้นข้อมูลและกฎกลาง

ทุกแถวเป็น 🟢 Official เว้นแต่ระบุ. คอลัมน์ "ใช้เมื่อ" = phase ที่แบรนด์ต้องเริ่มใช้

| ระบบ | ทำอะไร | ที่มา / DR | เอกสารหลัก | ตาราง/สคริปต์หลัก | ใช้เมื่อ |
|---|---|---|---|---|---|
| **Federation & shared-table governance** | แบรนด์แชร์ DB เดียว · `brand_scope` · ใครชนะตอนชื่อซ้ำ | DR-001, DR-010, DR-015, DR-046 | Bible Part 10 | `brands`, `brand_scope` ทุกตาราง | Bootstrap |
| **Two-Column Identity** | fingerprint (ไม่เปลี่ยน) + ชื่อแสดง | DR-008 | Bible 18.9 | `*_fingerprint` | Bootstrap |
| **Page System** | page_master · editorial review · internal links · live state | Bible 5.5 | `Schema_Overview_EYWA_v1_23.md` group 3 | `seo_website_page_master`, `seo_page_internal_links`, `seo_editorial_reviews` | Phase B |
| **Sitemap design & viability** | lean Phase B · thin-page gate | DR-016, DR-022 | Bible Part 4 | — | Phase B |
| **Internal linking** | hybrid cross/in-brand · หน้า Merged ตัดลิงก์สองทาง | DR-021, DR-049, DR-066 | DR | `seo_page_internal_links` · `audit-anchor-text.py` | Phase B–F |
| **Entity Graph (EGP + EUG + Reuse-First)** | 1 concept = 1 row ข้ามแบรนด์ · ขั้นสร้าง entity | DR-011, DR-014, DR-042 | Bible 2.6 | `seo_entity_graph` + ตาราง extension | Phase B |
| **Edge vocabulary** | ชนิดความสัมพันธ์ + นโยบายเพิ่มชนิด | DR-012, DR-013 | Bible 2.7 | `seo_entity_relationships` | Phase B |
| **Entity Identity** | ICD-11/10, MeSH, Wikidata → `sameAs` · สามด่าน · sameAs ผิดแย่กว่าไม่มี | DR-033, DR-050, DR-079 | `Entity_Identity_SOP_v1_0.md` | `scripts/entity-identity/` · skill `eywa-evidence` | Phase B–E |
| **Knowledge-graph quality** | entity_type rule · dedupe · edge verification · priority score · MV รายวัน · keyword/page↔entity links | DR-079, DR-080, DR-081 | BROADCAST 2026-10-23 a/b/c | `v_page_priority`, `seo_priority_weights`, `mv_keyword_near_pairs`, triggers `trg_keyword_entity_name` | ต่อเนื่อง |
| **Keyword Assignment** | 1 หน้า 1 primary keyword · one intent = one URL · relevancy > volume · owner = หน้าที่ Google จัดอันดับ | DR-043, DR-048, DR-051, DR-064, DR-076, DR-082 | `Keyword_Assignment_SOP_v1_0.md` | `v_page_keyword_conflicts`, `check-keyword-collisions.py` | Phase B–F |
| **Citation Pool** | สระอ้างอิงกลาง · locator ต้องยิงกลับต้นทางก่อนรับ | DR-044, DR-061, DR-063 | `Citation_Pool_SOP_v1_0.md` | `seo_citations`, `seo_page_citations` | Phase E |
| **Citation tier system** | ลำดับหลักฐาน · conduct ชนะ pubtype · tier ตาม type | Bible 23.1, DR-077 (+DR-086 🟡 บน branch) | Citation SOP §2 | `seo_citations.citation_tier` · `reconcile-citation-tiers.py` | Phase E |
| **Authority Scoring** | สูตร 3 ชั้น สเกล 0–10 · Brand Authority Score | Bible Part 27, DR-060 | `Authority_Scoring_SOP_v1_0.md` | `brands.brand_authority_score`, `entity_authority_score`, `citation_authority_weight` | ต่อเนื่อง |
| **Person Authority** | แพทย์หนึ่งคน `@id` เดียวทุกแบรนด์ · reviewer scope เป็นเกต · sameAs registry | DR-083 · 🟡 migration รอ operator apply | `Person_Authority_SOP_v1_0.md` | `migrations/2026-10-30_p1a/p1b` | เมื่อมีแพทย์ review ข้ามแบรนด์ |
| **Clinical contraindication layer** | ข้อห้ามอยู่ store เดียวในตารางลูก · render บนหน้าที่เป็นหัตถการ | DR-058, DR-069 (Accepted vth · Proposed deezy/smile) | BROADCAST 2026-09-18 | `scripts/clinical-gates/` | Phase E (แบรนด์การแพทย์) |
| **Sensitive Topic Compliance** | product tier × content tier · PDPA · ads gating | DR-030, DR-065 | Bible Part 32 | `content_topic_tier`, `sensitive_topic_flag` | Phase B |
| **Editorial review** | review หลายชั้นตาม tier | Bible 23.4 | Bible | `seo_editorial_reviews` | Phase F |
| **Content templates** | T1–T22 · tension model · T5 skeleton · PAA×FAQ routing · ความยาวหน้า | DR-017, DR-018, DR-020, DR-034, DR-039 | `Content_Templates_EYWA_v1_0.md` (Active v1.9) | `examples/` | Phase D–F |
| **Heading & DOM standard** | 1 h1 · ห้ามข้ามระดับ · 1 DOM ต่อคอมโพเนนต์ · 1 `data-cta-id` ต่อหน้า | DR-041, DR-067 | Bible 9.9 | `heading-semantics-conformance.template.md` · `scan:headings` | Phase F |
| **Design System** | DTCG tokens 3 ชั้น + brand-foundation specs | DR-029 | Bible Part 31 | `templates/folder-skeleton/design/` | Phase A–D |
| **Media & R2** | DAM กลาง · bucket แยกต่อแบรนด์ · ชื่อ key | DR-035, DR-038, DR-040 | Bible 18.5b | `seo_media_assets` | Astro brands |
| **Schema generation** | CPT → schema.org · edge → property · หลังยุค rich results | DR-019 | Bible Part 26 | — | Phase F |
| **WordPress Universal Kit** | CPT · ACF · Elementor (+ Signature System) | DR-002, DR-036 | Bible Part 25 | — | WP brands |
| **Multilingual URL** | subdirectory + ไทยเป็นค่าเริ่มต้น · entity เดียวหลายภาษา | DR-003, DR-004 (DR-009 Tier 2 ถูกแทนโดย Lì'fya) | Bible Part 28 | — | Bootstrap |
| **Local SEO + federation tables** | สาขา · รีวิว · GBP · payer partners · multi-center (⚪ dormant) | DR-024, DR-025, DR-032, DR-037 | DR | `seo_branches`, `seo_payer_partners` | Phase B |
| **AI search alignment + crawler policy** | llms.txt · chunking · อนุญาต answer-engine ปฏิเสธ training crawler | DR-031 · AI Crawler Policy SOP | `AI_Crawler_Policy_SOP_v1_0.md` | `seo_ai_agent_visits` | Deploy |
| **Web performance method** | อ่าน field data ก่อน · ซ่อม paint path ก่อนแตะ third-party | DR-056 | DR | — | Deploy |
| **Page change history** | สมุดแล็บของแต่ละหน้า: แก้อะไร · live เมื่อไหร่ · ผลดีขึ้นไหม | DR-078 | `scripts/page-history/README.md` | `seo_page_change_log`, `v_page_change_impact` · `templates/brand-workflows/page-history.caller.yml` | หลังหน้าแรก live |
| **Vocabulary governance** | 9 คำตัดสินว่าอะไรแบรนด์ต่างกันได้/ต้องตรงกัน · หมวดกลาง `pricing_page`, `insurance_page` | DR-057, DR-059, DR-062 | DR | `page_category` | Phase B |
| **Data quality & KPI frameworks** | DAMA dimensions · 15 KPIs 4 ชั้น · embeddings/AI ops | Bible Part 19, 20, 21 | Bible | `seo_data_quality_metrics` | ต่อเนื่อง |
| **Notion ↔ Supabase sync** | two-phase hierarchy sync · Supabase-first, Notion ทีหลัง | DR-006 | Bible 16–18 · `n8n-flows/` | — | ภายหลัง |
| **Gate suites (กลาง)** | citation QA · locator · anchor · template registry · keyword collision · clinical · i18n (hreflang, translation rows, fonts) | หลาย DR | `scripts/citation-gates/` · `scripts/clinical-gates/` · `scripts/i18n-gates/` | — | CI ทุกแบรนด์ |
| **Writer brief** | สคริปต์ brief กลาง brand-agnostic อ่าน JSON ต่อแบรนด์ | DR-068 (Proposed → Accepted เมื่อครบ 3 แบรนด์) | `BROADCAST-2026-09-17-writer-brief.md` | `scripts/writer-brief/` | ก่อนเขียนหน้า |
| ⚪ **Ads LP track · Campaign master** | landing page โฆษณา · ตาราง campaign | DR-026, DR-027 (dormant) | Bible Part 29 | — | ยังไม่ใช้ |
| 🔵 **SEO × Ads keyword priority** | จัดลำดับคีย์ paid vs organic | proposal 2026-11-02 (เคยหมายตา DR-084 — เลขนี้ Ayrel ใช้แล้ว) | `proposals/2026-11-02-seo-x-ads-keyword-priority.md` | — | รอตัดสิน |

---

## §4 รอขึ้นบ้าน — ของที่พบใน repo แบรนด์ แต่ยังไม่ส่งขึ้น protocol 🌱

สำรวจ 2026-11-26 ทุก repo ใน `repos/brands/` + platform repos (อ่านจาก header/ชื่อไฟล์/grep ไม่ใช่อ่านเต็ม). เจ้าของแบรนด์หรือ session ถัดไปเลือก: **promote** (ทำ DR + ย้ายโค้ดเข้า `scripts/`) · **ทิ้ง** · **คงไว้เป็นของแบรนด์**. ทุกแถวมีเรื่อง 🌱 คู่กันใน Tree of Voices §5

| # | ของ | ทำอะไร | อยู่ที่ (`repos/brands/…`) | ทำไมควรขึ้นบ้าน |
|---|---|---|---|---|
| K-01 | **Ayrel ทั้งชุด** | ดู §2 | `eywa-deezy/web/scripts/ayrel/` | ✅ DR + SOP อยู่บน main แล้ว (2026-11-27) · ตัว builder ยังอยู่ใน repo แบรนด์ — ยกเป็น script กลางเมื่อแบรนด์ที่สามใช้ |
| K-02 | **Tsaheylu client tag** | GTM tag ES5 ส่ง `sendBeacon` ไป `tsa_bond` ไม่ redirect ไม่มี PII | `eywa-vitalsleep-wellness/tools/tsa/client.js` (+test) | ทุกแบรนด์ที่ติด Tsaheylu ต้องใช้ ตอนนี้ไม่มีชุดกลาง |
| K-03 | **Call matcher (Clarity/3CX → bond → GA4)** | จับคู่สายเข้ากับการแตะบนเว็บ | `eywa-vitalsleep-wellness/tools/clarity/match-calls.js` · `eywa-vth-biodent/web/worker/match-calls.ts` · `eywa-connect-app/scripts/threecx-relay.mjs` | มีสองสำเนากฎเดียวกัน ต้องเลือกตัว canonical · ขัดกับ MSW-DR-011 (mousai ไม่ track สาย) — ต้องเป็น opt-in |
| K-04 | **GTM container generator** | สร้าง GTM import JSON + self-check ทุก `{{ref}}` | `eywa-vitalsleep-wellness/tools/gen-gtm-container.py` | กันบั๊ก event name หายเงียบ |
| K-05 | **Page-context generator (Layer A)** | path → page_type, product_line, fp, cluster · ตรวจกับ `tsa_param` | `eywa-vitalsleep-wellness/tools/gen-page-context.py` | ชิ้นที่ Tsaheylu ต้องใช้ทุกแบรนด์ |
| K-06 | **Build gate set (JS)** | block-gate · structure-gate · link-gate · voice-gate · keyword-density · check-keyword-rules · check-canonical · check-entity-binding · check-sync · dead-link-scan | `eywa-vth-biodent/web/scripts/`, `eywa-deezy/web/scripts/`, `eywa-tc-smile-gates/web/scripts/` | สามแบรนด์มีชุดคล้ายกันแยกกัน — ควรเป็นชุดกลางเหมือน `scripts/citation-gates/` |
| K-07 | **Internal-link exporter** | export แผนลิงก์เป็น JSON · กันลิงก์ไปหน้าที่ยังไม่ live | `eywa-tc-smile-gates/web/scripts/gen-internal-links.mjs` | DR-049 บังคับให้ exporter กรอง status แต่ไม่มี exporter กลาง |
| K-08 | **Parallel-launch noindex belt** | Worker ใส่ `X-Robots-Tag: noindex` บน host ที่ไม่ใช่ apex แล้วปิดตัวเองตอน cutover | `eywa-vth-biodent/web/worker/index.ts` · `eywa-smile-scape` SS-DR-017 | ทุกแบรนด์ที่ย้ายเว็บจะเจอ |
| K-09 | **WP ops kit** | REST helper · sitewide replace · backup ก่อนเขียน · dry-run/apply · md → Gutenberg | `eywa-vertex-clinic/scripts/`, `eywa-clearisma/scripts/` | แบรนด์ WP ทุกตัวทำซ้ำ |
| K-10 | **Clarity daily pull worker** | ดึง Clarity export ลง `seo_clarity_daily` | `eywa-vitalsleep-wellness/tools/clarity/worker.js` | ไม่มีใน protocol · ตาราง `seo_clarity_daily` ต้องลง Schema ด้วย |
| K-11 | **GSC pulls** | backfill/weekly position/inspect | `eywa-vth-biodent/web/scripts/gsc-*.mjs`, `eywa-tc-smile/scripts/gsc_*.mjs`, `eywa-vitalsleep-wellness/tools/gsc/` | 3 สำเนา · ตรวจทับกับ Kameie ก่อน |
| K-12 | **Claims register (YMYL)** | ทะเบียนคำกล่าวอ้าง + กฎ consent ก่อน/หลัง & รีวิว | `eywa-estique-clinic/docs/regulatory/claims-register.md` | แบรนด์ความงาม/การแพทย์ทุกตัวต้องมี · ต่อกับ eywa-tools Guard |
| K-13 | **EmDash platform plan** | Astro + EmDash บน Cloudflare · git-first content · **ใช้งานจริงแล้วที่ smile-scape (2026-12-03):** hybrid (หน้าเดิม prerender + template SSR จาก D1) · admin บน `preview.` | `eywa-mousai-wellness/docs/platform-plan-emdash.md` · ของจริง: `eywa-smile-scape/docs/EMDASH-TEMPLATES.md` | 4 แบรนด์อ้างถึง แต่ Bootstrap Step 1.2 มีแค่ WP/Astro · บทเรียนติดตั้ง: Tree of Voices S-31..S-34 |
| K-14 | **Stemcell protocol-feedback PF-1..PF-9** | คิวข้อเสนอจากแบรนด์ authority-hub (paired-isolated sites, YMYL case rules, negative scope, citation anti-padding) | `eywa-stemcell-web/docs/protocol-feedback.md` | เป็นคิวส่งขึ้นที่เขียนไว้แล้ว มีแค่ PF-2 ที่ขึ้นมา |
| K-15 | **Deezy staged protocol drafts** | ร่าง DR หลายฉบับ + broadcast 3 ฉบับที่ไม่เคยขึ้น | `eywa-deezy/docs/proposed-protocol-changes/` · `eywa-deezy/docs/BROADCAST-*` | **เลข DR ชนกับ protocol** (042–045, 057, 038) — ต้องจัดเลขใหม่ตอน promote |
| K-16 | **Nobel WP implementation notes** | hierarchical pages · i18n path-prefix ด้วย mu-plugin ตัวเดียว · 3 CPT ไม่ใช่ 11 · JSON-LD ผ่าน ACF | `eywa-nobel-clinic/docs/wordpress-implementation-notes.md` | บทเรียนสำหรับ WP Bootstrap ทาง A |
| K-17 | **Page board generator** | สร้างภาพผังไซต์จากแผน | `eywa-baanta-clinic/scripts/build_page_board.py` | ใช้ได้ทุกแบรนด์ตอน Phase B |
| K-18 | **Person gates script** | เกตของ DR-083 | `eywa-dr-amornpong/web/scripts/person-gates.mjs` | SOP มีแล้ว ตัวบังคับยังไม่มีกลาง |
| K-19 | **CRM lead intake + outbox** | adapter มี SHA-256 test · LeadOutbox DO · "no lead travels two ways" | `eywa-smile-scape/web/src/lib/go-crm-intake-adapter.mjs` | ทุกแบรนด์ที่ส่ง lead เข้า CRM |
| K-20 | **PDPA erase-hold** | กันลบข้อมูลที่อยู่ระหว่าง hold | `brands/mousai-crm/src/lib/eraseHold.js` + `scripts/check-erase-hold.mjs` | แบบแผนสำหรับ CRM คลินิก (นอก SEO) |
| K-21 | **Self-assessment suite + profile simulator** | 9 แบบประเมิน (STOP-BANG · TMD · NOSE · photo symmetry/E-line/thirds …) ประมวลผลในเบราว์เซอร์ · E-line มีสเกลเลื่อนคาง/ริมฝีปาก/จมูก ดัดรูปผู้ใช้สด (`profile-sim.ts`) | `eywa-the-face-hospital/web/src/lib/assessment/` (ต้นฉบับ) · `eywa-vertex-clinic/web/src/lib/assessment/` (+`profile-sim.ts`, LINE CTA, Vertex tokens) | ตอนนี้มีสองสำเนาแยกกันแล้ว · แบรนด์ศัลยกรรม/ทันตกรรมอื่นใช้ได้ · ยังไม่มีแพทย์ sign-off rule engine |
| K-22 | **Brand icon set + `/designsystem/` catalogue** | ชุดไอคอน 75 ตัวบนระบบเดียว (grid 24 · เส้น 2px · ปลายมน · currentColor) เก็บเป็น data file เดียว → `<Icon name stroke>` + หน้า design system วนแสดงทุกตัว คลิกคัดลอกโค้ด · ไอคอนทันตกรรมใช้ฟันทรงเดียวกัน | `eywa-smile-scape/web/src/lib/icons.ts` · `web/src/components/ui/Icon.astro` · `web/src/pages/designsystem.astro` | แบรนด์คลินิกทันตกรรมอื่นใช้ชุดเดียวกันได้ทันที (เปลี่ยนสีผ่าน token) · หน้า `/designsystem/` ที่อ่าน token + icon data ตรง ๆ เป็นแพตเทิร์นกลางได้ |
| K-23 | **Glass panel + DoctorProfile section** | `.glass` = glassmorphism ใช้กับอะไรก็ได้ที่วางบนรูป/พื้นสี (blur + saturate · ขอบสว่าง · fallback ทึบเมื่อ browser ไม่รองรับ blur) ปรับผ่าน `--glass-*` · `<DoctorProfile>` = section Medical Director: รูป cut-out บนแผงมุมโค้ง (`--curve-corner`) + ป้ายชื่อกระจก + eyebrow/ชื่อ/bio slot + แถว credential 4 ช่อง + actions slot · ปรับแบรนด์ผ่าน `--doctor-accent` `--doctor-panel-from/to` `--doctor-plate-ink` | `eywa-vertex-clinic/web/src/styles/components.css` (`.glass` ท้ายไฟล์) · `eywa-vertex-clinic/web/src/components/DoctorProfile.astro` · ตัวอย่าง `/styleguide#Glass` | ทพ.ดร. อมรพงษ์ เป็น medical director ทั้ง 8 แบรนด์ (TV-038) → ทุกแบรนด์ต้องมี section นี้ · copy แล้วเปลี่ยนแค่ token · แบรนด์ปลายทางต้องมี `--curve-corner`, `.cluster`, `.btn` · วุฒิในตัวอย่างยังรอแพทย์ยืนยัน |
| K-24 | **EmDash template collections + host router** | 20 template (T1–T19 + T6a) เป็น collection ของ EmDash จาก Zod schema เดียว (`fieldPlan` → seed + reader) · demo draft ต่อ template · `hostRedirect` แบ่ง apex / www / go. / preview. ตามหน้าที่ + `staticFirst` ให้ไฟล์ build ชนะ route ของ EmDash | `eywa-smile-scape/web/src/lib/emdash-fields.ts` · `web/scripts/emdash/` · `web/worker/hosts.ts` · `web/src/worker.ts` · SS-DR-019 | แบรนด์ Astro ที่ใช้ template ชุด EYWA แล้วจะย้ายเข้า EmDash · router ใช้ได้กับทุกแบรนด์ที่แยก LP โฆษณาไว้ subdomain |
| ~~K-25~~ | ~~**Seasonal Decor layer**~~ | ✅ **ขึ้นบ้านแล้ว 2026-12-04** → การ์ด ❄️ Decor (§2) · DR-089 · TV-040 · ต้นฉบับ `web-kit/decor/` | ต้นทาง `eywa-deezy` (`515193eb`, `70ba1343`) | — |
| K-26 | **Ayrel on EmDash (adapter)** | EmDash plugin `eywa-ayrel`: upload page with consent questions → WebP master in R2 (public / gated) + registry RPC `ayrel_register_media` + D1 mirror · EmDash Library upload refused (`media:beforeUpload`, needs capability `media:write` + `errorPolicy: 'abort'`) · field widget picker with focal point · `/img/<w>/<ar>/<fx>,<fy>/<p\|g>/<key>` crops via Images binding · og cards rendered in the Worker (D1 queue `ayrel_og_cards`, minute cron, Browser Rendering, `og/<hash>.jpg`) · Home text as a text-only EmDash collection laid over git YAML · LIVE smile-scape 2026-12-05 (v81da1a45) | `eywa-smile-scape/web/src/ayrel/` · `web/worker/ayrel-img.ts` · `web/src/lib/home-text.ts` · guide `docs/AYREL-EDITOR-GUIDE.md` | the Ayrel P4 path for every EmDash brand (clinic runs images + share cards with EmDash + Cloudflare only); lift `src/ayrel/` to `web-kit/ayrel-emdash/` + DR |
| K-27 | **Quick facts แบบล็อกคำถาม** | 4 การ์ดต่อหน้า คำถามอยู่ในโค้ดตาม template หน้าเก็บแค่คำตอบ + ย่อหน้า "Good to know" พับได้ · ด่าน publish และ build audit คุมจำนวนกับความยาว · มาแทน B02 (5 แถว + toggle รหัสแพทย์) · ทำเสร็จ 2026-12-22 ยังไม่ขึ้นเว็บ | `eywa-smile-scape/web/src/lib/quick-facts.ts` · `web/src/components/blocks/QuickFacts.astro` (branch `feat/quick-facts` ยังไม่ push) | ใช้ได้กับทุกแบรนด์ที่มี template Concern / Service / Technology · ขึ้นเว็บที่ smile-scape ก่อน แล้วเสนอแก้สเปก B02 เป็น DR · 🌱 S-70 |

**Platform repos ที่เกี่ยวข้อง (ไม่ใช่ระบบ protocol แต่ต่อกัน):**
- `eywa-kameie` — ตัว console ของ Kameie
- `eywa-connect-app` — omnichannel CRM (LINE/FB/IG/WA, 3CX, นัดหมาย) · มี call-intelligence blueprint ที่ใช้คู่กับ Tsaheylu
- `eywa-tools` — EYWA Checkup → Guard (ad-copy compliance SaaS) · ยังเป็นแค่ดีไซน์ · กฎ "ไม่พูดว่าคลินิกผิดกฎหมาย · ทุก flag ต้องมีแหล่ง" ควรใช้ร่วมกับ K-12
- `eywa-intelligence-fabric` — แนวคิดแพลตฟอร์มระดับองค์กร ยังไม่มีระบบไหนใช้

---

## §5 เปิดใช้ระบบไหนเมื่อไหร่ (ผูกกับ `templates/NEW_BRAND_BOOTSTRAP.md`)

| ช่วง | ต้องเปิด | เลือกเปิด |
|---|---|---|
| **Bootstrap (วันแรก)** | Federation · Two-Column Identity · Multilingual URL · Design System skeleton · อ่าน Tree of Voices | Kameie (ให้ทีมเห็นแบรนด์) |
| **Phase A** | BGP | DNAi (เมื่อสร้างเสร็จ) |
| **Phase B (ผังไซต์)** | Page System · Sitemap viability · Entity Graph (Reuse-First!) · Keyword Assignment · Sensitive Topic · Vocabulary governance | Local SEO · multi-center |
| **Phase D–E (โครงหน้า + หลักฐาน)** | Content templates · Citation Pool + tiers · Entity Identity | Clinical layer (แบรนด์การแพทย์) · Person Authority |
| **Phase F (เขียน + publish)** | Pamrel + writer brief · Gate suites · Heading & DOM · Schema generation | Ayrel · Lì'fya (เมื่อเปิดภาษาที่สอง) |
| **Deploy / live** | AI crawler policy · Web performance method · Page change history caller · Tsaheylu (ถ้ามี CTA) | — |
| **ต่อเนื่อง** | KG quality views · Authority Scoring · Data-quality KPIs | — |

---

## §6 เรื่องค้างของทะเบียน

1. ~~**Ayrel + DR-084..086 อยู่นอก `main`**~~ — ✅ merge แล้ว 2026-11-27 (DR v1.54, Schema v1.33)
2. **Kameie ไม่มี DR** — ล็อก contract `console_api` + กฎ no-PII
3. **คำว่า "Tier" มีอย่างน้อย 5 ความหมาย** (authority tier §3.3 · schema tiers · CPT tiers · citation tiers · sensitive tier matrix + `content_topic_tier`) — ต้องตั้งชื่อแยกให้ชัด
4. **ชื่อไฟล์ ≠ เวอร์ชัน:** `EYWA_PROTOCOL_v3_33.md` คือ v3.44 · `Schema_Overview_EYWA_v1_23.md` คือ v1.30 · `Keyword_Assignment_SOP_v1_0.md` header เขียน v1.1 แต่ changelog ถึง v2.1 · Schema บอก 11 groups แต่ Bible §5.2 บอก 9
5. **เลข DR ชนกัน** ระหว่างร่างของ deezy กับ protocol (K-15) — ก่อนออก DR ใหม่ ให้เช็ค branch ที่ยังไม่ merge ด้วยเสมอ
