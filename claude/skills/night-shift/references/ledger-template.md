# Ledger template

Copy this into the ledger file at the start of the run (Phase 0) and keep it current. It is the anchor
and the memory of the run: re-read the Anchor before every phase, and write the resume checkpoint so a
new session could pick up after a context reset or a usage stop.

```markdown
# Night shift, <date>

Claude worked on <project> unattended from <start time> while <the user> was away (back around
<return time>). This file is the anchor and the ledger: re-read it before every major step. The
report is at the end.

## Anchor

**North star.** <one or two sentences from the interview>

**Answers (interview, <date and time>)**

| # | Question | Answer |
|---|---|---|
| 1 | ... | ... |

**Overrides for this run.** <project or CLAUDE.md rules the interview set aside, such as "wait for
approval between phases", and why>

**Hard lines that stay.** <SKILL.md rule 2 plus the project's own>

**Skills.** <the skills used, and which ones were missing and replaced by their fallback>

**Branches or folders.** <base, integration branch, stream branches; or the output folders>

## Time log

| Time | What |
|---|---|
| <hh:mm> | Interview answered |
| <hh:mm> | Run started |

## Spend log (cap <amount, or "nothing paid">)

| Time | What | Calls | Cost |
|---|---|---|---|
| | **Total** | | |

## Plan

<written from the council's verdict: what and why, then the streams table>

| Stream | Branch or folder | Scope | Owns (others keep out) | Start | Done when | Verified by | Kill |
|---|---|---|---|---|---|---|---|

**Shared files.** <who owns them; other streams add at most one-line hooks and say so>

**Merge order.** <order; full tests and build after every merge; a merge that turns them red is
reverted and listed>

**Rest of the window.** <break-it, merge freeze, review passes, report time>

**Cut list.** <left out on purpose, and why>

## Progress

<notes for the report, added as they come up>

### Resume checkpoint (<hh:mm>)

- Merged: ...
- Running: ...
- Next: ...
- Last full test run: ...
- Usage: weekly <n> %, session window <n> %

## Decisions

- **<hh:mm> <topic>.** <what was decided, the options, why>

## Report

<from report-template.md, written at the end and updated after every later round>
```
