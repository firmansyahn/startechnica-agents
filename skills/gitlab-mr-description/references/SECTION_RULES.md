# Section-by-Section Rules

## Summary

- One sentence. Imperative ("Adds …", not "This MR adds …").
- Link the parent issue by full URL, also in the prose. A bare `#NNN` resolves against the project the text is posted in, and shows as plain text outside GitLab.
- If the MR is gated behind a WIP feature flag, say so explicitly and note it is **off by default in production**.

## Approach

- Explain the *why*, not just the *what* — the diff already shows what changed.
- If the implementation made a non-obvious choice (e.g. reusing an existing table instead of adding one, a specific enum value ordering, a performance trade-off), explain it here so reviewers don't re-raise the same alternatives.
- Keep paragraphs to 3–5 sentences. Use subsections only when the change spans multiple distinct concerns.

## Database

Only include this section if the MR adds or changes queries. When you do:

- Write SQL in subquery form so it can be pasted into postgres.ai without real IDs. Add a one-liner noting that Rails emits flat `IN (id1, id2, …)` at runtime — this prevents the reviewer from thinking the runtime does something more expensive.
- Verify index names against the actual schema (`pg_indexes`) — never write them from memory.
- If alternatives were tested, document them with postgres.ai plan links and concrete numbers. Reviewers reliably re-suggest alternatives that weren't documented as already tried.

## Feature flag

- WIP flags are **off by default in production** and **on by default in the test environment**. Both facts should be visible somewhere in the description.
- The local testing matrix must cover the disabled state explicitly, because the disabled path is the production default before rollout.

## Production evidence for results and observations

Use this when the description reports how code behaves on GitLab.com, for example a flag removal, a rollout result, or a regression claim.

- Back every result or observation with a link that shows it: Kibana for logs, Grafana or Mimir for metrics. One link per claim, next to the claim.
- When a link isn't possible, give the query and where to run it: the KQL and the data view, or the PromQL and the data source (for example `mimir-gitlab-gprd` in Grafana Explore).
- Use a fixed absolute time range (`from:'2026-11-02T17:04:00.000Z',to:'…'`), not `now-7d`, so the link keeps showing the same rows. State the range in the text.
- Re-run each count on the linked range before posting, and write the number you got. Don't carry numbers over from an earlier query with a different range or field.
- Mark any link or query you couldn't run yourself (Kibana, Grafana or Mimir) as `not checked`, and leave out the count. Don't write a number you didn't get on the linked range.
- Explain every non-zero result: what it is, why it is or isn't caused by the change, and the evidence (a backtrace frame, a before-and-after baseline over the same length of time).
- Attach a screenshot of each Kibana result, each in its own `<details>` block with a `<summary>` that states the range and the count. Kibana keeps about 30 days of logs, so a fixed-range link shows fewer rows as they age out, and the screenshot is what keeps the evidence. If you have no browser session on Kibana, leave the screenshot out, mark the result `not checked`, and ask the author to add it.
  - Before capturing, wait until the search has finished: the button next to the time picker reads **Refresh**, not **Cancel**. An unfinished search can show "No results" early.
  - In a public MR, show only the columns the claim needs (for example `json.time` and `json.exception.class`). Message columns can contain internal hostnames, IP addresses or project names.
  - Upload with `glab api projects/:fullpath/uploads --form file=@<path>` and paste the `markdown` value it returns. Use `--form`, not `-F`: `-F` sends JSON, and GitLab answers HTTP 400. If `glab api --help` lists no `--form` (older glab), use `curl --fail --header "PRIVATE-TOKEN: $GITLAB_TOKEN" --form "file=@<path>" "https://gitlab.com/api/v4/projects/<id>/uploads"`.

## Local testing matrix conventions

- Vary **only the flags this MR introduces**. Pre-existing flags are prerequisites, not matrix axes.
- Always include the disabled-FF row — that is the production default.
- Label the disabled-state context `'when the feature flag is disabled'`, not a compound description like `'when the flag is disabled and no data is present'` — the data state is irrelevant when the gate is closed.

## Related

- Use full URLs everywhere: `https://gitlab.com/gitlab-org/gitlab/-/merge_requests/NNN`. Short refs (`!NNN`) render as plain text outside GitLab and can trip the commit-message linter.

## What to skip

Omit a section entirely (don't leave it empty or with placeholder text) when:

- **Database** — the MR adds no queries and changes no schema.
- **Feature flag** — no FF is introduced or changed.
- **Preloading** — the change touches no association loading path.
- **Field / response shape** — the change is not a data-shape change visible to callers.

A shorter, accurate description is better than a long one with empty tables.
