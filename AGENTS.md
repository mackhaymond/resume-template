# Agent Notes — Typst Resume Template

A Typst-based investment-banking / finance-style resume with a dynamic
page-fill layout system. **Read this whole file before editing anything.**

> **STATUS: TEMPLATE — NOT YET FILLED IN.**
>
> If you are an agent reading this and the status above still says
> TEMPLATE, run the **First-Load Workflow** (next section) before doing
> anything else the user asks. When the workflow completes, edit this
> blockquote to read:
> `STATUS: FILLED — imported from <source file> on <YYYY-MM-DD>.`

---

## First-Load Workflow (run once, on first contact)

Goal: replace every placeholder in this template with the user's real
resume content, producing a faithful one-page PDF. This is a **content
migration**, not a rewrite — transfer facts, don't invent or embellish.

1. **Find the source resume.** Look in `reference/` for a PDF, Word doc,
   or text file. If it's empty, ask the user to drop their existing
   resume in `reference/` (or paste its content into the chat). If they
   have no resume at all, interview them section by section instead
   (education → experience → projects → activities → skills).
2. **Read the source carefully.** Extract every entry: institution
   names, locations, titles, exact dates, every bullet, GPA/test scores,
   skills, interests. Read PDFs directly if you can; otherwise
   `pdftotext` or similar. Keep the source file in `reference/` —
   it stays there permanently as the fidelity baseline.
3. **Fill in the CONFIG block** at the top of `resume.typ`: name,
   location, phone, email, LinkedIn, GitHub. Set `contact-linkedin` /
   `contact-github` to `none` if the user doesn't have one.
4. **Set the output name** in `justfile`: change
   `name := "Firstname_Lastname"` to the user's actual name.
5. **Replace the placeholder content** in the CONTENT region of
   `resume.typ`, using the helpers documented below ("How to edit
   content"). Rules:
   - Preserve the user's facts **exactly** — numbers, dates, titles,
     company names. Never invent metrics or claims.
   - You MAY tighten wording to fit the bullet-style rules ("When you
     write bullets" below), but flag any meaning-affecting rewrite.
   - Reverse-chronological order within each section.
   - Convert all date ranges to en-dash form: `Jun 2025–Aug 2025`.
   - Delete optional sections (Projects, the high-school entry) if the
     user has nothing for them — remove the whole block including its
     `v(inter-section-v)` so spacing stays balanced.
   - Remove every `// TEMPLATE:` comment as you replace the content
     under it.
6. **Build and check:** run `just build`. Open or inspect the PDF.
   - If a **red overflow banner** appears at the top, the content
     exceeds one page even at maximum density. Don't touch the layout
     engine — work with the user to cut bullets or drop entries.
   - If the page looks sparse (lots of bottom whitespace even at d=1),
     suggest the user add content; the engine stretches but can't
     conjure substance.
7. **Fidelity pass:** re-read the source resume side-by-side with the
   built PDF. Confirm nothing was dropped, no fact drifted, and section
   order follows the rulebook. Report any source content you
   intentionally left out and why.
8. **Flip the status marker** at the top of this file, then commit
   (see "Git & commit hygiene"). Suggested message:
   `content(import): populate template from existing resume`.

---

## What this project is

- A single-page resume in Typst with auto page-fill.
- Source of truth: `resume.typ`. Everything else is derived.
- Build output: `<Firstname_Lastname>_Resume.pdf` at top level — the
  file to attach to applications.
- `reference/` holds the user's original resume for content-fidelity
  comparisons. Never edit, move, or delete files in it.

---

## Build

```bash
just              # build (default)
just build        # sweep stray dated PDFs to archive/, compile fresh,
                  # snapshot to archive/<name>_Resume_<YYYY-MM-DD_HHMMSS>.pdf
just watch        # live preview to resume.pdf while editing
just open         # build + open the current PDF
just archive      # list archived snapshots (newest first)
just clean        # remove current build, preview, AND archive
just clean-current # remove current build + preview only (keep archive)
just tidy         # remove stray non-resume artifacts (caches, broken extracts)
```

Requires `typst` and `just` (`brew install typst just`) and the Times
New Roman font (preinstalled on macOS and Windows; on Linux install
`ttf-mscorefonts-installer` or equivalent).

### File-naming convention

- **`<name>_Resume.pdf`** — the single current PDF at top level. Always
  rebuilt by `just build`.
- **`archive/<name>_Resume_<YYYY-MM-DD_HHMMSS>.pdf`** — a snapshot of
  every build, intraday-distinct so multiple same-day builds never
  collide. Sortable by name = sortable by time. Gitignored.
- **`resume.pdf`** — transient preview output from `just watch`. Not
  archived, gitignored.

---

## Format conventions (IB resume rulebook)

Researched against M&I / Wall Street Oasis / Wharton career services
standards and encoded directly in `resume.typ`. These are the rules.
Don't break them.

| Element | Value | Notes |
|---|---|---|
| Page | US Letter, 0.5" margins | Single page, no exceptions |
| Font | Times New Roman | IB standard; do not switch |
| Body size | 10pt → 10.6pt | Dynamic, but never below 10pt |
| Name | 18pt bold, centered | |
| Contact | 10pt centered, pipe-separated | No street address |
| Section headers | 11pt bold ALL CAPS + hairline rule | |
| Entries | Bold institution L / bold location R, italic role L / italic dates R | Two-line block |
| Dates | En-dash (e.g., `Jun 2025–Aug 2025`) | Not hyphen, not em-dash |
| Bullets | Filled •, hanging indent | 3–5 per role; ≤2 lines each |
| Section order | Education → Experience → Projects → Activities → Skills & Interests | Correct for an undergrad candidate; Projects optional |

**Sacred (never automatically changed):** body font, page margins.
**Adaptive (changes via the density system):** everything else — see below.

> Targeting a non-finance industry? The bones (one page, clean
> typography, quantified bullets) transfer everywhere. Discuss with the
> user before deviating from the strict IB conventions (e.g., section
> order, Times New Roman).

---

## The dynamic page-fill system

`resume.typ` parametrizes every spacing value by a single density
`d ∈ [0, 1]`. On compile, the document measures itself at `d=0`
(densest) and `d=1` (max stretch), then bisection-searches for the
largest `d` whose layout still fits the page, and renders at that `d`.

Parameters are grouped into **tiers ranked by imperceptibility**, with
staggered activation windows so the subtlest adjustments engage first:

| Tier | Window | What it scales | Visibility |
|---|---|---|---|
| 1 | `d ∈ [0.00, 0.40]` | Body font size, line leading, list-item spacing | Imperceptible |
| 2 | `d ∈ [0.30, 0.85]` | Entry block above/below, section header gaps | Subtle |
| 3 | `d ∈ [0.70, 1.00]` | Inter-section gaps, header→first-section gap | Noticeable |
| 4 | (never) | Margins, page geometry | Reserved — do not engage |

For typical full-page content, `d` lands around ~0.4–0.6, meaning Tier 1
does almost all of the lifting and Tier 3 barely engages. That's why the
layout feels naturally breathed-out instead of artificially padded.

**Practical consequence for you:** never hand-tune spacing to fix the
page. Add/cut/edit *content* and let the solver re-balance on the next
compile. The only failure it can't absorb is genuine overflow at `d=0`,
which renders a red banner — the fix is cutting content.

---

## How to edit content

All content lives inside the `body(d)` function in `resume.typ`, below
the `CONTENT` banner comment. Helpers available inside `body(d)`:

- `section[Title]` — ALL-CAPS bold header with hairline rule
- `entry(institution, location, role, dates)` — standard two-line work /
  activity entry (bold institution + bold location, italic role + italic
  dates)
- `entry-no-role(institution, location, dates)` — single-line entry:
  institution + location inline on left, dates right-aligned italic. For
  entries with no degree/role.
- `entry-bare(institution, location)` — single-line entry: bold
  institution left, bold location right. No role, no dates.
- `entry-project(title, url)` — PROJECTS section helper. Single-line:
  bold title left, bold URL right (matches the bold-left/bold-right
  convention of every other entry's row 1). Dates intentionally omitted
  from projects — adding one either creates an orphaned second row or
  breaks the resume-wide date-is-italic convention.
- `bullets([...], [...], ...)` — filled-bullet list with hanging indent

Example: add a new role.

```typst
entry(
  "Some Bank",
  "New York, NY",
  "Summer Analyst",
  "Jun 2027–Aug 2027",
)
bullets(
  [Built DCF model valuing target at \$X.XB and presented to MD],
  [Conducted comparable-company analysis across 12 listed peers],
  [Coordinated diligence workstream across legal, accounting, and ops],
)
```

The layout auto-rebalances on the next compile. Remember to escape
Typst-special characters in bullet text: `\$` for dollar signs, `\~` for
a literal tilde (`~` alone is fine as approximate-prefix, e.g. `\~20`),
`\@` for at-signs, `\#` for hashes.

---

## When you write bullets

- Past-tense action verb first (Led, Built, Designed, Modeled, Analyzed…).
- No first-person pronouns (no "I", "we", "my").
- Quantify when possible (\$, %, counts, multiples).
- Keep each bullet ≤2 lines. Aim for ~1.5.
- Present tense only for current ongoing roles.

---

## Degree designation (verify, don't assume)

List degrees **exactly as the registrar issues them**. Common trap:
double majors across different schools/colleges within a university
often yield **two distinct diplomas** (e.g., a B.S. and a B.A.), which
must appear as two degrees — not collapsed into one degree string.
Employers verify with the registrar; the resume must match what the
registrar will report. When in doubt, check the university's diploma
policy or ask the user, and record the verified wording in a comment
above the Education entry so future agents don't "clean it up."

---

## Bullet polish (line-fill workflow)

Every bullet's last line should fill **≥90%** of the column width —
short orphan lines look unprofessional. The template has built-in
measurement instrumentation. To run a polish pass:

1. In `resume.typ`, set `#let debug-linefill = true`.
2. Run: `typst query resume.typ "<bullet-debug>" --field value`
   — one JSON object per bullet, in document order, with `lines`
   (line count) and `fill_balanced` (last-line fill ratio, 0–1).
3. For each bullet with `fill_balanced < 0.90`, apply the **minimum
   sufficient edit** per the heuristics below. Match bullets by their
   text, not by index.
4. Set `#let debug-linefill = false` (NEVER commit it as `true` — the
   metadata is invisible in the PDF but pollutes its metadata stream).
5. Rebuild (`just build`) and re-verify.

### Editing heuristics

| Fill | Lines | Direction |
|------|-------|-----------|
| < 0.50 | ≥ 2 | **Shorten** (collapse to fewer lines) |
| 0.50–0.74 | ≥ 2 | **Either** — prefer lengthen if a factual qualifier exists |
| 0.75–0.89 | ≥ 2 | **Lengthen** (close to threshold) |
| < 0.90 | 1 | **Lengthen** (single-line, must grow) |

- Skip single-line bullets with fill in [0.88, 0.90) — measurement noise.
- Gap ≤3 points: one-word swap/add/drop. Gap 4–10: one short factual
  phrase. Gap >10: smallest factual clause that closes it.
- **Lengthen tactics:** restore an article, add an implied qualifier,
  longer synonym, expand an abbreviation.
- **Shorten tactics:** drop an article, shorter synonym, compress
  phrasing, drop a soft qualifier.
- **Hard rules:** no fact changes (never invent or alter numbers, dates,
  names, claims), no voice/tense changes, no semantic erosion — if the
  edit would lose a meaningful detail, skip that bullet.

---

## Editing the density system

Rarely needed. If you must tune how the document stretches:

- Tier endpoint values are in the `body(d)` function. Each
  `lerp(min, max, t)` call defines the range a single parameter spans
  from baseline to maximum.
- Tier activation windows are the `tier-factor(d, start, end)` calls at
  the top of `body(d)`. Adjust `start`/`end` to widen, narrow, or
  stagger tier engagement.
- Do NOT add margin scaling, or push body font below 10pt, without
  explicit user approval — those are sacred (Tier 4).

---

## Git & commit hygiene

Commit on substantive changes, with the user's awareness. Conventional
Commits format:

```
<type>(<scope>): <subject>           # imperative, lowercase, no trailing period
```

| Type | Use for |
|---|---|
| `content` | resume content edits (bullets, dates, contact, sections) |
| `layout` | typesetting changes in `resume.typ` (helpers, density tiers, formatting) |
| `build` | `justfile`, archive/tidy logic, build conventions |
| `docs` | `AGENTS.md` / `README.md` updates |
| `chore` | housekeeping (file moves, `.gitignore`, repo metadata) |

- One commit per logical unit. Don't commit after every `just build` —
  only commit the PDF alongside the source change that produced it.
- Never commit: `resume.pdf` (watch preview), `archive/`, caches — all
  gitignored.
- Never force-push, rebase published commits, or skip hooks without
  explicit user approval.

---

## Don't

- Don't change the font, the 10pt body-size floor, or margins without
  explicit user approval.
- Don't add color, photos, graphics, columns, or non-standard symbols —
  ATS parsers and IB recruiters both punish them.
- Don't suppress or paper over the overflow banner — if the resume
  exceeds one page, cut content. The system will refuse to scale Tier 4
  to hide overflow.
- Don't invent facts, metrics, titles, or dates — ever. This document
  gets fact-checked in interviews.
- Don't commit `resume.typ` with `#let debug-linefill = true`.
- Don't edit or move anything in `reference/`.

---

## Files in this repo

| Path | Purpose |
|---|---|
| `resume.typ` | Typst source (single source of truth) |
| `justfile` | Build commands |
| `AGENTS.md` | This file — agent documentation |
| `CLAUDE.md` | Pointer to this file for Claude Code |
| `README.md` | Human-facing usage guide |
| `reference/` | User's original resume (fidelity baseline — read-only) |
| `<name>_Resume.pdf` | Current build output (always rebuilt by `just build`) |
| `archive/` | Timestamped snapshots of every build (gitignored) |
| `resume.pdf` | Transient preview from `just watch` (gitignored) |
