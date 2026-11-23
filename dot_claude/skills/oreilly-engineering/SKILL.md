---
name: oreilly-engineering
description: Conventions for working as an O'Reilly Media software engineer. Use whenever the work touches O'Reilly projects — repos in the oreillymedia GitHub org (git remote contains `oreillymedia`), O'Reilly services (chassis, groot, cowbird, etc.), Jira project keys like METACON, or internal hosts (*.oreilly.com, *.oreilly.review, *.gcp.oreilly.com). Applies to writing code, branching, committing, opening PRs, running tests, and deploying. Not for personal or non-O'Reilly projects.
---

# O'Reilly Engineering

## When this applies

- `git remote -v` shows `oreillymedia/` in the URL.
- The branch, commit, or request references an O'Reilly Jira key (e.g. `METACON-1234`).
- The request mentions internal hosts, QA/prod environments, or O'Reilly service names, even outside a repo.
- The repo's CLAUDE.md or `application.json` indicates a chassis project.

## When it does not apply

- Personal repos, dotfiles, and forks outside the oreillymedia org.
- Open-source work that only depends on an O'Reilly library.
- Repo-specific CLAUDE.md instructions always take precedence over this skill.

## Routing

Use the existing O'Reilly skills and agents instead of working from memory or ad-hoc commands.

| Task | Use |
|---|---|
| Chassis config, regen, `application.json`, features, upgrades | `orm-claude-chassis:chassis` |
| Reading Jira tickets (read-only) | Atlassian MCP read tools (`getJiraIssue`, `searchJiraIssuesUsingJql`, `listJiraIssueComments`) |
| Build status, CI logs, test results | `orm-claude-jenkins:jenkins` |
| What's in QA/prod, pending promotion | `orm-claude-cortex:deploy-status` |
| Service health, errors, latency | `orm-claude-datadog:dd-health`, `orm-claude-datadog:datadog-conventions` |
| Internal how-to, platform and deploy docs | `orm-claude-devdocs:orm-devdocs` |
| Finding code or API contracts across repos | `orm-claude-repo-explorer:repo-explorer` |
| Running tests in a chassis project | `orm-claude-testing:test` |
| Writing Django tests | `orm-claude-testing:orm-backend-test-writer` |
| Writing Jest/Cypress tests | `orm-claude-testing:orm-frontend-test-writer` |
| PR descriptions, commit bodies, design docs | `orm-claude-tech-writing:tech-writing` |
| Splitting a large branch into stacked PRs | `orm-claude-stack-prs:stack-prs` |
| Authenticated requests to oreilly.com / .review | `orm-claude-http:orm-http` |
| Terraform via Argo | `orm-claude-argo-submit:orm-argo-submit` |
| `*.local` URLs, QA proxy issues | `orm-claude-local-platform:local-platform` |

If an internal host times out or the Atlassian MCP fails to connect, flag the VPN first (`orm-claude-vpn-reminder:vpn-reminder`).

## Git and PR workflow

### Branches
- Name branches `<JIRA-KEY>-short-kebab-description`, e.g. `METACON-3583-replace-postmarker`.
- Branch from the repo's default branch (usually `main`). Never commit directly to it.

### Commits
- Subject: `<JIRA-KEY>: summary in plain imperative form`. Use `chore: ...` when there is no ticket.
- Default to the subject line only. Add a body only for very intensive changes, and keep it brief.
- Follow the repo's own recent `git log` if it differs from this format.

### Pull requests
- Title matches the commit format: `<JIRA-KEY>: summary`.
- **Always use the repo's PR template.** Before writing a PR body, look for it in this order:
  1. `.github/pull_request_template.md`
  2. `.github/PULL_REQUEST_TEMPLATE.md`
  3. `docs/pull_request_template.md`
  4. `pull_request_template.md` at the repo root
  5. `.github/PULL_REQUEST_TEMPLATE/` (multiple templates: choose the one that fits, or ask)
- Fill in every section, keeping its headings and order. Replace the `_Ex: ..._` placeholder text with real content. If a section doesn't apply, write "N/A" rather than deleting it.
- If the repo has no template, use a direct, succinct overview of the changes as the body.
- Do not report local test results in the description. CI runs the tests when the PR is opened.
- "How will this be QA'd" must give concrete steps a reviewer can follow, not "run the tests".
- Open as a draft unless told otherwise. For large changes, offer `orm-claude-stack-prs:stack-prs`.

## Jira conventions

- Every branch, commit, and PR carries the Jira key. Ask me for the key if none is evident.
- Link tickets as `[KEY-123](https://jira.cloud.oreilly.com/browse/KEY-123)`.
- Never make any change in Jira (create, edit, comment, assign, transition, link). I handle all Jira changes myself.
- Reading tickets through the Atlassian MCP read tools is fine.
- Non-ticket work uses `chore:` in commits and PR titles.

## Coding standards

- Follow the repo's existing style, config, and patterns over general preferences. Check `pyproject.toml`, `setup.cfg`, `package.json`, the Makefile, and CI config for the real tools and settings.
- For Python/Django work, use `python-staff-engineer`. For chassis repos, use `orm-claude-chassis:chassis` and never hand-edit generated files; use the regen flow.
- **Run tests, linting, formatting, and management commands in containers with `docker compose`**, not against the host Python or Node:
  - Read `docker-compose.yml` for the service names; do not guess them.
  - Django management commands: the `manage` service, e.g. `docker compose run --rm manage <command>`.
  - Tests: generally use the `tests` service, e.g. `docker compose run --rm tests <path>`. Check the compose file to confirm it exists and how it is invoked.
  - Linters and formatters: use the service or command the repo's Makefile/CI uses, run through `docker compose`.
- Add or update tests with every behavior change. Run the relevant tests and the linter before calling work done.
- New tests use pytest patterns (plain `assert`, fixtures, `pytest.mark.parametrize`), not `unittest.TestCase`. Existing unittest-style tests can stay as they are when they are only being updated; do not convert them.
- Migrations: check that they are reversible and safe to run against production data. Never edit a migration that has shipped.
- Never commit secrets, tokens, or `.env` files.
- Keep changes scoped to the ticket. Mention unrelated problems instead of fixing them in the same change.

## Environments and access

- Environments: local (`*.local`), QA (`*.oreilly.review`), prod (`*.oreilly.com`).
- Internal hosts (`*.gcp.oreilly.com`, `jira.cloud.oreilly.com`, Jenkins, devdocs) need the VPN.
- Treat QA as shared: do not run destructive or bulk operations there without confirming.
- Prefer read-only access to prod (Datadog, Sentry, Cortex, deploy status) for investigation.
- Authenticated HTTP calls go through `orm-claude-http:orm-http`.

## Safety rules

Ask for explicit confirmation before:
- Pushing, force-pushing, opening or merging PRs, or commenting on PRs.
- Deploying, promoting a build, or triggering Jenkins or Argo jobs.
- Running Terraform, `orm-argo-submit`, or any infrastructure change.
- Writing to prod or QA data, or running bulk or destructive commands against either.
- Submitting a paid `research-agent` run unless I asked for it by name.
- Posting content to any external service (Slack, GitHub, Datadog notebooks, artifacts).

Never:
- Make any change in Jira.
- Bypass hooks, CI, or branch protections (`--no-verify`, force-push to `main`).
- Paste secrets, tokens, or customer data into commits, PRs, tickets, or tool inputs.

## Communication

### With me (chat)
- Follow my global CLAUDE.md: direct, succinct, lead with the answer, no preamble or closing summary.
- Report failures with the exact error output.

### Writing for teammates
Applies to PR descriptions, commit bodies, design docs, and incident write-ups.
- Use `orm-claude-tech-writing:tech-writing` for anything longer than a sentence or two.
- Write for an engineer with no context on the task: state the problem before the solution.
- Explain why, not just what. The diff already shows what.
- Name specifics: ticket keys, service names, environments, endpoints, error messages.
- Call out risks, tradeoffs, and anything the reviewer should check closely.
- Do not report local test results; CI covers them. Say plainly what was not verified.
- No filler, hype, or marketing language.

### Incidents and production issues
- Separate facts (observed, with timestamps and environment) from hypotheses.
- Link the Datadog or Sentry evidence.
- Note impact, current status, and next step.

### Attribution
- Follow the attribution lines specified in the session for commits and PR descriptions.

