# Technology Footprint Rubric (TFR)

> v1.0 · 2026-12-07 · approved by operator · Vitality first · posted to EYWA protocol as candidate (Tree of Voices S-37 / S-38).
> Source of truth while 🌱 candidate: `brands/eywa-vitality-hospital/content-plan/rubrics/technology-footprint-rubric.md`. Examples are Vitality pages; the rules are brand-neutral. To enforce on every brand, issue a DR.
> "Footprint" = every place one technology touches: each outcome it delivers, in each center, plus the questions people ask about it.
> Pair with [`concern-knowledge-rubric.md`](2026-12-07-concern-knowledge-rubric.md).

## 1. Why

One technology serves many outcomes across many centers; one outcome may use several technologies. Spreading each technology over §3 · §4 · §5 · §6 by a fixed pattern gives a dense, **bidirectional** internal-link network and a knowledge graph staff can use (send a patient "EMFACE คืออะไร" or the aftercare page).

Example footprint — EMFACE (RF + HIFES):
submental lift → weight loss (หน้าตอบ/เหนียง), sleep (เหนียงกับนอนกรน ↗ vitalsleepclinic.com) · facial tightening → skin/aesthetic center (if any).
Emsella (pelvic HIFEM): urinary leakage → intimacy · fewer night wakings → sleep · core → weight loss.

## 2. Scope and classes

| Class | What | Examples |
|---|---|---|
| **T** treatment device / platform | machines, lasers, appliances, injectables made in-house | EMFACE · Emsculpt Neo · CoolSwiss · Emsella · ExoMind · Waterlase · Myobrace · PBM · mHBOT · PRF · night guard |
| **D** diagnostic device / test | imaging, monitoring, lab-like measures | DEXA · CGM · point-of-care ultrasound · CBCT · MRI protocol · capnometry · sEMG · HRV · epigenetic clock |
| **M** medication | always by generic or class name, never brand | GLP-1/GIP · carbamazepine · hormone therapy |

## 3. Layer rules (naming + role)

| Section | One page per | Title | Device brand name |
|---|---|---|---|
| §3 Services (center) | outcome the patient gets | what the patient gets ("ยกกระชับใบหน้าและเหนียงหลังลดน้ำหนัก") | body only, as one of the methods |
| §4 Technology (global) | technology type | technology in Thai + term ("RF + กระตุ้นกล้ามเนื้อใบหน้า (HIFES)") | body only ("เครื่องที่เราใช้") |
| §5 Concerns (global) | symptom | symptom (see 5/6 rubric) | never |
| §6.4 Treatment & Device Guides (global) | question about the device / drug / test | **brand or generic name allowed in title** ("EMFACE คืออะไร") | yes — this is the brand name's only home |
| §7 Cases | consented case | outcome story | body only |

Rules:
- Two devices on one technology → one §4 page. One device on two technologies → each §4 page names it.
- A device appears in as many §3 pages as it has outcomes; a §3 page may list several devices.
- Drugs (class M): generic/class name only, everywhere. No brand names. No regulatory (อย.) talk. No outcome guarantees. Research numbers labelled as research, never as our results.

## 4. Default package (exists regardless of search volume)

Search volume only picks wording; it never decides whether a page exists. Relevancy first.

| Class | §6.4 pages (default) |
|---|---|
| **T** | ① X คืออะไร (device hub) · ② X ดีไหม — ผล ใครเหมาะ หลักฐาน · ③ X อันตรายไหม — ผลข้างเคียง เจ็บไหม ใครห้ามทำ · ④ X vs (real alternative) · ⑤ ก่อนและหลังทำ X (sendable care guide) |
| **D** | ① X คืออะไร ตรวจอะไร เตรียมตัวอย่างไร (one page) · ② อ่านผล X อย่างไร — only when results are numbers people must interpret (DEXA, CGM, HRV, biological age) · ③ X อันตรายไหม — only for radiation or invasive tests (CBCT) |
| **M** | ① ยา X ทำงานอย่างไร ใครเหมาะ · ② ผลข้างเคียงและวิธีรับมือ · ③ ใช้/หยุดยาอย่างปลอดภัย (gene test, stopping, interactions) |

Plus, for every class: the §4 technology page and one §3 service page per outcome per center.
Unconfirmed services (⚠️) get no package until confirmed.

## 5. Link contract (bidirectional)

```
§5 symptom  ⇄  §3 service (per center)  ⇄  §4 technology  ⇄  §6.4 device hub ⇄ device package pages
                     ↑______________________ CTA from every §6.4 page ______________|
```

| From → To | Anchor | Back link |
|---|---|---|
| §5 → §3 | treatment / outcome words | §3 → §5 "อาการที่ช่วยได้" |
| §3 → §4 | technology term (RF, HIFEM, cryolipolysis) | §4 → §3 "บริการที่ใช้เทคโนโลยีนี้" — lists services in **every** center |
| §4 → §6.4 | device name ("EMFACE") | §6.4 → §4 "หลักการทำงาน" |
| §6.4 → §3 | CTA to the matching service(s) | §3 → §6.4 "รู้จักเครื่องนี้ละเอียด" |
| §6.4 hub ⇄ package pages | page-type words (ดีไหม, อันตรายไหม…) | each package page links back to its hub |

**Anchor ownership:** a device brand anchor points only to its §6.4 hub · a technology term only to §4 · an outcome only to §3. Anchors stay diverse and each page owns its words.

## 6. Footprint register (one row per technology)

Kept in the Knowledge sitemap: `device · class · §4 page · §3 outcomes by center · §5 concerns · §6.4 package`. Center listings and the §4 "services using this" block are generated from it, not hand-kept.

## 7. When package pages collide or run thin

1. Twist: give the page a question no sibling answers (one-sentence test).
2. Only if impossible: merge into the best sibling, keep the content, 301.
3. Single-device technology still keeps both §4 (mechanism, technology-level evidence) and §6.4 hub (this device: session, who, how it feels, link to pricing page).
