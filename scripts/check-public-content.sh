#!/usr/bin/env bash
# Public-content gate: fails when a change would publish machine-specific
# paths or compiled artifacts. Canonical copy lives in agent-rules; projects
# keep their own copy in scripts/ (keep them in sync with this one).
#
# Usage:
#   check-public-content.sh <file>...   check the given files (hk pre-commit
#                                       passes the staged files)
#   check-public-content.sh --history   verify the whole history is clean
#                                       (run after a history scrub)
set -euo pipefail

# Machine-layout path spellings. Keep this list EXHAUSTIVE: when a new
# spelling slips through, add it here — not ad hoc in a filter. Every entry
# must fire on a known sample; entries that never fire are noise and get
# removed. Deliberately NOT included: the game's own data paths
# ($HOME/Library/Application Support/fheroes2, ~/.local/share/fheroes2,
# %LOCALAPPDATA%/...) — those are user-facing documentation.
PATTERNS=( "~/Projects" '\$HOME/Projects' "/Users/" "Users/[a-z]" )

if [[ "${1:-}" == "--history" ]]; then
    for p in "${PATTERNS[@]}"; do
        if git log -S "$p" --all --oneline | grep -q .; then
            echo "history contains pattern: $p" >&2
            git log -S "$p" --all --oneline | head -5 >&2
            exit 1
        fi
    done
    echo "history clean"
    exit 0
fi

regex=""
for p in "${PATTERNS[@]}"; do
    regex="${regex:+$regex|}$p"
done

status=0
for f in "$@"; do
    [[ -f "$f" ]] || continue
    # The pattern list itself lives here; skip self-checks.
    [[ "$(basename "$f")" == "check-public-content.sh" ]] && continue
    if grep -InE "$regex" "$f" 2>/dev/null | grep -q .; then
        grep -InE "$regex" "$f" >&2
        status=1
    fi
    if [[ "$f" == *"__pycache__/"* ]]; then
        echo "compiled artifact must not be committed: $f" >&2
        status=1
    fi
    case "$(basename "$f")" in
        *.pyc|*.o|*.a|*.dylib|*.so|*.exe|*.dll)
            echo "compiled artifact must not be committed: $f" >&2
            status=1
            ;;
    esac
done
exit $status
