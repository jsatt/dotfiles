---
name: session-context
description: Persist and resume per-work context in ~/dev/sessions. Use at the start of every session (before exploring code) to check for existing work on the same ticket or topic, and throughout the session to save context, proposals, and artifacts so work can resume in a new session. Also handles archiving finished work when the user asks.
---

# Session Context

Store state for each unit of work in `~/dev/sessions/` so a new session can pick up where the last one stopped.

## Layout

    ~/dev/sessions/
      tickets/<TICKET>/        e.g. tickets/METACON-123
      topics/<helpful-name>/   e.g. topics/claude-session-skill
      archive/
        tickets/<TICKET>/
        topics/<helpful-name>/
          meta.md              metadata and one-paragraph summary
          context.md           running state, rewritten as work progresses
          proposal.md          proposed approaches, created when first needed
          artifacts/           anything else worth keeping: notes, queries, output, drafts

Each work folder has the same contents (shown once, under `archive/topics/`). Ticket folder names use the ticket key exactly as written (uppercase, with project prefix). Topic names are short, lowercase, kebab-case, and describe the work.

## At session start

1. If `~/dev/sessions/` is missing, create it with `tickets/`, `topics/`, and `archive/`.
2. List `tickets/*` and `topics/*`. Read only the `meta.md` of candidates. Do not search `archive/` at this stage.
3. Match against the user's first message, the current git branch, and the cwd repo:
   - Ticket key present in the message or branch: use `tickets/<KEY>` if it exists.
   - No ticket: compare the request to `summary` and `title` in each `topics/*/meta.md`.
4. If there is a match, read its `context.md` and `proposal.md` (if present), and list `artifacts/`. Tell the user in one or two lines what was found and what the recorded next steps are. Then continue.
5. If several folders plausibly match, ask one question to pick.
6. If nothing active matches but a ticket key or topic matches a folder under `archive/`, tell the user it is archived and ask whether to restore it or start fresh. Do not restore or read it further without their answer.
7. Create a new folder only when nothing matches, and say which name was chosen. Never create a duplicate for work that already has a folder.

## meta.md

    ---
    title: <short title>
    ticket: <KEY or none>
    status: active | blocked | done | parked | archived
    created: YYYY-MM-DD
    updated: YYYY-MM-DD
    archived: <YYYY-MM-DD, only once archived>
    repos: [<repo names or paths>]
    branch: <branch, if any>
    summary: <one or two sentences: what this work is and why>
    ---

Keep `summary` accurate. It is what future sessions use to decide whether work matches.

## context.md

Sections, in this order, kept current rather than appended to:

- **Goal**: what done looks like.
- **Current state**: what has been done and verified.
- **Decisions**: choices made and why. Reference `proposal.md` rather than repeating it.
- **Next steps**: ordered, concrete.
- **Open questions**: things awaiting the user or another party.
- **Pointers**: key files, PRs, tickets, URLs.

## proposal.md

One file per work folder. Structure:

    # <title>

    <Preamble: problem, constraints, and any details common to all options.
    Omit if there is nothing shared.>

    ## Option A: <short name> (proposed | approved | rejected | superseded)

    <Approach, file changes, trade-offs.>

    ## Option B: <short name> (proposed | approved | rejected | superseded)

    ...

    ## Decision

    <Which option was chosen, by whom, when, and any changes made to it.>

A single proposal is still written as `Option A`. When the user asks for a revised or new proposal, update this file in place: edit the affected option, add a new option, or mark old ones `superseded`. Do not create additional proposal files.

## Saving

- Update `context.md` and `meta.md` (`updated`, `status`) after a milestone, after a decision, when a proposal is approved or rejected, and when the user says they are wrapping up or switching sessions.
- Keep `proposal.md` in step with what was shown to the user, including its statuses and the `Decision` section.
- Put large or reusable outputs in `artifacts/` rather than `context.md`.
- Do not store secrets, tokens, or credentials.
- Writes to the work's own folder in `~/dev/sessions/` do not need per-change approval. Changes to any file outside `~/dev/sessions/` still do.
- Do not mention routine saves to the user. Report only if a write fails, with the exact error.

## Archiving

Only when the user explicitly asks to archive (or restore) a piece of work. Never archive on your own, even if the work looks finished; at most, mention that it could be archived.

1. Make a final update to `context.md`, and in `meta.md` set `status: archived`, `updated`, and `archived` to today's date.
2. Move the whole folder, preserving its group: `tickets/<KEY>` to `archive/tickets/<KEY>`, `topics/<name>` to `archive/topics/<name>`.
3. If the destination already exists, stop and ask. Do not overwrite or merge.
4. Confirm the new path in one line.

Restoring is the reverse move, set `status: active`, remove `archived`, and likewise only on request.
