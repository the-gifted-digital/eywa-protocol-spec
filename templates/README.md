# 🌱 EYWA Brand Bootstrap Templates

> **Baseline templates for spinning up a new brand repo within the EYWA portfolio.**
> **Goal:** zero → Phase A ready in ~15 minutes.

---

## What's in this folder

```
templates/
├── README.md                          ← this file (orientation)
├── NEW_BRAND_BOOTSTRAP.md             ⭐ START HERE — step-by-step checklist
├── brand-config.template.json         (federation config template — Bible §25.6)
├── README.template.md                 (brand repo README template)
└── folder-skeleton/                   (copy this whole tree into new brand repo)
    ├── docs/
    │   ├── brand-concept.template.md       (Phase A — brand identity)
    │   ├── decision-records.template.md    (brand-specific DRs per §9.1 Path 1)
    │   ├── changelog.template.md           (audit trail)
    │   └── signature-programs/             (per-signature deep dives, optional)
    │
    ├── content-plan/                  (Stage 1 — Phase B-E markdown outputs)
    │   ├── keyword-seed-list.template.md          (Phase B — DR-022)
    │   ├── competitor-scan.template.md            (Phase B — DR-022)
    │   ├── citation-pool-seed.template.md         (Phase B.2 — Bible §23.1)
    │   ├── patient-journey.template.md            (Phase B — DR-022)
    │   └── archive/                               (frozen earlier drafts)
    │
    ├── content-drafts/{pillar-pages, supporting-pages, citations}/
    ├── content-published/                          (Phase G snapshots)
    ├── theme/{brand-assets, custom-css, elementor-templates-overrides}/
    ├── deployment/{acf-overrides/}
    ├── multilingual/
    └── reports/
```

---

## Quick Start

1. **Read** `NEW_BRAND_BOOTSTRAP.md` (full checklist, ~15-min process)
2. **Copy** `folder-skeleton/` contents into your new brand repo
3. **Customize** `brand-config.json` + `README.md` + `docs/brand-concept.md`
4. **Commit** initial bootstrap

---

## Flexibility Clause 🌿

Templates are **baselines**, not strict cages. Each brand may:

- ✅ ADD brand-specific files for real production needs
- ✅ OMIT non-applicable files (e.g., single-language brands skip `multilingual/`)
- ✅ CREATE custom subfolders under existing folders

**Core 4 are required** (federation contracts):

- `brand-config.json`
- `docs/brand-concept.md`
- `docs/decision-records.md`
- `docs/changelog.md`

Log any structural deviation in `docs/decision-records.md` as a brand DR.

---

## When to Update These Templates

If you find the SAME manual fix across multiple brand bootstraps, that's a signal to update the template. Propose via DR:

```
Title: Bootstrap Template Update — {what changed}
Status: Proposed
Rationale: Observed in 3+ brand bootstraps (list them)
```

---

## Reference Implementations

- **Full bootstrap example:** `eywa-vth-biodent/` (Stage 1 done)
- **Fresh DR-022 field test:** `eywa-smile-scape/` (Stage 1 Phase E)

---

## Versioning

| Templates Version | Date | Aligns With |
|------------------|------|-------------|
| 1.0 | 2026-05-11 | Bible v3.14 / Schema v1.10 / Handover v1.8 / DR v1.8 (incl. DR-022 Proposed) |
| 1.1 | 2026-05-25 | + `brand_structure` (DR-032) — every brand picks `monolithic \| multi_center` upfront |
| 1.2 | 2026-06-03 | Snapshot defaults refreshed → Bible v3.24 / Schema v1.20 / Templates v1.8 / Handover v1.18 / DR v1.20. Locked set DR-001..022 + 024/025/028..034; Proposed DR-026 |
| 1.3 | 2026-06-04 | Snapshot → Bible v3.26 / Schema v1.21 / DR v1.22 (+ DR-035 image storage, DR-036 condition/symptom split — both Locked). **Tier-1 Core now 9 CPTs** (+`symptom`, DR-036). Proposed DR-026 |
| 1.4 | 2026-06-14 | Snapshot → Bible v3.33 / Schema v1.23 / Templates v1.9 / DR v1.26. +DR-037 (payer_partners), DR-038 (media_assets DAM + CF config), DR-039 (content tension + T5), DR-040 (R2 per-brand bucket isolation + key naming) — all Locked. 🆕 **Astro R2 media skeleton** at `deployment/cloudflare/r2-media.template.md`. Proposed DR-026 |
| 1.5 | 2026-06-21 | Snapshot → Bible v3.34 / Handover v1.19 / DR v1.27 (Schema v1.23 / Templates v1.9 unchanged). +DR-041 (Heading Hierarchy & Document-Semantics Standard — universal §9.9, WCAG 2.2 AA, stack-agnostic Elementor Pro + Astro) — Locked. 🆕 **Heading-semantics conformance skeleton** at `docs/heading-semantics-conformance.template.md` (every brand copies + fills per release). Documentation-only, no schema change. Proposed DR-026 |
| 1.6 | 2026-10-23 | Snapshot → Bible v3.39 / Schema v1.27 / DR v1.46 (Handover v1.19 / Templates v1.9 unchanged). +DR-078 (Page change history — live-crawl SEO change log) — Locked. DR-079 (knowledge-graph data quality round) Accepted, not in the locked list — brand sessions: see `BROADCAST-2026-10-23-knowledge-graph-quality.md`. 🆕 **Per-brand caller workflow** `brand-workflows/page-history.caller.yml` — copy to `<brand-repo>/.github/workflows/page-history.yml` and set `brand_id`. |
| 1.7 | 2026-10-23 | Snapshot → Bible v3.40 / Schema v1.28 / DR v1.47 (Handover v1.19 / Templates v1.9 unchanged). DR-080 (knowledge-graph quality round 2 — `entity_type` rule, daily MV refresh, page priority, merge/retype checklist) Accepted, not in the locked list — brand sessions: see `BROADCAST-2026-10-23b-entity-type-and-priority.md`. No new template files. |
| 1.8 | 2026-10-23 | Snapshot → Bible v3.41 / Schema v1.29 / DR v1.48 (Handover v1.19 / Templates v1.9 unchanged). DR-081 (knowledge-graph quality round 3 — keyword/page entity links, trigger-maintained keyword `primary_entity_name`, same-round checklist for every brand repo that binds entities) Accepted, not in the locked list — brand sessions: see `BROADCAST-2026-10-23c-keyword-page-entity-links.md`. No new template files. |
| 1.10 | 2026-11-26 | **Current.** 🆕 `protocol_boards` in brand-config (`voices_last_read`, `kelutral_systems`) + Bootstrap **Step 0**: read [`KELUTRAL.md`](../KELUTRAL.md) (systems registry) and [`TREE_OF_VOICES.md`](../TREE_OF_VOICES.md) (lessons/changes + per-brand ack matrix); brand `CLAUDE.md` gets a session-start block. Snapshot unchanged. |
| 1.9 | 2026-10-24 | Snapshot → Bible v3.42 / Schema v1.29 / DR v1.49 (Handover v1.19 / Templates v1.9 unchanged). DR-082 (site-wide quick-win triage W38–W39 — target-or-reason for every Live page, owner = the page Google already ranks, page_master merge convention, 14-day hold rule; Keyword_Assignment_SOP §10.2) Accepted, not in the locked list. No new template files. |

---

*See `EYWA_HANDOVER.md` §1 Project Setup Checklist + §5.11 Per-Brand Folder Structure for spec context.*
