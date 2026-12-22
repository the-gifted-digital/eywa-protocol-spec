# Proposal — AI answer probing (เติมตาราง `seo_llm_*` + แผง Kameie)

> **Status:** Draft · รอ operator อนุมัติ · 2026-11-30 · **แก้ 2026-12-04:** เพิ่มข้อมูล AI ของ Google จาก Search Console (§3.0, migration `2026-12-04_dr088_gsc_ai_performance.sql`) · **แก้ 2026-12-23:** Google เปิด API แล้ว → โหลดผ่าน API แทน CSV, แก้ตัวหารของ share (migration `2026-12-23_dr088b_gsc_ai_overall.sql`)
> **DR ที่จะออก:** DR-088 (เลขถัดจาก DR-087 — ตรวจอีกครั้งก่อนออก)
> **ที่มา:** เทียบฟีเจอร์ AI visibility tracker ของ Distribb (distribb.io) กับ EYWA → พบว่าตารางมีแล้ว แต่ไม่มี runner
> **คู่กัน:** Schema §9.2–9.3 · Bible Part 13 + Dashboard 4 (AI Visibility) · DR-073–075 (AI referral) · DR-074 (`seo_ai_agent_visits`) · `eywa-tools/docs/handoff/2026-10-07-checkup-design-handoff.md` (`ai_probes`)

---

## 1. ปัญหา

EYWA วัดชั้น AI ได้สองจุดแล้ว:

| ชั้น | ตอบคำถาม | ระบบ | สถานะ |
|---|---|---|---|
| Crawled | บอท AI มาอ่านหน้าไหม | `seo_ai_agent_visits` (DR-074) · Kameie Insights | 🟢 live (deezy, vth) |
| **Cited — Google** | **หน้าเราโผล่ใน AI Overviews / AI Mode กี่ครั้ง · คลิกกี่ครั้ง** | **GSC Generative AI report → `seo_gsc_ai_performance` (ใหม่ §3.0)** | 🟢 **โหลดครบตั้งแต่ 2026-05-18 · รันรายวันใน n8n** |
| **Cited — engine อื่น** | **ChatGPT / Gemini / Perplexity ตอบแล้วพูดถึง/อ้างเราไหม · อ้างคู่แข่งแทนไหม** | `seo_llm_query_simulations` · `seo_llm_citations` | 🔴 **0 rows — ไม่มี runner** |
| Clicked → converted | คนคลิกจาก AI แล้วกด LINE/โทรไหม | Tsaheylu AI referral (DR-073–075) — **จับได้แค่ ChatGPT/Perplexity** · คลิกจาก AI Overview มาเป็น `google / organic` | 🟢 live (deezy, vth) · Google ใช้ค่าประมาณ §3.0 |

ชั้นกลางหายไป → funnel "AI อ่าน → AI อ้าง → คนคลิก → คนจอง" ขาดตรงกลาง และ Bible เรียก Dashboard 4 ว่า differentiator หลัก

## 2. Goal / Done when

**Goal:** ทุกสัปดาห์ (1) โหลดตัวเลข AI Overviews/AI Mode จาก Search Console เข้า DB และ (2) ถาม AI engine หลักด้วยคำถามแบบที่คนไข้ถาม แล้วบันทึกว่าแบรนด์ถูกพูดถึง/อ้าง URL ไหน · คู่แข่งคนไหนถูกอ้าง · แสดงใน Kameie

**Done when:**
1. Migration ใช้แล้ว (operator รันใน SQL editor) · ตาราง §9.2–9.3 ไม่เปลี่ยนความหมายเดิม (เพิ่มคอลัมน์เท่านั้น)
2. `--dry-run` เรียก engine จริงได้ ไม่เขียน DB · พิมพ์ผล match
3. รันจริงครั้งแรก: 2 แบรนด์นำร่อง × ≥10 prompt × 4 engine → ได้แถวใน `seo_llm_citations` ครบ หรือแถว error ที่ระบุ engine
4. engine ล่มหนึ่งตัวไม่ทำให้ทั้ง run ล้ม · เกินงบต่อ run → หยุดและบันทึก
5. Kameie แสดง: mention rate + citation rate ต่อ engine ต่อสัปดาห์ · ตาราง prompt × engine (ล่าสุด) · คู่แข่งที่ถูกอ้างบ่อย · หน้าเราที่ถูกอ้าง
6. Unit test: parser ของแต่ละ engine (fixture) + matcher (domain, alias, page fp) ผ่าน
7. Doc fan-out ครบ: DR-088 · Schema · KELUTRAL card · Tree of Voices · README
8. `seo_gsc_ai_performance` + `v_gsc_ai_page_share` ใช้แล้ว (test PGlite `migrations/tests/pglite/run-dr088.mjs` ผ่าน) · แบรนด์นำร่องมีข้อมูล ≥4 สัปดาห์ · Kameie แสดง AI clicks/impr/CTR ต่อสัปดาห์ + ตารางหน้า (AI CTR เทียบ CTR รวม) + "AI-assisted conversions (ประมาณ)"

## 3. การออกแบบ

### 3.0 Google AI data จาก Search Console (ใหม่ 2026-12-04)

**ที่มา:** รายงาน *Performance → Generative AI features* (Search) — ข้อมูลเริ่ม **2026-05-18** (ยืนยันจากเอกสาร Google) · clicks + CTR เพิ่ม 2026-12-01 · **API เปิด 2026-12-09** (Search Analytics API, `scope: generativeAi`)

**ข้อเท็จจริงที่ล็อกเป็นกฎ:**
- รวม AI Overviews + AI Mode เป็นก้อนเดียว — **แยกไม่ได้**
- เป็น **subset ของ search type Web** ในรายงาน Performance ปกติ → ทุกคลิกอยู่ใน `seo_gsc_query_daily` แล้ว · **ห้ามบวกกัน**
- มิติ: page · country · device · date (+ search type text / multimodal) · **ไม่มี query** (query groups + impression share อยู่ในรายงาน Insights แยก — ยังไม่เก็บรอบนี้)
- API ให้รายวันได้ทุกมิติ (`date` + page/country/device) · ไม่มี query และ position
- GA4 / Tsaheylu แยกคลิก AI Overview ไม่ได้ (มาเป็น `google / organic` · `#:~:text=` สคริปต์อ่านไม่ได้)

**ตาราง `seo_gsc_ai_performance`** (migration `2026-12-04_dr088_gsc_ai_performance.sql` · DRAFT · operator รัน)
- 1 แถว = brand × search_type × ช่วงวันที่ × มิติ × ค่า · `dimension ∈ total/page/country/device`
- API = แถวรายวัน (`period_start = period_end`, `source = 'api'`) · `ui_export` เก็บไว้เป็นทางสำรองเท่านั้น
- `overall_clicks` / `overall_impressions` (dr088b) = ยอด Web **ทั้งหมด** ของ slice เดียวกันจาก API เดียวกัน · หน้า/วันที่ไม่มี AI = แถวที่ clicks, impressions เป็น 0
- สิทธิ์เหมือน `seo_gsc_query_daily`: RLS on ไม่มี policy → service_role เท่านั้น

**View `v_gsc_ai_page_share`** (dr088b) — ต่อหน้า ในช่วง 28 วันล่าสุดที่โหลดของแบรนด์: AI clicks/impr/CTR เทียบยอดรวมของหน้า → `ai_click_share` · `share_reliable` = overall_clicks ≥ 20
- **ห้ามใช้ `seo_gsc_query_daily` เป็นตัวหาร** — GSC ซ่อน query ที่คนค้นน้อย ยอดรวมจึงขาดมาก: deezy 4 พ.ย.–1 ธ.ค. มี 2,018 คลิกในตาราง แต่จริง 8,697 (และ AI อย่างเดียว 2,530)
- ค่าจริง 4 พ.ย.–1 ธ.ค. 2026 (AI clicks ÷ Web clicks): deezy 29.1% · the-face-by-vertex 34.1% · vitalsleep-clinic 32.5% · estique 26.6% · tc-smile 33.5% · clearisma 41.3% · vth 17.1% (ฐานเล็ก)

**การโหลด:** รายวันใน n8n flow `v9OtLWHtRlGrCfkl` (DR-076, 06:00 Asia/Bangkok) สาย `AI slices to load` → … → `Upsert seo_gsc_ai_performance` · ทุกแบรนด์ที่มี `gsc_property_url` · เริ่มซ้ำ 2 วันก่อนวันล่าสุดที่มี จึงเติมวันที่ขาดเอง และแบรนด์ใหม่โหลดย้อนถึง 2026-05-18 เอง · `scripts/gsc-ai/load.mjs` ใช้โหลดซ้ำด้วยมือ (service account ของ script ไม่มีสิทธิ์ใน alyss แต่บัญชี GSC ของ n8n มี)

**Tsaheylu — AI-assisted conversions (ประมาณ):** ต่อหน้า = `ai_click_share` × `tsa_bond` ที่ `entry_source = 'google'` **และ `entry_channel = 'organic_search'`** โดยจับคู่ `entry_page` (path เช่น `/implant/` = หน้าแรกที่เข้า = หน้าที่ AI ลิงก์มา) กับ path ของ `page_url` (URL เต็ม — ตัดโดเมนก่อนเทียบ) (เฉพาะ `share_reliable`) — **ต้องกรอง organic เสมอ:** `entry_source = 'google'` ส่วนใหญ่เป็น paid (ณ 2026-12-04: paid_search 2,293 · organic_search 84) · ป้าย "ประมาณการ" ใน Kameie เสมอ (แบบเดียวกับ conversion ระดับ keyword) · aggregate เท่านั้น (PDPA)

**ผลต่อ engine `Google AI Overview` ใน §3.2:** ยังเก็บไว้ — GSC บอก *ว่า* หน้าไหนถูกอ้าง แต่ไม่บอก *คำถามไหน* และไม่บอกคู่แข่ง · probe ให้ query-level + คู่แข่ง · ถ้างบตึง ตัด engine นี้ก่อนตัวอื่น เพราะ GSC ครอบส่วนใหญ่แล้ว

### 3.1 รันที่ไหน — GitHub Actions กลางใน spec repo (แนะนำ)

- `scripts/ai-probe/` (Node, fetch-only ไม่ใช้ SDK) + `.github/workflows/ai-probe.yml` (schedule รายสัปดาห์ + manual dispatch)
- **ต่างจาก page-history:** ไม่ต้องมี caller ต่อแบรนด์ เพราะงานอยู่ที่ prompt ไม่ใช่เว็บไซต์ → job เดียวอ่าน `seo_llm_query_simulations where is_active` ทุกแบรนด์
- adapter แต่ละ engine เป็น pure fetch → ยกไปใช้ใน Checkup (Cloudflare Worker) ได้ทีหลังโดยไม่ต้องเขียนใหม่
- ทางเลือก: รันใน Worker ของ Checkup (eywa-tools) — ไม่แนะนำตอนนี้ เพราะ Checkup ยังไม่ได้สร้าง และใช้ D1 ไม่ใช่ Supabase

### 3.2 Engines (MVP 4 ตัว)

| Engine | วิธีเรียก | `llm_platform` |
|---|---|---|
| ChatGPT | OpenAI Responses API + web search tool | `ChatGPT` |
| Gemini | Gemini API + Google Search grounding | `Gemini` |
| Perplexity | Sonar API | `Perplexity` |
| Google AI Overview | DataForSEO SERP (item `ai_overview`), location TH, ภาษาไทย | `Google AI Overview` (ค่าใหม่) |

ตั้ง locale ไทย/ประเทศไทยทุกตัว. Claude เพิ่มทีหลังได้ (adapter เดียว)

**ข้อจำกัดที่ต้องเขียนใน DR:** คำตอบจาก API ≠ คำตอบในแอปที่คนไข้ใช้ (ไม่มี memory/personalization, model อาจต่าง) และสุ่มต่างกันทุกครั้ง → อ่านเป็น **อัตรา (rate) ตามเวลา ≥4 สัปดาห์** ไม่ใช่ผลรายครั้ง. ป้ายใน Kameie: "API probe"

### 3.3 Prompt มาจากไหน

1. สคริปต์ `seed-prompts.mjs` ร่าง prompt จาก keyword pool (primary keyword ของหน้า live ที่ intent เป็น informational/commercial) + `target_entity_fp` → เขียนเป็นคำถามภาษาคนไข้ ไม่ใส่ชื่อแบรนด์
2. บันทึกเป็นแถว `is_active = false`
3. operator ติ๊ก active (MVP: SQL หรือ CSV · หน้าแก้ใน Kameie ทำทีหลัง)
4. แนะนำ 10–15 prompt ต่อแบรนด์: unbranded เป็นหลัก ("ทำฟันแบบไม่เจ็บ กรุงเทพ ที่ไหนดี") + branded 2–3 ข้อเพื่อดู sentiment

ห้าม prompt ที่ชักนำให้ AI ให้คำแนะนำการรักษาเฉพาะบุคคล — เราวัดการถูกค้นพบ ไม่ได้ทดสอบความถูกต้องทางการแพทย์

### 3.4 Matcher (ตัดสินว่า "ถูกอ้าง")

- `was_cited` = มี URL ที่อ้างตรง `brand-config.domain` หรือ `domain_alternates`
- `cited_page_fp` = map URL → `seo_website_page_master` (canonical, รวมแถว locale ของ Lì'fya)
- `brand_mentioned` = ชื่อแบรนด์/alias (ไทย + อังกฤษ) อยู่ใน response text
- `competitors_cited` = domain ใน `brand-config.competitors` (เพิ่ม key ใหม่ — ดึงจาก `content-plan/competitor-scan.md` ที่หลายแบรนด์มีอยู่) · `source_domains_cited` = ทุก domain
- `citation_position` = ลำดับ URL ของเราในรายการอ้างอิงของ engine

### 3.5 Schema delta (เพิ่มเท่านั้น)

| ตาราง | เปลี่ยน | ทำไม |
|---|---|---|
| `seo_llm_citations` | + `simulation_fp text` FK → `seo_llm_query_simulations.fingerprint` | ตอนนี้ไม่มีทางรู้ว่าแถวมาจาก prompt ไหน (มีแค่ `test_run_id`) |
| `seo_llm_citations` | + `status text` (`ok` / `engine_error` / `no_answer`) + `error_detail` | แยก "ไม่ถูกอ้าง" ออกจาก "engine ล่ม" |
| `seo_llm_citations` | ขยาย CHECK `llm_platform` + `'Google AI Overview'` | engine ใหม่ |
| `seo_llm_citations` | UNIQUE (`test_run_id`, `simulation_fp`, `llm_platform`) | rerun ไม่ซ้ำ |
| `seo_llm_query_simulations` | ไม่เปลี่ยน · runner อัปเดต `total_runs`, `citation_rate`, `brand_mention_rate`, `last_run_at` | — |
| `brand-config.json` | + `competitors[]` (domain + ชื่อ) · + `brand_aliases[]` | matcher |
| **`seo_gsc_ai_performance`** | **ตารางใหม่** (§3.0) | ตัวเลข AI ของ Google จาก GSC |
| **`v_gsc_ai_page_share`** | **view ใหม่** (§3.0) | AI share ต่อหน้า → ค่าประมาณ conversion |

ตรวจ CHECK/คอลัมน์จริงใน DB ก่อนเขียน migration (spec drift — ดู memory "Verify Patch Anchors")

### 3.6 งบและความปลอดภัย

- `AI_PROBE_MAX_CALLS` ต่อ run (default 250) → เกินแล้วหยุด เขียนแถวสรุป
- retry 2 ครั้งต่อ call แล้ว `status = engine_error`
- secrets: `OPENAI_API_KEY`, `GEMINI_API_KEY`, `PERPLEXITY_API_KEY`, `DATAFORSEO_LOGIN/PASSWORD`, `SUPABASE_SERVICE_KEY` → Actions secrets ของ spec repo เท่านั้น
- ไม่มี PII: prompt เป็นคำถามสมมติ response เป็นข้อความสาธารณะ

### 3.7 Kameie (repo `eywa-kameie`, migration `k11a`)

- `console_api.ai_answer_weekly` — brand × engine × week: prompts, mention_rate, citation_rate
- `console_api.ai_answer_prompts` — brand × prompt: ผลล่าสุดของแต่ละ engine, คู่แข่งที่ถูกอ้าง
- `console_api.ai_answer_cited_pages` — brand × page: ถูกอ้างกี่ครั้ง · join `v_page_priority`
- `console_api.ai_google_weekly` — brand × week: AI clicks/impr/CTR จาก `seo_gsc_ai_performance` (dimension total) เทียบ Web ทั้งหมด
- `console_api.ai_google_pages` — brand × page: จาก `v_gsc_ai_page_share` + AI-assisted conversions (ประมาณ) · เรียงหน้าที่ "ถูกอ้างเยอะแต่คลิกน้อย" ขึ้นก่อน
- แผงใหม่ใน Insights ถัดจาก AI crawler visits → อ่านเป็น funnel เดียว: crawled → cited (Google + engine อื่น) → clicked (Tsaheylu)
- ทุก view กรองด้วย `console.readable_brands()` ตามแบบ K7a

## 4. ขั้นตอน

| # | Step | Model | Why this model | Risk |
|---|---|---|---|---|
| 1 | DR-088 + schema delta final (ตรวจ DB จริงก่อน) | Opus | contract ข้ามแบรนด์ · DR-046 | กลาง — spec drift |
| 2 | Migration SQL → operator รัน → verify read-only | Opus เขียน · operator รัน | schema/RLS | กลาง |
| 2b | `seo_gsc_ai_performance` + `dr088b` — operator รันแล้ว, verify แล้ว 2026-12-23 | เสร็จ | schema/RLS | — |
| 2c | loader + backfill ตั้งแต่ 2026-05-18 + รันรายวันใน n8n — เสร็จ 2026-12-23 | เสร็จ | — | — |
| 3 | Engine adapters ×4 + fixtures + tests | Sonnet (`implementer`) | สเปกชัด | กลาง — รูปแบบ response API เปลี่ยนบ่อย |
| 4 | Matcher + tests | Sonnet | สเปกชัด | ต่ำ |
| 5 | Runner + budget cap + dry-run + `ai-probe.yml` (push ผ่าน GitHub MCP — PAT ไม่มี workflow scope) | Sonnet | ตามแบบ page-history | ต่ำ |
| 6 | `seed-prompts.mjs` + ร่าง prompt ไทยของแบรนด์นำร่อง | Sonnet ร่าง · Opus ตรวจภาษา/YMYL | ถ้อยคำคนไข้ไทย | กลาง |
| 7 | Kameie `k11a` views + แผง Insights | Sonnet | ตามแบบ K7a | ต่ำ |
| 8 | Doc fan-out: Schema · KELUTRAL · TV · README · brand-config template | Sonnet | งานเอกสาร | ต่ำ |
| 9 | Review (`reviewer`) + รันจริงครั้งแรก + ตรวจผลกับ "Done when" | Opus | ด่านสุดท้าย | — |

3, 4, 7 รันขนานได้หลัง step 1 ล็อก schema

## 5. นอกขอบเขต (รอบนี้)

- `seo_brand_mentions` (social listening — Pantip/FB) · หน้าแก้ prompt ใน Kameie · prompt รายแพทย์ (`subject_author_fp`) · ต่อเข้า Checkup · Claude/Copilot engine

## 6. Open questions (ต้องตอบก่อนเริ่ม)

1. **API keys** — มี OpenAI / Gemini / Perplexity แล้วหรือยัง? (DataForSEO มีแล้ว) — เอา engine ไหนบ้างใน MVP
2. **แบรนด์นำร่อง** — deezy + vth (มี Tsaheylu แล้ว ได้ funnel ครบ) ใช่ไหม
3. **ความถี่ + จำนวน** — รายสัปดาห์ · 10–15 prompt/แบรนด์ ตกลงไหม
4. **ที่รัน** — GitHub Actions กลาง (แนะนำ) หรือรอรวมกับ Checkup Worker
5. **ใครอนุมัติ prompt** — operator คนเดียว หรือทีม SEO ใน workspace
6. ~~ใคร export GSC AI ทุกสัปดาห์~~ — ตกไป เพราะใช้ API ได้แล้ว

## 7. ค่าใช้จ่าย (ประมาณ — ต้องเช็กราคาปัจจุบันก่อนเริ่ม)

- นำร่อง 2 แบรนด์ × 15 prompt × 4 engine × 4 สัปดาห์ ≈ 480 calls/เดือน → หลักสิบ USD/เดือน
- ทุกแบรนด์ (~24) รายสัปดาห์ → หลักร้อย USD/เดือน → ตัวขับหลักคือ web search fee ต่อ call ของ OpenAI/Gemini
- งานสร้าง: กลาง (9 ขั้น · ส่วนใหญ่ Sonnet) · ตัวขับคือ adapter 4 ตัว + Kameie views
