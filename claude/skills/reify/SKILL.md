---
name: reify
description: Find rules that live only in people's heads or in prose — implicit state machines, comments that explain special cases, docs that tell the agent what a check could enforce — and propose the structure that should hold each one instead. Reports, then grills through whichever finding the user picks. Use when the user invokes /reify.
disable-model-invocation: true
argument-hint: '[folder, or "this branch"]'
---

# Reify

A rule that lives in someone's head or in prose should live in the structure. Find such rules in
three places, and propose what should hold each one instead.

## Hard rules

- **Read-only.** Never edit, branch, commit or post. Building a fix is a separate request. Trying
  something out is fine in a copy outside the repo.
- **Three lenses only:** `state`, `comment`, `doc`. This is not a code review. Anything else worth
  knowing gets one line at the end of the report.
- **Never weigh effort.** The size of a change, the work of migrating and the number of files
  touched are not reasons to drop a finding, rank it lower or water down its fix. Don't mention
  them as a drawback.
- **"Nothing worth changing" is a valid result.** Don't fill the list.

## What holds a rule

Finding a rule and deciding what should hold it are separate steps. For every rule found, take the
strongest holder that fits:

1. **Type** — the mistake can't be written.
2. **Static check** — compiler setting, lint rule, or a script that reads the source.
3. **Test** — for rules that depend on values at run time.
4. **Prose** — only for rules that need judgement.

Git hooks, CI steps, Claude Code hooks and wrapper scripts are ways to run a check, or to make a
wrong command impossible. Prefer what the project already runs over a new tool. Check what the
language and its tools can really do before proposing something; don't assume a feature exists.

## The lenses

### `state` — implicit state machines

A finding needs both of these:

- You can **name the states and the transitions**.
- You can show at least one of these **in the code**:
  - a combination of fields that must never happen but can be written
  - the same state worked out again in several places
  - a transition guarded in one place and not in another

Look for flags that are set and cleared together, optional fields that are only valid in some
modes, sentinel values (`-1`, `""`, `0` meaning "none yet"), and chains of `if`s that ask the same
question in a different order. Independent booleans that are honestly independent are fine.

The usual fix is one type with a case per state, each case holding only the data valid in it. No
state machine library unless the project already uses one.

### `comment` — comments standing in for a design

A finding is a comment that explains a special case, where a change to code in this codebase would
make the comment unnecessary, and you can sketch that change. The strongest sign is the same
exception explained in several places.

The only exemption is a bug outside the codebase. Everything the project controls is open to
question, whoever wrote it and however settled it sounds. "It's a product decision" explains the
behaviour, not why the code needs a comment to carry it.

A comment that says why, and that no change of structure would make unnecessary, is not a finding.

### `doc` — instructions a check could enforce

Read `CLAUDE.md`, `AGENTS.md`, agent rules, the project's own skills, `README` and `CONTRIBUTING`,
including nested ones. Look only at lines that tell someone what to do or avoid. Descriptions and
design docs are out. So are global skills and memory, unless the user names them.

A finding is a line that something giving the same answer every time could enforce. First check
whether something already does: then the finding is that the line is redundant. Don't trust a test's
name for this. Break the rule in a copy and see whether anything fails.

Propose deleting the line and moving its reason into the check's error message, where it is read
at the moment the rule is broken. Keep the line only if finding out that late is expensive, and
say why.

## Process

### 1. Scope

- **Argument given:** a folder or "this branch" (changes since the merge base with the default
  branch, plus uncommitted ones) narrows all three lenses.
- **No argument:** read all the docs. For code, start from what changes most:
  `git log --since='6 months ago' --name-only --format= | sort | uniq -c | sort -rn | head -40`.

Learn what the project already runs: compiler settings, linters, tests, CI, hooks. Read its
decision records if it has any, and say so when a finding goes against one.

### 2. Search

For a large scope, use up to three read-only sub-agents, one per lens. Give each its lens section
above, word for word, and ask for places and evidence, not fixes.

Read the code behind every candidate yourself. For `state`, find every place that writes the
fields before claiming that something is unguarded. For `doc`, confirm the rule is still true.

When the evidence is that today's code already goes wrong, prove it with a throwaway test in a copy
outside the repo. Say in the report what was run and what was only read.

### 3. Filter

Sketch before and after for each candidate, then drop it if either is true:

- The mistake it prevents **can't be made in today's code**. An imagined future doesn't count.
- The result would be **worse to live with for good**: more concepts to learn, without ruling out
  a mistake.

Merge findings that share a cause: a flag, the comment excusing it and the doc line warning about
it are one finding with three pieces of evidence.

### 4. Report

Start with any bug you proved, in one or two sentences: what happens to the user, and which finding
it belongs to. Say which code was not read.

Then one ranked list in the terminal, at most 6. Rank by how bad the mistake is and how easily today's
code allows it. For each:

- **Title** and tags (`state`, `comment`, `doc`)
- **Where** — `file:line` for every place involved
- **Rule** — one plain sentence
- **Evidence** — the concrete way it can go wrong today
- **Before / after** — a short sketch with real names
- **Held by** — type, static check, test or prose, and why nothing stronger fits

```text
2. A download is loading, failed or ready            state, comment

Where     download.ts:12, :48, :90   list.tsx:31
Rule      A download never shows an old error while it is loading.
Evidence  retry() at :90 sets loading but leaves failed set, so list.tsx:31 shows both.

before    loading: bool, failed: bool, data?: File
after     Loading | Failed(error) | Ready(file)

Held by   type
```

Then one line counting what was left out, and one line for anything outside the three lenses. If
the real problem is a shallow module, point to `/improve-codebase-architecture`.

End with which finding to take first and why, in one sentence, and ask which one to explore.

### 5. Grill the chosen finding

Use the `grill-me` skill if it is available. Otherwise ask in rounds, with a recommended answer to
each question. Settle the states and what each one holds, the transitions and who may trigger
them, what happens to saved data and to callers, and which comments, doc lines and tests go away.

Summarise the agreed shape and stop.
