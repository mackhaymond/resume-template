# Typst Resume Template

A single-page, finance-grade resume that **always exactly fills one
page**. You edit content; a built-in layout solver handles the spacing.

Built around three ideas:

1. **Strict IB formatting conventions** (Times New Roman, 0.5" margins,
   the section order recruiters expect) encoded once, so you can't
   accidentally break them.
2. **Dynamic page-fill**: every spacing value is driven by a single
   density parameter, and the document bisection-searches at compile
   time for the density that exactly fills the page — adding or cutting
   a bullet never leaves awkward gaps or overflow.
3. **Agent-first workflow**: `AGENTS.md` documents everything an AI
   coding agent needs to maintain this resume for you, including a
   one-time import workflow that migrates your existing resume into the
   template.

## Setup

```bash
brew install typst just     # macOS; see typst.app + just.systems for other OSes
```

(Linux only: also install Times New Roman, e.g. `ttf-mscorefonts-installer`.)

Then click **"Use this template"** on GitHub (or clone this repo),
and you have your own resume repo.

## First run — import your existing resume

1. Drop your current resume (PDF, Word, whatever) into `reference/`.
2. Open the repo in your AI coding agent of choice (Claude Code,
   Cursor, etc.).
3. Say something like: *"Read AGENTS.md and run the first-load
   workflow."* — most agents will find AGENTS.md on their own, but it
   never hurts to point.

The agent will read your old resume, migrate every entry into the
template faithfully (no invented facts), set up the build, and produce
`Your_Name_Resume.pdf`. Review the result against your original —
you're the final fact-checker.

No existing resume? Same flow — the agent will interview you section
by section instead.

## Day-to-day use

Talk to your agent (see the prompt cookbook below), or edit
`resume.typ` directly — the content area is plain and well-commented.

```bash
just            # build → Your_Name_Resume.pdf (+ timestamped snapshot in archive/)
just watch      # live-reloading preview while you edit
just open       # build and open the PDF
just archive    # list past builds
```

The PDF at the repo root is always the current one — that's the file
you attach to applications.

## Prompt cookbook

Copy-paste starters for an agent running in this repo. They work as-is;
add specifics where the brackets are.

**Understand the setup**

> Read AGENTS.md and explain how this template works and how I should
> use it day to day.

**First load (one-time import)**

> Read AGENTS.md and run the first-load workflow. My current resume is
> in reference/.

**Add a new role**

> Add a new entry to Professional Experience: [company], [city],
> [title], [dates]. Here's what I did there: [notes]. Draft 3 bullets
> following the bullet rules in AGENTS.md, then build and show me.

**Update an existing entry**

> Update my [company] entry: [what changed — new title, end date,
> accomplishment]. Don't touch anything else, then rebuild.

**Polish the bullets**

> Run the bullet polish workflow from AGENTS.md and report which
> bullets you changed and why.

**Tailor for a posting**

> Here's a job posting: [paste]. Suggest wording changes to my existing
> bullets and skills ordering that better match it — without inventing
> or exaggerating anything. Show me the diff before applying.

**Fix an overflow**

> The build shows the red overflow banner. Recommend the lowest-value
> content to cut or condense so it fits one page, and show me the
> options before editing.

**Sanity-check before sending**

> Rebuild, then review the PDF against the conventions in AGENTS.md and
> against reference/ for factual drift. Tell me anything that looks
> off; change nothing.

## What you should know

- **One page is enforced.** If your content can't fit even at maximum
  density, the build shows a red warning banner instead of silently
  spilling to page two. The fix is cutting content, not shrinking fonts.
- **Some things are sacred.** Font, margins, and the 10pt minimum body
  size never change automatically — they're the conventions recruiters
  expect.
- **ATS-friendly by construction.** Single-column text flow, straight
  quotes, no graphics — applicant tracking systems parse it cleanly.
- **Git is your history.** Commit when content changes; every build is
  also snapshotted locally to `archive/` (not tracked) so you can
  recover the exact PDF you sent to any application.
