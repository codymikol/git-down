# How does GitUp lay out its map?

Research for [#323](https://github.com/codymikol/git-down/issues/323) (child of map wayfinder [#322](https://github.com/codymikol/git-down/issues/322)). Sibling notes: which refs are shown and the "Show" menu ([#324](https://github.com/codymikol/git-down/issues/324), branch `research/gitup-map-refs`); navigation (branch `research/gitup-map-navigation`).

**Clean-room note:** git-down is MIT and GitUp is GPLv3. Everything here comes from GitUp's wiki, website, GitHub issues, PR *descriptions*, release notes, and screenshots. I did not open, quote, or paraphrase any GitUp source file, diff, or bot-generated code review (for example the Greptile summaries on PRs, which describe the code).

Each rule is tagged:

- **confirmed** — stated in a first-party doc, release note, or maintainer/PR-author comment (linked).
- **corroborated** — reported by users in issues, not contradicted by maintainers.
- **inferred** — read off screenshots; needs a check on a Mac.

## TL;DR

GitUp's map is a **tip-first, lane-per-branch** layout, not a chronological log:

1. **All visible branch tips sit in one row at the top of the map**, one column each. Branch labels are drawn above them, rotated about 45°.
2. **Columns are ordered left to right by recency**: the checked-out (HEAD) branch is normally leftmost, and the other tips follow, with the most recently updated first. The order changes as branches are updated, so lanes "move around".
3. **Each branch's commits are packed downward from its tip** on a regular row grid. Rows are not time-proportional, and two commits in the same row on different lanes have no time relation.
4. **A fork is drawn on the child lane**: the lane runs straight down, then angles across into the parent commit on the lane it forked from. **Merged-in history with no tip of its own** is drawn as **thin** lines in a nearby free column, bulging out of the merge commit and rejoining lower down. **Branches with a live tip** get **thick** lines.
5. **Nothing is collapsed.** Every visible commit is a node. Commits are **skipped only by tip filtering**: a commit appears only if a visible tip reaches it, and the Show menu decides which tips are visible (stale > 60 days, merged "virtual" tips, non-upstream remotes, orphan tags).
6. A branch whose tip commit **already lies on another branch's line** (a merged branch, or an upstream the local branch is ahead of) still gets a top-row tip. A **thin dashed** line runs from that tip down to its real commit.
7. **HEAD** is a red "HEAD" badge on the HEAD commit, at the top of the leftmost lane. **Tags** are callout bubbles to the right of their commit. **Branch names** label the top-row tips.
8. The **whole graph** is laid out up front. There is no paging.

## Findings

### 1. Vertical ordering

| Rule | Status |
|---|---|
| Branch tips, including virtual ones, are placed **at the top of the map**. | **confirmed**: wiki, Show menu: "show branches that have been merged, but not deleted yet, **at the top of the map like regular branches**" ([Map View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)). A user calls the Show options a choice of "which branches tips should be displayed at the top" ([#452](https://github.com/git-up/GitUp/issues/452)). |
| All visible tips share **one top row**, even when the tip commit is old. | **inferred** from screenshots ([wiki image](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View), [#336](https://github.com/git-up/GitUp/issues/336), [#81 git-flow example](https://github.com/git-up/GitUp/issues/81)) |
| Newest is at the **top**; history grows downward. | **corroborated**: a commenter says "newest at the bottom … is the opposite of what gitup does" ([#346](https://github.com/git-up/GitUp/issues/346)) |
| Rows sit on a **regular grid** and are **not proportional to time**. | **corroborated**: "spaced at some regular distance apart, not sensitive to the time and date of each commit" ([#947](https://github.com/git-up/GitUp/issues/947)). The maintainer declined a date-sorted "timeline" view as not GitUp's intent and pointed to HEAD Ancestors (Cmd-D) instead ([#394](https://github.com/git-up/GitUp/issues/394)). |
| A branch's commits are **packed up toward its tip**, not placed by date. A short or old side branch therefore sits high up, and a long line "dangles" down to its fork point. | **corroborated**: "when there are parallel branches, all the commits are stacked on top, so that the bottom lines kinda 'dangle'" ([#81](https://github.com/git-up/GitUp/issues/81), with many screenshots). **inferred** from the wiki screenshot: the `test` tip commit is in row 1, but its fork point on `demo` is about 6 rows lower. |
| A commit is always **below all of its children** (topological order holds), but rows say nothing about order *across* lanes. | **inferred** from screenshots |
| GitUp offers no option to order by date, pin a branch, or keep a branch in one column. These are all open feature requests. | **confirmed**: [#81](https://github.com/git-up/GitUp/issues/81), [#342](https://github.com/git-up/GitUp/issues/342), [#346](https://github.com/git-up/GitUp/issues/346), [#545](https://github.com/git-up/GitUp/issues/545), [#2717](https://github.com/git-up/GitUp/issues/2717) |

### 2. Columns and the mainline

| Rule | Status |
|---|---|
| **One column (lane) per visible tip**, laid out left to right. | **inferred** from screenshots; consistent with every image in [#81](https://github.com/git-up/GitUp/issues/81) and [#336](https://github.com/git-up/GitUp/issues/336) |
| The **HEAD branch is leftmost** and acts as the "mainline": a thick vertical line straight down the left edge. | **corroborated**: "GitUp displays active branch (HEAD) first on the left and rest of the branches are somewhat randomly shuffled depending on recent activity" ([#342](https://github.com/git-up/GitUp/issues/342)). Every screenshot taken in a normal state shows HEAD in column 0 ([wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View), [#336](https://github.com/git-up/GitUp/issues/336), [#81](https://github.com/git-up/GitUp/issues/81)). Counter-example: in the [#44](https://github.com/git-up/GitUp/issues/44) bug screenshot, `origin/develop` is leftmost and HEAD (`develop`, one commit ahead) is in column 1. That screenshot shows the virtual-tips rendering bug, so treat it as an open question. |
| The remaining tips are **sorted by the date of their tip commit, newest first** (further left). | **confirmed** by a maintainer describing the app's behaviour: "There is logic for sorting the latest commit to appear first for an array of tips", and identical timestamps made the order come out wrong ([#336 comment by lucasderraugh](https://github.com/git-up/GitUp/issues/336)). **corroborated**: "if I've updated them recently … they therefore show on the left" ([#261](https://github.com/git-up/GitUp/issues/261)); "just doing a merge will often move all the branches around in the graph" ([#342](https://github.com/git-up/GitUp/issues/342)). |
| No branch name is special: `master`/`main` is **not** pinned to the left. | **corroborated**: a contributor patched his fork "to always sort `master` first", which implies the stock app does not ([#545](https://github.com/git-up/GitUp/issues/545)) |
| Which date is used (committer or author), and how ties break, are not documented. | **open**; see the Mac checks below |
| When a lane ends at its fork point, lanes to its right **shift left** to reuse the space. Lines step sideways at 45° and keep running parallel ("jogs"). | **inferred** from the [#81](https://github.com/git-up/GitUp/issues/81) screenshots (a staircase of parallel tag lines; the thick gold lane moving between columns) |
| Lines sometimes **route around** other lanes, going right before coming back left to reach a fork point lower down. | **inferred** from the third [#81](https://github.com/git-up/GitUp/issues/81) screenshot |

### 3. Forks and merges

| Rule | Status |
|---|---|
| **Fork**: the child lane runs straight down from its tip, then angles across to end **on the parent commit's node** in the parent's lane. The parent lane stays straight. | **inferred** from the [wiki screenshot](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View) (`test` → `demo`, `master` → `demo`) |
| Older screenshots (2015–16) draw the connector as a straight diagonal. Newer ones draw rounded elbows. | **inferred** ([wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View) vs [#678](https://github.com/git-up/GitUp/issues/678)) |
| **Merge**: the merge commit sits on its first parent's lane. The second-parent edge leaves the merge node diagonally toward wherever the second parent is drawn. | **inferred** from screenshots |
| **Merged-in history with no live tip** (the commits of a branch that was merged and deleted) is drawn as a **thin** line in a free column next to the lane it merged into, coloured differently. It bulges out of the merge commit and rejoins at the fork commit, often as a small "diamond" for one-commit side branches. | **inferred** from the [#81 git-flow screenshot](https://github.com/git-up/GitUp/issues/81) and [#44](https://github.com/git-up/GitUp/issues/44) |
| **Line weight**: a real branch (one with a visible tip) is a **thick solid** line; a virtual branch is a **thin dashed** line. | **confirmed**: PR author: "real branches (thick solid lines) are drawn as virtual (thin dashed lines)" ([PR #2822](https://github.com/git-up/GitUp/pull/2822)); wiki: virtual tips "rendered with dotted lines" ([Map View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)) |
| Merge-line drawing through intermediate commit points was fixed in 1.5.x. | **confirmed**: release note "Fix merge line not being drawn connecting the intermediate commit points" ([releases](https://github.com/git-up/GitUp/releases)) |
| Keyboard Down follows the first parent. ⌥+arrow steps into the merged (second-parent) branch. | **confirmed** ([#298](https://github.com/git-up/GitUp/issues/298), [PR #581](https://github.com/git-up/GitUp/pull/581), release note "⌥ in Map view navigates off branch") |

### 4. Skipping and collapsing

| Rule | Status |
|---|---|
| The map shows "all the local branches, remote branches and tags … along with all their commits". It draws **every** commit reachable from a visible tip as its own node and **never collapses** linear runs. | **confirmed** (wiki wording); no-collapse is **corroborated** by requests for per-commit labels because the "commits … all look identical" ([#355](https://github.com/git-up/GitUp/issues/355), [#192](https://github.com/git-up/GitUp/issues/192)) |
| Commits **not reachable from any visible tip are not drawn** (abandoned commits, and anything reachable only from hidden tips). | **corroborated**: [#2714](https://github.com/git-up/GitUp/issues/2714) asks for "an option that shows also commits that are not reachable from a local git branch or HEAD"; the maintainer acknowledged it as a new request |
| Which tips are visible comes from the **Show** menu: virtual (merged, not deleted), stale (last updated > 60 days ago), remote (all, not just upstreams), orphan tags. | **confirmed** ([Map View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)); details and defaults in the #324 notes |
| **Virtual tip**: a branch already merged into another line. It still gets a column in the top row, joined by a **thin dashed** line down to the real commit. Since 1.6.0, a branch whose tip is part of another newer branch is dashed only for that connector, and its own commits below are solid and thick. | **confirmed**: wiki (above); [PR #2822](https://github.com/git-up/GitUp/pull/2822) ("real branches … are drawn as virtual … when their tip is a part of another, newer branch. The fix splits branch line drawing into two segments, dashed and solid"); 1.6.0 release note "Fix real branches drawn as virtual". Bug history: [#44](https://github.com/git-up/GitUp/issues/44), [#336](https://github.com/git-up/GitUp/issues/336), [#442](https://github.com/git-up/GitUp/issues/442). |
| An **upstream that the local branch is ahead of** (e.g. `origin/demo` one behind `demo`) is drawn the same way: its own top-row tip as a small dot, with a dashed connector down to its commit on the local branch's lane. | **inferred** from the [wiki screenshot](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View) |
| Hiding tips makes layout faster on big repos; thousands of remote branches make it slow. | **corroborated** ([#415](https://github.com/git-up/GitUp/issues/415)) |

### 5. Labels: branch, tag, HEAD

| Rule | Status |
|---|---|
| **Branch labels** sit **above each top-row tip**, rotated about 45°, with a thin leader line down to the tip. A local branch and its upstream at the same commit share one label stack. | **inferred** for placement and angle (every screenshot); label sharing is documented in the #324 notes. Labels were redesigned in b1010 (**confirmed**, [release notes](https://github.com/git-up/GitUp/releases)). |
| A **tag on a tip commit** also appears in the top label, in brackets, e.g. `master [v20161027.1]`. | **inferred** from the [#81 git-flow screenshot](https://github.com/git-up/GitUp/issues/81) |
| **Tag labels** are callout bubbles to the **right** of the tagged commit, joined by a short leader. Several tags down one lane stack as a column of bubbles. | **inferred** ([wiki screenshot](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View) `v1.0`; [#81](https://github.com/git-up/GitUp/issues/81)). The wiki **confirms** "Tag Labels: display bubbles next to tagged commits". |
| Labels are not collision-avoided and can overlap. A maintainer says the map is "mostly a pre-generated graph". | **corroborated** ([#589](https://github.com/git-up/GitUp/issues/589)) |
| **HEAD** is a red rounded "HEAD" badge drawn **on the HEAD commit node**, which in normal use is the top of the leftmost lane. | **inferred** from screenshots ([wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View), [#336](https://github.com/git-up/GitUp/issues/336), [#678](https://github.com/git-up/GitUp/issues/678)) |
| The **selected commit** gets a detail bubble ("[n] sha: subject / Author / Date"). Only one bubble shows at a time. | **confirmed**: "you cannot select more than one commit at a time" ([wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)); [#948](https://github.com/git-up/GitUp/issues/948) asks for persistent bubbles |

### 6. Performance and scope

- GitUp "loads and renders the entire graph of 40,000 commits for the official Git repo in less than a second" (**confirmed**, [gitup.co](https://gitup.co)). It was tested on repos up to 150,000 commits (**confirmed**, [wiki Home](https://github.com/git-up/GitUp/wiki)). The layout needs the whole graph; there is no paging.
- History reloads walk only new commits incrementally (**confirmed**, [PR #2707](https://github.com/git-up/GitUp/pull/2707) description). Whether *layout* is incremental is not documented.

## Behaviours only a Mac can settle

Build small scripted repos and screenshot GitUp for each:

1. **Column 0 rule:** is HEAD's branch always leftmost? What about a detached HEAD, HEAD on a remote-only commit, or HEAD behind its upstream (the [#44](https://github.com/git-up/GitUp/issues/44) shape)?
2. **Tip sort key:** committer date or author date? How do equal timestamps break (refname? creation order)? Are remote, virtual, stale, and tag tips sorted together with local tips or grouped?
3. **Row assignment:** for two branches forked from the same commit with interleaved dates, which rows do the commits land on? Does a lane pack its commits up to row 1, or start just below the tip?
4. **Lane reuse:** when a lane ends, do lanes to its right always shift left? When exactly does a line "jog", and does it ever route around (see [#81](https://github.com/git-up/GitUp/issues/81))?
5. **Merged-history columns:** which side do thin merged-branch lines go, and how far out? Does a long merged branch get its own column for its whole length?
6. **Octopus merges, multiple roots, and orphan branches:** how are they drawn?
7. **Shared tip commit:** two local branches on one commit (one column with stacked labels?), and a branch plus a tag on one commit.
8. **Node styles:** what do filled vs hollow nodes and coloured vs white dots mean ([#2725](https://github.com/git-up/GitUp/issues/2725))? Possibly "on a local branch" vs not.
9. **Tag bubbles:** what does the trailing `*` on some tag bubbles mean (annotated? not on the HEAD branch?) ([#81](https://github.com/git-up/GitUp/issues/81) screenshots)?
10. **Colours:** is a lane's colour stable per branch across reloads, or assigned by column?
11. **Virtual-tip definition:** merged into *which* branch counts (HEAD? any visible branch?), and does the post-1.6.0 dashed/solid split apply to upstream-behind tips too?
12. **Label overlap:** what happens when many tips or tags crowd together?

## Sources

- Wiki: [Using GitUp Map View](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View), [Home / known issues](https://github.com/git-up/GitUp/wiki), [Browsing HEAD Ancestors](https://github.com/git-up/GitUp/wiki/Browsing-HEAD-Ancestors-with-GitUp)
- Website: [gitup.co](https://gitup.co)
- Releases: [github.com/git-up/GitUp/releases](https://github.com/git-up/GitUp/releases) (b1010, b1017, v1.1.x, 1.5.0 betas, 1.6.0)
- Issues: [#44](https://github.com/git-up/GitUp/issues/44), [#81](https://github.com/git-up/GitUp/issues/81), [#145](https://github.com/git-up/GitUp/issues/145), [#192](https://github.com/git-up/GitUp/issues/192), [#261](https://github.com/git-up/GitUp/issues/261), [#298](https://github.com/git-up/GitUp/issues/298), [#336](https://github.com/git-up/GitUp/issues/336), [#342](https://github.com/git-up/GitUp/issues/342), [#346](https://github.com/git-up/GitUp/issues/346), [#355](https://github.com/git-up/GitUp/issues/355), [#394](https://github.com/git-up/GitUp/issues/394), [#415](https://github.com/git-up/GitUp/issues/415), [#442](https://github.com/git-up/GitUp/issues/442), [#452](https://github.com/git-up/GitUp/issues/452), [#545](https://github.com/git-up/GitUp/issues/545), [#589](https://github.com/git-up/GitUp/issues/589), [#678](https://github.com/git-up/GitUp/issues/678), [#947](https://github.com/git-up/GitUp/issues/947), [#948](https://github.com/git-up/GitUp/issues/948), [#2714](https://github.com/git-up/GitUp/issues/2714), [#2725](https://github.com/git-up/GitUp/issues/2725)
- PR descriptions only: [#581](https://github.com/git-up/GitUp/pull/581), [#2707](https://github.com/git-up/GitUp/pull/2707), [#2822](https://github.com/git-up/GitUp/pull/2822)
