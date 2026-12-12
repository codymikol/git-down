#!/usr/bin/env bash
#
# Generates the reference repos for the GitUp-style Map view spec
# (wayfinder map: https://github.com/codymikol/git-down/issues/322).
#
# Each repo isolates one layout case. Open it in GitUp, screenshot the map,
# and the spec checks git-down's layout against that screenshot.
#
# Determinism: authors, committers, and timestamps are fixed, so the same
# anchor always gives byte-identical repos (same SHAs). Every timestamp is
# an offset from the anchor. By default the anchor is today at 00:00 UTC,
# because GitUp hides "stale" tips by wall-clock age (> 60 days): pinning an
# old anchor would make every tip stale. Layout depends only on the relative
# offsets, so screenshots taken on different days stay comparable. Pass
# --anchor to reproduce an exact earlier run (it's recorded in MANIFEST.txt).
#
# Portable to macOS's bash 3.2 and git >= 2.28.

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: scripts/reference-repos.sh [--out DIR] [--anchor EPOCH] [--only CASE] [--list]

  --out DIR       where to write the repos (default: build/reference-repos).
                  Replaced on every run; refuses a non-empty dir it didn't create.
  --anchor EPOCH  Unix time every commit date is offset from
                  (default: today 00:00 UTC).
  --only CASE     generate a single case.
  --list          print each case and what it checks, then exit.
EOF
}

# One line per case: name|what it isolates. The layout research's numbered
# "behaviours only a Mac can settle" are cited as (Mac #n).
CASES='
linear|Baseline: one branch, five commits. Row grid, node and HEAD badge style.
fork-unmerged|One live topic branch forked from main, main moved on. Fork connector shape; HEAD lane leftmost.
fork-interleaved|Two branches forked from the same commit with alternating commit dates. Row assignment and packing toward the tip (Mac #3).
lane-reuse|Four branches forking at different depths with different lengths. Whether lanes shift left as they end, jogs, routing around (Mac #4).
stacked-branches|feature-2 continues from feature'"'"'s tip. The post-1.6.0 split: dashed connector, then solid own commits (Mac #11).
merged-deleted|Feature merged with --no-ff, branch deleted. Thin merged-history line and its column (Mac #5).
merged-kept|Same as merged-deleted but the branch is kept. Virtual tip in the top row with a dashed connector (Mac #11).
long-merged|Eight-commit feature merged while main advanced in parallel, branch deleted. Long merged history: own column for its whole length? (Mac #5).
criss-cross|Two live branches that each merged the other. Second-parent edges crossing lanes.
octopus|Three branches merged in one octopus commit, then deleted (Mac #6).
multiple-roots|An unrelated history merged into main, plus an unmerged orphan branch (Mac #6).
tip-order|Four tips whose date order, creation order, and name order all differ; HEAD (main) is the oldest tip. Sort key and HEAD-leftmost (Mac #1, #2). Reload and re-screenshot for colour stability (Mac #10).
tip-ties|Three tips with identical timestamps, created in non-alphabetical order. Tie-break rule (Mac #2).
author-vs-committer|Tips whose author and committer dates disagree in opposite directions. Committer or author date as the sort key (Mac #2).
detached-head|HEAD detached two commits below main'"'"'s tip. Column 0 rule without a HEAD branch (Mac #1).
head-ahead-upstream|main two ahead of origin/main; topic level with origin/topic. Upstream-behind dashed tip; shared label stack.
head-behind-upstream|main two behind origin/main (GitUp #44 shape). Which tip takes column 0 (Mac #1, #11).
diverged-upstream|main and origin/main each have commits the other lacks.
remote-only|Remote branches with no local branch. Hidden by default (Remote Branch Tips off); toggle it on for a second screenshot. Node style on non-local commits (Mac #8).
detached-on-remote|Same refs as remote-only, HEAD detached at origin/experiment. HEAD on a remote-only commit (Mac #1).
shared-tip|Two local branches on one commit, and a branch plus a tag on one commit (Mac #7).
tags|Lightweight vs annotated tags, a stack of tags down one lane, two tags on one commit, tags off the HEAD branch, a tag on a tip (Mac #9).
orphan-tag|An annotated tag on commits no branch reaches. Orphan Tag Tips toggle; screenshot with it off and on.
stale|Tips 150, 90, 61, 59, and 5 days old. Stale Branch Tips (> 60 days) toggle; screenshot with it off and on.
many-tips|Fourteen tips and a cluster of tags near main'"'"'s tip. Label crowding and overlap (Mac #12).
gitflow|Composite main/develop/feature/release/hotfix history with tags (GitUp #81 shape). Overall sanity check.
'

OUT=build/reference-repos
ANCHOR=
ONLY=
while [ $# -gt 0 ]; do
  case $1 in
    --out) OUT=$2; shift 2 ;;
    --anchor) ANCHOR=$2; shift 2 ;;
    --only) ONLY=$2; shift 2 ;;
    --list) printf '%s\n' "$CASES" | sed '/^$/d' | awk -F'|' '{ printf "%-22s %s\n", $1, $2 }'; exit 0 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done

DAY=86400
HOUR=3600
if [ -z "$ANCHOR" ]; then
  now=$(date -u +%s)
  ANCHOR=$((now - now % DAY))
fi

# Keep the user's git config (signing, hooks, templates, default branch) out.
export GIT_CONFIG_GLOBAL=/dev/null
export GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME='Ref Author' GIT_AUTHOR_EMAIL='author@example.invalid'
export GIT_COMMITTER_NAME='Ref Author' GIT_COMMITTER_EMAIL='author@example.invalid'
export TZ=UTC

# --- helpers -----------------------------------------------------------------

# The clock is seconds relative to ANCHOR; every git write uses it.
set_clock() {
  CLOCK=$1
  GIT_AUTHOR_DATE="@$((ANCHOR + CLOCK)) +0000"
  GIT_COMMITTER_DATE=$GIT_AUTHOR_DATE
  export GIT_AUTHOR_DATE GIT_COMMITTER_DATE
}
days_ago() { set_clock $((-$1 * DAY)); }
tick() { set_clock $((CLOCK + HOUR)); }

# c MESSAGE: commit a new file at the current clock, then advance it an hour.
# Each commit touches its own file, so merges never conflict.
c() {
  N=$((N + 1))
  printf '%s\n' "$*" > "f$N.txt"
  git add "f$N.txt"
  git commit -q -m "$*"
  tick
}

# m MESSAGE [merge args...]: always a real merge commit.
m() {
  msg=$1; shift
  git merge -q --no-ff --no-edit -m "$msg" "$@"
  tick
}

br() { git switch -q -c "$@"; }   # br NAME [START]
sw() { git switch -q "$@"; }
atag() { git tag -a -m "$1" "$@"; } # atag NAME [REV]: annotated, tagger date = clock

new_repo() {
  CASE=$1
  N=0
  mkdir "$OUT/$CASE"
  cd "$OUT/$CASE"
  git init -q -b main
  days_ago 30
}

with_origin() {
  bare="$OUT/.origins/$CASE.git"
  mkdir -p "$OUT/.origins"
  git init -q --bare -b main "$bare"
  git remote add origin "$bare"
}

# --- cases -------------------------------------------------------------------

case_linear() {
  c m1; c m2; c m3; c m4; c m5
}

case_fork_unmerged() {
  c m1; c m2
  br topic; c t1; c t2
  sw main; c m3; c m4
}

case_fork_interleaved() {
  c m1; c m2
  git branch a; git branch b
  sw a; c a1
  sw b; c b1
  sw a; c a2
  sw b; c b2
  sw a; c a3
  sw main; c m3
}

case_lane_reuse() {
  c m1; c m2; c m3; c m4; c m5; c m6; c m7; c m8
  br long main~7; c l1; c l2; c l3; c l4; c l5
  br short-low main~6; c s1
  br mid main~4; c d1; c d2; c d3
  br short-high main~2; c h1
  sw main
}

case_stacked_branches() {
  c m1
  br feature; c f1; c f2
  br feature-2; c f3; c f4
  sw main; c m2
}

case_merged_deleted() {
  c m1
  br feature; c f1; c f2; c f3
  sw main; c m2
  m 'Merge feature' feature
  git branch -q -D feature
  c m3
}

case_merged_kept() {
  c m1
  br feature; c f1; c f2; c f3
  sw main; c m2
  m 'Merge feature' feature
  c m3
}

case_long_merged() {
  c m1
  git branch feature
  for i in 1 2 3 4; do
    sw feature; c "f$((2 * i - 1))"; c "f$((2 * i))"
    sw main; c "m$((i + 1))"
  done
  m 'Merge feature' feature
  git branch -q -D feature
  c m6
}

case_criss_cross() {
  c m1
  git branch a; git branch b
  sw a; c a1
  sw b; c b1
  a1=$(git rev-parse a)
  sw a; m 'Merge b into a' b
  sw b; m 'Merge a into b' "$a1"
  sw a; c a2
  sw b; c b2
  sw a
}

case_octopus() {
  c m1
  br x; c x1; c x2
  br y main; c y1
  br z main; c z1; c z2
  sw main; c m2
  m 'Octopus merge x, y, z' x y z
  git branch -q -D x y z
  c m3
}

case_multiple_roots() {
  c m1; c m2
  git switch -q --orphan vendor; c v1; c v2
  sw main; m 'Merge unrelated vendor history' --allow-unrelated-histories vendor
  git branch -q -D vendor
  git switch -q --orphan docs; c d1; c d2
  sw main; c m3
}

case_tip_order() {
  # date (newest first): delta alpha charlie bravo main
  # creation:            charlie alpha bravo delta
  # name:                alpha bravo charlie delta
  c m1; c m2
  br charlie main; days_ago 20; c c1
  br alpha main;   days_ago 5;  c a1
  br bravo main;   days_ago 25; c b1
  br delta main;   days_ago 2;  c d1
  sw main
}

case_tip_ties() {
  c m1; c m2
  for name in zulu mike alpha; do
    br "$name" main; days_ago 3; c "$name-1"
  done
  sw main
}

case_author_vs_committer() {
  c m1; c m2
  # by committer date: y z x; by author date: x z y
  br x main; days_ago 10; export GIT_AUTHOR_DATE="@$((ANCHOR - 1 * DAY)) +0000";  c x1
  br y main; days_ago 1;  export GIT_AUTHOR_DATE="@$((ANCHOR - 10 * DAY)) +0000"; c y1
  br z main; days_ago 5;  c z1
  sw main
}

case_detached_head() {
  c m1; c m2; c m3; c m4
  br topic main~2; c t1
  git switch -q --detach main~2
}

case_head_ahead_upstream() {
  with_origin
  c m1; c m2
  git push -q -u origin main
  br topic; c t1
  git push -q -u origin topic
  sw main; c m3; c m4
}

case_head_behind_upstream() {
  with_origin
  c m1; c m2
  git push -q -u origin main
  c m3; c m4
  git push -q origin main
  git reset -q --hard main~2
}

case_diverged_upstream() {
  with_origin
  c m1; c m2
  git push -q -u origin main
  c o1; c o2
  git push -q origin main
  git reset -q --hard main~2
  c m3
}

case_remote_only() {
  with_origin
  c m1; c m2
  git push -q -u origin main
  br experiment main~1; c e1; c e2
  git push -q origin experiment
  br release main; c r1
  git push -q origin release
  sw main
  git branch -q -D experiment release
}

case_detached_on_remote() {
  case_remote_only
  git switch -q --detach origin/experiment
}

case_shared_tip() {
  c m1; c m2
  git branch alias
  br topic main~1; c t1
  git branch topic-copy
  git tag topic-tag
  sw main
}

case_tags() {
  c m1; git tag light
  c m2; atag v0.1
  c m3; atag v0.2
  c m4; atag v0.3
  c m5; atag v0.4; git tag v0.4-rc
  br topic main~2; c t1; atag topic-v1; c t2; git tag topic-tip
  sw main; c m6; atag v1.0
}

case_orphan_tag() {
  c m1; c m2
  br scratch main~1; c s1; c s2; atag orphan
  sw main; c m3
  git branch -q -D scratch
}

case_stale() {
  days_ago 200; c m1; c m2
  br ancient main;          days_ago 150; c a1
  br stale main;            days_ago 90;  c s1
  br borderline-stale main; days_ago 61;  c bs1
  br borderline-fresh main; days_ago 59;  c bf1
  br fresh main;            days_ago 5;   c f1
  sw main;                  days_ago 1;   c m3
}

case_many_tips() {
  c m1; c m2; c m3
  for name in api auth build cache cli config docs i18n logging metrics perf search ui wip; do
    br "$name" main; c "$name-1"
  done
  sw main
  atag v2.0 main~1; git tag nightly main~1; git tag beta main~1
  atag v2.1; git tag latest
}

case_gitflow() {
  c m1; atag v1.0
  br develop; c d1
  br feature/login; c l1; c l2
  sw develop; c d2
  m 'Merge feature/login into develop' feature/login
  git branch -q -D feature/login
  br feature/search; c s1
  sw develop; br release/1.1; c r1
  sw main; m 'Merge release/1.1' release/1.1; atag v1.1
  sw develop; m 'Merge release/1.1 into develop' release/1.1
  git branch -q -D release/1.1
  sw main; br hotfix/1.1.1; c h1
  sw main; m 'Merge hotfix/1.1.1' hotfix/1.1.1; atag v1.1.1
  sw develop; m 'Merge hotfix/1.1.1 into develop' hotfix/1.1.1
  git branch -q -D hotfix/1.1.1
  c d3
}

# --- main --------------------------------------------------------------------

names=$(printf '%s\n' "$CASES" | sed '/^$/d' | cut -d'|' -f1)
if [ -n "$ONLY" ]; then
  printf '%s\n' "$names" | grep -qx "$ONLY" || { echo "unknown case: $ONLY" >&2; exit 2; }
  names=$ONLY
fi

MARKER=.git-down-reference-repos
if [ -d "$OUT" ] && [ -n "$(ls -A "$OUT")" ] && [ ! -e "$OUT/$MARKER" ]; then
  echo "refusing to replace $OUT: it is not empty and was not made by this script" >&2
  exit 1
fi
rm -rf "$OUT"
mkdir -p "$OUT"
OUT=$(cd "$OUT" && pwd)
touch "$OUT/$MARKER"

manifest="$OUT/MANIFEST.txt"
{
  echo "anchor $ANCHOR ($(date -u -r "$ANCHOR" 2>/dev/null || date -u -d "@$ANCHOR"))"
  echo "regenerate: scripts/reference-repos.sh --anchor $ANCHOR"
} > "$manifest"

for name in $names; do
  fn="case_$(printf '%s' "$name" | tr '-' '_')"
  (new_repo "$name"; "$fn")
  {
    echo
    echo "== $name"
    echo "HEAD $(git -C "$OUT/$name" rev-parse HEAD) $(git -C "$OUT/$name" symbolic-ref -q --short HEAD || echo '(detached)')"
    git -C "$OUT/$name" for-each-ref --format='%(objectname) %(refname)'
  } >> "$manifest"
  echo "$name"
done

echo "wrote $OUT (manifest: $OUT/MANIFEST.txt)"
