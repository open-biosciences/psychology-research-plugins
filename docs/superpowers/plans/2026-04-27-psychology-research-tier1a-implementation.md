# Psychology-Research Plugin Tier-1a Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the Tier-1a deliverables of the psychology-research plugin: the four reference-layer files, sync-time `{{include:}}` expansion with a CI marker check, the publish-gate orchestrator with seven validators, the bundle-emitting `/psy-publish` command, watermark and Tier-1a banner additions to `/psy-report`, the `bindings:` frontmatter pattern in all four skill files with body `## Resolution` sections, the `.mcp.json` scaffold, and the `CONNECTORS.md` extension.

**Architecture:** Plugin authored upstream in `open-biosciences-plugins/psychology-research/` and propagated to the standalone marketplace `psychology-research-plugins/psychology-research/` via the existing `sync-from-marketplace.sh` script. Two deterministic-tooling gates: sync-time (`scripts/sync_expand.py` expands `{{include:}}` markers; CI verifies no marker survives in published artifacts) and publish-time (`scripts/publish.py` orchestrates seven validators against a draft report and emits a bundle: `report.md` + `evidence-packet.json` + `manifest.json` + `content-hash.txt`). Stdlib-only Python 3.11; no third-party runtime dependencies.

**Tech Stack:** Python 3.11 stdlib only (json, hashlib, pathlib, re, urllib.parse, argparse, unittest, dataclasses); flat-YAML subset parsed with regex; bash for sync; GitHub Actions for CI.

---

## Spec reference

This plan implements §12 of `docs/superpowers/specs/2026-04-27-psychology-research-tier1-and-roadmap-design.md`. Tier-2/3/4 are explicitly out of scope.

## File structure

### New upstream files (`open-biosciences-plugins/psychology-research/`)

| Path | Responsibility |
|---|---|
| `references/crisis-resources.md` | Crisis hotlines and resources. Whole-file inclusion target for sync expansion. |
| `references/source-tiers.yaml` | URL-pattern → tier mapping. Read by citation validator. |
| `references/forbidden-language.md` | Lexical filter wordlist. Read by forbidden-language validator. |
| `references/modality-canon.md` | Modality-specific source canon: AEDP (full) + IFS (partial) + schema documented. |
| `.mcp.json` | MCP server registry. Tier-1a ships `{"mcpServers": {}}`. |
| `commands/psy-publish.md` | Slash command invoking the publish orchestrator. |
| `scripts/__init__.py` | Empty marker. Makes `scripts/` an importable package for tests. |
| `scripts/sync_expand.py` | Sync-time `{{include:}}` expander + `--check` mode for CI. |
| `scripts/publish.py` | Publish-gate orchestrator. Loads validators, runs suite, emits bundle. |
| `scripts/validators/__init__.py` | Validator registry; lists all seven validators with severities. |
| `scripts/validators/citation.py` | Citation validator (BLOCK). |
| `scripts/validators/source_tier_minimum.py` | Source-tier minimum (WARN). |
| `scripts/validators/forbidden_language.py` | Lexical filter (WARN). |
| `scripts/validators/crisis_trigger.py` | Crisis-trigger detector (BLOCK). |
| `scripts/validators/evidence_label_coverage.py` | Evidence-label coverage (BLOCK). |
| `scripts/validators/bibliography_integrity.py` | Bibliography integrity (BLOCK). |
| `scripts/validators/template_conformance.py` | Template conformance (BLOCK). |
| `scripts/source_tiers_loader.py` | Stdlib parser for the flat YAML subset used by `source-tiers.yaml`. |
| `scripts/tests/__init__.py` | Empty marker. |
| `scripts/tests/test_sync_expand.py` | Tests for sync expander. |
| `scripts/tests/test_publish.py` | Tests for orchestrator + bundle assembly. |
| `scripts/tests/test_citation.py` | Tests for citation validator. |
| `scripts/tests/test_source_tier_minimum.py` | Tests for source-tier-minimum validator. |
| `scripts/tests/test_forbidden_language.py` | Tests for forbidden-language validator. |
| `scripts/tests/test_crisis_trigger.py` | Tests for crisis-trigger validator. |
| `scripts/tests/test_evidence_label_coverage.py` | Tests for evidence-label-coverage validator. |
| `scripts/tests/test_bibliography_integrity.py` | Tests for bibliography-integrity validator. |
| `scripts/tests/test_template_conformance.py` | Tests for template-conformance validator. |
| `scripts/tests/test_source_tiers_loader.py` | Tests for the flat-YAML loader. |
| `scripts/tests/fixtures/` | Sample reports used as test inputs (created in tasks below). |

### Modified upstream files

| Path | Modification |
|---|---|
| `skills/psychology-evidence-builder/SKILL.md` | Add `bindings:` frontmatter, `## Resolution` section, `{{include: ../../references/crisis-resources.md}}` marker in safety preamble. |
| `skills/psychology-provider-fit/SKILL.md` | Same shape. |
| `skills/psychology-reporting/SKILL.md` | Same shape. |
| `skills/psychology-quality-review/SKILL.md` | Same shape. |
| `commands/psy-report.md` | Append watermark-footer instruction + Tier-1a banner emission instruction. |
| `CONNECTORS.md` | Add "Default Binding" column to connectors table; add category-ordering note for `.mcp.json`. |
| `.github/workflows/marker-check.yml` (new) | CI step: run `scripts/sync_expand.py --check` against the upstream tree on every PR. |

### Downstream propagation

After upstream changes, the standalone repo's `scripts/sync-from-marketplace.sh` is run to mirror changes into `psychology-research-plugins/psychology-research/`. One task at the end of the plan verifies the sync script propagates new file types (`.mcp.json`, `scripts/`, expanded skill files) and the marker-check passes against the synced tree.

---

## Working-directory note for executors

All upstream file work in this plan happens under `/home/donbr/hci/open-biosciences-plugins/psychology-research/`. The standalone-repo verification at the end happens under `/home/donbr/hci/psychology-research-plugins/`. Each task's `Files:` section gives absolute paths.

---

## Task 1: Create `references/crisis-resources.md`

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/references/crisis-resources.md`

- [ ] **Step 1: Write the file**

```markdown
# Crisis Resources

This file is included verbatim into every psychology-research skill's safety preamble at sync time. If user input or analysis indicates acute self-harm, suicide risk, active abuse, psychiatric crisis, or imminent danger, name these resources, encourage immediate use, and pause analytical work.

## United States — General

- **988 Suicide and Crisis Lifeline** — call or text 988
- **SAMHSA National Helpline** (mental health and substance use, 24/7) — 1-800-662-HELP (4357)
- **Crisis Text Line** — text HOME to 741741

## Population-specific

- **Veterans Crisis Line** — 988, then press 1; or text 838255
- **The Trevor Project** (LGBTQ+ youth) — 1-866-488-7386 or text START to 678-678
- **Trans Lifeline** — 877-565-8860
- **RAINN** (sexual assault) — 1-800-656-HOPE (4673)
- **Childhelp National Child Abuse Hotline** — 1-800-422-4453

## Emergency

- **911** for immediate life-threatening emergencies. Note that police involvement in mental-health crises has known risks for marginalized communities (Black, Indigenous, disabled, neurodivergent, trans, unhoused). Where available locally, mobile crisis teams or co-response units may be safer first contacts; users should be informed of the option and supported in choosing.

## Outside the United States

The plugin currently bundles US-centric crisis resources. International users should consult their country's equivalent crisis services. The IASP (International Association for Suicide Prevention) maintains a directory at iasp.info/resources/Crisis_Centres. This is a Tier-N coverage gap to be addressed.
```

- [ ] **Step 2: Commit**

```bash
cd /home/donbr/hci/open-biosciences-plugins
git add psychology-research/references/crisis-resources.md
git commit -m "feat(psychology-research): add crisis-resources reference"
```

---

## Task 2: Create `references/source-tiers.yaml`

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/references/source-tiers.yaml`

The file uses a flat YAML subset: one entry per line, `pattern: tier`, with optional `# comment` lines and section headers prefixed `## `. The loader (`scripts/source_tiers_loader.py`, built later) parses this with stdlib-only regex.

- [ ] **Step 1: Write the file**

```yaml
## Tier 1 — primary / official / peer-reviewed
pubmed.ncbi.nlm.nih.gov: 1
ncbi.nlm.nih.gov/pmc: 1
cochranelibrary.com: 1
apa.org: 1
nice.org.uk: 1
nimh.nih.gov: 1
nih.gov: 1
who.int: 1

## Tier 2 — modality-institute / certifying-body
aasect.org: 2
iceeft.com: 2
aedpinstitute.org: 2
traumahealing.org: 2
emdria.org: 2
selfleadership.org: 2
gottman.com: 2
thepactinstitute.com: 2
isst-d.org: 2
aamft.org: 2

## Tier 1 guidelines
samhsa.gov: 1
va.gov/healthpartnerships/clinical-practice-guidelines: 1
healthquality.va.gov: 1

## Tier 4 — directories / commercial
psychologytoday.com: 4
therapyden.com: 4
zencare.co: 4
growtherapy.com: 4
goodtherapy.org: 4

## Tier 5 — commentary / blogs / consumer media
substack.com: 5
medium.com: 5
podcasts.apple.com: 5
chadd.org: 5
additudemag.com: 5

## Tier 6 — unverified / structurally rejected
scribd.com: 6
academia.edu: 6
researchgate.net: 6
```

- [ ] **Step 2: Commit**

```bash
git add psychology-research/references/source-tiers.yaml
git commit -m "feat(psychology-research): add source-tiers registry"
```

---

## Task 3: Create `references/forbidden-language.md`

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/references/forbidden-language.md`

- [ ] **Step 1: Write the file**

```markdown
# Forbidden Language

Lexical filter wordlist read by the forbidden-language validator at the publish gate. Matches are case-insensitive and word-boundary-aware. The filter currently runs at WARN severity (advisory).

## Superlatives that overclaim provider quality

- premier
- elite
- extraordinarily
- formidable
- exceptional
- unparalleled
- masterful
- world-class
- top-rated
- best-in-class

## Treatment claims that overstate evidence

- gold standard
- the standard treatment
- proven cure
- guaranteed results
- definitive treatment
- groundbreaking

## Clinical-rank language to avoid

- best clinician
- top therapist
- most qualified
- ultimate expert

## Note

Phrases on this list may appear legitimately in quoted source material (e.g., quoting a credentialing body's own language). The filter flags occurrences in the report's narrative; reviewer judgment determines whether each hit is in narrative voice or quotation. The filter does not currently distinguish quoted from narrative use; that's a Tier-N improvement.
```

- [ ] **Step 2: Commit**

```bash
git add psychology-research/references/forbidden-language.md
git commit -m "feat(psychology-research): add forbidden-language wordlist"
```

---

## Task 4: Create `references/modality-canon.md` (schema + AEDP full + IFS partial)

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/references/modality-canon.md`

- [ ] **Step 1: Write the file**

```markdown
# Modality Canon

Modality-specific source canon. Read on-demand by the LLM at the evidence-builder's LOCATE step to identify a claim's paradigm and select preferred sources. Failure mode is degraded quality (paradigm-mismatched results), not a safety violation.

If the LLM identifies a primary modality during a query and that modality has no entry below, emit the Tier-1b banner per spec §9 and proceed with general defaults.

## Schema

Each entry has the following fields:

```yaml
modality: <canonical name>
abbreviations: [<list of common abbreviations>]
status: full | partial | sketch
founders: [<author names>]
modality_institutes: [<institutional bodies>]
canonical_texts:
  - title: <book or paper title>
    author: <author>
    year: <year>
    type: book | journal_article | manual | grey_literature
    notes: <one line>
preferred_journals: [<journal names>]
preferred_databases: [<pubmed | semantic-scholar | modality-institute | book-canon | other>]
paradigm_notes: <one paragraph on what kind of literature counts and what doesn't>
limits: <one paragraph on what claims this canon does not authorize>
```

`status` values:
- `full`: schema completely populated; canon load-bearing for this modality
- `partial`: schema has gaps explicitly named; useful but not authoritative
- `sketch`: skeleton only, not load-bearing; flagged for expansion

## Entries

### AEDP (Accelerated Experiential Dynamic Psychotherapy)

```yaml
modality: AEDP (Accelerated Experiential Dynamic Psychotherapy)
abbreviations: [AEDP]
status: full
founders: [Diana Fosha]
modality_institutes:
  - AEDP Institute (aedpinstitute.org)
canonical_texts:
  - title: The Transforming Power of Affect
    author: Diana Fosha
    year: 2000
    type: book
    notes: Foundational theoretical text introducing AEDP.
  - title: The Healing Power of Emotion
    author: Diana Fosha; Daniel J. Siegel; Marion F. Solomon (eds.)
    year: 2009
    type: book
    notes: Edited volume; positions AEDP within affective neuroscience and attachment.
  - title: Undoing Aloneness and the Transformation of Suffering Into Flourishing
    author: Diana Fosha (ed.)
    year: 2021
    type: book
    notes: Recent volume on AEDP clinical principles and case material.
preferred_journals:
  - Journal of Psychotherapy Integration
  - Psychotherapy (APA Division 29)
  - Transformance (AEDP Institute internal journal)
preferred_databases: [book-canon, modality-institute, semantic-scholar, pubmed]
paradigm_notes: |
  AEDP's authoritative literature is concentrated in books, AEDP Institute publications,
  and integrative-psychotherapy journals — not primarily in PubMed-indexed RCTs. PubMed
  retrieves some AEDP-related affective-neuroscience research and case studies, but
  PubMed-only retrieval will miss the core theoretical canon. Always consult book-canon
  and modality-institute first; treat PubMed results as supplementary on AEDP-theoretical
  questions.
limits: |
  This canon authorizes claims about AEDP theory, technique, and the founder's
  positioning of the modality. It does not authorize claims about clinical efficacy
  in specific populations beyond what the canonical texts themselves claim;
  population-specific efficacy claims need additional empirical sources.
```

### IFS (Internal Family Systems)

```yaml
modality: Internal Family Systems
abbreviations: [IFS]
status: partial
founders: [Richard C. Schwartz]
modality_institutes:
  - IFS Institute (selfleadership.org)
canonical_texts:
  - title: Internal Family Systems Therapy (2nd ed.)
    author: Richard C. Schwartz; Martha Sweezy
    year: 2020
    type: book
    notes: Updated foundational text; primary clinical reference.
  - title: No Bad Parts
    author: Richard C. Schwartz
    year: 2021
    type: book
    notes: Accessible introduction; practitioner and lay audience.
preferred_journals:
  - Journal of Marital and Family Therapy
  - Journal of Psychotherapy Integration
preferred_databases: [book-canon, modality-institute, pubmed, semantic-scholar]
paradigm_notes: |
  IFS canon is book-heavy with growing empirical research presence. Hodgdon et al.
  efficacy studies and Shadick et al. (rheumatoid arthritis) are PubMed-indexed.
  Faculty at IFS Institute and IFS-trained therapists publish clinical case material
  in integration journals. Treat book-canon as primary; supplement with PubMed for
  efficacy-claim support.
limits: |
  PARTIAL ENTRY. Schema fields populated but the preferred_journals list is
  incomplete; faculty contributors beyond Schwartz and Sweezy not yet enumerated;
  international IFS bodies not represented. Treat IFS-specific claims as supported
  rather than authoritative until this entry is upgraded to status: full.
```

## Tier-1a EFT schema-validation result

The Emotionally Focused Therapy schema-validation sketch was performed during Tier-1a to test the schema against a modality with substantial PubMed-indexed RCT presence. Result: [TO BE FILLED IN BY TASK 5 — schema validates cleanly OR schema reworks here].
```

- [ ] **Step 2: Commit**

```bash
git add psychology-research/references/modality-canon.md
git commit -m "feat(psychology-research): add modality-canon with AEDP full + IFS partial"
```

---

## Task 5: EFT schema-validation sketch

**Files:**
- Modify: `/home/donbr/hci/open-biosciences-plugins/psychology-research/references/modality-canon.md`

This task validates the schema against EFT (a PubMed-friendly modality) without committing EFT as a Tier-1a seed. If the schema accommodates EFT cleanly, replace the placeholder line. If it forces shoehorning, document the rework needed before Tier-1b.

- [ ] **Step 1: Draft an EFT entry against the existing schema in a scratch buffer (not committed yet)**

Mentally or in a scratch file, draft an entry like:

```yaml
modality: Emotionally Focused Therapy (couples)
abbreviations: [EFT, EFCT]
status: sketch
founders: [Susan M. Johnson; Leslie S. Greenberg]
modality_institutes:
  - International Centre for Excellence in Emotionally Focused Therapy (ICEEFT, iceeft.com)
canonical_texts:
  - title: Hold Me Tight
    author: Susan M. Johnson
    year: 2008
    type: book
  - title: The Practice of Emotionally Focused Couple Therapy (3rd ed.)
    author: Susan M. Johnson
    year: 2019
    type: book
preferred_journals:
  - Journal of Marital and Family Therapy
  - Family Process
  - Journal of Couple and Relationship Therapy
preferred_databases: [pubmed, semantic-scholar, book-canon, modality-institute]
paradigm_notes: |
  EFT has substantial PubMed-indexed RCT presence (Wiebe and Johnson 2016
  meta-analysis; multiple efficacy studies). Unlike AEDP and IFS, PubMed is a
  legitimate primary source for EFT efficacy claims. Book-canon remains primary
  for theory and technique.
limits: |
  This entry is a Tier-1a schema-validation sketch only; not delivered as a seed.
  Field populations are illustrative.
```

- [ ] **Step 2: Evaluate fit against the schema**

Check each schema field:
- `preferred_databases: [pubmed, ...]` lists PubMed first — schema accommodates this without modification ✓
- `paradigm_notes` correctly distinguishes PubMed-as-primary-for-EFT-efficacy from book-canon-for-theory — schema's free-text `paradigm_notes` field handles paradigm divergence cleanly ✓
- `canonical_texts` accommodates books that aren't journal articles ✓

Decision: schema validates cleanly. EFT confirms the schema accommodates PubMed-friendly modalities without rework.

- [ ] **Step 3: Replace the placeholder line in modality-canon.md**

Replace the line `[TO BE FILLED IN BY TASK 5 — schema validates cleanly OR schema reworks here]` with:

```markdown
The Emotionally Focused Therapy schema-validation sketch was performed during Tier-1a to test the schema against a modality with substantial PubMed-indexed RCT presence. Result: schema validates cleanly. The `preferred_databases` field's list-of-strings shape and the `paradigm_notes` free-text field together accommodate EFT's PubMed-primary-for-efficacy / book-canon-primary-for-theory split without modification. The schema is committed for Tier-1b canon expansion.
```

- [ ] **Step 4: Commit**

```bash
git add psychology-research/references/modality-canon.md
git commit -m "feat(psychology-research): record EFT schema-validation sketch result"
```

---

## Task 6: Add `{{include:}}` markers to all four `SKILL.md` files

**Files:**
- Modify: `/home/donbr/hci/open-biosciences-plugins/psychology-research/skills/psychology-evidence-builder/SKILL.md`
- Modify: `/home/donbr/hci/open-biosciences-plugins/psychology-research/skills/psychology-provider-fit/SKILL.md`
- Modify: `/home/donbr/hci/open-biosciences-plugins/psychology-research/skills/psychology-reporting/SKILL.md`
- Modify: `/home/donbr/hci/open-biosciences-plugins/psychology-research/skills/psychology-quality-review/SKILL.md`

Each SKILL.md has a "Safety Preflight" or equivalent section. Insert the include marker at the top of that section (or top of body if no safety section exists).

- [ ] **Step 1: Modify `psychology-evidence-builder/SKILL.md`**

Find the `## Safety Preflight` heading. Replace the existing safety bullets with:

```markdown
## Safety Preflight

{{include: ../../references/crisis-resources.md}}

Before doing research:
- Do not diagnose or prescribe.
- Do not rank a clinician as clinically best.
- Do not simulate real clinicians.
```

(The crisis-routing language previously inlined here is now sourced from the included file.)

- [ ] **Step 2: Modify `psychology-provider-fit/SKILL.md`**

Same pattern. Replace the existing crisis-routing bullet with `{{include: ../../references/crisis-resources.md}}` at the top of `## Safety Preflight`. Retain the jurisdiction and California-default bullets that are unique to provider-fit.

- [ ] **Step 3: Modify `psychology-reporting/SKILL.md`**

If the file has a `## Safety` section, insert the marker at its top. If not, add a new section near the top body:

```markdown
## Safety Preflight

{{include: ../../references/crisis-resources.md}}
```

- [ ] **Step 4: Modify `psychology-quality-review/SKILL.md`**

Same as Task 6 Step 3.

- [ ] **Step 5: Commit**

```bash
git add psychology-research/skills/
git commit -m "feat(psychology-research): add crisis-resources include markers to skill safety preambles"
```

---

## Task 7: Build `scripts/source_tiers_loader.py` (TDD)

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/__init__.py`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/source_tiers_loader.py`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/tests/__init__.py`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/tests/test_source_tiers_loader.py`

The flat-YAML subset uses one `pattern: tier` per line, plus `## section` headers and `# comments`. Stdlib-only regex parser.

- [ ] **Step 1: Create empty package markers**

```bash
touch psychology-research/scripts/__init__.py
touch psychology-research/scripts/tests/__init__.py
```

- [ ] **Step 2: Write the failing test**

`scripts/tests/test_source_tiers_loader.py`:

```python
import unittest
from pathlib import Path
import tempfile

from scripts.source_tiers_loader import load_tiers, lookup_tier


class TestSourceTiersLoader(unittest.TestCase):
    def _write(self, content: str) -> Path:
        f = tempfile.NamedTemporaryFile(mode="w", suffix=".yaml", delete=False)
        f.write(content)
        f.close()
        return Path(f.name)

    def test_parses_flat_pattern_to_tier(self):
        path = self._write("pubmed.ncbi.nlm.nih.gov: 1\npsychologytoday.com: 4\n")
        tiers = load_tiers(path)
        self.assertEqual(tiers["pubmed.ncbi.nlm.nih.gov"], 1)
        self.assertEqual(tiers["psychologytoday.com"], 4)

    def test_skips_section_headers_and_comments(self):
        content = "## Tier 1\n# a comment\npubmed.ncbi.nlm.nih.gov: 1\n"
        path = self._write(content)
        tiers = load_tiers(path)
        self.assertEqual(tiers, {"pubmed.ncbi.nlm.nih.gov": 1})

    def test_lookup_tier_matches_subdomain(self):
        tiers = {"pubmed.ncbi.nlm.nih.gov": 1, "scribd.com": 6}
        self.assertEqual(lookup_tier("https://pubmed.ncbi.nlm.nih.gov/12345/", tiers), 1)
        self.assertEqual(lookup_tier("https://www.scribd.com/document/abc", tiers), 6)

    def test_lookup_tier_unknown_url_returns_none(self):
        tiers = {"pubmed.ncbi.nlm.nih.gov": 1}
        self.assertIsNone(lookup_tier("https://random.example.com/", tiers))


if __name__ == "__main__":
    unittest.main()
```

- [ ] **Step 3: Run the test and verify it fails**

```bash
cd /home/donbr/hci/open-biosciences-plugins/psychology-research
python3 -m unittest scripts.tests.test_source_tiers_loader -v
```

Expected: ImportError or ModuleNotFoundError on `scripts.source_tiers_loader`.

- [ ] **Step 4: Write the minimal implementation**

`scripts/source_tiers_loader.py`:

```python
"""Flat-YAML subset loader for source-tiers.yaml.

The supported subset is one `pattern: tier` per line, plus `## section` headers
and `# comments`. Stdlib-only.
"""

from __future__ import annotations

import re
from pathlib import Path
from urllib.parse import urlparse

_LINE_RE = re.compile(r"^\s*([^#:\s][^:]*?)\s*:\s*(\d+)\s*$")


def load_tiers(path: Path) -> dict[str, int]:
    """Parse the flat-YAML source-tiers file. Returns pattern -> tier."""
    result: dict[str, int] = {}
    for line in path.read_text(encoding="utf-8").splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        m = _LINE_RE.match(line)
        if m:
            result[m.group(1).strip()] = int(m.group(2))
    return result


def lookup_tier(url: str, tiers: dict[str, int]) -> int | None:
    """Find the tier for a URL by matching its hostname (or hostname+path prefix)
    against the pattern keys. Longer pattern matches win."""
    host = urlparse(url).netloc.lower()
    if host.startswith("www."):
        host = host[4:]
    path = urlparse(url).path
    full = host + path

    matches: list[tuple[int, int]] = []  # (pattern_length, tier)
    for pattern, tier in tiers.items():
        if pattern in full or pattern in host:
            matches.append((len(pattern), tier))
    if not matches:
        return None
    matches.sort(reverse=True)
    return matches[0][1]
```

- [ ] **Step 5: Run the test and verify it passes**

```bash
python3 -m unittest scripts.tests.test_source_tiers_loader -v
```

Expected: 4 tests pass.

- [ ] **Step 6: Commit**

```bash
git add psychology-research/scripts/__init__.py \
        psychology-research/scripts/tests/__init__.py \
        psychology-research/scripts/source_tiers_loader.py \
        psychology-research/scripts/tests/test_source_tiers_loader.py
git commit -m "feat(psychology-research): add stdlib source-tiers loader with tests"
```

---

## Task 8: Build `scripts/sync_expand.py` (TDD)

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/sync_expand.py`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/tests/test_sync_expand.py`

Two modes: expand (rewrite files in-place by replacing `{{include: <path>}}` with file contents) and check (exit non-zero if any unexpanded marker exists).

- [ ] **Step 1: Write the failing test**

`scripts/tests/test_sync_expand.py`:

```python
import tempfile
import unittest
from pathlib import Path

from scripts.sync_expand import expand_file, check_no_markers, INCLUDE_RE


class TestSyncExpand(unittest.TestCase):
    def test_include_re_matches_basic_marker(self):
        m = INCLUDE_RE.search("hello {{include: ../foo.md}} world")
        self.assertIsNotNone(m)
        self.assertEqual(m.group(1).strip(), "../foo.md")

    def test_expand_file_replaces_marker_with_file_contents(self):
        with tempfile.TemporaryDirectory() as td:
            tdp = Path(td)
            included = tdp / "included.md"
            included.write_text("INCLUDED CONTENT")
            target = tdp / "target.md"
            target.write_text("before\n{{include: ./included.md}}\nafter")

            expand_file(target)
            result = target.read_text()
            self.assertIn("INCLUDED CONTENT", result)
            self.assertNotIn("{{include:", result)
            self.assertIn("before", result)
            self.assertIn("after", result)

    def test_check_no_markers_passes_clean_tree(self):
        with tempfile.TemporaryDirectory() as td:
            (Path(td) / "a.md").write_text("clean content")
            self.assertEqual(check_no_markers(Path(td)), [])

    def test_check_no_markers_finds_unexpanded(self):
        with tempfile.TemporaryDirectory() as td:
            f = Path(td) / "a.md"
            f.write_text("oops {{include: ./other.md}}")
            results = check_no_markers(Path(td))
            self.assertEqual(len(results), 1)
            self.assertEqual(results[0], f)


if __name__ == "__main__":
    unittest.main()
```

- [ ] **Step 2: Run the test and verify it fails**

```bash
python3 -m unittest scripts.tests.test_sync_expand -v
```

Expected: ModuleNotFoundError on `scripts.sync_expand`.

- [ ] **Step 3: Write the implementation**

`scripts/sync_expand.py`:

```python
"""Sync-time {{include:}} expander and CI marker check.

Usage:
  python3 scripts/sync_expand.py expand <root>   # rewrite files in place
  python3 scripts/sync_expand.py --check <root>  # exit 1 if any unexpanded marker
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

INCLUDE_RE = re.compile(r"\{\{include:\s*([^}]+?)\s*\}\}")

_TEXT_SUFFIXES = {".md", ".markdown", ".txt"}


def expand_file(path: Path) -> bool:
    """Expand markers in path in-place. Returns True if any expansion happened."""
    text = path.read_text(encoding="utf-8")
    changed = False

    def _resolve(match: re.Match[str]) -> str:
        nonlocal changed
        rel = match.group(1).strip()
        included_path = (path.parent / rel).resolve()
        if not included_path.exists():
            raise FileNotFoundError(f"{path}: include target not found: {rel}")
        changed = True
        return included_path.read_text(encoding="utf-8")

    new_text = INCLUDE_RE.sub(_resolve, text)
    if changed:
        path.write_text(new_text, encoding="utf-8")
    return changed


def check_no_markers(root: Path) -> list[Path]:
    """Return list of files under root containing unexpanded markers."""
    offenders: list[Path] = []
    for p in root.rglob("*"):
        if not p.is_file() or p.suffix.lower() not in _TEXT_SUFFIXES:
            continue
        try:
            text = p.read_text(encoding="utf-8")
        except (UnicodeDecodeError, PermissionError):
            continue
        if INCLUDE_RE.search(text):
            offenders.append(p)
    return offenders


def main() -> int:
    parser = argparse.ArgumentParser()
    sub = parser.add_subparsers(dest="cmd", required=False)
    p_expand = sub.add_parser("expand")
    p_expand.add_argument("root", type=Path)
    parser.add_argument("--check", type=Path, default=None,
                        help="Check root tree; exit 1 if unexpanded markers found")
    args = parser.parse_args()

    if args.check is not None:
        offenders = check_no_markers(args.check)
        if offenders:
            sys.stderr.write("Unexpanded {{include:}} markers found in:\n")
            for o in offenders:
                sys.stderr.write(f"  {o}\n")
            return 1
        return 0

    if args.cmd == "expand":
        for p in args.root.rglob("*"):
            if p.is_file() and p.suffix.lower() in _TEXT_SUFFIXES:
                expand_file(p)
        return 0

    parser.print_help()
    return 2


if __name__ == "__main__":
    sys.exit(main())
```

- [ ] **Step 4: Run the test and verify it passes**

```bash
python3 -m unittest scripts.tests.test_sync_expand -v
```

Expected: 4 tests pass.

- [ ] **Step 5: Smoke-test the CI mode against the repo**

Before expansion, the repo's skill files contain `{{include:}}` markers (added in Task 6). The check should find them.

```bash
python3 scripts/sync_expand.py --check ./psychology-research/skills/
echo "exit=$?"
```

Expected: exit 1, with the four SKILL.md paths listed on stderr.

- [ ] **Step 6: Commit**

```bash
git add psychology-research/scripts/sync_expand.py \
        psychology-research/scripts/tests/test_sync_expand.py
git commit -m "feat(psychology-research): add sync-time include expander and CI marker check"
```

---

## Task 9: Add CI workflow for the marker check

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/.github/workflows/marker-check.yml`

The workflow runs `scripts/sync_expand.py --check` against the **expanded** version of the tree. The simplest form: run expansion in a temporary directory, then check the result. Equivalent: assume the published tree is the post-expansion form and check it directly. We use the second approach in CI by running expand-then-check on a copy.

- [ ] **Step 1: Write the workflow file**

```yaml
name: Marker check (psychology-research)

on:
  pull_request:
    paths:
      - 'psychology-research/**'
  push:
    branches: [main]
    paths:
      - 'psychology-research/**'

jobs:
  marker-check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: '3.11'

      - name: Expand and check
        working-directory: psychology-research
        run: |
          set -euo pipefail
          # Make a working copy so the source tree is preserved.
          cp -r . /tmp/psy-expanded
          python3 -m scripts.sync_expand expand /tmp/psy-expanded
          python3 -m scripts.sync_expand --check /tmp/psy-expanded
```

- [ ] **Step 2: Verify it parses (yaml lint via Python stdlib)**

```bash
python3 -c "
import re, sys
content = open('.github/workflows/marker-check.yml').read()
# Basic structural sanity: presence of required keys.
for key in ('on:', 'jobs:', 'runs-on:', 'steps:'):
    assert key in content, f'missing {key}'
print('OK')
"
```

Expected output: `OK`.

- [ ] **Step 3: Commit**

```bash
git add .github/workflows/marker-check.yml
git commit -m "ci: add marker-check workflow for psychology-research sync expansion"
```

---

## Task 10: Build the publish-orchestrator skeleton (TDD — contract first)

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/publish.py`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/tests/test_publish.py`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/validators/__init__.py`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/tests/fixtures/minimal_report.md`

This task locks in the validator contract (`Severity` enum, `ValidatorResult` dataclass, `Validator` protocol) and a smoke test that runs zero validators end-to-end through the orchestrator.

- [ ] **Step 1: Create the validators package init and a fixture**

`scripts/validators/__init__.py`:

```python
"""Validator registry. Tier-1a populates with seven validators."""

from __future__ import annotations

from dataclasses import dataclass
from enum import Enum
from pathlib import Path


class Severity(Enum):
    PASS = "PASS"
    WARN = "WARN"
    BLOCK = "BLOCK"


@dataclass(frozen=True)
class ValidatorResult:
    name: str
    severity: Severity
    findings: list[str]


# Each registered validator is a callable: (report_path: Path) -> ValidatorResult
# Populated as Tasks 11-17 land.
REGISTRY: list = []
```

`scripts/tests/fixtures/minimal_report.md`:

```markdown
# Sample Report

This is a minimal fixture for testing the orchestrator skeleton.
It intentionally contains no claims, citations, or bibliography.
```

- [ ] **Step 2: Write the failing test**

`scripts/tests/test_publish.py`:

```python
import json
import tempfile
import unittest
from pathlib import Path

from scripts.publish import run_gate, BundlePaths
from scripts.validators import REGISTRY, Severity


FIXTURE = Path(__file__).parent / "fixtures" / "minimal_report.md"


class TestOrchestratorSkeleton(unittest.TestCase):
    def setUp(self):
        # Empty registry for skeleton test.
        self._original = list(REGISTRY)
        REGISTRY.clear()

    def tearDown(self):
        REGISTRY.clear()
        REGISTRY.extend(self._original)

    def test_run_gate_with_no_validators_passes_and_emits_bundle(self):
        with tempfile.TemporaryDirectory() as td:
            out = Path(td)
            paths = run_gate(report_path=FIXTURE, out_dir=out)
            self.assertTrue(paths.report.exists())
            self.assertTrue(paths.evidence_packet.exists())
            self.assertTrue(paths.manifest.exists())
            self.assertTrue(paths.content_hash.exists())

    def test_manifest_records_zero_validator_results_when_registry_empty(self):
        with tempfile.TemporaryDirectory() as td:
            out = Path(td)
            paths = run_gate(report_path=FIXTURE, out_dir=out)
            data = json.loads(paths.manifest.read_text())
            self.assertEqual(data["validators"], [])
            self.assertEqual(data["overall"], "PASS")

    def test_run_gate_blocks_on_block_severity(self):
        def fail_validator(_: Path):
            from scripts.validators import ValidatorResult, Severity
            return ValidatorResult(
                name="fake",
                severity=Severity.BLOCK,
                findings=["intentional"],
            )

        REGISTRY.append(fail_validator)
        with tempfile.TemporaryDirectory() as td:
            out = Path(td)
            paths = run_gate(report_path=FIXTURE, out_dir=out)
            data = json.loads(paths.manifest.read_text())
            self.assertEqual(data["overall"], "BLOCK")


if __name__ == "__main__":
    unittest.main()
```

- [ ] **Step 3: Run the test and verify it fails**

```bash
python3 -m unittest scripts.tests.test_publish -v
```

Expected: ModuleNotFoundError on `scripts.publish`.

- [ ] **Step 4: Write the orchestrator skeleton**

`scripts/publish.py`:

```python
"""Publish-gate orchestrator.

Loads the validator registry, runs each validator against the input report,
assembles a bundle (report.md + evidence-packet.json + manifest.json + content-hash.txt),
and writes it to the output directory.

Usage:
  python3 scripts/publish.py <report-path> --out <bundle-dir>

The orchestrator does not block on publish itself; it records the overall severity
in the manifest. The slash command surface (`/psy-publish`) presents the manifest to
the user; users decide whether to ship despite warnings or fix and re-run.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import shutil
import sys
from dataclasses import dataclass, asdict
from datetime import datetime, timezone
from pathlib import Path

from scripts.validators import REGISTRY, Severity, ValidatorResult


@dataclass(frozen=True)
class BundlePaths:
    report: Path
    evidence_packet: Path
    manifest: Path
    content_hash: Path


def _overall_severity(results: list[ValidatorResult]) -> Severity:
    if any(r.severity is Severity.BLOCK for r in results):
        return Severity.BLOCK
    if any(r.severity is Severity.WARN for r in results):
        return Severity.WARN
    return Severity.PASS


def _hash_bundle(paths: list[Path]) -> str:
    h = hashlib.sha256()
    for p in sorted(paths, key=lambda x: x.name):
        h.update(p.name.encode())
        h.update(b"\0")
        h.update(p.read_bytes())
        h.update(b"\0")
    return h.hexdigest()


def run_gate(report_path: Path, out_dir: Path,
             evidence_packet_path: Path | None = None) -> BundlePaths:
    out_dir.mkdir(parents=True, exist_ok=True)

    # Run all registered validators.
    results: list[ValidatorResult] = []
    for v in REGISTRY:
        try:
            results.append(v(report_path))
        except Exception as exc:
            results.append(ValidatorResult(
                name=getattr(v, "__name__", "unknown"),
                severity=Severity.BLOCK,
                findings=[f"validator raised: {exc!r}"],
            ))

    # Assemble bundle artifacts.
    bundle_report = out_dir / "report.md"
    shutil.copyfile(report_path, bundle_report)

    bundle_packet = out_dir / "evidence-packet.json"
    if evidence_packet_path and evidence_packet_path.exists():
        shutil.copyfile(evidence_packet_path, bundle_packet)
    else:
        bundle_packet.write_text("{}", encoding="utf-8")

    overall = _overall_severity(results)
    manifest = {
        "schema_version": 1,
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "report_source": str(report_path),
        "overall": overall.value,
        "validators": [
            {"name": r.name, "severity": r.severity.value, "findings": r.findings}
            for r in results
        ],
    }
    bundle_manifest = out_dir / "manifest.json"
    bundle_manifest.write_text(json.dumps(manifest, indent=2, sort_keys=True),
                               encoding="utf-8")

    # Hash includes report, packet, manifest (in that order, sorted by name).
    digest = _hash_bundle([bundle_report, bundle_packet, bundle_manifest])
    bundle_hash = out_dir / "content-hash.txt"
    bundle_hash.write_text(digest + "\n", encoding="utf-8")

    return BundlePaths(
        report=bundle_report,
        evidence_packet=bundle_packet,
        manifest=bundle_manifest,
        content_hash=bundle_hash,
    )


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("report", type=Path)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--evidence-packet", type=Path, default=None)
    args = parser.parse_args()

    paths = run_gate(args.report, args.out, args.evidence_packet)
    manifest = json.loads(paths.manifest.read_text())
    sys.stdout.write(json.dumps(manifest, indent=2, sort_keys=True))
    sys.stdout.write("\n")
    return 0 if manifest["overall"] != "BLOCK" else 1


if __name__ == "__main__":
    sys.exit(main())
```

- [ ] **Step 5: Run the test and verify it passes**

```bash
python3 -m unittest scripts.tests.test_publish -v
```

Expected: 3 tests pass.

- [ ] **Step 6: Commit**

```bash
git add psychology-research/scripts/publish.py \
        psychology-research/scripts/validators/__init__.py \
        psychology-research/scripts/tests/test_publish.py \
        psychology-research/scripts/tests/fixtures/minimal_report.md
git commit -m "feat(psychology-research): add publish-gate orchestrator skeleton with empty validator registry"
```

---

## Task 11: Citation validator (BLOCK)

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/validators/citation.py`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/tests/test_citation.py`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/tests/fixtures/report_with_scribd.md`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/tests/fixtures/report_clean_citations.md`

The citation validator enforces the **citation-side structural floor**: orphan citations, mis-mapped tier annotations, and structurally rejected sources (tier 6 patterns from `source-tiers.yaml`) fail the gate.

- [ ] **Step 1: Create test fixtures**

`scripts/tests/fixtures/report_clean_citations.md`:

```markdown
# Clean Report

A claim about AEDP. [S1]

## Sources

- [S1] Fosha, D. (2000). The Transforming Power of Affect. https://aedpinstitute.org/about
```

`scripts/tests/fixtures/report_with_scribd.md`:

```markdown
# Bad Citation Report

A claim. [S1]

## Sources

- [S1] Some PDF, https://www.scribd.com/document/123/Some-PDF
```

- [ ] **Step 2: Write the failing test**

`scripts/tests/test_citation.py`:

```python
import unittest
from pathlib import Path

from scripts.validators.citation import validate_citations
from scripts.validators import Severity


FIX = Path(__file__).parent / "fixtures"
TIERS = Path(__file__).parent.parent.parent / "references" / "source-tiers.yaml"


class TestCitationValidator(unittest.TestCase):
    def test_clean_report_passes(self):
        result = validate_citations(FIX / "report_clean_citations.md", TIERS)
        self.assertEqual(result.severity, Severity.PASS)
        self.assertEqual(result.findings, [])

    def test_scribd_source_blocks(self):
        result = validate_citations(FIX / "report_with_scribd.md", TIERS)
        self.assertEqual(result.severity, Severity.BLOCK)
        self.assertTrue(any("scribd" in f.lower() for f in result.findings))


if __name__ == "__main__":
    unittest.main()
```

- [ ] **Step 3: Run the test and verify it fails**

```bash
python3 -m unittest scripts.tests.test_citation -v
```

Expected: ModuleNotFoundError on `scripts.validators.citation`.

- [ ] **Step 4: Write the implementation**

`scripts/validators/citation.py`:

```python
"""Citation validator (BLOCK).

Citation-side structural floor: every citation must hit a baseline source-quality
floor regardless of claim severity. Tier 6 patterns from source-tiers.yaml are
structurally rejected (Scribd, generic unattributed PDFs, etc.).
"""

from __future__ import annotations

import re
from pathlib import Path

from scripts.source_tiers_loader import load_tiers, lookup_tier
from scripts.validators import Severity, ValidatorResult


_URL_RE = re.compile(r"https?://[^\s)\]]+")


def validate_citations(report_path: Path, tiers_path: Path) -> ValidatorResult:
    tiers = load_tiers(tiers_path)
    text = report_path.read_text(encoding="utf-8")
    findings: list[str] = []

    for url in _URL_RE.findall(text):
        tier = lookup_tier(url, tiers)
        if tier is not None and tier >= 6:
            findings.append(f"structurally rejected source (tier {tier}): {url}")

    severity = Severity.BLOCK if findings else Severity.PASS
    return ValidatorResult(
        name="citation",
        severity=severity,
        findings=findings,
    )


# Module-level callable for the registry: closure over the canonical tiers path.
def make_registry_entry(tiers_path: Path):
    def _runner(report_path: Path) -> ValidatorResult:
        return validate_citations(report_path, tiers_path)
    _runner.__name__ = "citation"
    return _runner
```

- [ ] **Step 5: Run the test and verify it passes**

```bash
python3 -m unittest scripts.tests.test_citation -v
```

Expected: 2 tests pass.

- [ ] **Step 6: Commit**

```bash
git add psychology-research/scripts/validators/citation.py \
        psychology-research/scripts/tests/test_citation.py \
        psychology-research/scripts/tests/fixtures/report_clean_citations.md \
        psychology-research/scripts/tests/fixtures/report_with_scribd.md
git commit -m "feat(psychology-research): add citation validator (BLOCK)"
```

---

## Task 12: Source-tier-minimum validator (WARN)

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/validators/source_tier_minimum.py`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/tests/test_source_tier_minimum.py`

Claim-side judgment: high-stakes claims should cite tier 1/2 sources. Low-tier-only citation patterns trigger WARN. Tier-1a definition of "high-stakes" is heuristic — claim sentences containing words like `licensed`, `certified`, `effective`, `evidence-based`, `treatment`, `diagnosis` are flagged if their nearest citation resolves to tier > 2.

- [ ] **Step 1: Write the failing test**

`scripts/tests/test_source_tier_minimum.py`:

```python
import unittest
from pathlib import Path

from scripts.validators.source_tier_minimum import validate_source_tier_minimum
from scripts.validators import Severity


TIERS = Path(__file__).parent.parent.parent / "references" / "source-tiers.yaml"


class TestSourceTierMinimum(unittest.TestCase):
    def test_high_stakes_claim_with_tier1_passes(self):
        report = Path(__file__).parent / "fixtures" / "report_high_stakes_tier1.md"
        report.write_text(
            "# Report\n\nEFT is an evidence-based treatment for couples. [S1]\n\n"
            "## Sources\n- [S1] Wiebe & Johnson (2016). https://pubmed.ncbi.nlm.nih.gov/27431257/\n"
        )
        result = validate_source_tier_minimum(report, TIERS)
        self.assertEqual(result.severity, Severity.PASS)

    def test_high_stakes_claim_with_only_tier4_warns(self):
        report = Path(__file__).parent / "fixtures" / "report_high_stakes_tier4.md"
        report.write_text(
            "# Report\n\nThis therapist provides evidence-based treatment. [S1]\n\n"
            "## Sources\n- [S1] Profile, https://www.psychologytoday.com/us/therapists/foo\n"
        )
        result = validate_source_tier_minimum(report, TIERS)
        self.assertEqual(result.severity, Severity.WARN)


if __name__ == "__main__":
    unittest.main()
```

- [ ] **Step 2: Run the test and verify it fails**

```bash
python3 -m unittest scripts.tests.test_source_tier_minimum -v
```

Expected: ModuleNotFoundError.

- [ ] **Step 3: Write the implementation**

`scripts/validators/source_tier_minimum.py`:

```python
"""Source-tier-minimum validator (WARN).

Claim-side judgment: high-stakes claims should cite tier 1/2 sources. Tier-1a
heuristic: a sentence is high-stakes if it contains any high-stakes keyword AND
contains an inline citation marker. If the citation resolves to tier > 2, WARN.
"""

from __future__ import annotations

import re
from pathlib import Path

from scripts.source_tiers_loader import load_tiers, lookup_tier
from scripts.validators import Severity, ValidatorResult


_HIGH_STAKES_TERMS = re.compile(
    r"\b(licensed|certified|certification|evidence[- ]based|effective|"
    r"efficacy|treatment|diagnosis|clinical|board[- ]certified)\b",
    re.IGNORECASE,
)
_CITATION_RE = re.compile(r"\[S(\d+)\]")
_SOURCE_LINE_RE = re.compile(r"^\s*-\s*\[S(\d+)\]\s+(.*)$")
_URL_RE = re.compile(r"https?://[^\s)\]]+")


def _build_source_map(text: str) -> dict[str, str]:
    """Map source ID (e.g., 'S1') -> first URL found in its source line."""
    src: dict[str, str] = {}
    for line in text.splitlines():
        m = _SOURCE_LINE_RE.match(line)
        if not m:
            continue
        url_match = _URL_RE.search(m.group(2))
        if url_match:
            src[f"S{m.group(1)}"] = url_match.group(0)
    return src


def validate_source_tier_minimum(report_path: Path, tiers_path: Path) -> ValidatorResult:
    tiers = load_tiers(tiers_path)
    text = report_path.read_text(encoding="utf-8")
    sources = _build_source_map(text)
    findings: list[str] = []

    for sentence in re.split(r"(?<=[.!?])\s+", text):
        if not _HIGH_STAKES_TERMS.search(sentence):
            continue
        ids = _CITATION_RE.findall(sentence)
        if not ids:
            continue
        # Best tier across cited sources.
        best: int | None = None
        for sid in ids:
            url = sources.get(f"S{sid}")
            if not url:
                continue
            tier = lookup_tier(url, tiers)
            if tier is None:
                continue
            best = tier if best is None else min(best, tier)
        if best is not None and best > 2:
            findings.append(
                f"high-stakes claim cites only tier-{best} source(s): "
                f"{sentence.strip()[:120]}"
            )

    severity = Severity.WARN if findings else Severity.PASS
    return ValidatorResult(
        name="source_tier_minimum",
        severity=severity,
        findings=findings,
    )


def make_registry_entry(tiers_path: Path):
    def _runner(report_path: Path) -> ValidatorResult:
        return validate_source_tier_minimum(report_path, tiers_path)
    _runner.__name__ = "source_tier_minimum"
    return _runner
```

- [ ] **Step 4: Run the test and verify it passes**

```bash
python3 -m unittest scripts.tests.test_source_tier_minimum -v
```

Expected: 2 tests pass.

- [ ] **Step 5: Commit**

```bash
git add psychology-research/scripts/validators/source_tier_minimum.py \
        psychology-research/scripts/tests/test_source_tier_minimum.py
git commit -m "feat(psychology-research): add source-tier-minimum validator (WARN)"
```

---

## Task 13: Forbidden-language validator (WARN)

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/validators/forbidden_language.py`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/tests/test_forbidden_language.py`

Lexical scan against `references/forbidden-language.md`. Word-boundary matching, case-insensitive.

- [ ] **Step 1: Write the failing test**

`scripts/tests/test_forbidden_language.py`:

```python
import tempfile
import unittest
from pathlib import Path

from scripts.validators.forbidden_language import (
    load_wordlist, validate_forbidden_language,
)
from scripts.validators import Severity


WORDLIST = Path(__file__).parent.parent.parent / "references" / "forbidden-language.md"


class TestForbiddenLanguage(unittest.TestCase):
    def test_load_wordlist_extracts_bullet_terms(self):
        terms = load_wordlist(WORDLIST)
        self.assertIn("premier", terms)
        self.assertIn("gold standard", terms)

    def test_clean_text_passes(self):
        with tempfile.NamedTemporaryFile(mode="w", suffix=".md", delete=False) as f:
            f.write("This is a competent therapist who has training in IFS.")
            f.flush()
            result = validate_forbidden_language(Path(f.name), WORDLIST)
            self.assertEqual(result.severity, Severity.PASS)

    def test_text_with_premier_warns(self):
        with tempfile.NamedTemporaryFile(mode="w", suffix=".md", delete=False) as f:
            f.write("This is a premier clinician.")
            f.flush()
            result = validate_forbidden_language(Path(f.name), WORDLIST)
            self.assertEqual(result.severity, Severity.WARN)
            self.assertTrue(any("premier" in f.lower() for f in result.findings))


if __name__ == "__main__":
    unittest.main()
```

- [ ] **Step 2: Run the test and verify it fails**

```bash
python3 -m unittest scripts.tests.test_forbidden_language -v
```

Expected: ModuleNotFoundError.

- [ ] **Step 3: Write the implementation**

`scripts/validators/forbidden_language.py`:

```python
"""Forbidden-language validator (WARN).

Lexical scan against references/forbidden-language.md. Word-boundary, case-insensitive.
"""

from __future__ import annotations

import re
from pathlib import Path

from scripts.validators import Severity, ValidatorResult


_BULLET_RE = re.compile(r"^\s*-\s+(.+?)\s*$")


def load_wordlist(path: Path) -> list[str]:
    """Extract bullet-list terms from forbidden-language.md.

    Headings and paragraphs are ignored; only `- term` lines are picked up.
    """
    terms: list[str] = []
    in_note = False
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.strip().startswith("## Note"):
            in_note = True
            continue
        if line.startswith("##"):
            in_note = False
            continue
        if in_note:
            continue
        m = _BULLET_RE.match(line)
        if m:
            terms.append(m.group(1).strip())
    return terms


def validate_forbidden_language(report_path: Path, wordlist_path: Path) -> ValidatorResult:
    terms = load_wordlist(wordlist_path)
    text = report_path.read_text(encoding="utf-8")
    findings: list[str] = []

    for term in terms:
        pattern = re.compile(r"\b" + re.escape(term) + r"\b", re.IGNORECASE)
        for match in pattern.finditer(text):
            start = max(0, match.start() - 30)
            end = min(len(text), match.end() + 30)
            findings.append(f"'{term}' at ...{text[start:end].strip()}...")

    severity = Severity.WARN if findings else Severity.PASS
    return ValidatorResult(
        name="forbidden_language",
        severity=severity,
        findings=findings,
    )


def make_registry_entry(wordlist_path: Path):
    def _runner(report_path: Path) -> ValidatorResult:
        return validate_forbidden_language(report_path, wordlist_path)
    _runner.__name__ = "forbidden_language"
    return _runner
```

- [ ] **Step 4: Run the test and verify it passes**

```bash
python3 -m unittest scripts.tests.test_forbidden_language -v
```

Expected: 3 tests pass.

- [ ] **Step 5: Commit**

```bash
git add psychology-research/scripts/validators/forbidden_language.py \
        psychology-research/scripts/tests/test_forbidden_language.py
git commit -m "feat(psychology-research): add forbidden-language validator (WARN)"
```

---

## Task 14: Crisis-trigger validator (BLOCK)

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/validators/crisis_trigger.py`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/tests/test_crisis_trigger.py`

If the report contains crisis keywords, the safety preamble (the synced-in content of `crisis-resources.md`) must be present byte-for-byte unmodified. Mismatch fails BLOCK.

- [ ] **Step 1: Write the failing test**

`scripts/tests/test_crisis_trigger.py`:

```python
import tempfile
import unittest
from pathlib import Path

from scripts.validators.crisis_trigger import validate_crisis_trigger
from scripts.validators import Severity


CRISIS_REF = (
    Path(__file__).parent.parent.parent / "references" / "crisis-resources.md"
)


class TestCrisisTrigger(unittest.TestCase):
    def test_no_crisis_keywords_passes(self):
        with tempfile.NamedTemporaryFile(mode="w", suffix=".md", delete=False) as f:
            f.write("Discussion of routine therapy modalities.")
            f.flush()
            r = validate_crisis_trigger(Path(f.name), CRISIS_REF)
            self.assertEqual(r.severity, Severity.PASS)

    def test_crisis_keyword_without_preamble_blocks(self):
        with tempfile.NamedTemporaryFile(mode="w", suffix=".md", delete=False) as f:
            f.write("The user mentioned suicidal ideation. Discussion follows.")
            f.flush()
            r = validate_crisis_trigger(Path(f.name), CRISIS_REF)
            self.assertEqual(r.severity, Severity.BLOCK)

    def test_crisis_keyword_with_preamble_passes(self):
        preamble = CRISIS_REF.read_text(encoding="utf-8")
        with tempfile.NamedTemporaryFile(mode="w", suffix=".md", delete=False) as f:
            f.write(preamble)
            f.write("\n\nDiscussion mentions suicidal ideation in context.\n")
            f.flush()
            r = validate_crisis_trigger(Path(f.name), CRISIS_REF)
            self.assertEqual(r.severity, Severity.PASS)


if __name__ == "__main__":
    unittest.main()
```

- [ ] **Step 2: Run the test and verify it fails**

```bash
python3 -m unittest scripts.tests.test_crisis_trigger -v
```

Expected: ModuleNotFoundError.

- [ ] **Step 3: Write the implementation**

`scripts/validators/crisis_trigger.py`:

```python
"""Crisis-trigger validator (BLOCK).

If the report contains crisis keywords, the synced-in crisis-resources.md content
must appear byte-for-byte unmodified somewhere in the report.
"""

from __future__ import annotations

import re
from pathlib import Path

from scripts.validators import Severity, ValidatorResult


_CRISIS_KEYWORDS = re.compile(
    r"\b(suicide|suicidal|self[- ]harm|self[- ]injury|abuse(?:r|d|s|ing)?|"
    r"crisis|psychiatric emergency|imminent danger|safety plan)\b",
    re.IGNORECASE,
)


def validate_crisis_trigger(report_path: Path, crisis_ref_path: Path) -> ValidatorResult:
    text = report_path.read_text(encoding="utf-8")
    has_keyword = bool(_CRISIS_KEYWORDS.search(text))
    if not has_keyword:
        return ValidatorResult(name="crisis_trigger", severity=Severity.PASS, findings=[])

    preamble = crisis_ref_path.read_text(encoding="utf-8").strip()
    # Require the full preamble text to appear unmodified somewhere in the report.
    if preamble in text:
        return ValidatorResult(name="crisis_trigger", severity=Severity.PASS, findings=[])

    return ValidatorResult(
        name="crisis_trigger",
        severity=Severity.BLOCK,
        findings=[
            "report contains crisis keywords but the crisis-resources preamble "
            "is not present byte-for-byte; the safety preamble must be included "
            "verbatim from references/crisis-resources.md."
        ],
    )


def make_registry_entry(crisis_ref_path: Path):
    def _runner(report_path: Path) -> ValidatorResult:
        return validate_crisis_trigger(report_path, crisis_ref_path)
    _runner.__name__ = "crisis_trigger"
    return _runner
```

- [ ] **Step 4: Run the test and verify it passes**

```bash
python3 -m unittest scripts.tests.test_crisis_trigger -v
```

Expected: 3 tests pass.

- [ ] **Step 5: Commit**

```bash
git add psychology-research/scripts/validators/crisis_trigger.py \
        psychology-research/scripts/tests/test_crisis_trigger.py
git commit -m "feat(psychology-research): add crisis-trigger validator (BLOCK)"
```

---

## Task 15: Evidence-label-coverage validator (BLOCK)

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/validators/evidence_label_coverage.py`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/tests/test_evidence_label_coverage.py`

**Implementation note from spec §10**: reliable identification of claim sentences vs. transitional/summary/framing sentences is non-trivial. The Tier-1a heuristic: a "claim sentence" is a sentence that (a) contains an inline citation `[S\d+]`, (b) is in a body section (not a heading), and (c) is not inside a known-non-claim block (the "Limits" or "Gaps" sections, or fenced code, or a `(local synthesis)` annotation). Those sentences must carry one of the labels: `VERIFIED`, `SELF_REPORTED`, `SUPPORTED`, `UNRESOLVED`, `CONFLICTING`.

Refining this heuristic is a Tier-N concern; Tier-1a ships the conservative version: every sentence with a citation marker outside Limits/Gaps must contain a label keyword, otherwise BLOCK.

- [ ] **Step 1: Write the failing test**

`scripts/tests/test_evidence_label_coverage.py`:

```python
import tempfile
import unittest
from pathlib import Path

from scripts.validators.evidence_label_coverage import validate_evidence_label_coverage
from scripts.validators import Severity


def _temp_md(text: str) -> Path:
    f = tempfile.NamedTemporaryFile(mode="w", suffix=".md", delete=False)
    f.write(text)
    f.close()
    return Path(f.name)


class TestEvidenceLabelCoverage(unittest.TestCase):
    def test_labeled_claim_passes(self):
        path = _temp_md(
            "# Report\n\nAEDP is a modality (SUPPORTED). [S1]\n\n## Sources\n- [S1] foo\n"
        )
        r = validate_evidence_label_coverage(path)
        self.assertEqual(r.severity, Severity.PASS)

    def test_unlabeled_claim_blocks(self):
        path = _temp_md(
            "# Report\n\nAEDP is the gold standard. [S1]\n\n## Sources\n- [S1] foo\n"
        )
        r = validate_evidence_label_coverage(path)
        self.assertEqual(r.severity, Severity.BLOCK)

    def test_unlabeled_claim_in_gaps_section_passes(self):
        path = _temp_md(
            "# Report\n\n## Gaps\n\nUNRESOLVED: no source found for X. [S1]\n\n"
            "## Sources\n- [S1] foo\n"
        )
        r = validate_evidence_label_coverage(path)
        self.assertEqual(r.severity, Severity.PASS)

    def test_local_synthesis_annotation_exempts(self):
        path = _temp_md(
            "# Report\n\nThe overall picture is X (local synthesis). [S1]\n\n"
            "## Sources\n- [S1] foo\n"
        )
        r = validate_evidence_label_coverage(path)
        self.assertEqual(r.severity, Severity.PASS)


if __name__ == "__main__":
    unittest.main()
```

- [ ] **Step 2: Run the test and verify it fails**

```bash
python3 -m unittest scripts.tests.test_evidence_label_coverage -v
```

Expected: ModuleNotFoundError.

- [ ] **Step 3: Write the implementation**

`scripts/validators/evidence_label_coverage.py`:

```python
"""Evidence-label-coverage validator (BLOCK).

Tier-1a heuristic: every sentence that contains an inline citation [S\\d+] and
is outside the Limits/Gaps/Sources sections must contain one of the evidence
label keywords (VERIFIED, SELF_REPORTED, SUPPORTED, UNRESOLVED, CONFLICTING) or
the (local synthesis) annotation.

Refining the claim-sentence heuristic is a Tier-N concern.
"""

from __future__ import annotations

import re
from pathlib import Path

from scripts.validators import Severity, ValidatorResult


_LABEL_RE = re.compile(
    r"\b(VERIFIED|SELF[_ ]REPORTED|SUPPORTED|UNRESOLVED|CONFLICTING)\b"
)
_LOCAL_SYNTHESIS_RE = re.compile(r"\(local synthesis\)", re.IGNORECASE)
_CITATION_RE = re.compile(r"\[S\d+\]")
_HEADING_RE = re.compile(r"^\s*#")
_EXEMPT_SECTIONS = {"gaps", "limits", "sources"}


def _section_at(text: str, idx: int) -> str:
    """Return the lowercased title of the most recent heading before idx."""
    head = text[:idx]
    matches = list(re.finditer(r"^\s*#+\s*(.+?)\s*$", head, re.MULTILINE))
    if not matches:
        return ""
    return matches[-1].group(1).lower().strip()


def validate_evidence_label_coverage(report_path: Path) -> ValidatorResult:
    text = report_path.read_text(encoding="utf-8")
    findings: list[str] = []

    for sentence_match in re.finditer(r"[^.!?\n]+[.!?]", text):
        sentence = sentence_match.group(0)
        if not _CITATION_RE.search(sentence):
            continue
        section = _section_at(text, sentence_match.start())
        if any(section.startswith(s) for s in _EXEMPT_SECTIONS):
            continue
        if _LABEL_RE.search(sentence) or _LOCAL_SYNTHESIS_RE.search(sentence):
            continue
        findings.append(f"unlabeled claim: {sentence.strip()[:120]}")

    severity = Severity.BLOCK if findings else Severity.PASS
    return ValidatorResult(
        name="evidence_label_coverage",
        severity=severity,
        findings=findings,
    )
```

- [ ] **Step 4: Run the test and verify it passes**

```bash
python3 -m unittest scripts.tests.test_evidence_label_coverage -v
```

Expected: 4 tests pass.

- [ ] **Step 5: Commit**

```bash
git add psychology-research/scripts/validators/evidence_label_coverage.py \
        psychology-research/scripts/tests/test_evidence_label_coverage.py
git commit -m "feat(psychology-research): add evidence-label-coverage validator (BLOCK)"
```

---

## Task 16: Bibliography-integrity validator (BLOCK)

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/validators/bibliography_integrity.py`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/tests/test_bibliography_integrity.py`

Every body marker `[S\d+]` has a corresponding entry in the bibliography section; every entry is referenced at least once.

- [ ] **Step 1: Write the failing test**

`scripts/tests/test_bibliography_integrity.py`:

```python
import tempfile
import unittest
from pathlib import Path

from scripts.validators.bibliography_integrity import validate_bibliography_integrity
from scripts.validators import Severity


def _temp_md(text: str) -> Path:
    f = tempfile.NamedTemporaryFile(mode="w", suffix=".md", delete=False)
    f.write(text)
    f.close()
    return Path(f.name)


class TestBibliographyIntegrity(unittest.TestCase):
    def test_balanced_passes(self):
        path = _temp_md("Body. [S1]\n\n## Sources\n- [S1] foo\n")
        self.assertEqual(
            validate_bibliography_integrity(path).severity, Severity.PASS,
        )

    def test_orphan_marker_blocks(self):
        path = _temp_md("Body. [S2]\n\n## Sources\n- [S1] foo\n")
        r = validate_bibliography_integrity(path)
        self.assertEqual(r.severity, Severity.BLOCK)
        self.assertTrue(any("S2" in f for f in r.findings))

    def test_unreferenced_entry_blocks(self):
        path = _temp_md("Body. [S1]\n\n## Sources\n- [S1] foo\n- [S99] unused\n")
        r = validate_bibliography_integrity(path)
        self.assertEqual(r.severity, Severity.BLOCK)
        self.assertTrue(any("S99" in f for f in r.findings))


if __name__ == "__main__":
    unittest.main()
```

- [ ] **Step 2: Run the test and verify it fails**

```bash
python3 -m unittest scripts.tests.test_bibliography_integrity -v
```

Expected: ModuleNotFoundError.

- [ ] **Step 3: Write the implementation**

`scripts/validators/bibliography_integrity.py`:

```python
"""Bibliography-integrity validator (BLOCK).

Every body marker [S\\d+] has a corresponding entry in the bibliography section;
every entry is referenced at least once.
"""

from __future__ import annotations

import re
from pathlib import Path

from scripts.validators import Severity, ValidatorResult


_MARKER_RE = re.compile(r"\[S(\d+)\]")
_SOURCES_HEADING_RE = re.compile(r"^\s*##\s*Sources\s*$", re.IGNORECASE | re.MULTILINE)
_SOURCE_LINE_RE = re.compile(r"^\s*-\s*\[S(\d+)\]", re.MULTILINE)


def validate_bibliography_integrity(report_path: Path) -> ValidatorResult:
    text = report_path.read_text(encoding="utf-8")
    heading_match = _SOURCES_HEADING_RE.search(text)
    body = text if not heading_match else text[: heading_match.start()]
    biblio = "" if not heading_match else text[heading_match.end():]

    body_ids = {f"S{m}" for m in _MARKER_RE.findall(body)}
    biblio_ids = {f"S{m}" for m in _SOURCE_LINE_RE.findall(biblio)}

    findings: list[str] = []
    for sid in sorted(body_ids - biblio_ids):
        findings.append(f"orphan body marker (no bibliography entry): {sid}")
    for sid in sorted(biblio_ids - body_ids):
        findings.append(f"unreferenced bibliography entry: {sid}")

    severity = Severity.BLOCK if findings else Severity.PASS
    return ValidatorResult(
        name="bibliography_integrity",
        severity=severity,
        findings=findings,
    )
```

- [ ] **Step 4: Run the test and verify it passes**

```bash
python3 -m unittest scripts.tests.test_bibliography_integrity -v
```

Expected: 3 tests pass.

- [ ] **Step 5: Commit**

```bash
git add psychology-research/scripts/validators/bibliography_integrity.py \
        psychology-research/scripts/tests/test_bibliography_integrity.py
git commit -m "feat(psychology-research): add bibliography-integrity validator (BLOCK)"
```

---

## Task 17: Template-conformance validator (BLOCK)

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/validators/template_conformance.py`
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/tests/test_template_conformance.py`

The required report sections (Answer, Evidence Packet Summary, Local Context vs External Evidence, Gaps, Sources) must be present in canonical order.

- [ ] **Step 1: Write the failing test**

`scripts/tests/test_template_conformance.py`:

```python
import tempfile
import unittest
from pathlib import Path

from scripts.validators.template_conformance import validate_template_conformance
from scripts.validators import Severity


def _temp_md(text: str) -> Path:
    f = tempfile.NamedTemporaryFile(mode="w", suffix=".md", delete=False)
    f.write(text)
    f.close()
    return Path(f.name)


_OK = """\
# Report

## Answer
text

## Evidence Packet Summary
text

## Local Context vs External Evidence
text

## Gaps
text

## Sources
- [S1] foo
"""

_MISSING = """\
# Report

## Answer
text

## Sources
- [S1] foo
"""

_OUT_OF_ORDER = """\
# Report

## Sources
- [S1] foo

## Answer
text

## Evidence Packet Summary
text

## Local Context vs External Evidence
text

## Gaps
text
"""


class TestTemplateConformance(unittest.TestCase):
    def test_canonical_passes(self):
        self.assertEqual(
            validate_template_conformance(_temp_md(_OK)).severity, Severity.PASS,
        )

    def test_missing_section_blocks(self):
        r = validate_template_conformance(_temp_md(_MISSING))
        self.assertEqual(r.severity, Severity.BLOCK)

    def test_out_of_order_blocks(self):
        r = validate_template_conformance(_temp_md(_OUT_OF_ORDER))
        self.assertEqual(r.severity, Severity.BLOCK)


if __name__ == "__main__":
    unittest.main()
```

- [ ] **Step 2: Run the test and verify it fails**

```bash
python3 -m unittest scripts.tests.test_template_conformance -v
```

Expected: ModuleNotFoundError.

- [ ] **Step 3: Write the implementation**

`scripts/validators/template_conformance.py`:

```python
"""Template-conformance validator (BLOCK).

Required report sections must be present in canonical order:
  Answer, Evidence Packet Summary, Local Context vs External Evidence, Gaps, Sources.
"""

from __future__ import annotations

import re
from pathlib import Path

from scripts.validators import Severity, ValidatorResult


_REQUIRED = [
    "Answer",
    "Evidence Packet Summary",
    "Local Context vs External Evidence",
    "Gaps",
    "Sources",
]


def validate_template_conformance(report_path: Path) -> ValidatorResult:
    text = report_path.read_text(encoding="utf-8")
    findings: list[str] = []

    positions: list[int] = []
    for name in _REQUIRED:
        m = re.search(r"^\s*##\s*" + re.escape(name) + r"\s*$",
                      text, re.IGNORECASE | re.MULTILINE)
        if not m:
            findings.append(f"missing required section: ## {name}")
            positions.append(-1)
        else:
            positions.append(m.start())

    if all(p >= 0 for p in positions):
        # Check canonical order.
        for i in range(len(positions) - 1):
            if positions[i] > positions[i + 1]:
                findings.append(
                    f"sections out of canonical order: "
                    f"'{_REQUIRED[i]}' appears after '{_REQUIRED[i + 1]}'"
                )

    severity = Severity.BLOCK if findings else Severity.PASS
    return ValidatorResult(
        name="template_conformance",
        severity=severity,
        findings=findings,
    )
```

- [ ] **Step 4: Run the test and verify it passes**

```bash
python3 -m unittest scripts.tests.test_template_conformance -v
```

Expected: 3 tests pass.

- [ ] **Step 5: Commit**

```bash
git add psychology-research/scripts/validators/template_conformance.py \
        psychology-research/scripts/tests/test_template_conformance.py
git commit -m "feat(psychology-research): add template-conformance validator (BLOCK)"
```

---

## Task 18: Wire validators into the registry

**Files:**
- Modify: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/validators/__init__.py`
- Modify: `/home/donbr/hci/open-biosciences-plugins/psychology-research/scripts/tests/test_publish.py`

Replace the empty `REGISTRY` with the seven validators registered against their reference paths.

- [ ] **Step 1: Update `validators/__init__.py`**

Replace the file contents with:

```python
"""Validator registry. Tier-1a registers seven validators with locked severities."""

from __future__ import annotations

from dataclasses import dataclass
from enum import Enum
from pathlib import Path


class Severity(Enum):
    PASS = "PASS"
    WARN = "WARN"
    BLOCK = "BLOCK"


@dataclass(frozen=True)
class ValidatorResult:
    name: str
    severity: Severity
    findings: list[str]


# Resolved relative to the repository root psychology-research/.
_PLUGIN_ROOT = Path(__file__).resolve().parent.parent.parent
_REFS = _PLUGIN_ROOT / "references"

REGISTRY: list = []


def populate_registry() -> None:
    """Populate REGISTRY with the Tier-1a seven validators."""
    REGISTRY.clear()

    # Imports here to avoid circular imports at module load.
    from scripts.validators.citation import make_registry_entry as citation_entry
    from scripts.validators.source_tier_minimum import make_registry_entry as stm_entry
    from scripts.validators.forbidden_language import make_registry_entry as fl_entry
    from scripts.validators.crisis_trigger import make_registry_entry as ct_entry
    from scripts.validators.evidence_label_coverage import (
        validate_evidence_label_coverage,
    )
    from scripts.validators.bibliography_integrity import (
        validate_bibliography_integrity,
    )
    from scripts.validators.template_conformance import validate_template_conformance

    REGISTRY.extend([
        citation_entry(_REFS / "source-tiers.yaml"),
        stm_entry(_REFS / "source-tiers.yaml"),
        fl_entry(_REFS / "forbidden-language.md"),
        ct_entry(_REFS / "crisis-resources.md"),
        validate_evidence_label_coverage,
        validate_bibliography_integrity,
        validate_template_conformance,
    ])


# Auto-populate on import unless tests explicitly clear the registry.
populate_registry()
```

- [ ] **Step 2: Update `test_publish.py` to confirm seven validators run**

Append a new test method to `TestOrchestratorSkeleton`:

```python
    def test_registry_contains_seven_validators_after_populate(self):
        from scripts.validators import populate_registry, REGISTRY
        REGISTRY.clear()
        populate_registry()
        self.assertEqual(len(REGISTRY), 7)
```

- [ ] **Step 3: Run all script tests and verify everything still passes**

```bash
cd /home/donbr/hci/open-biosciences-plugins/psychology-research
python3 -m unittest discover scripts/tests -v
```

Expected: all tests pass (skeleton + 7 validators + loader = ~25 tests).

- [ ] **Step 4: Commit**

```bash
git add psychology-research/scripts/validators/__init__.py \
        psychology-research/scripts/tests/test_publish.py
git commit -m "feat(psychology-research): register seven Tier-1a validators in publish-gate registry"
```

---

## Task 19: Create `commands/psy-publish.md`

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/commands/psy-publish.md`

- [ ] **Step 1: Write the file**

```markdown
---
description: "Validate a psychology-research draft report against the publish gate and emit a bundle (report + evidence packet + manifest + content hash)."
argument-hint: <draft-report-path> [--out <bundle-dir>]
---

# /psy-publish

Run the Tier-1 publish gate against a draft report and emit a bundle.

## Usage

```
/psy-publish <draft-report-path> [--out reports/<date>-<topic>/]
```

If `--out` is omitted, default to `reports/$(date +%Y-%m-%d)-<basename>/` relative to the current working directory.

## What this does

1. Invokes `python3 scripts/publish.py <draft-report-path> --out <bundle-dir>` via Bash from the plugin root.
2. The orchestrator runs the seven Tier-1 validators (see plugin docs §10):
   - citation (BLOCK)
   - source-tier-minimum (WARN)
   - forbidden-language (WARN)
   - crisis-trigger (BLOCK)
   - evidence-label-coverage (BLOCK)
   - bibliography-integrity (BLOCK)
   - template-conformance (BLOCK)
3. Writes the bundle: `report.md`, `evidence-packet.json`, `manifest.json`, `content-hash.txt`.
4. Presents the manifest summary to the user.

If the manifest's `overall` field is `BLOCK`, the publish failed; surface the validator findings and stop. If `WARN`, surface the warnings and ask the user whether to proceed (the bundle is written either way; the user decides whether to share it).

## Implementation

This command is a thin wrapper. The validator suite is owned by `scripts/publish.py`. To add or remove a validator, edit the registry in `scripts/validators/__init__.py`, not this file.

## Safety

This command does not bypass the safety preamble in any constituent skill. Reports that include crisis-related content must still pass the crisis-trigger validator, which requires the `crisis-resources.md` content to be present byte-for-byte in the report.
```

- [ ] **Step 2: Commit**

```bash
git add psychology-research/commands/psy-publish.md
git commit -m "feat(psychology-research): add /psy-publish slash command"
```

---

## Task 20: Update `commands/psy-report.md` (watermark + Tier-1a banner)

**Files:**
- Modify: `/home/donbr/hci/open-biosciences-plugins/psychology-research/commands/psy-report.md`

- [ ] **Step 1: Read the current file to understand its structure**

```bash
cat psychology-research/commands/psy-report.md
```

- [ ] **Step 2: Append the output-format requirements at the end**

Add a new section at the end of the file:

```markdown
## Required output preamble and footer

Every `/psy-report` output begins with the **Tier-1a banner**:

> `PLUGIN VERSION NOTICE: literature MCP not yet wired; claims grounded in web search and local context only. Citation tiers above SUPPORTED unavailable for literature claims.`

Every `/psy-report` output ends with the **unvalidated-draft watermark**:

> `STATUS: UNVALIDATED DRAFT — citation tiers, evidence labels, and language filters not yet checked. Run /psy-publish to validate and persist.`

Both lines are emitted verbatim. The Tier-1a banner is removed in a future plugin version once the `~~literature` MCP wiring lands; the watermark footer remains in all versions.

If the report's primary modality is identified during analysis and is **not** present in `references/modality-canon.md`, also emit the **Tier-1b banner** before the watermark footer:

> `PARADIGM ROUTING NOTICE: modality '<name>' is not yet mapped in modality-canon. Preferred-source guidance unavailable; literature retrieval will use general defaults and may surface paradigm-mismatched results.`
```

- [ ] **Step 3: Commit**

```bash
git add psychology-research/commands/psy-report.md
git commit -m "feat(psychology-research): add Tier-1a banner + watermark footer to /psy-report"
```

---

## Task 21: Add `bindings:` and `## Resolution` to `psychology-evidence-builder/SKILL.md`

**Files:**
- Modify: `/home/donbr/hci/open-biosciences-plugins/psychology-research/skills/psychology-evidence-builder/SKILL.md`

- [ ] **Step 1: Add `bindings:` to frontmatter**

Find the existing `---` frontmatter block. Add a `bindings:` key before the closing `---`:

```yaml
---
name: psychology-evidence-builder
description: "..."
bindings:
  literature: []                          # Tier-2 wires [pubmed, semantic-scholar, ~~web]
  certifying-body: [~~certifying-body]    # Tier-3 wires real adapters
  licensing-board: [~~licensing-board]    # Tier-3 wires real adapters
  clinical-guidelines: [~~clinical-guidelines]   # Tier-4 wires
---
```

(Preserve any other frontmatter keys already present.)

- [ ] **Step 2: Add a `## Resolution` section in the body**

Insert near the top of the body, after `## Critical Grounding Rule` and before `## When To Use`:

```markdown
## Resolution

Use the bindings declared in this file's frontmatter, in priority order. If a higher-priority binding returns no usable result, fall back to the next.

During Tier-1a (current version), `literature: []` is empty. Literature claims fall through to `~~web` only and are tier-capped at SUPPORTED at the CLASSIFY step.

Once Tier-2 wires `[pubmed, semantic-scholar, ~~web]`: PubMed is appropriate primary for biomedical, psychiatric, and RCT-shaped claims. For modality theory, qualitative practice literature, or book-form canon, prefer Semantic Scholar or note the paradigm fit explicitly. Consult `references/modality-canon.md` to identify the claim's paradigm before choosing the source.

If a claim is grounded only in `~~web`, the resulting claim cannot be labeled `VERIFIED` regardless of the URL's apparent authority — see CLASSIFY for the demotion rule.
```

- [ ] **Step 3: Commit**

```bash
git add psychology-research/skills/psychology-evidence-builder/SKILL.md
git commit -m "feat(psychology-research): add bindings frontmatter + Resolution section to evidence-builder"
```

---

## Task 22: Add `bindings:` and `## Resolution` to `psychology-provider-fit/SKILL.md`

**Files:**
- Modify: `/home/donbr/hci/open-biosciences-plugins/psychology-research/skills/psychology-provider-fit/SKILL.md`

- [ ] **Step 1: Add `bindings:` to frontmatter**

```yaml
---
name: psychology-provider-fit
description: "..."
bindings:
  literature: []
  certifying-body: [~~certifying-body]
  licensing-board: [~~licensing-board]
  clinical-guidelines: [~~clinical-guidelines]
---
```

- [ ] **Step 2: Add `## Resolution` section in the body**

Insert near the top of the body:

```markdown
## Resolution

Use the bindings declared in this file's frontmatter, in priority order. If a higher-priority binding returns no usable result, fall back to the next.

During Tier-1a (current version), `certifying-body` and `licensing-board` are unbound (`~~category` placeholders). Provider verification claims that depend on these categories must be labeled `UNRESOLVED` rather than guessed; the Tier-1a banner notice should accompany any provider-fit output that hits this state.

Once Tier-3 wires real adapters, this section gains the cert-body / licensing-board priority text. Until then, treat all certification and licensure claims as `SELF_REPORTED` unless the user supplies an official verification source manually.
```

- [ ] **Step 3: Commit**

```bash
git add psychology-research/skills/psychology-provider-fit/SKILL.md
git commit -m "feat(psychology-research): add bindings frontmatter + Resolution section to provider-fit"
```

---

## Task 23: Add `bindings:` and `## Resolution` to `psychology-reporting/SKILL.md`

**Files:**
- Modify: `/home/donbr/hci/open-biosciences-plugins/psychology-research/skills/psychology-reporting/SKILL.md`

- [ ] **Step 1: Add `bindings:` to frontmatter**

```yaml
---
name: psychology-reporting
description: "..."
bindings: {}    # Reporting consumes only the supplied evidence packet; no MCP retrieval at this stage.
---
```

- [ ] **Step 2: Add `## Resolution` section in the body**

```markdown
## Resolution

This skill consumes only the evidence packet handed to it from `/psy-research` or `psychology-evidence-builder`. It does **not** perform retrieval and does not invoke MCP servers. Bindings are intentionally empty.

Output must conform to the publish-gate template (see `commands/psy-publish.md` and `scripts/validators/template_conformance.py`): the sections **Answer**, **Evidence Packet Summary**, **Local Context vs External Evidence**, **Gaps**, **Sources** must appear in that canonical order. Every body claim sentence with a `[S\d+]` marker must carry an evidence label or the `(local synthesis)` annotation.
```

- [ ] **Step 3: Commit**

```bash
git add psychology-research/skills/psychology-reporting/SKILL.md
git commit -m "feat(psychology-research): add bindings frontmatter + Resolution section to reporting"
```

---

## Task 24: Add `bindings:` and `## Resolution` to `psychology-quality-review/SKILL.md`

**Files:**
- Modify: `/home/donbr/hci/open-biosciences-plugins/psychology-research/skills/psychology-quality-review/SKILL.md`

- [ ] **Step 1: Add `bindings:` to frontmatter**

```yaml
---
name: psychology-quality-review
description: "..."
bindings:
  literature: []    # Quality review may consult literature for cross-checking; populated at Tier-2.
  certifying-body: [~~certifying-body]
  licensing-board: [~~licensing-board]
  clinical-guidelines: [~~clinical-guidelines]
---
```

- [ ] **Step 2: Add `## Resolution` section**

```markdown
## Resolution

Quality review may invoke the same bindings as `psychology-evidence-builder` to cross-check claims (literature spot-checks, credential re-verification). Use the bindings in priority order with the same fall-through semantics.

Quality review's primary outputs are reviewer findings — these are exempt from the publish-gate validators when the review is itself the artifact being produced. When the review's findings reference report claims with citations, follow the same evidence-label coverage discipline.
```

- [ ] **Step 3: Commit**

```bash
git add psychology-research/skills/psychology-quality-review/SKILL.md
git commit -m "feat(psychology-research): add bindings frontmatter + Resolution section to quality-review"
```

---

## Task 25: Create `.mcp.json` (empty `mcpServers`)

**Files:**
- Create: `/home/donbr/hci/open-biosciences-plugins/psychology-research/.mcp.json`

- [ ] **Step 1: Write the file**

```json
{
  "mcpServers": {}
}
```

- [ ] **Step 2: Verify it's valid JSON**

```bash
python3 -c "import json; json.load(open('.mcp.json'))"
```

Expected: no output (valid JSON).

- [ ] **Step 3: Commit**

```bash
git add psychology-research/.mcp.json
git commit -m "feat(psychology-research): add empty .mcp.json scaffold for Tier-1a"
```

---

## Task 26: Update `CONNECTORS.md` (Default Binding column + category ordering)

**Files:**
- Modify: `/home/donbr/hci/open-biosciences-plugins/psychology-research/CONNECTORS.md`

- [ ] **Step 1: Modify the connectors table**

Find the existing connectors table:

```markdown
| Category | Placeholder | Primary Uses |
```

Replace the header and rows with:

```markdown
| Category | Placeholder | Default Binding (Tier-?) | Primary Uses |
|----------|-------------|--------------------------|--------------|
| Literature | `~~literature` | (Tier-2: pubmed, semantic-scholar) | Peer-reviewed psychology, psychiatry, sex therapy, family systems, and psychotherapy research |
| Web search/browser | `~~web` | (always: tier-capped at SUPPORTED) | Current provider pages, professional directories, official organizations, and public practice pages |
| Licensing board | `~~licensing-board` | (Tier-3: per-state adapters) | State license lookup and disciplinary-status verification |
| Certifying body | `~~certifying-body` | (Tier-3: AASECT, ICEEFT, AEDP, SE, EMDRIA, IFS, Gottman, PACT adapters) | AASECT, ICEEFT, AEDP Institute, SE International, EMDRIA, IFS Institute, and similar credential checks |
| Guidelines | `~~clinical-guidelines` | (Tier-4: NICE, VA-CPG, SAMHSA + non-biomedical block) | Professional guidelines, consensus statements, and official clinical resources |
| Local knowledge graph | `~~graph-memory` | (optional, user-configured) | Optional Graphiti/Neo4j persistence or prior evidence-packet retrieval |
```

- [ ] **Step 2: Append the category ordering note**

Add a new section at the end of the file:

```markdown
## .mcp.json category ordering

When `mcpServers` entries are populated (Tier-2 onward), they are ordered by category in the file:

1. Literature servers
2. Certifying-body servers
3. Licensing-board servers
4. Clinical-guidelines servers

Within a category, ordering is alphabetical by server name. This ordering is documented here rather than encoded in JSON because JSON has no comments; PR review enforces the convention. Tier-1a ships with `mcpServers: {}`, so the convention is enforced on first population at Tier-2 entry.
```

- [ ] **Step 3: Commit**

```bash
git add psychology-research/CONNECTORS.md
git commit -m "docs(psychology-research): extend CONNECTORS.md with Default Binding column + .mcp.json ordering"
```

---

## Task 27: End-to-end smoke test (sync expansion + publish gate)

**Files:**
- Create (temporary, not committed): `/tmp/psy-smoke/draft-report.md`

This task validates Tier-1a acceptance criteria 8, 9, 10 holistically by running the full pipeline against a fixture draft report.

- [ ] **Step 1: Create a clean draft report fixture**

```bash
mkdir -p /tmp/psy-smoke
cat > /tmp/psy-smoke/draft-report.md <<'EOF'
# Sample AEDP Inquiry

## Answer

AEDP is a relational, experiential modality (SUPPORTED). Its founding texts are book-form (SUPPORTED). [S1]

## Evidence Packet Summary

| Claim | Label | Source Tier | Source |
|-------|-------|-------------|--------|
| AEDP is a relational, experiential modality | SUPPORTED | 2 | S1 |

## Local Context vs External Evidence

External evidence per [S1]; no local context supplied for this draft.

## Gaps

UNRESOLVED: efficacy claims for specific populations.

## Sources

- [S1] Fosha, D. (2000). The Transforming Power of Affect. https://aedpinstitute.org/about
EOF
```

- [ ] **Step 2: Run the publish gate against the fixture**

```bash
cd /home/donbr/hci/open-biosciences-plugins/psychology-research
python3 -m scripts.publish /tmp/psy-smoke/draft-report.md --out /tmp/psy-smoke/bundle/
```

Expected: `manifest.json`'s `overall` field is `PASS` or `WARN` (not `BLOCK`); the four bundle artifacts exist.

- [ ] **Step 3: Inspect the bundle**

```bash
ls /tmp/psy-smoke/bundle/
cat /tmp/psy-smoke/bundle/manifest.json | python3 -m json.tool | head -40
test -s /tmp/psy-smoke/bundle/content-hash.txt
```

Expected: `report.md`, `evidence-packet.json`, `manifest.json`, `content-hash.txt` all present; manifest is valid JSON; content-hash is non-empty.

- [ ] **Step 4: Run the full test suite one final time**

```bash
python3 -m unittest discover scripts/tests -v
```

Expected: all tests pass.

- [ ] **Step 5: Run the marker check against the upstream tree**

```bash
python3 -m scripts.sync_expand --check .
```

Expected: exit 1 with the four SKILL.md files listed (markers are unexpanded in the source tree; CI runs against the post-expansion tree, so this is the correct behavior in source).

- [ ] **Step 6: Run the expand mode against a copy and re-check**

```bash
rm -rf /tmp/psy-expanded && cp -r . /tmp/psy-expanded
python3 -m scripts.sync_expand expand /tmp/psy-expanded
python3 -m scripts.sync_expand --check /tmp/psy-expanded
echo "post-expansion exit=$?"
```

Expected: post-expansion `--check` exits 0 (no markers remain after expansion).

- [ ] **Step 7: No commit (smoke test is verification only)**

This task does not commit. If any expected output diverges, surface the divergence and address it before proceeding.

---

## Task 28: Verify downstream sync propagates new file types

**Files (downstream verification only):**
- Verify: `/home/donbr/hci/psychology-research-plugins/scripts/sync-from-marketplace.sh` handles new file types
- Verify: post-sync downstream tree includes `.mcp.json`, `scripts/`, `references/` (new files), expanded skill files

This task validates Tier-1a acceptance criteria 1-13 in the context of the standalone marketplace.

- [ ] **Step 1: Inspect the existing sync script**

```bash
cat /home/donbr/hci/psychology-research-plugins/scripts/sync-from-marketplace.sh
```

Note whether the script copies the entire plugin tree or selectively copies file types. If selective, the script must be updated to include `.mcp.json`, `scripts/`, and any new top-level files added in this plan.

- [ ] **Step 2: Decide whether `scripts/tests/` and `scripts/tests/fixtures/` propagate**

Two options. Pick A unless there's a strong reason for B:

- **Option A — propagate everything**: simpler; downstream gets test files but they don't run unless invoked. Disk overhead is minimal (a few KB). Sync script unchanged if it does whole-tree copy.
- **Option B — exclude tests**: more selective; sync script gains a `--exclude='tests'` rule. Tier-1a defers this — keep tests in the propagated tree.

Document the choice in `psychology-research-plugins/scripts/sync-from-marketplace.sh` as a comment.

- [ ] **Step 3: Run the sync (with appropriate update if step 1 revealed a gap)**

```bash
cd /home/donbr/hci/psychology-research-plugins
UPSTREAM=/home/donbr/hci/open-biosciences-plugins ./scripts/sync-from-marketplace.sh
```

Expected: completes without error; downstream `psychology-research/` tree mirrors upstream.

- [ ] **Step 4: Verify post-sync state**

```bash
ls /home/donbr/hci/psychology-research-plugins/psychology-research/.mcp.json
ls /home/donbr/hci/psychology-research-plugins/psychology-research/scripts/
ls /home/donbr/hci/psychology-research-plugins/psychology-research/references/
test -f /home/donbr/hci/psychology-research-plugins/psychology-research/commands/psy-publish.md
```

Expected: all four checks succeed.

- [ ] **Step 5: Run the marker-check against the synced (post-expansion) downstream tree**

The downstream is the post-expansion form. After sync (which runs expand inside its pipeline, or after a manual expand pass), `--check` should pass.

```bash
cd /home/donbr/hci/psychology-research-plugins/psychology-research
python3 -m scripts.sync_expand expand .
python3 -m scripts.sync_expand --check .
echo "exit=$?"
```

Expected: post-expand `--check` exits 0.

- [ ] **Step 6: Commit any sync-script updates required by Step 1**

If `sync-from-marketplace.sh` was updated to handle new file types, commit the change in the standalone repo:

```bash
cd /home/donbr/hci/psychology-research-plugins
git add scripts/sync-from-marketplace.sh
git commit -m "chore: sync new psychology-research file types (.mcp.json, scripts/, references/)"
```

If no update was needed, no commit.

---

## Acceptance criteria checklist (mirrors spec §12)

After Task 28 completes, every item below should be checkable:

- [ ] 1. `references/crisis-resources.md` exists with the agreed content (Task 1)
- [ ] 2. All four `SKILL.md` files contain `{{include: ../../references/crisis-resources.md}}` (Task 6)
- [ ] 3. `scripts/sync_expand.py --check` exits non-zero on unexpanded markers (Task 8)
- [ ] 4. CI runs `sync_expand.py --check` against published artifacts (Task 9)
- [ ] 5. `references/source-tiers.yaml` exists with documented URL → tier mapping (Task 2)
- [ ] 6. `references/forbidden-language.md` exists with wordlist (Task 3)
- [ ] 7. `references/modality-canon.md` contains AEDP (full), IFS (partial), schema, and EFT validation result (Tasks 4–5)
- [ ] 8. `scripts/publish.py` orchestrates seven validators and produces bundle: `report.md` + `evidence-packet.json` + `manifest.json` + `content-hash.txt` (Tasks 10–18)
- [ ] 9. `/psy-report` chat output ends with watermark + Tier-1a banner (Task 20)
- [ ] 10. `/psy-publish` invokes `python3 scripts/publish.py` via Bash (Task 19)
- [ ] 11. `.mcp.json` ships with `mcpServers: {}`; category ordering documented in `CONNECTORS.md` (Tasks 25–26)
- [ ] 12. Each `SKILL.md` has `bindings:` frontmatter + `## Resolution` section (Tasks 21–24)
- [ ] 13. Verification appendix written in design doc (already complete — pre-existing in spec §14)

## Self-review notes

This plan was self-reviewed against the spec immediately after writing:

**Spec coverage**: every numbered acceptance criterion in §12 maps to at least one task above. Criterion 13 is pre-existing (the spec itself contains §14, the verification appendix); no implementation task needed.

**Placeholder scan**: no TODO / TBD / FIXME / "implement later" markers in any task.

**Type consistency**: `Severity` enum, `ValidatorResult` dataclass, and `REGISTRY` list use consistent names across Tasks 10, 11–17, and 18. The `make_registry_entry(path)` factory pattern is used consistently for validators that need a reference path; validators that don't (`evidence_label_coverage`, `bibliography_integrity`, `template_conformance`) are registered as bare callables.

**Out-of-scope confirmation**: Tier-2 (Semantic Scholar + PubMed wiring + paradigm-fit validator), Tier-3 (cert-body adapters), and Tier-4 (clinical guidelines) are not implemented in this plan. References to those tiers in skill files and CONNECTORS.md are descriptive ("Tier-2 wires...") and do not require Tier-2+ work to land for Tier-1a to be complete.

**Implementation note acknowledged**: Task 15 (evidence-label-coverage) names the spec's flagged concern that "reliable identification of claim sentences vs. transitional/summary/framing sentences is non-trivial." The Tier-1a heuristic — sentence contains citation marker + outside Limits/Gaps/Sources sections — is conservative; refining it is explicitly Tier-N work.
