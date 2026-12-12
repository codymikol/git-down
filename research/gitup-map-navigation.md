# How keyboard navigation and selection work in GitUp's map

Research for [#325](https://github.com/codymikol/git-down/issues/325), part of the map wayfinder [#322](https://github.com/codymikol/git-down/issues/322).

**Clean-room note:** git-down is MIT and GitUp is GPLv3. Everything below about GitUp comes from GitUp's wiki, its website and its public GitHub issues. None of it comes from GitUp's source code, which was not opened. Each claim is marked **confirmed** (with a link to the source) or **inferred**.

## Summary

GitUp's map has **one selected commit at a time**. **Arrow keys move the selection to a "neighboring" commit** on screen, and **Cmd+Arrow jumps to the top, bottom, left or right edge** of the map. The selection is a hub for single keystrokes: **Space** opens Quick View, **Return** checks out the commit, **`.`** opens the context menu, **Cmd-C** copies the SHA, and the letter Quick Keys (for example **E**) run edit operations. There is **no documented key to jump to a parent, a child or a branch tip**. To get back to HEAD you press **Esc to deselect and then any arrow key**. Moving sideways is known to be weak: the right arrow cannot always reach a branch that forks off the current commit (GitUp issue #206, still open).

git-down's #295 navigation already matches the basic model: a single selection, up and down by row, left and right by lane. It differs on the details listed under [Differences from git-down](#differences-from-git-down-295).

## Findings

### Selection model

| # | Finding | Status |
|---|---|---|
| S1 | Only one commit can be selected at a time: "Note that you cannot select more than one commit at a time." | confirmed ([Map View wiki, Navigating](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)) |
| S2 | Users have asked for multi-select (to cherry-pick a group of commits). The request is still open, so multi-select does not exist. | confirmed ([GitUp #969](https://github.com/git-up/GitUp/issues/969)) |
| S3 | You select a commit by clicking it or with the arrow keys. Clicking a commit makes GitUp "display basic information about that commit". | confirmed ([Map View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)) |
| S4 | The full message and diff are **not** shown inline. Space opens Quick View for them ("Highlight a commit and hit the spacebar to quickly see its message and diff"). | confirmed ([gitup.co](https://gitup.co/), [Quick View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Quick-View)) |
| S5 | Esc clears the selection. | confirmed (a contributor's answer on [GitUp #511](https://github.com/git-up/GitUp/issues/511): "pressing esc to deselect followed by any arrow key") |
| S6 | Branches are not selected separately. You select a branch's **tip commit**: "If you want to operate on a branch, be sure to select its tip commit first". | confirmed ([Map View wiki, Tips](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)) |
| S7 | The "basic information" in S3 is drawn as a label or bubble next to the selected node, not in a side panel. | inferred (the wiki says "basic information" but not where it appears; needs a check on a Mac) |

### Movement keys

| # | Finding | Status |
|---|---|---|
| M1 | Once a commit is selected, the arrow keys "jump to neighboring commits". | confirmed ([Map View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)) |
| M2 | Cmd+Up, Down, Left and Right jump to the top, bottom, left and right of the map. | confirmed ([Map View wiki, Keyboard Shortcuts](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)) |
| M3 | With nothing selected, pressing an arrow key selects HEAD. This is the documented answer to "jump to HEAD", which has no key of its own. | confirmed ([GitUp #511](https://github.com/git-up/GitUp/issues/511), closed after that answer) |
| M4 | Left and right only reach a commit that sits **beside** the current one on screen. From a commit where other branches fork off lower down, the right arrow cannot reach those branches. Issue #206 proposes "the commit to the right and below" and an Opt+Right "go to the branch" key. Both are still unimplemented. | confirmed ([GitUp #206](https://github.com/git-up/GitUp/issues/206), open) |
| M5 | Up and down follow visual position (time order), not strictly first-parent. | inferred (the wiki says "neighboring" rather than parent or child, and #206 describes movement in screen terms; needs a check on a Mac) |
| M6 | There are no documented keys for parent, child, next branch tip or HEAD. | confirmed absent from the [Map View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View). Feature requests for vim `j`/`k` ([#605](https://github.com/git-up/GitUp/issues/605)) and a shortcut cheat sheet ([#285](https://github.com/git-up/GitUp/issues/285)) are still open. |
| M7 | The map scrolls to keep the selected commit visible. | inferred (needed for M1 and M2 to be usable; not stated anywhere) |

### Actions on the selected commit

| Key | Action | Status |
|---|---|---|
| Space | Quick View (message and full diff). Opt-Space opens the external diff tool instead. | confirmed ([Quick View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Quick-View)) |
| Return | Check out the branch whose tip is selected. On a plain commit or a remote tip it checks out a detached HEAD. If several local branches share the commit, pressing Return again cycles through them. | confirmed ([Map View wiki, Checking Out](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)); the cycling has a known worktree bug ([GitUp #2818](https://github.com/git-up/GitUp/issues/2818)) |
| `.` (period) | Opens the context menu for the selected commit. | confirmed ([Map View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)) |
| Cmd-C | Copies the commit's SHA-1. | confirmed ([Map View wiki, Tips](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)) |
| Letter Quick Keys (for example E to edit the message, then Opt-Return to save) | Each context-menu operation shows its own one-key shortcut. | confirmed ([Map View wiki, Quick Keys](https://github.com/git-up/GitUp/wiki/Using-GitUp-Map-View)); the full key list is only shown in the app |
| Cmd-Z | Undo. | confirmed ([gitup.co](https://gitup.co/)) |

### Quick View navigation (related)

Inside Quick View, Cmd+Up and Cmd+Down load the previous and next commit, and plain Up and Down move between files. When Quick View is opened from the map, "next and previous refer to ancestors and descendants". From search results they step through the result list instead. ([Quick View wiki](https://github.com/git-up/GitUp/wiki/Using-GitUp-Quick-View), confirmed.) This is the only place GitUp documents moving along ancestry. In the map itself, movement is spatial.

The HEAD Ancestors pane (Repository > Browse HEAD Ancestors…) lists the first 1,000 ancestors of HEAD. You move through it with the mouse or arrow keys and can jump to any of them in the map ([wiki](https://github.com/git-up/GitUp/wiki/Browsing-HEAD-Ancestors-with-GitUp), confirmed).

## git-down today (#295)

Window-level key handling is in `src/main/kotlin/com/codymikol/windows/GitDown.kt` and calls `MapState.selectAdjacentNode(rowOffset, laneOffset)` in `src/main/kotlin/com/codymikol/state/MapState.kt`:

- **Up/Down** move ±1 row through the ordered commit list, regardless of lane, and stop at the ends of the **loaded window**.
- **Left/Right** move to lane ±1, picking that lane's commit nearest the current row (the upper one on a tie). They do nothing if that lane has no loaded commit.
- **Nothing selected** (or the selection has been paged out): any arrow selects `commits.first()`, the top loaded commit.
- Single selection. Clicking a selected node again clears it (`toggleSelectedNode`). Right-click always selects the node.
- Space opens Quick View (#254), Enter does a detached checkout (#279), and I diffs against HEAD (#280).
- The map scrolls to keep the selection on screen (MapView.kt).

## Differences from git-down (#295)

| Area | GitUp | git-down | Gap |
|---|---|---|---|
| Starting point with no selection | Arrow selects **HEAD** (M3) | Arrow selects the **top loaded commit** | Start from `headSha` instead |
| Clearing the selection | **Esc** clears it (S5) | Only by clicking the selected node again | Add Esc to deselect on the map |
| Edge jumps | **Cmd+Arrow** jumps to the top, bottom, left or right of the map (M2) | None | Add Ctrl/Cmd+Arrow. "Bottom" interacts with lazy paging (load more, or stop at the loaded window) |
| Sideways movement | Only to a visually adjacent commit; known weakness #206 (M4) | Nearest commit in lane ±1 at any row distance | git-down is already **more permissive** than GitUp. It may jump far up or down, which is the fix #206 asks for. Keep it |
| Up/Down | "Neighboring" commit on screen (M1, M5 inferred) | ±1 row in the commit list, ignoring lane | Probably equivalent. Confirm whether GitUp's Up/Down stays in the lane |
| Return on a branch tip | Checks out the **branch**, and repeated presses cycle through branches on the same commit | Detached checkout of the commit (#279) | A behaviour gap; belongs to a checkout ticket rather than navigation |
| Context menu from the keyboard | `.` | None (right-click only) | Add `.` |
| Copy SHA | Cmd-C | None known | Add Ctrl/Cmd-C |
| Letter Quick Keys | One-key edit operations (E, …) | Only `I` (diff with HEAD) | Out of scope for navigation |
| Multi-select | Not supported (S1, S2) | Not supported | Same |
| What the selection shows | A brief info label in the map; message and diff in Quick View (S3, S4) | Detail card on the selected node; Quick View on Space | Roughly the same |
| Jump to parent, child or branch tip | Not available (M6) | Not available | Same. A chance to improve on GitUp, not a parity item |

## Open questions that need GitUp running on a Mac

1. When nothing is selected, does an arrow key select HEAD or the first visible commit, and does the direction matter? (#511's answer suggests HEAD.)
2. Do Up/Down stay in the current lane or column, or move to the next commit in time across lanes? What happens at a merge or fork?
3. What exactly do Left/Right pick? Same row only, or the nearest node in the next column within some distance? Does Left from a branch move onto its parent line?
4. Do Cmd+Left/Right go to the leftmost or rightmost **column** at the current height, or to a corner?
5. What does the "basic information" for a selection look like (bubble or label contents), and does arrow-key selection show it too?
6. Does the map scroll or centre on the selection when it moves off screen, and is the movement animated?
7. Does Esc do anything else in the map, such as cancel a search?
8. Is there a menu command for jumping to HEAD in the current version (#511 was closed without one)? Can the full list of Quick Keys be read from the context menu?
