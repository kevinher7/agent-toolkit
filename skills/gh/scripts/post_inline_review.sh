#!/usr/bin/env bash
# Posts a PR review with inline diff comments anchored to specific code lines.
#
# Usage: post_inline_review.sh <OWNER/REPO> <PR_NUMBER> <EVENT> <COMMIT_SHA> <BODY_FILE> <COMMENTS_FILE>
#
# Arguments:
#   OWNER/REPO    - e.g., "myorg/myrepo"
#   PR_NUMBER     - the pull request number
#   EVENT         - APPROVE, REQUEST_CHANGES, or COMMENT
#   COMMIT_SHA    - the commit that was reviewed; comment lines refer to it
#   BODY_FILE     - path to file containing the overall review body text
#   COMMENTS_FILE - path to JSON file with comments array:
#                   [{"path": "file.py", "line": 42, "body": "comment text"}, ...]
#                   Optional: "start_line" for multi-line comments

set -euo pipefail

if [ $# -ne 6 ]; then
    echo "Usage: $0 <owner/repo> <pr_number> <event> <commit_sha> <body_file> <comments_file>" >&2
    echo "  event: APPROVE, REQUEST_CHANGES, or COMMENT" >&2
    exit 1
fi

OWNER_REPO=$1
PR_NUMBER=$2
EVENT=$3
COMMIT_ID=$4
BODY_FILE=$5
COMMENTS_FILE=$6

# Validate event type
case "$EVENT" in
    APPROVE|REQUEST_CHANGES|COMMENT) ;;
    *)
        echo "Invalid event: $EVENT. Must be APPROVE, REQUEST_CHANGES, or COMMENT."
        exit 1
        ;;
esac

# Read body text
BODY=$(cat "$BODY_FILE")

# Build the full payload using jq
PAYLOAD_FILE=$(mktemp)
trap 'rm -f "$PAYLOAD_FILE"' EXIT

jq -n \
    --arg event "$EVENT" \
    --arg body "$BODY" \
    --arg commit_id "$COMMIT_ID" \
    --slurpfile comments "$COMMENTS_FILE" \
    '{
        event: $event,
        body: $body,
        commit_id: $commit_id,
        comments: $comments[0]
    }' > "$PAYLOAD_FILE"

# Post the review
gh api "repos/$OWNER_REPO/pulls/$PR_NUMBER/reviews" \
    --method POST \
    --input "$PAYLOAD_FILE"

echo "Review posted successfully on PR #$PR_NUMBER ($EVENT) with $(jq length "$COMMENTS_FILE") inline comment(s)."
