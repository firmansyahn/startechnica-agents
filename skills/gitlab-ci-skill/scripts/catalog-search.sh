#!/usr/bin/env bash
# Query the GitLab CI/CD Catalog via GraphQL.
#
# Usage:
#   scripts/catalog-search.sh [VERIFICATION] [SORT] [LIMIT] [SEARCH]
#
# Arguments (all positional, all optional):
#
#   VERIFICATION (default GITLAB_MAINTAINED):
#     GITLAB_MAINTAINED            created and maintained by GitLab (tanuki badge).
#     GITLAB_PARTNER_MAINTAINED    independently maintained by a GitLab-verified partner.
#     VERIFIED_CREATOR_MAINTAINED  maintained by a user verified by an administrator.
#     UNVERIFIED                   everything else.
#
#   SORT (default USAGE_COUNT_DESC):
#     USAGE_COUNT_DESC, USAGE_COUNT_ASC
#     LATEST_RELEASED_AT_DESC, LATEST_RELEASED_AT_ASC
#     STAR_COUNT_DESC, STAR_COUNT_ASC
#     NAME_ASC, NAME_DESC
#
#   LIMIT (default 20): number of results to return. Non-negative integer.
#
#   SEARCH (default empty): substring match against name and description.
#
# Output: raw GraphQL JSON on stdout. Pipe through jq or another parser to
# extract fields. The agent typically reads: nodes[].name, .fullPath,
# .description, .topics, .last30DayUsageCount, .starCount, .archived, and the
# latest release tag at .versions.nodes[0].name.
#
# Examples:
#   scripts/catalog-search.sh
#   scripts/catalog-search.sh GITLAB_PARTNER_MAINTAINED
#   scripts/catalog-search.sh GITLAB_MAINTAINED STAR_COUNT_DESC 50
#   scripts/catalog-search.sh UNVERIFIED USAGE_COUNT_DESC 20 terraform
#
# Runs through glab against the GitLab instance glab resolves: GITLAB_HOST when
# set, else the current repository's remote, else gitlab.com. A self-managed
# instance has its own catalog, and `include: component:` takes components
# from the same instance, so search the instance the project lives on; set
# GITLAB_HOST=gitlab.com to browse the public catalog. Needs glab logged in to
# that host (glab auth login). Depends only on bash and glab.

set -uo pipefail

VERIFICATION="${1:-GITLAB_MAINTAINED}"
SORT="${2:-USAGE_COUNT_DESC}"
LIMIT="${3:-20}"
SEARCH="${4:-}"

case "$LIMIT" in
  ''|*[!0-9]*)
    echo "ERROR: LIMIT must be a non-negative integer, got: $LIMIT" >&2
    exit 2
    ;;
esac

if ! command -v glab >/dev/null 2>&1; then
  echo "ERROR: glab is required but not installed (https://gitlab.com/gitlab-org/cli#installation)." >&2
  exit 2
fi

# The GraphQL query. Single-quoted so $variableName inside refers to GraphQL
# variables, not shell variables.
QUERY='query getCatalogResources($verificationLevel: CiCatalogResourceVerificationLevel, $sortValue: CiCatalogResourceSort, $first: Int, $searchTerm: String) { ciCatalogResources(verificationLevel: $verificationLevel, sort: $sortValue, first: $first, search: $searchTerm) { nodes { name fullPath description topics last30DayUsageCount starCount archived versions(first: 1) { nodes { name } } } pageInfo { hasNextPage } } }'

# glab api graphql sends every field except query as a GraphQL variable;
# -F types the integer, -f keeps the enums and the search term as strings.
ARGS=(-f "query=$QUERY" -F "first=$LIMIT" -f "verificationLevel=$VERIFICATION" -f "sortValue=$SORT")
if [ -n "$SEARCH" ]; then
  ARGS+=(-f "searchTerm=$SEARCH")
fi

glab api graphql "${ARGS[@]}"
