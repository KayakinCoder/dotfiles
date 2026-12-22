# Plan: checksums and automatic updates for pinned versions

Written 2026-12-22. Neither part is built yet. Delete this file once both are.

1. Checksums: make the install scripts refuse a download that has changed since it was pinned.
2. Automatic updates: have an agent update the pins once a month and open a pull request. On hold on purpose: for now John asks an agent to do the updates by hand.

Do part 1 first. It is useful without part 2, and the monthly agent would then keep the checksums up to date too.

## Starting point

Two things are already in place:

- Every tool the dotfiles install is pinned to an exact version.
- `AGENTS.md` in the repo root explains how to update those versions: where each pin lives, the official source for each tool's releases and release dates, the rule that a version must be at least 7 days old, how to test, and the summary table to produce.

# Part 1: checksums

## Why

A pinned version only fixes the name of a download. Someone who takes over a project's account could replace the file behind that version, and the scripts would install it. A SHA-256 checksum saved in this repo fixes the exact contents.

| Risk | What helps |
| --- | --- |
| A new release is malicious from the start | Waiting 7 days |
| A good release is swapped later | A checksum in this repo |

`tflint.sh` already checks a checksum, but downloads it from the same place as the file. That catches a broken download, not an attacker who replaces both.

## What to build

- One small shared script in `tools/lib/` that downloads a file, compares its SHA-256 with an expected value, and fails without installing anything if they differ. All eight scripts below use it.
- Two checksums next to the version in each script, one for x86 and one for ARM64.
- `tfenv.sh` pinned to a full commit ID, with the tag in a comment. A tag can be moved to different code; a commit ID can't.
- The checksum steps below added to `AGENTS.md`.

A mismatch must print a clear warning, skip that tool, and let the rest of the dotfiles install carry on.

## Where each checksum comes from

Checked on 2026-12-22 for the versions pinned that day.

| Tool | Source |
| --- | --- |
| uv | `.sha256` file for each download, in the GitHub release |
| Starship | `.sha256` file for each download, in the GitHub release |
| terraform-docs | `.sha256sum` file in the GitHub release |
| tflint | `checksums.txt` in the GitHub release |
| Pulumi | `pulumi-<version>-checksums.txt` in the GitHub release. It also has a `.sig` signature. |
| Terraform MCP server | `SHA256SUMS` on releases.hashicorp.com. It also has a `.sig` signature. |
| Git Credential Manager | No separate file found. The GitHub API lists a `digest` for each download. |
| AWS CLI | None found. AWS publishes a `.sig` signature for each download, so check that and calculate the checksum ourselves. |

`00-uv.sh` currently runs uv's versioned install script. Change it to download the release archive directly, so there is one file to check.

These don't need checksums:

- Terraform and Azure CLI come from the vendors' signed apt repositories.
- pre-commit and Playwright come from PyPI, which doesn't allow a published file to be replaced. The packages they depend on still aren't pinned, and we don't check the browser that Playwright downloads.

## Steps to add to `AGENTS.md`

When changing a version:

1. Download the x86 and ARM64 files from the official source.
2. Calculate the SHA-256 of each file. Don't just copy the published value.
3. Compare it with the published checksum, where there is one.
4. For the AWS CLI and the Terraform MCP server, check the signature too. Get the public key from the vendor's own documentation, not from the place that hosts the download, and confirm its fingerprint.
5. Save the calculated checksums in the script with the new version.
6. If anything doesn't match, stop, leave that tool on its old version, and tell John.

The first time a checksum is recorded is the weak moment: if the file is already bad, the bad checksum is saved. The signature checks and the 7-day wait are what reduce that risk.

## How to check the checksums work

1. Run every changed script in a throwaway container on ARM64 and x86. Each tool should install and report the pinned version.
2. Change one character of a checksum and run that script again. It should print a warning and install nothing.
3. Run the scripts one after another with that wrong checksum still in place, and confirm that the others still install.

# Part 2: automatic updates

The automation runs the instructions in `AGENTS.md` on a schedule. Keep the update rules in that file only, so the manual and automated routes can't drift apart.

## Goal

Once a month, an agent follows `AGENTS.md` and John gets a pull request to review. Nothing reaches `main` without his approval. The 7-day wait is there because of supply chain attacks: it gives others time to catch a bad release before it is installed in every container.

## Design

One GitHub Actions workflow, `.github/workflows/update-versions.yml`, with two jobs in a single run. It starts on a monthly schedule, or by hand with `workflow_dispatch`. It must have no other triggers, because the repo is public.

| Job | What it does | Repo access |
| --- | --- | --- |
| `update-versions` | Runs Claude Code, which follows `AGENTS.md`, edits and tests the scripts, and writes the summary table. Saves the edits as a patch file. | Read-only |
| `open-pr` | Plain script, no agent. Applies the patch to a new branch and opens the pull request, with the summary table as its description. | Write |

The agent reads release notes from the internet, which could contain text meant to trick it. Keeping it in a read-only job means the worst it can do to the repo is propose a bad change, which John would see in review. They have to be separate jobs, not steps, because GitHub sets token permissions per job and each job gets a fresh machine.

```yaml
on:
  schedule:
    - cron: "0 16 1 * *" # 16:00 UTC on the 1st of each month
  workflow_dispatch:

permissions: {}

jobs:
  update-versions:
    runs-on: ubuntu-24.04
    timeout-minutes: 30
    permissions:
      contents: read
    # check out the repo, install a pinned Claude Code, run it with `claude -p`,
    # then upload the patch and the summary as an artifact

  open-pr:
    needs: update-versions
    # skip this job when there is no patch
    runs-on: ubuntu-24.04
    permissions:
      contents: write
      pull-requests: write
    # check out the repo, download the artifact, apply the patch, open the pull request
```

### Agent job

- Run the Claude Code command line directly, not `anthropics/claude-code-action`. The action uses the Claude GitHub App by default, and this design avoids installing an app.
- Name `AGENTS.md` in the prompt, so it doesn't matter whether that version of Claude Code loads the file by itself.
- Pass `CLAUDE_CODE_OAUTH_TOKEN` only to the step that runs Claude, and set `persist-credentials: false` on the checkout.
- Limit the tools Claude can use to what the instructions need.
- Keep the output short. The run logs are public.
- Produce no patch when nothing needs updating.

### Pull request job

- Use the built-in `GITHUB_TOKEN`. It only works on this repo and expires when the job ends.
- Treat the patch and summary as untrusted. Fail if the patch touches anything under `.github/`, never run the patched scripts in this job, and pass the summary to `gh pr create` with `--body-file` instead of inserting it into a shell command.

### Pins in the workflow itself

Pin each action to a full commit SHA and Claude Code to an exact version. The built-in token can't change workflow files, so John has to update any pin in the workflow himself. Keeping the Claude Code version in a file outside `.github/` would let the monthly run update it like any other tool.

## Setup John has to do

1. Run `claude setup-token` and save the result as a repo secret named `CLAUDE_CODE_OAUTH_TOKEN`. Runs then use his Claude subscription, not a separately billed API key. The token lasts one year, so set a reminder to renew it.
2. In the repo settings, turn on "Allow GitHub Actions to create and approve pull requests".
3. Protect `main` so that changes need a pull request.

## Known limits

- The agent job can use the Claude token, so a successful trick could leak it. That is the main remaining risk. If it happens, revoke the token.
- GitHub turns off scheduled workflows in public repos after 60 days without activity. Merging the monthly pull requests should normally prevent that. If it does happen, turn the workflow back on from the Actions tab.
- Pull requests opened with `GITHUB_TOKEN` don't start other workflows without manual approval. That only matters if checks are added to this repo later.
- GitHub's standard machines are x86, so the monthly run tests x86 only. John's Mac containers are ARM64, so check that each new version also has an ARM64 build.

## Options considered

| Option | Why not |
| --- | --- |
| Dependabot | Works through package managers. No support was found for versions in shell scripts. |
| Renovate, as a GitHub app | Gives an outside company (Mend) ongoing write access to a repo whose scripts run in every container. |
| Renovate, self-hosted in GitHub Actions | No app needed, but Mend's code would still run with write access to the repo. |
| GitHub Copilot automations | Not available in public repos. |
| Claude Code scheduled cloud tasks | Simpler, with no workflow file or stored token, but a research preview with less control over what the agent can do. Worth another look when this is built. |
| A reminder in `AGENTS.md` or `install.sh` | Still depends on John noticing it and acting on it. |

## How to check the automation works

1. Start the workflow by hand while at least one tool has a newer version that is more than 7 days old.
2. Confirm that the pull request changes only version pins and their checksums.
3. Check a few release dates in the summary table against the official release pages.
4. Create a dev container from the branch, or run the changed scripts in a throwaway container, on both ARM64 and x86.
5. After merging, start it by hand again. With nothing to update, it should finish without opening a pull request.

## References

- [Installing the AWS CLI, including how to check its signature](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- [Claude Code in GitHub Actions](https://code.claude.com/docs/en/github-actions.md)
- [Claude Code authentication, including `claude setup-token`](https://code.claude.com/docs/en/authentication.md)
- [Claude Code scheduled cloud tasks](https://code.claude.com/docs/en/routines.md)
