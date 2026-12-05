---
name: gitlab-mr-description
description: Write or update a GitLab MR description. Reads the branch diff, drafts structured markdown using GitLab's standard sections, and applies conventions for feature flags, database queries, and local testing matrices. Use when opening a new MR or refreshing an existing description.
version: 1.3.0
license: MIT
category: Development Workflow
---

# GitLab MR Description

When invoked, read the branch diff, infer the change's intent and shape, then produce a complete MR description. Fill every section you have evidence for; omit sections that genuinely don't apply. Never leave placeholder text in the final output.

**The project's own MR rules come first.** Check `AGENTS.md` and the files it points to (for example `.ai/merge-requests.md` in gitlab-org/gitlab) for MR description rules. Where they differ from this skill, such as on which template to use, whether to keep sections that don't apply, link headings or quick actions, follow them.

## Step 1 — Gather context

```bash
BASE=$(git rev-parse --abbrev-ref origin/HEAD 2>/dev/null || echo "origin/$(git remote show origin | awk '/HEAD branch/ {print $NF}')")
git diff "$BASE"..HEAD --stat
git log --oneline "$BASE"..HEAD
git diff "$BASE"..HEAD
glab mr view <number> --output json | jq -r '.description'   # live description, if the MR exists
ls .gitlab/merge_request_templates/ 2>/dev/null
```

Answer: *What does this MR add or fix? Why? What surfaces does it touch? Which of the project's MR templates fits the change best?*

Read the chosen template file in full before drafting. Follow its HTML comments, then remove them from the description, except comments that the template or the project's rules say to keep (gitlab-org/gitlab's `Stable Branch.md` does, because Danger reads its `template sourced from` line).

## Step 2 — Write the description

- **Base structure**: the live description, if the MR already has one (see [Updating an existing description](#updating-an-existing-description)). Otherwise the most specific project MR template for the change (the file names say what each is for, such as `Pipeline Configuration.md` for CI changes), then `Default.md` when no specific template clearly fits or when unsure, or else [references/TEMPLATE.md](references/TEMPLATE.md).
- **Fill sections**: use [references/TEMPLATE.md](references/TEMPLATE.md) as the population guide for every heading in the base.
- **Fill gaps**: if the diff touches a surface the base template has no heading for, add that section from [references/TEMPLATE.md](references/TEMPLATE.md).
- **Production results**: back each result or observation with a Kibana, Grafana or Mimir link, or the query and where to run it. See [Production evidence](references/SECTION_RULES.md#production-evidence-for-results-and-observations).
- Fill only sections you have evidence for; omit the rest (unless the project's rules say to keep them); no placeholder text.

### Updating an existing description

The author may have edited the description in GitLab since it was generated, so start from the live description fetched in Step 1, not from a blank page. Reconcile it with your draft using the diff: keep the author's edits, refresh what the code made inaccurate, and add what's new. Use the template only to fill gaps, not to rebuild the structure. The live description is the author's intent; the diff is what the code does. On conflict or doubt, ask the author rather than overwriting.

## References

- **Full section template**: [references/TEMPLATE.md](references/TEMPLATE.md)
- **Per-section writing rules and what to omit**: [references/SECTION_RULES.md](references/SECTION_RULES.md)

