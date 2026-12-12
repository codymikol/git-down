# Which refs does GitUp's map show, and which can be toggled?

Research for [#324](https://github.com/codymikol/git-down/issues/324) (child of map wayfinder [#322](https://github.com/codymikol/git-down/issues/322)).

**Clean-room note:** git-down is MIT and GitUp is GPLv3. Everything here comes from GitUp's wiki, website, GitHub issues, PR descriptions, release notes, and screenshots. I did not open, quote, or paraphrase any GitUp source file. Some issue comments link to or quote source files, and I left those out on purpose.

Each finding is tagged **confirmed** (with a link) or **inferred**.

## TL;DR

- The map shows **local branches, remote branches, and tags**, plus a **HEAD** badge on the checked-out commit. **Stashes are not on the map.**
- A **"Show" popup menu in the status bar** (bottom-left) has six toggles in three groups:
  1. **Virtual Branch Tips** (⇧⌘V): branches that are merged but not deleted, drawn as thin dashed lines at the top of the map
  2. **Stale Branch Tips** (⇧⌘S): branches last updated more than 60 days ago
  3. **Remote Branch Tips** (⇧⌘R): every remote branch. When it is off, you still see the remote branches that are upstreams of local branches.
  4. **Orphan Tag Tips** (⇧⌘G): tags that are not on any branch
  5. **Tag Labels**: name bubbles beside tagged commits
  6. **Branch Labels**: name bubbles beside branch tips
- The first four control **which tips feed the graph**, so they change which commits and lanes appear. The last two only decorate the map.
- These settings are **saved per repository** (stored in the repo).
- **Default values are not documented anywhere** I could find. The only documented default is that Remote Branch Tips starts off. Someone has to check the rest on a Mac.

## Findings

### 1. Which refs appear on the map

| Ref kind | On the map? | Status |
|---|---|---|
| Local branches | Yes, each one is a coloured lane with its name at the tip | **confirmed**: wiki says "The map area lets you see all the local branches, remote branches and tags of the repository, along with all their commits" ([Using GitUp Map View](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)) |
| Remote branches | Yes. By default only the remote branches that are upstreams of local branches show; the rest need *Remote Branch Tips* | **confirmed** ([Map View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)) |
| Tags | Yes. Tags on branch history appear as labels. Tags reachable from no branch need *Orphan Tag Tips* | **confirmed** ([Map View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)) |
| HEAD | Yes, as a "HEAD" badge on the checked-out commit, tinted in its branch's colour | **confirmed** from a screenshot ([#219](https://github.com/git-up/GitUp/issues/219)) |
| Detached HEAD | Exists: checking out a remote branch gives a detached HEAD at that commit | Exists: **confirmed** ([Map View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)). How it is drawn is **not documented**; I *infer* the same HEAD badge with no local branch label beside it |
| Stashes | **No.** Stashes live in a separate Stashes view. Issue [#82](https://github.com/git-up/GitUp/issues/82) "Show stashes in the graph" is still an open feature request | **confirmed** ([Stashes View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Stashes-View), [#82](https://github.com/git-up/GitUp/issues/82)) |
| Upstream relationship | Shown in two places. (a) If a local branch and its upstream point at the same commit, they share one label stack: the local name is bold and the upstream follows as a fainter `origin/<name>` with a small ↙ arrow. (b) The status bar reads "On branch X • tracking upstream origin/X" and gives ahead/behind counts | **confirmed** from a screenshot ([#219](https://github.com/git-up/GitUp/issues/219)). The ↙ arrow means "upstream" (**inferred**) |
| Upstream of the *current* branch | Always visible, even with *Remote Branch Tips* off | **confirmed**: maintainer says "The remaining remote branch is still visible because it's the upstream of the current local branch" and won't change it ([#219](https://github.com/git-up/GitUp/issues/219)) |
| Stale upstream | When the current branch's upstream is stale, you have to turn on *both* Remote Branch Tips and Stale Branch Tips to see it, so stale filtering overrides the upstream exception | **confirmed** by user report ([#145](https://github.com/git-up/GitUp/issues/145), open enhancement) |

### 2. The "Show" menu: options, shortcuts, defaults

The wiki says: "You can filter what to display with the 'Show' menu in the status bar" ([Map View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)). Screenshots from 2016 ([#219](https://github.com/git-up/GitUp/issues/219)) and 2023 ([#950](https://github.com/git-up/GitUp/issues/950)) show the same menu with three groups separated by dividers:

| Group | Option | Shortcut | What it does | Default |
|---|---|---|---|---|
| Tips | Virtual Branch Tips | ⇧⌘V | Shows merged-but-not-deleted branches at the top of the map, drawn with dotted or dashed lines | Unknown: **check on a Mac** |
| Tips | Stale Branch Tips | ⇧⌘S | Shows branches last updated more than 60 days ago. The 60 days is fixed; [#400](https://github.com/git-up/GitUp/issues/400) asks for a setting | Unknown: **check on a Mac** |
| Tips | Remote Branch Tips | ⇧⌘R | Shows all remote branches, not only upstreams | **Off** (**confirmed**: wiki says "By default only remote branches that are upstream of local branches are visible") |
| Tips | Orphan Tag Tips | ⇧⌘G | Shows tags that are not on any branch | Unknown: **check on a Mac** (*inferred* off) |
| Labels | Tag Labels | none | Bubbles with tag names beside tagged commits | Unknown: **check on a Mac** |
| Labels | Branch Labels | none | Bubbles with branch names beside branch tips | Unknown: **check on a Mac** |

Sources for the table: the six option meanings come from the [Map View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View), and the shortcuts and grouping from the screenshots in [#219](https://github.com/git-up/GitUp/issues/219) and [#950](https://github.com/git-up/GitUp/issues/950). In #950 a user asked for a way to hide tags, and a maintainer pointed to the existing *Tag Labels* toggle.

The screenshots do not settle the defaults:

- The #219 screenshot has **no options checked**, but that user had just turned Remote Branch Tips off.
- The #950 screenshot has **Virtual Branch Tips, Stale Branch Tips and Tag Labels checked**. That is the maintainer's own working setup, not necessarily the defaults.

**Saved per repository:** the build b1017 release notes say "Make the view options for the Map view persistent by storing them in the repository" ([releases](https://github.com/git-up/GitUp/releases/tag/b1017)). **confirmed.** Where and how they are stored is not documented. I *infer* repo-local storage, such as a file under `.git` or git config.

**Branch names show even with "Branch Labels" off.** In the #219 screenshot that option is unchecked, but branch names still appear as rotated, diagonal text in a header above each lane. So **branch-name text at the tip is always drawn**, and "Branch Labels" adds extra bubbles next to the tips. **confirmed** (screenshot) / exact look of the bubbles **check on a Mac**. Build b1010 notes "Redesigned branch labels in Map view" ([release b1010](https://github.com/git-up/GitUp/releases/tag/b1010)).

### 3. How hidden refs change the layout

- **Tip toggles change the graph's input, not just how it is painted.** Hidden tips do not count as graph tips, so commits that only they reach drop out and lanes are recomputed. Evidence:
  - Turning on Remote Branch Tips (⇧⌘R) can trigger a layout bug that depends on which tips exist ([#336](https://github.com/git-up/GitUp/issues/336)).
  - Users describe the Show menu as choosing "which branches tips should be displayed at the top" ([#452](https://github.com/git-up/GitUp/issues/452)).
  - A layout glitch appeared "after removing virtual remote branches" ([#81](https://github.com/git-up/GitUp/issues/81)).
  - PR [#2707](https://github.com/git-up/GitUp/pull/2707) describes "tip hiding" during history reload.

  Status: **confirmed** that tips are hidden from the graph. That commits reachable only from hidden tips vanish is **inferred**; **check on a Mac**.
- **Hiding does not affect keyboard navigation.** The maintainer says Quick View "ignores what's visible and invisible in the map view: it always navigates the real topology of the repo… all branches and tags and HEAD" ([#219](https://github.com/git-up/GitUp/issues/219)). **confirmed.**
- **Search covers hidden refs too.** Release v1.1.3 added "Checkout branches from search without showing remotes on map" ([v1.1.3](https://github.com/git-up/GitUp/releases/tag/v1.1.3)). **confirmed** that you can search for and check out remote branches that are hidden on the map.
- **Other menus ignore the filters.** "Rebase onto" and "Set Upstream to" still list stale branches ([#261](https://github.com/git-up/GitUp/issues/261), user comment). **confirmed** (user report).
- **Virtual tips are drawn differently.** Their lanes are thin dashed lines, real branches are thick solid lines, and the branch holding HEAD is bold ([#336](https://github.com/git-up/GitUp/issues/336), [PR #2822](https://github.com/git-up/GitUp/pull/2822)). A long-standing bug drew real branches dashed all the way down. It is fixed in #2822 by drawing one segment dashed and one solid. **confirmed.**
- **Lane order.** The map is not chronological, so old branches do not scroll off the bottom; that is why stale hiding exists ([#400](https://github.com/git-up/GitUp/issues/400)). Recently updated branches sit on the **left** ([#261](https://github.com/git-up/GitUp/issues/261), [#545](https://github.com/git-up/GitUp/issues/545); one fork hard-codes `master` first). Users want to pin lanes ([#545](https://github.com/git-up/GitUp/issues/545)) or hide arbitrary branches ([#261](https://github.com/git-up/GitUp/issues/261)); neither exists. **confirmed** as user-observed behaviour. That the sort key is the tip commit's date is **inferred** (a PR #336 comment mentions sorting tips by date).
- **Label overflow.** Many refs on one commit (for example 13 tags, 3 remotes and 1 local) get truncated, and long names are clipped in the top header ([#502](https://github.com/git-up/GitUp/issues/502), [#94](https://github.com/git-up/GitUp/issues/94)). Both are known open issues. **confirmed.**
- There is no option to hide arbitrary branches, no per-remote filter, and no glob filters; these are requested in [#261](https://github.com/git-up/GitUp/issues/261) and [#452](https://github.com/git-up/GitUp/issues/452). **confirmed.**

## Implications for git-down (suggested, not decided)

- Model the filter as a **tip-set selector**: local branches, plus upstreams of local branches, plus the current branch's upstream (always), plus optional virtual/stale/all-remote/orphan-tag tips. Lay out the graph from that tip set. Label toggles are a separate render-only layer.
- Keep navigation and search working over the full repository topology, as GitUp does.
- Save the toggles per repository.
- Leave stashes off the map for parity; adding them would be a git-down extension.

## Needs running GitUp on a Mac

1. The default on/off state of every Show-menu option on a fresh repository (only Remote Branch Tips = off is documented).
2. How a **detached HEAD** is drawn: badge only, or a lane with a label?
3. What **Branch Labels** and **Tag Labels** bubbles look like compared with the always-on rotated tip names, and where tag names appear when Tag Labels is off.
4. Whether commits reachable *only* from hidden tips disappear entirely or remain as unlabelled lanes.
5. How GitUp decides which tips are "virtual" (for example, merged into which branch, and whether that covers remote branches).
6. Whether "stale" is measured by the committer date or the author date of the tip commit, and whether it applies to local branches only or remote branches too.
7. Where the per-repo view options are stored.
8. Whether lightweight and annotated tags look different.
