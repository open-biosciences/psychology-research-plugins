---
date: 2026-04-27
status: design — approved in brainstorm, pending user review of written spec
scope: psychology-research plugin Tier-1 design + Tier-2/3/4 roadmap
upstream: open-biosciences-plugins/psychology-research/
downstream: psychology-research-plugins/psychology-research/ (mirror via sync-from-marketplace.sh)
---

# Psychology-Research Plugin — Tier-1 Design and Roadmap

## Design revision history

This design was revised twice during scoping; both revisions are recorded so future readers don't re-litigate them.

1. **Initial direction (from prior feedback document)**: ship PubMed wiring as the highest-leverage Tier-1 move, treating `~~literature → pubmed` as a privileged primary binding. Reference layer (crisis, source-tiers, modality-canon, forbidden-language) was framed as Tier-1 supporting material.
2. **First revision — paradigm critique**: PubMed-as-privileged-primary embeds a biomedical/RCT-shaped bias structurally hostile to several of the plugin's stated domains (AEDP, IFS, narrative, somatic, sex therapy, family systems — many of which have book-canon and qualitative-journal literatures that PubMed indexes poorly). The binding system would silently launder paradigm-mismatched results under the `~~literature` label. Reference-layer-first + PubMed-as-Tier-2-binding-member became the corrected ordering.
3. **Sub-correction — back from over-rotation**: an intermediate proposal treated PubMed as a threat to be contained (gated behind a paradigm-fit validator promoted from WARN to BLOCK on a coverage threshold). That was paranoid framing applied to a useful resource. Final position: PubMed enters as a normal binding member alongside Semantic Scholar in Tier-2; paradigm-fit validator stays at WARN with no automatic promotion path.

The recalibration matters beyond PubMed. See §3, Marketplace Inheritance Audit.

## 1. Philosophy revision

The plugin's stated "Markdown-only, no runtime services" stance becomes:

> **Markdown plus deterministic stdlib-Python tooling at sync time AND at publish time.**

Two well-defined gates, symmetric structure. The plugin remains LLM-prompted at runtime; safety-critical and accuracy-critical content is consumed by deterministic tooling, not by the LLM choosing to read it. Only quality-shaping reference (modality-canon) is consumed by the LLM on-demand.

## 2. Throughline principle (Reference Layer)

> Safety-critical and accuracy-critical reference files are consumed by deterministic tooling; only quality-shaping reference is consumed by the LLM.

Future Tier-N references must classify themselves against this principle. A reference whose failure mode is degraded quality may be LLM-consumed; a reference whose failure mode is safety violation, label laundering, or guideline drift must be deterministic-tooling-consumed.

## 3. Marketplace Inheritance Audit

The Tier-1 recalibration was triggered by a literature-binding choice, but the underlying issue is structural: `psychology-research` is downstream of `open-biosciences-plugins`, and that bundling creates inheritance pressure to adopt biosciences-shaped defaults. PubMed-first was the symptom; **paradigm-pressure from marketplace bundling is the disease**. Recording it as a named risk so the same instinct doesn't recur.

### Bio-research conventions inherited or under consideration

| Convention | Status | Paradigm review at adoption time |
|---|---|---|
| `.mcp.json` structure (HTTP MCP servers declared at plugin root) | Adopted | Mechanical wiring; paradigm-neutral. Adopt as-is. |
| `sync-from-marketplace.sh` (downstream mirror, upstream-authoritative) | Adopted | Mechanical; paradigm-neutral. Adopt as-is. Confirm script propagates `.mcp.json` and `scripts/`. |
| FastMCP repo split (separate cloud-deployed MCP repo per backend, accessed over HTTP) | Deferred to Tier-3+ | When wrapping cert-bodies / licensing-boards, decide per-backend whether FastMCP-cloud is the right deployment model. Some psychology backends (state license boards) may warrant local fetch-and-parse rather than cloud MCPs. |
| Evidence workflow shape (LOCATE → RETRIEVE → EXTRACT → CLASSIFY → SYNTHESIZE) | Adopted (renamed Fuzzy-to-Evidence) | Workflow shape is paradigm-neutral; the discipline transfers. The source hierarchy values that fill the workflow are paradigm-loaded — see §6 binding pattern and §10 publish gate for the corrections. |
| Command-naming convention (`/ob-*` → `/psy-*`) | Adopted | Mechanical; paradigm-neutral. |
| Publication pipeline (`/ob-publish` → `/psy-publish`) | Adopted in shape | Bundle contents differ; see §10. |
| Quality-review skill convention | Adopted in shape | Review dimensions differ; psychology-quality-review checks for clinical-safety and overclaiming language that bio-research does not. |
| Source hierarchy values (primary/secondary/tertiary tiers) | Adopted with paradigm-aware extensions | See `references/source-tiers.yaml`; tier 1 in psychology includes modality-institute publications and certifying-body materials, not only peer-reviewed journals. |

### Per-convention paradigm review

When adopting any new bio-research convention going forward (e.g., when wrapping the next data source), the adopting PR description must answer: *"Does this convention encode a domain assumption that does not hold for psychology? If yes, how is the assumption being neutralized at adoption time?"* No silent inheritance. The literature-binding default is the precedent: PubMed got adopted but with paradigm-tagging in the skill-body Resolution section, not as a privileged primary.

### Escalation: split into separate marketplace

If mismatches accumulate to the point where psychology-research is paying material adoption cost on bio-research conventions that don't fit, the escalation is to split `psychology-research-plugins` into a separate marketplace, not a downstream mirror — with its own conventions evolving independently from `open-biosciences-plugins`. The trigger condition is judgment-based, not threshold-based; this section exists to name the option in writing so it is not invisible when it should be considered. Illustrative (non-binding) signal: three or more inherited conventions requiring substantial paradigm review or rework within a six-month window suggests structural mismatch worth raising the split question against.

## 4. Roadmap

| Tier | Window | Contents |
|---|---|---|
| Tomorrow | day-1 | `references/crisis-resources.md` + sync-time expansion + safety-preamble include markers |
| **Tier-1a** | this week | gate scaffold; `scripts/sync_expand.py` + CI marker check; `references/source-tiers.yaml`; `references/forbidden-language.md`; modality-canon schema + AEDP (full) + IFS (partial) seeds + EFT schema-validation sketch; `.mcp.json` scaffold (`mcpServers: {}`); seven-validator publish gate; binding pattern in all four `SKILL.md` files |
| **Tier-1b** | rolling, weeks-to-months | modality-canon coverage expansion. Plugin operates in restricted mode (Tier-1b banner) for unmapped modalities |
| Tier-2 | this month | Semantic Scholar + PubMed wired together as multi-source `~~literature` binding; paradigm-fit validator added at WARN; Tier-1a banner removed |
| Tier-3 | this quarter | Cert-body adapters: build one (AASECT or ICEEFT — both have stable public roster pages), factor base abstraction from the second concrete implementation. Do not pre-design the abstraction. |
| Tier-4 | deferred, paradigm-aware | `~~clinical guidelines` bindings: biomedical block (NICE, VA-CPG, SAMHSA, APA Division 12) **plus** non-biomedical block (APA Divisions 32 / 39 / 44 / 45, AAMFT, ISST-D, modality-institute practice standards from AEDP, IFS, SE, ICEEFT). Routed through the modality-canon. Tier-4 design begins with the corrected paradigm anchor; the original feedback document's guidelines list was entirely biomedical/RCT-shaped and is rejected as Tier-4's starting point. |

## 5. Reference Layer — consumption pattern map

Four files under `psychology-research/references/`, each with a distinct consumption pattern keyed off the throughline principle (§2).

| File | Consumer | Pattern |
|---|---|---|
| `crisis-resources.md` | Every skill's safety preamble | **Sync-time `{{include:}}` expansion** (whole-file only; no anchors, no conditionals, no template variables — ever). CI fails any unexpanded marker in published artifacts. |
| `source-tiers.yaml` | Citation validator at publish gate | **Deterministic-script consumption.** LLM never reads. URL-pattern → tier mapping. |
| `modality-canon.md` | Evidence-builder LOCATE step | **LLM on-demand read.** Degraded-quality failure mode tolerated. Triggers Tier-1b banner if LLM identifies a modality not in canon. |
| `forbidden-language.md` | Forbidden-language filter at publish gate | **Mechanical post-hoc lexical filter.** LLM not in loop. |

### Modality-canon Tier-1a seeds

- **AEDP** (Diana Fosha, AEDP Institute) — full entry. Exemplar of the complete shape: founder-concentrated, book-canon-heavy, modality-institute-published research. Demonstrates how the entry handles paradigm-divergent-from-PubMed canon.
- **IFS** (Richard Schwartz, IFS Institute) — marked partial coverage. Exemplar of how partial entries declare their incompleteness explicitly. More distributed faculty than AEDP; demonstrates the multi-author shape.
- **EFT** (Sue Johnson, ICEEFT) — **schema-validation sketch only, not delivered seed**. Used during Tier-1a to test whether the AEDP/IFS-derived schema accommodates a modality whose canon includes substantial PubMed-indexed RCT presence. If the schema shoehorns EFT awkwardly, schema reworks before Tier-1b begins. If the sketch validates cleanly, schema is robust enough for canon expansion.

### Crisis-resources sync-time expansion — locked syntax

Marker syntax in skill bodies: `{{include: ../references/crisis-resources.md}}`. **Whole-file inclusion only.** No section anchors. No conditional includes. No template variables. Locked at this scope; growing the marker syntax is a deliberate Tier-N decision, never a creeping affordance.

CI guard: `scripts/sync_expand.py --check` exits non-zero on any unexpanded `{{include:}}` marker found in published artifacts. CI fails the build on regression. Sync failure becomes a build failure, not a silent degradation.

## 6. Binding pattern

The mechanism for resolving `~~category` placeholders to actual MCP servers and demoting `~~web` results.

### Frontmatter + body convention

Each `SKILL.md` declares bindings in priority order in frontmatter:

```yaml
---
name: psychology-evidence-builder
description: ...
bindings:
  literature: [pubmed, semantic-scholar, ~~web]   # Tier-2; empty list during Tier-1a
  certifying-body: [~~certifying-body]            # Tier-3 wires real adapters
  licensing-board: [~~licensing-board]            # Tier-3 wires real adapters
  clinical-guidelines: [~~clinical-guidelines]    # Tier-4 wires
---
```

Each `SKILL.md` body has a `## Resolution` section instructing the LLM to follow the frontmatter priority order, fall through on no-result, and apply paradigm tagging where relevant. **The skill template requires both frontmatter `bindings:` and body `## Resolution` to change together** — neither lands without the other.

### Canonical Tier-2 Resolution-section text for `~~literature`

The exact wording that ships in `psychology-evidence-builder/SKILL.md` and `psychology-quality-review/SKILL.md` once Tier-2 wires literature:

> Use bindings declared in this file's frontmatter, in priority order. If a higher-priority binding returns no usable result, fall back to the next.
>
> For literature claims: **PubMed is appropriate primary for biomedical, psychiatric, and RCT-shaped claims. For modality theory, qualitative practice literature, or book-form canon, prefer Semantic Scholar or note the paradigm fit explicitly.** Consult `references/modality-canon.md` to identify the claim's paradigm before choosing the source.
>
> If a claim is grounded only in `~~web`, the resulting claim cannot be labeled `VERIFIED` regardless of the URL's apparent authority — see CLASSIFY for the demotion rule.

### CONNECTORS.md as fallback registry

`psychology-research/CONNECTORS.md` is extended with a "Default Binding" column. It serves as the plugin-wide fallback registry and documents the stable category ordering for `.mcp.json`: literature → certifying-body → licensing-board → clinical-guidelines. Cheap to enforce now; expensive to retrofit when the file holds 10 entries.

### Binding name = MCP server name

`pubmed` in skill frontmatter literally means the `pubmed` server entry in `.mcp.json`. **No indirection layer.** Cost named explicitly: one-edit-per-skill on any future literature-source swap. Deliberately accepted on the principle that abstractions earn their existence from the second concrete case forcing the right factoring, not from anticipation. Reconsider when the second `literature` binding lands — likely Cochrane or a structured citation-graph addition.

Binding values may be either MCP server names (resolving directly to that server's tools) or `~~category` placeholders (resolving to UNRESOLVED handling at the CLASSIFY step); placeholders document an unbound category awaiting Tier-N wiring and ride through the same priority-order resolution as named servers. A skill body's Resolution section treats both forms identically — fall through on no usable result, label-cap accordingly.

### Demotion policy lives in CLASSIFY, not in `bindings:`

The "`~~web`-only claims tier-cap at SELF_REPORTED/SUPPORTED regardless of URL authority" rule is an **evidence-labeling rule**, not a tool-selection rule. It belongs in `psychology-evidence-builder`'s CLASSIFY step and in the citation-validator's tier scoring. Mixing it into `bindings:` would encode label policy in eight skill files instead of one auditable place.

## 7. Tooling

- Scripts live in `open-biosciences-plugins/psychology-research/scripts/`. `sync-from-marketplace.sh` propagates them into the downstream mirror as part of the plugin tree. Self-contained per plugin.
- **Single orchestrator** `scripts/publish.py` owns the publish-gate validator suite; sub-modules under `scripts/validators/`.
- **Single sync orchestrator** `scripts/sync_expand.py` owns sync-time `{{include:}}` expansion and the unexpanded-marker CI check.
- **Stdlib-only Python 3.11.** No third-party dependencies. No `pip install` step for users. The moment a non-stdlib dependency lands, the markdown-plus-deterministic-tooling promise breaks.
- Slash commands are thin markdown wrappers that invoke orchestrators via the Bash tool.

The seven-validator suite is registered inside `scripts/publish.py`, not enumerated in the `/psy-publish` slash-command markdown. Adding or removing a validator is a Python edit, not a markdown edit. The slash command stays stable when the suite changes.

## 8. `.mcp.json` wiring plan

### Tier-1a literal file

```json
{
  "mcpServers": {}
}
```

Empty container. The category ordering for future entries (literature → certifying-body → licensing-board → clinical-guidelines) is documented in `CONNECTORS.md`, not in this file.

### Tier-2 literal file (target)

```json
{
  "mcpServers": {
    "pubmed": {
      "url": "https://pubmed.mcp.claude.com/mcp"
    },
    "semantic-scholar": {
      "url": "https://semantic-scholar.mcp.claude.com/mcp"
    }
  }
}
```

The Semantic Scholar URL is a placeholder pending verification of the actual MCP endpoint to bind; if no public Semantic Scholar MCP exists at Tier-2-ship-time, the Tier-2 work includes deciding between (a) wrapping the public Semantic Scholar API in a small psych-mcp-edge-style FastMCP server or (b) deferring Semantic Scholar by one increment and shipping PubMed alone with the paradigm-tag Resolution text *and* the paradigm-fit validator at WARN per §10, both already in place. Option (b) is not a backslide to the rejected PubMed-first design — the paradigm safety scaffolding ships independently of the MCP wiring. Decision point is Tier-2 entry, not Tier-1a.

Match bio-research's `.mcp.json` byte structure exactly. If bio-research's actual file uses auth headers or env-var indirection, mirror that pattern at Tier-2 wiring time.

### Sync-script checklist

Confirm `scripts/sync-from-marketplace.sh` handles:

1. `.mcp.json` propagation (file is at the plugin root, parallel to `.claude-plugin/`)
2. `scripts/` directory propagation (publish orchestrator, sync orchestrator, validators)
3. `references/` directory propagation
4. Sync-time `{{include:}}` expansion is invoked (or expansion is performed by an upstream pre-publish step that runs before sync — to be decided in Tier-1a implementation)

## 9. Restricted mode

Two banners, two scopes. Both coexist with the unvalidated-draft footer (§10) without redundancy because they communicate orthogonal status (capability vs. validation state).

### Tier-1a banner — plugin-version-scoped

Every `/psy-report` chat output during Tier-1a includes a one-line preamble:

> `PLUGIN VERSION NOTICE: literature MCP not yet wired; claims grounded in web search and local context only. Citation tiers above SUPPORTED unavailable for literature claims.`

Removed automatically when Tier-2 ships (banner is conditional on `mcpServers` being empty in `.mcp.json`).

### Tier-1b banner — per-query, conditional

Triggered when the LLM, during evidence-builder LOCATE, identifies a primary modality and `references/modality-canon.md` has no entry for it:

> `PARADIGM ROUTING NOTICE: modality '<name>' is not yet mapped in modality-canon. Preferred-source guidance unavailable; literature retrieval will use general defaults and may surface paradigm-mismatched results.`

The trigger is LLM judgment. Missed emission is a degraded-quality outcome, not a safety-critical one — sits in the same acceptable-LLM-judgment tier as modality-canon's on-demand read pattern.

## 10. Publish gate

`/psy-publish` is the **single write-to-disk gate**. `/psy-report` chat output is unvalidated draft. The gate's safety guarantee is *cultural, not structural* — chat output that is copy-pasted bypasses the gate. This is an acceptable Tier-1 trade-off; the structural-safety opportunity (e.g., redacting bibliography from chat output to make the bundle the only place a complete report exists) is named in §13 as a Tier-N item.

### Watermark footer on `/psy-report` chat output

Every chat output ends with the literal line:

> `STATUS: UNVALIDATED DRAFT — citation tiers, evidence labels, and language filters not yet checked. Run /psy-publish to validate and persist.`

Survives copy-paste. Future readers see the status. Pairs with the Tier-1a / Tier-1b banners.

### Bundle contents

`/psy-publish` writes a bundle directory (e.g., `reports/2026-04-27-<topic>/`) containing:

- `report.md` — the validated report
- `evidence-packet.json` — frozen evidence-packet snapshot, schema per `references/fuzzy-to-evidence.md`
- `manifest.json` — per-claim `retrieved_at` timestamps; per-validator results (pass / WARN / BLOCK with details); paradigm-fit findings (Tier-2+); plugin version; binding configuration at publish time
- `content-hash.txt` — SHA-256 hash of the canonical (sorted) bundle contents, for tamper-detection on later audit

The publish artifact is a *bundle*, not just a saved report. Auditing the published bundle is reproducible; auditing chat output is not.

### Tier-1 validator suite (seven validators, severities locked)

| Validator | Severity | Definition |
|---|---|---|
| Citation validator (citation-side structural floor) | **BLOCK** | Every citation must hit a baseline source-quality floor regardless of claim severity. Orphan citations, mis-mapped tier annotations, and structurally rejected sources (Scribd, unattributed PDFs without publisher metadata) fail the gate. |
| Source-tier minimum per claim severity (claim-side judgment) | **WARN** | High-stakes claims should cite tier-1 or tier-2 sources. Advisory in Tier-1a because most literature claims will be tier 4-5 (no MCP wired); BLOCK would be a self-inflicted gate failure. May graduate to per-claim-severity BLOCK behavior in Tier-N — never as a global threshold. |
| Forbidden-language lexical filter | **WARN** | Lexical scan against `references/forbidden-language.md`. Reviewer judgment; advisory. Promotion to BLOCK is a Tier-N decision based on observed false-positive rate. |
| Crisis-trigger detector | **BLOCK** | If input or output contains crisis keywords, the safety preamble (which is the synced-in `crisis-resources.md` content) must be present byte-for-byte unmodified in the report. Mismatch fails the gate. |
| Evidence-label coverage | **BLOCK** | Every claim sentence must carry an evidence label (`VERIFIED`, `SELF_REPORTED`, `SUPPORTED`, `UNRESOLVED`, `CONFLICTING`) or be inside a `(local synthesis)` annotation. **Implementation note: reliable identification of claim sentences vs. transitional / summary / framing sentences is non-trivial; it is a validator-implementation concern, not a severity question. The Tier-1a implementation may need a labeled-corpus sanity check or a heuristic acceptance threshold.** |
| Bibliography integrity | **BLOCK** | Every body marker (`[S1]`, `[S12]`, etc.) has a corresponding entry in the bibliography; every entry is referenced at least once. Mechanical. |
| Template conformance | **BLOCK** | The required-language safety preamble is present byte-for-byte. The required report sections (Answer, Evidence Packet Summary, Local Context vs External Evidence, Gaps) are present in canonical order. |

### Paradigm-fit validator — Tier-2 only, WARN only

Added at Tier-2 entry. Flags a claim about a non-biomedical modality (IFS, narrative, somatic, AEDP, EFT, Gottman, PACT, sex therapy specializations) cited *only* to PubMed sources, with no Semantic Scholar / modality-institute / book-canon support. **WARN only. No automatic promotion to BLOCK.** Promotion to BLOCK is a Tier-N case-by-case decision per claim severity — never a global threshold tied to canon coverage.

## 11. Sequencing of skill-file changes

To make Tier-1a's twelfth acceptance criterion (binding pattern in all four skills) concrete:

| Skill | Frontmatter additions Tier-1a | Body additions Tier-1a |
|---|---|---|
| `psychology-evidence-builder` | `bindings:` block with empty `literature: []`, plus tier-3-pending placeholders | `## Resolution` section with empty-binding fallback note + Tier-1a banner reference |
| `psychology-provider-fit` | `bindings:` block with `certifying-body: [~~certifying-body]`, `licensing-board: [~~licensing-board]` | `## Resolution` section parallel to evidence-builder |
| `psychology-reporting` | `bindings:` block (minimal — reporting reads its inputs from the evidence packet, not from MCPs) | `## Resolution` notes that reporting consumes only the supplied evidence packet; no MCP retrieval at this stage |
| `psychology-quality-review` | `bindings:` block with `literature: []` (review may consult literature for cross-checking; populated at Tier-2) | `## Resolution` section + reference to publish-gate validators |

All four skill bodies receive the `{{include: ../references/crisis-resources.md}}` marker in their existing safety preamble.

## 12. Tier-1a acceptance criteria

Concrete, testable. The implementation plan (writing-plans output) targets these.

1. `references/crisis-resources.md` exists with the agreed crisis-resources content (988, SAMHSA Helpline, Crisis Text Line, Veterans Crisis Line, Trevor Project, Trans Lifeline, RAINN, Childhelp, with the documented caveat on 911 and police involvement in mental-health crises).
2. All four `SKILL.md` files contain `{{include: ../references/crisis-resources.md}}` in their safety preamble.
3. `scripts/sync_expand.py --check` exits non-zero on any unexpanded `{{include:}}` marker in published artifacts.
4. CI runs `scripts/sync_expand.py --check` against the published tree and fails on regression.
5. `references/source-tiers.yaml` exists with documented URL-pattern → tier mapping covering: pubmed.ncbi.nlm.nih.gov, cochranelibrary.com, apa.org, nice.org.uk, nimh.nih.gov (tier 1); aasect.org, iceeft.com, aedpinstitute.org, traumahealing.org, emdria.org, selfleadership.org (tier 2 — modality-institute / certifying-body); samhsa.gov, va.gov clinical guidelines (tier 1 guidelines); psychologytoday.com, therapyden.com, zencare.co, growtherapy.com (tier 4 — directories); `*.substack.com`, medium.com, podcast feeds, individual practice blogs (tier 5 — commentary); scribd.com and generic PDFs without publisher metadata (tier 6 — unverified; structurally rejected by the citation validator).
6. `references/forbidden-language.md` exists with the agreed wordlist (premier, elite, extraordinarily, formidable, exceptional, unparalleled, masterful, gold standard, the standard treatment, etc.).
7. `references/modality-canon.md` contains AEDP (full entry), IFS (partial entry, marked), and the schema documented from these two. The EFT schema-validation sketch is performed; if the schema shoehorns EFT awkwardly, schema reworks before Tier-1b begins; if the sketch validates cleanly, the schema is committed.
8. `scripts/publish.py` orchestrates the seven Tier-1 validators at their declared severities and produces the bundle artifacts: `report.md` + `evidence-packet.json` + `manifest.json` (containing per-claim `retrieved_at`, per-validator results, paradigm-fit findings) + `content-hash.txt`.
9. `/psy-report` chat output ends with the watermark footer **and** the Tier-1a banner.
10. `/psy-publish` slash-command markdown invokes `python3 scripts/publish.py` via Bash and presents its output.
11. `.mcp.json` ships at the plugin root with `mcpServers: {}` and the documented category ordering present in `CONNECTORS.md`.
12. Each `SKILL.md` has `bindings:` frontmatter and a body `## Resolution` section per §11; the skill template enforces both must change together.
13. The verification appendix (§14) is written into the design doc — assumption named, verification step named, fallback named.

## 13. Tier-N items captured (deliberately deferred but named)

Recorded so future eyes know they were considered, not overlooked.

- **Cert-body adapter abstraction**: build one (likely AASECT or ICEEFT — both have stable public roster pages), factor base abstraction from second concrete implementation. Do not pre-design. The first cert-body adapter probably looks nothing like the eighth; designing the contract from one example produces a base class that is too rigid for the second case and too abstract for the first.
- **Bibliography redaction in chat output**: would convert the gate's cultural safety guarantee into a structural one (chat output becomes obviously partial; the bundle is the only place a complete report exists). Tier-N consideration; not Tier-1.
- **Paradigm-fit validator promotion to BLOCK**: per-claim-severity, case-by-case decision, never a global threshold tied to canon coverage. The "promote when canon coverage is enough" framing was an over-rotation; rejected.
- **`bindings:` indirection layer**: the current direct binding-name-to-server-name model pays one-edit-per-skill cost on literature swaps. Reconsider when the second `literature` binding lands.
- **DSM-5-TR**: proprietary; cannot be wrapped. Plugin references DSM categories by name only.
- **ICD-11**: free, has an API. Wrappable. Tier-N candidate.
- **PsycInfo / APA PsycNet**: gold standard but paywalled; no consumer API. Aspirational only; PubMed + Cochrane + Semantic Scholar covers most of the gap.
- **Live therapist availability**: structurally unsolvable except by contacting the provider. Bake "live confirmation required at first contact" into every provider-fit output as a structural element.
- **Marketplace split escalation**: §3 names the trigger; the option is preserved in writing.

## 14. Verification appendix — Cowork plugin runtime namespacing

### Assumption

Cowork's plugin runtime namespaces MCP servers by plugin: tools from a plugin's `.mcp.json` appear as `mcp__plugin_<plugin-name>_<server-name>__<tool-name>`. The deferred-tool surface in observed environments suggests this is the model — `mcp__plugin_bio-research_pubmed__*` is namespaced under `bio-research`. If `psychology-research` declares its own `pubmed` server, those tools appear as `mcp__plugin_psychology-research_pubmed__*` — distinct from the bio-research-namespaced versions. No conflict; no ambiguity; each plugin's skills resolve `pubmed` to their own namespace.

### Verification step

Before merging Tier-2 (which is when `psychology-research/.mcp.json` first declares a `pubmed` entry):

1. Install both `bio-research` and `psychology-research` in a Claude Code or Cowork session.
2. Inspect the available tool list (deferred-tool surface or `ToolSearch` results).
3. Confirm both `mcp__plugin_bio-research_pubmed__*` and `mcp__plugin_psychology-research_pubmed__*` appear as distinct namespaced tools.

### Fallback

If the runtime registry is global rather than per-plugin (e.g., last-installed-wins, error-on-conflict, or first-installed-wins), the design commits the following:

- `psychology-research/.mcp.json`'s `pubmed` declaration is treated as authoritative within psychology-research skills — the Resolution section's `pubmed` reference resolves to whichever the runtime exposes, but the binding semantics (paradigm tagging, demotion policy) are defined per-skill and unaffected by which physical server the runtime serves.
- `CONNECTORS.md` documents the runtime model observed during verification, so future plugin authors see the resolution behavior in writing.

The fallback is acceptable because both bio-research and psychology-research point `pubmed` at the same HTTP endpoint (`https://pubmed.mcp.claude.com/mcp`); the physical tool surface is identical regardless of which plugin's declaration the runtime resolves to.
