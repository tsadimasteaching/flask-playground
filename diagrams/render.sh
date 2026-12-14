#!/usr/bin/env bash
# Εξάγει κάθε diagrams/*.html σε images/web-flask/*.svg, για την παρουσίαση web-flask.md (Marp).
#
# Τα .html είναι η πηγή των διαγραμμάτων (φτιαγμένα με το skill diagram-design του Claude Code).
# Τα .mmd είναι τα αρχικά Mermaid, κρατιούνται μόνο ως αναφορά για το περιεχόμενο.
#
# Χρειάζεται το export_svg.py του diagram-design. Αν δεν το βρίσκει αυτόματα:
#   DD_SKILL=/path/to/skills/diagram-design ./diagrams/render.sh
# Γραμματοσειρές: Noto Sans / Noto Serif / Noto Sans Mono (εγκατεστημένες στο σύστημα).
#
# Χρήση (από τη ρίζα του repo):
#   ./diagrams/render.sh                 όλα τα διαγράμματα
#   ./diagrams/render.sh 08-dns          μόνο ένα
set -euo pipefail

cd "$(dirname "$0")/.."
out=images/web-flask
mkdir -p "$out"

skill=${DD_SKILL:-$(ls -d "$HOME"/.claude/plugins/cache/diagram-design/diagram-design/*/skills/diagram-design 2>/dev/null | sort -V | tail -1)}
exporter="$skill/scripts/export_svg.py"
[[ -f "$exporter" ]] || { echo "Δεν βρέθηκε το export_svg.py (ορίστε DD_SKILL)" >&2; exit 1; }

if [[ $# -gt 0 ]]; then
    files=()
    for name in "$@"; do files+=("diagrams/${name%.html}.html"); done
else
    files=(diagrams/*.html)
fi

for f in "${files[@]}"; do
    name=$(basename "$f" .html)
    echo "→ $name"
    python3 "$exporter" --system-fonts "$f" "$out/$name.svg" >/dev/null
done
