# Rubric — Concern (§5) vs Knowledge (§6)

> v1.0 · 2026-12-07 · approved by operator · Vitality first · posted to EYWA protocol as candidate (Tree of Voices S-37 / S-38).
> Source of truth while 🌱 candidate: `brands/eywa-vitality-hospital/content-plan/rubrics/concern-knowledge-rubric.md`. Examples are Vitality pages; the rules are brand-neutral. To enforce on every brand, issue a DR.
> Pair with [`technology-footprint-rubric.md`](2026-12-07-technology-footprint-rubric.md).

## 1. One-line rule

**§5 = a person talking about their own body. §6 = a person who wants to understand a thing.**

## 2. Decision test (run in order, stop at the first yes)

| # | Question | Yes → |
|---|---|---|
| 1 | Is the subject a device, laser, test, drug or procedure (incl. "X ดีไหม", "X อันตรายไหม", "X vs Y", "ก่อน/หลังทำ X")? | §6.4 Treatment & Device Guides |
| 2 | Is it a symptom, feeling or worry in lay words, said before any diagnosis ("ตื่นมาปวดกราม", "หายใจไม่อิ่ม")? | §5 — if it is the head term of that symptom |
| 3 | Is it a variant of a §5 head (by population, situation, cause, combination, how-to: "นอนกรนในผู้หญิง", "ลูกนอนกัดฟัน")? | §6.3 Clinical Insights, child of that §5 head |
| 4 | Is it a condition people self-label in lay words ("นอนกัดฟัน", "ลิ้นติด", "ไขมันพอกตับ")? | §5 owns the lay head term; the deep reference goes to §6.2 under the medical term |
| 5 | Is it a disease by medical name, its classification, mechanism or full treatment spectrum? | §6.2 Clinical Guides |
| 6 | Is it a study, trial or evidence round-up? | §6.6 Research Summaries |
| 7 | Is it a single term to define? | §6.5 Glossary (anchor entry; own page only when it grows) |
| 8 | Is it how we write, review and cite? | §6.1 Clinical Knowledge Framework |

FAQ items live on their source page; §6.7 FAQ Library only aggregates them (no second copy of an answer).

## 3. What each side must contain

| | §5 Concern page | §6 Knowledge page |
|---|---|---|
| Opening question | "ฉันเป็นอะไร ทำอย่างไรดี" | "มันคืออะไร ต่างกันอย่างไร เตรียมตัวอย่างไร" |
| Must have | possible causes · red flags · self-check · when to see a doctor · treatment paths → §3 services | explanation · comparison · evidence (labelled as research, not our results) · practical guidance |
| Selling | clear path to services | explains, does not sell; soft CTA only |
| Count | one page per symptom, only symptoms people really search | no cap; relevancy first |
| URL | global `/by-concern/{symptom}/` | global `/knowledge/{slug}/` (flat) |

## 4. Ownership

- Both sections are **shared (global)**. A center never owns a §5 or §6 leaf; its `/{center}/concerns/` and `/{center}/knowledge/` pages are listings filtered by tags.
- Every leaf carries `primary_center` (breadcrumb, byline, schema) and `centers[]` (which center listings show it).
- One topic = one page. Different centers' angles go into sections of the same page; a new page only when the question itself differs (one-sentence test: "what does this page answer that no sibling answers?").
- Vital Sleep exception: sleep leaves live on vitalsleepclinic.com; main-site pages link out.

## 5. Head-term guard (no in-domain cannibalization)

- Lay head term → §5. Medical term + depth → §6.2. Device name → §6.4. Never two pages on the same head term.
- §6.3 Insights always link up to their §5 head, and the head lists its Insights.

## 6. Thin / cannibal handling

1. Twist the angle until the page answers a question no sibling answers.
2. Only if impossible: merge into the best page, carry the content over, 301 the URL. Never drop content.

## 7. Worked examples (Vitality, 2026-12-07)

| Page | Was | Now | Why |
|---|---|---|---|
| ข้อต่อขากรรไกรอักเสบ | FP §5.11 | merged into §6.2 TMD guide | same entity, same intent as "TMD คืออะไร"; twist not possible |
| ลูกนอนกัดฟัน | FP §5.8 | §6.3 under §5 นอนกัดฟัน | population variant |
| นอนกรนเพราะลิ้นตก · ลูกหายใจทางปาก | Breathing §5.4 · §5.7 | §6.3 | cause / population variants |
| ผลข้างเคียงยาคาร์บามาซีพีน | TN §5.7 | §6.4 (drug package) | subject is a drug |
| ตื่นมาปัสสาวะกลางคืน กับน้ำหนัก | Weight Loss §5.10 | §6.3 under §5 nocturia | combination variant |
| EMFACE ดีไหม / อันตรายไหม | — | §6.4 | subject is a device |
