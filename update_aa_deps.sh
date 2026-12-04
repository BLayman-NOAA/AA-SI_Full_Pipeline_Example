#!/usr/bin/env bash
# Pull this repo and reinstall the AA-SI dependencies at the latest commit on
# their default branches. A recipe manager clone beside this repo is then
# installed over the GitHub copy as an editable install, at whatever commit
# and local changes the clone holds.
#
# Usage:
#   ./update_aa_deps.sh               # pull, re-resolve the AA-SI git deps, install
#   ./update_aa_deps.sh --clean       # also wipe poetry.lock, the poetry caches, and the venv
#   ./update_aa_deps.sh --no-pull     # leave this repo's checkout alone
#   ./update_aa_deps.sh --no-editable # keep the GitHub recipe manager, not the clone

set -euo pipefail

cd "$(dirname "$0")"

clean=0
pull=1
editable=1
for arg in "$@"; do
    case "$arg" in
        --clean) clean=1 ;;
        --no-pull) pull=0 ;;
        --no-editable) editable=0 ;;
        -h|--help) sed -n '2,11p' "$0" | sed 's/^# \?//'; exit 0 ;;
        *) echo "unknown option: $arg" >&2; exit 2 ;;
    esac
done

# The AA-SI packages are the pyproject dependencies pinned to a git URL, so
# reading them back out keeps this script in sync with pyproject.toml.
mapfile -t packages < <(sed -n 's/^\(aa-[a-z0-9-]*\) *=.*git *=.*/\1/p' pyproject.toml)
if [ "${#packages[@]}" -eq 0 ]; then
    echo "no AA-SI git dependencies found in pyproject.toml" >&2
    exit 1
fi

if [ "$pull" -eq 1 ]; then
    echo "== pulling AA-SI_Full_Pipeline_Example"
    git pull --ff-only || echo "warning: git pull failed, continuing with the current checkout" >&2
fi

if [ "$clean" -eq 1 ]; then
    echo "== clearing the poetry caches"
    rm -f poetry.lock
    while read -r cache; do
        [ -n "$cache" ] && poetry cache clear --all --no-interaction "$cache"
    done < <(poetry cache list --no-ansi)
    # Poetry keeps its clones of the git dependencies here.
    rm -rf "$(poetry config cache-dir)/src"

    echo "== recreating the virtualenv"
    poetry env remove --all || true

    echo "== installing everything"
    poetry install
else
    echo "== updating ${packages[*]}"
    poetry update "${packages[@]}"
fi

# The browser client is built inside a recipe manager clone, and poetry has just
# put the GitHub copy, which has no client, back over it. Reinstall the clone.
# The clone is used as it stands, so say which commit that is.
recipe_manager="../AA-SI_recipe_manager"
if [ "$editable" -eq 1 ] && [ -f "$recipe_manager/pyproject.toml" ]; then
    echo "== reinstalling $recipe_manager as the editable recipe manager"
    if git -C "$recipe_manager" rev-parse --git-dir >/dev/null 2>&1; then
        branch="$(git -C "$recipe_manager" rev-parse --abbrev-ref HEAD)"
        commit="$(git -C "$recipe_manager" rev-parse --short HEAD)"
        echo "   clone is on $branch at $commit"
        if [ -n "$(git -C "$recipe_manager" status --porcelain)" ]; then
            echo "   note: the clone has uncommitted changes, and they are installed too" >&2
        fi
        echo "   it is not pulled here; run 'git pull' in the clone for the latest"
    fi
    poetry run python -m pip install --quiet --no-deps -e "$recipe_manager"
    if [ ! -f "$recipe_manager/src/aa_recipe_manager/server/static/index.html" ]; then
        echo "note: the client is not built; run 'npm ci && npm run build' in $recipe_manager/web" >&2
    fi
fi

echo "== installed commits"
poetry run python show_dep_commits.py
