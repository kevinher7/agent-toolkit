---
name: gh
description: Post a review or a comment on a GitHub pull request. Use when the user asks to post, approve, request changes or comment on a PR, or picks review findings to post.
---

# Posting to GitHub pull requests

Post only what the user asked for or selected. A posted review lands on someone's PR under the user's name, so when the selection is unclear, ask before posting.

## Installed resources

Resolve supporting files relative to the installed directory containing this `SKILL.md`, not the project working directory. In shell examples, set `SKILL_DIR` to that absolute directory and quote it. Keep the working directory in the target project.

## Language

In the Bee and Honeycomb repos, write in Japanese unless the PR author is `NaabZer`, `herolgaibin` or `kevinher7`. Write to those three in English. In any other repo, write in the language the PR uses.

Get the author with `gh pr view <PR> --json author --jq .author.login`. If that fails, ask instead of guessing. The user can override with "in English" or "in Japanese".

## Posting a review

Post one review per request. It carries the verdict, the summary and every inline comment together.

Write the summary to a `mktemp` file and delete it afterwards. Don't pass long text as a shell argument.

Without inline comments:

```bash
gh pr review <PR> --approve --body-file "$body_file"
```

Use `--request-changes` or `--comment` for the other verdicts.

With inline comments:

```bash
bash "$SKILL_DIR/scripts/post_inline_review.sh" <OWNER/REPO> <PR_NUMBER> <EVENT> <COMMIT_SHA> <BODY_FILE> <COMMENTS_FILE>
```

- `EVENT` is `APPROVE`, `REQUEST_CHANGES` or `COMMENT`.
- `COMMIT_SHA` is the head commit you reviewed, not whatever the head is now. If `gh pr view <PR> --json headRefOid` shows the author has pushed since, tell the user and ask before posting, because your line numbers may point at code you never read.
- `COMMENTS_FILE` is a JSON array:

```json
[
  {"path": "src/file.py", "line": 42, "body": "Comment on one line"},
  {"path": "src/other.py", "start_line": 10, "line": 15, "body": "Comment on lines 10 to 15"}
]
```

`path` is relative to the repo root. `line` is the line number in the file at `COMMIT_SHA`, on the right side of the diff. GitHub rejects the whole review if any comment sits on a line outside the diff hunks, so put findings about unchanged lines, and findings with no line, in the summary.

## Posting a comment

For a follow-up or status update that carries no verdict:

```bash
gh pr comment <PR> --body-file "$body_file"
```
