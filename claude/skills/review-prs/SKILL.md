---
name: review-prs
description: >
  Review the pull requests waiting on you. With no PR given, finds the PRs that name you personally
  as a reviewer and opens one Rex tab per PR, each running its own Claude session that reviews that
  PR. With a PR given, reviews it in this session: /code-review plus the repo's own review rules,
  verifies the findings, then reports in plain language and drafts a postable review — without
  being asked twice. Triggers on "what needs my review", "review my PRs", "check PRs assigned to
  me", "draft a review for #N", or /review-prs [owner/repo#N]. The go-ahead is needed only to
  publish. Needs Rex.
---

Turn a review queue into one review session per PR, without checking what is waiting by hand.

Two modes, chosen by the argument:

- **No PR given** → [Dispatch](#dispatch). Find the queue, open a tab per PR, stop.
- **A PR given** (`owner/repo#N`, `#N`, a PR URL, "draft a review for #N") → [Review](#review),
  in this session.

# Dispatch

The dispatcher finds and hands off. It reviews nothing and summarises nothing: each review, its
follow-up questions and its posting happen in that PR's tab.

## Phase 0 — Find the queue

Resolve the login first: `gh api user --jq .login`.

Two different questions, and the difference matters:

```sh
# named personally as a reviewer — this is "explicitly assigned to me"
gh api -X GET search/issues -f q='is:open is:pr user-review-requested:@me' -f per_page=50 \
  --jq '.total_count, (.items[] | "\(.repository_url|split("/")|.[-2:]|join("/"))#\(.number)\t\(.user.login)\t\(.title)")'

# the above PLUS ones routed via a team or CODEOWNERS
gh api -X GET search/issues -f q='is:open is:pr review-requested:<login>' -f per_page=50 --jq '...'
```

Default to the personal set. **Name the team-routed remainder in one line and offer it** — do not
silently open tabs for them, and do not silently drop them either.

Never use `gh search prs`: it returns partial results under secondary rate limits without saying so.

## Phase 1 — One tab per PR

For each PR, `owner/repo#N`:

1. **Find the local clone.** Look at the folders next to the current repo's root
   (`git rev-parse --show-toplevel`, then its parent) and pick the one whose
   `git -C <dir> remote get-url origin` names `owner/repo`. Match on the remote, not the folder
   name. No match → don't clone; list the PR under "no local clone".
2. **Skip what is already open.** The tabs live in a Rex session labelled `review-prs`, and each
   tab is labelled `repo#N`. `rex window ls -s review-prs --json` lists them in
   `.windows[].label`. A PR whose label is there is "already open": don't open a second tab and
   don't re-review. If the author pushed since, the user asks in that tab.
3. **Open the tab.** The session may not exist yet (`window ls` fails). Then create it with the
   first tab; otherwise add a tab without taking focus:

   ```sh
   cmd=(claude -w "review-<repo>-<N>" -n "<repo>#<N>" --permission-mode auto "/review-prs <owner>/<repo>#<N>")
   rex new review-prs --window "<repo>#<N>" -c "<clone>" --json -- "${cmd[@]}"           # first tab
   rex window new -s review-prs "<repo>#<N>" -c "<clone>" --focus=false --json -- "${cmd[@]}"
   ```

   `-w` gives the tab its own worktree under `<clone>/.claude/worktrees/`, so tabs never share a
   checkout and the user's own checkout is never touched. On exit Claude Code asks whether to
   keep it. A clone Claude Code has not opened before asks for workspace trust once, in the tab.

Then print one line per tab opened, `repo#N · title · author`, followed by the "already open" and
"no local clone" lines if any, and the team-routed offer. Nothing about findings. Stop.

If the user takes the team-routed offer, run Phase 1 for those PRs.

# Review

One PR, reviewed in this session. No sub-agent: follow-up questions come to this session, and
only the session that read the code can answer them.

Run straight through to a drafted review. There is exactly one stop: publishing. Do not pause to
ask whether to draft — the draft costs the user nothing and waiting costs them a round-trip.

## Phase 1 — Check out and review

1. **Work in a disposable worktree.** In a dispatcher tab you already are one
   (`.claude/worktrees/` in the path). Anywhere else, call `EnterWorktree` first; never check a
   PR out in the user's own working tree.
2. Check out the PR head detached: `git fetch origin pull/<N>/head && git checkout --detach FETCH_HEAD`.
   The diff range is `git diff origin/<base>...HEAD`.
3. `gh api repos/{owner}/{repo}/pulls/{n}` for author, draft status, base, head, changed files,
   additions/deletions, and `.body` for the description. Bare `gh pr view` fails on some orgs
   (Projects-classic deprecation); `--json` or the REST path avoids it.
4. Invoke the `code-review` skill at `high`. **Never `--comment` or `--fix`** — read-only, this is
   someone else's PR.
5. Apply the repo's own review rules if `.claude/rules/` exists — read `index.md`, load the rules
   whose trigger glob matches the changed files. Rules the repo marks as required (e.g.
   `severity: must`) outrank everything else you find.
6. **Never report what `npm run lint` already catches.** A finding a linter could have produced
   costs trust in the ones that matter.
7. Know what the diff is *about*, so you know where to press. Analytics → classify every property
   of every event. An edit/update flow → form initialisation, partial vs full payload, validation
   differences from create, failed-save behaviour. A UI-library migration → what the new component
   does that the old one didn't.

## Phase 2 — Verify before you repeat it

A finding from `code-review`'s agents is a lead, not a finding. Before any of it reaches the user
or the PR:

- **Re-check every line number.** They drift, and a wrong one in a posted review is embarrassing in
  a way the prose isn't. Grep for the symbol, don't trust the number.
- **Confirm the single highest-stakes claim yourself.** Anything about personal data leaving the
  browser, data loss, or a security boundary — read the actual code. In practice this is one grep.
- **Check the branch hasn't moved**: fetch `pull/<N>/head` again and compare to `HEAD`.
  Reviewing a stale commit wastes the author's time.
- If two passes disagree — `code-review`'s agents and your own read often do — **say so and give
  the union.** Neither alone tends to be complete.

Correct the report where it's wrong. Don't narrate the correction at length; just carry the right
version forward.

## Phase 3 — Report and draft, in one pass

The PR gets both: the plain-language read *and* a finished draft. Don't offer the draft, produce it.

For the plain-language part, follow the `bro` skill's bar: one human talking to another, no jargon.
That means:

- Lead with what the reader would *notice*, not the mechanism. "The '+ Translate' menu gets sliced
  off" before "AccordionContent carries `ui:overflow-hidden`".
- Concrete reproduction over category names. "Select 60 tickets, pick an assignee" beats "missing
  guard".
- Say what is genuinely fine. A review that only lists problems reads as a hostile skim.
- Rank by consequence, not by how interesting the bug is.

End with the call the user actually has to make — which is only ever whether to post.

## Phase 4 — Draft format

Write the draft to the scratchpad directory and show it inline.

Structure that works:

```
<One short paragraph crediting what holds up — name the specific calls that could have gone
 wrong and didn't. This is not padding; it tells the author you read it.>

### Blocking            ← only if something genuinely cannot ship
### Should fix
### Non-blocking
### Checked and clear   ← the risk areas you cleared, so the author knows the scope of the read
```

Per finding: `file.ext:line`, what's wrong, then **the concrete failure** — inputs and result. Add
the fix when it's short, and the reason the obvious fix is wrong when it is (e.g. "can't just be
`overflow: visible`, the animation needs the clip"). Flag where the PR's own description or docs
now contradict the code — that lands harder than the bug.

Keep the tone collegial. These are colleagues, and the author usually already knows about half of it.

## Phase 5 — Post only on an explicit go-ahead

Posting a review is outward-facing and lands in a colleague's notifications. Never post without the
user saying so for this PR.

When drafting, **recommend an event type and say why**, one line:

- `REQUEST_CHANGES` — something ships that can't be undone (data at a processor, data loss) or the
  PR would merge broken.
- `APPROVE` — real findings, but none needs another round from you.
- `COMMENT` — flag-gated or otherwise unreachable, and you don't want to gate on it.

Post with the body as a file, so quoting can't mangle it:

```sh
jq -n --rawfile b "$SP/pr<N>-review.md" '{body:$b, event:"<EVENT>"}' > "$SP/pr<N>-review.json"
gh api -X POST repos/{owner}/{repo}/pulls/<N>/reviews --input "$SP/pr<N>-review.json" \
  --jq '"posted: \(.html_url)\nstate: \(.state)"'
```

**If approving a body that contains a "Should fix" heading, add one reconciling line at the top** —
otherwise the review contradicts itself. Something like: "Approving — none of this needs another
round from me. #1 is real though, please take it before merging." Tell the user you added it and
what it says.

## After posting

Surface anything the PR thread can't fix. A leak that already shipped behind a flag is not resolved
by the patch that stops it — say so, once, and leave it with the user.
