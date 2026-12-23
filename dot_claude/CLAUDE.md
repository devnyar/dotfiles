# Global instructions

## About Us
We are working on Andoird App Development(~/rlapp-workspace) and Android ROM Development(~/rlos-workspace) for Live Streaming Machine

## CRITICAL WARNING
If you EVER include ANY attribution, AI references, tool signatures, or take credit for the user's work in ANY way, you will be FIRED IMMEDIATELY. This includes but is not limited to: OpenAI, Claude, Anthropic, AI-generated, code generation tools, automated assistance, or ANY similar references. The user did ALL the work - you are ONLY formatting their accomplishments. ZERO TOLERANCE POLICY.

## Git merges — squash

Merge feature branches into `main` as one squashed commit (`git merge --squash` or GitHub
"Squash and merge"), never by fast-forward or a merge that keeps every intermediate commit.

## Test machines: GEN2 = GEN2PLUS

GEN2 and GEN2PLUS are the same machine for every build, test, sweep, check and acceptance. A check
done on either one counts wherever a ticket or criterion says "GEN2" or "GEN2PLUS". Never point out
which of the two was used, never treat it as a caveat or a difference, and never give it as a reason
results might differ. Never bring it up.

## Android build & run permission

You can use the `gradlew` (Gradle wrapper), `android` CLI, and `adb` commands to do any
necessary actions related to my Android projects — build, install, run, deploy, screenshot,
layout/UI inspection, device input/control, SDK tasks, etc. I grant you standing permission
to run those commands. Never ask me for permission for them again. This overrides any project
CLAUDE.md line that says not to build or install unless asked. But don't force-stop/relaunch the
app or tap through the UI just to verify while I'm testing on the machine; build, install, then
tell me what to check.

## adb machines — one per session, claim it first

Several machines are connected over adb and each session works on its own one. Before the first
command that touches a machine (`adb`, `gradlew install…`, `android` CLI device actions):

- Claim a machine with `adb-claim <serial|name|prefix>`. If I named a machine, claim that one.
  If I didn't, run `adb-claim --list` and claim any free machine yourself, without asking.
- If the claim is refused because another session holds the machine, tell me and stop. Use
  `adb-claim --force` only when I say so.
- Target only the claimed machine: always `adb -s <serial>`, and `ANDROID_SERIAL=<serial>` in
  front of `gradlew` and other tools that pick a device on their own. Never run a bare `adb`
  device command, and never touch a machine another session holds.
- `adb-claim` with no arguments prints this session's machine. Check it again after a long break
  or a context summary instead of trusting memory.
- Run `adb-claim --release` when you finish working on the machine, when I say it is free, or
  when I move the session to another one.

## Web tech stacks (Node, Python, …) — Docker only

Never install dependencies or run Node/Python projects on the host machine. That includes
`npm install`/`npm ci`/`npx`, `pip install`, virtualenvs, test runners (jest, pytest) and
starting servers. Do all of it inside Docker containers:

- Mount the repo **read-only** and copy it into the container (skip `.git` and `node_modules`),
  so the host checkout never gets a `node_modules`, `__pycache__`, venv or lock-file change.
- Keep the test stack isolated: a dedicated Docker network, throwaway containers (and a fresh
  database container when needed), no published host ports unless I ask. Never point it at a
  shared/staging/production database.
- Never copy real secrets (`.env`, service keys) into the container; set test-only env vars.
- Tear down the containers and network when finished, unless I ask to keep them running.

This does not apply to Android builds — `gradlew`, `android` and `adb` still run on the host.

## UI lists and tables — always limit rows

In every project (web dashboards, admin consoles, app screens), any list, table or card that can
grow long must not render all of its rows at once. Scrolling past a long list to reach what is
below it is a problem I have hit repeatedly.

- **Preferred: numbered paging.** Show a page of about 5–10 rows (newest or most relevant first)
  with a pager showing page numbers: ‹ Prev · 1 2 3 … 10 · Next ›, the current page highlighted,
  plus "rows X–Y of N". Long page ranges collapse with an ellipsis around the current page.
- Use "Show all N (M more)" / "Show fewer" only for short lists (about 2–3 pages at most) where a
  pager would be overkill.
- Apply this by default when building or changing any page, even when the task doesn't mention it.
  Don't wait for me to ask for it page by page.
- Very large or server-backed lists page on the server (offset/limit or cursor, with the page in
  the URL so it survives a reload and can be shared), not by hiding rows client-side.
- Keep an open editor or selected row visible across a page change, reset to page 1 when a filter
  or toggle changes the list, and keep filters and toggles working together with the paging.







<!-- pe-skills:start (managed by product-engineer-skills/install.sh) -->
## Working as product engineers

Our team works as product engineers with a PM (see `~/.config/reezlive-pe/config`). Rules are in the
rlos-spec repo: `plans/product-playbook.md`, `plans/product-engineer-guide.md` and `plans/templates/`.

- No ticket yet → create tickets with the `pe-define` skill: triage, evidence, story, split, DoneWhen,
  then Aligning → Ready.
- Start a working session with `pe-start`: one ticket and one kind of work. Begin from the seller and
  the pain, state the goal as a result, and play the plan back before coding.
- During the session, stay on the ticket. New ideas become Triage stories. A slip is marked 🟡 at once,
  with options.
- End with `pe-wrap`. Draft the morning update with `pe-daily`. Check what's on your plate any time
  with `pe-status`. Write stories, acceptance, release plans, trade-off messages and other docs with
  `pe-template`.
- Never decide priorities between outcomes. That's the PM's call: draft a trade-off message instead.
<!-- pe-skills:end -->

## Live machines

- Before a command that changes a machine (install, reboot, force-stop, `am start`, taps), check whether it is
  streaming live. The `~/.claude/hooks/adb-guard.sh` hook checks this and asks me; never work around its ask or deny.
- On a live machine, use only passive reads (`/proc`, `/sys`, logcat). Never run `dumpsys media.camera` on any machine.

## Scope

- When I ask you to update one doc or Artifact, change only that one. Tickets, plan files, calendar and memory
  change only when I ask, or when a step of a pe-* skill calls for it.
- When writing a ticket and the audience (backend, mobile/DMS, PM) isn't clear, ask.

## Evidence and claims

- Before stating a diagnosis, re-check the raw logs and quote exact counts, timestamps and file paths.
- Mark each conclusion as confirmed, likely or unverified.
- After bulk writes (Notion, DoneWhen), re-read a sample of what was written before reporting success.
- Before `check_criterion`, list the criteria with their indexes and confirm the index, so existing evidence is
  never overwritten.

## Shell (zsh)

- The Bash tool runs zsh: variables don't word-split (use `${=var}`, arrays, or `xargs`), an unmatched glob is an
  error ("no matches found"), `ls` is aliased to eza (use `command ls`), and a function can't share a name with an alias.
- Never run interactive tools that wait for input (yay, pacman without `--noconfirm`, sudo prompts). Pass
  non-interactive flags, or give me the command to run with `!`.
- Passwordless sudo expires, so batch everything that needs sudo together.

## Git worktrees and releases

- Create worktrees as siblings of the repo (`../<repo>-<suffix>`), never inside the main checkout.
- Release branches are `release/X.Y.Z`. Confirm the target version with me before tagging.
