# =====================================================================
# Resume build tasks
#
# TEMPLATE: set `name` below to the resume owner's name in
# Firstname_Lastname form during the first-load workflow (AGENTS.md).
#
# Convention:
#   - Top level holds ONE current PDF: <name>_Resume.pdf
#   - Every build also snapshots a timestamped copy into archive/
#     (intraday-distinct: YYYY-MM-DD_HHMMSS), so re-builds on the same
#     day are preserved without overwriting earlier snapshots
#   - resume.pdf is the live preview from `just watch` (transient)
#
# Usage:
#   just                build (default)
#   just build          sweep stray dated PDFs -> archive/,
#                       compile fresh top-level <name>_Resume.pdf,
#                       snapshot to archive/<name>_Resume_<ts>.pdf
#   just watch          live preview to resume.pdf
#   just open           build + open in default viewer
#   just archive        list archived snapshots, most recent first
#   just clean          remove current build, preview, AND archive
#   just clean-current  remove only current + preview (keep archive)
#   just tidy           remove non-resume build artifacts (caches, stray HTML/PNG)
# =====================================================================

name    := "Firstname_Lastname"
src     := "resume.typ"
out     := name + "_Resume.pdf"
archive := "archive"
preview := "resume.pdf"

# Default target
default: build

# Build the resume.
#   1. Sweep stray dated PDFs at top level into archive/ (preserve their mtime in filename)
#   2. Compile fresh to canonical current path: <name>_Resume.pdf
#   3. Snapshot to archive/<name>_Resume_<YYYY-MM-DD_HHMMSS>.pdf
build:
    #!/usr/bin/env bash
    set -euo pipefail
    mkdir -p "{{archive}}"

    # Sweep any dated builds at top level into archive/
    shopt -s nullglob
    for f in *_Resume_20[0-9][0-9]-*.pdf; do
        mt=$(stat -f "%Sm" -t "%Y-%m-%d_%H%M%S" "$f" 2>/dev/null \
             || date -r "$f" "+%Y-%m-%d_%H%M%S")
        target="{{archive}}/{{name}}_Resume_${mt}.pdf"
        n=1
        while [ -e "$target" ]; do
            target="{{archive}}/{{name}}_Resume_${mt}_${n}.pdf"
            n=$((n+1))
        done
        mv "$f" "$target"
        echo "Archived stray build: $target"
    done

    # Compile fresh to canonical current path
    typst compile "{{src}}" "{{out}}"

    # Snapshot a timestamped copy of this build into archive/
    ts=$(date "+%Y-%m-%d_%H%M%S")
    target="{{archive}}/{{name}}_Resume_${ts}.pdf"
    n=1
    while [ -e "$target" ]; do
        target="{{archive}}/{{name}}_Resume_${ts}_${n}.pdf"
        n=$((n+1))
    done
    cp "{{out}}" "$target"

    count=$(ls "{{archive}}" 2>/dev/null | wc -l | xargs)
    echo "Built:    {{out}}"
    echo "Snapshot: $target"
    echo "Archive:  {{archive}}/ ($count snapshot$([ "$count" -eq 1 ] || echo s))"

# Live-reload preview while editing. Renders to resume.pdf, not archived.
watch:
    typst watch "{{src}}" "{{preview}}"

# Build, then open the current PDF in the default viewer
open: build
    open "{{out}}"

# List archived snapshots, newest first
archive:
    @ls -lt "{{archive}}" 2>/dev/null | tail -n +2 || echo "No archive yet."

# Remove current build, preview, AND archive
clean:
    rm -f "{{out}}" "{{preview}}"
    rm -rf "{{archive}}"
    @echo "Cleaned: {{out}}, {{preview}}, {{archive}}/"

# Remove current build and preview only (preserve archive)
clean-current:
    rm -f "{{out}}" "{{preview}}"
    @echo "Cleaned current builds; {{archive}}/ preserved."

# Tidy stray non-resume build artifacts (agent caches, stale PDF→HTML
# conversion files starting with `-`, .DS_Store). Never touches
# resume.typ, justfile, AGENTS.md, reference/, the current build,
# or the archive.
tidy:
    #!/usr/bin/env bash
    set -euo pipefail
    removed=0

    # Stray pandoc-style files whose names start with `-` (broken PDF extracts)
    shopt -s nullglob
    for f in -*.html -*.png -*.htm; do
        rm -f -- "$f" && echo "Removed stray artifact: $f" && removed=$((removed+1))
    done

    # Agent traces / caches
    for d in .playwright-mcp .pytest_cache __pycache__ .ruff_cache .mypy_cache; do
        if [ -d "$d" ]; then
            rm -rf "$d"
            echo "Removed cache dir: $d/"
            removed=$((removed+1))
        fi
    done

    # macOS noise
    find . -name ".DS_Store" -not -path "./{{archive}}/*" -delete -print 2>/dev/null || true

    if [ "$removed" -eq 0 ]; then
        echo "Nothing to tidy."
    else
        echo "Tidy complete: $removed item(s) removed."
    fi
