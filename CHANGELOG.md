# Changelog

All notable changes per release. Versions follow [semver](https://semver.org)
pre-1.0 conventions: minor bumps may include breaking input/behavior changes
(called out explicitly), patch bumps are docs / build / fixes only.

## v0.60.1 (2026-12-12)

- The failure issue report drops its closing to-do sentence about reading the run log and fixing the cause. The report now holds the run link, the job results and the last fix answer. Callers need no changes.

## v0.60.0 (2026-12-12)

- Behavior change: the failure issue report now quotes Claude's answer from the last fix attempt, so the issue shows why the repair failed without opening the run log. A code block holds the answer, so mentions, links and HTML in it do not render. The report cuts answers longer than 4,000 characters. The first line of the report is unchanged, so a recovered run still closes the issue. Callers need no changes.

## v0.59.0 (2026-11-27)

- Add `pin_images` to `clawhub-publish.yml`. On a tag publish it rewrites bare and `:latest` references to the listed Docker Hub images in the published skill files to `image:TAG@sha256:...`, so ClawHub's scanners and installers see an exact image instead of a mutable one. The repository keeps its references. The default `[]` changes nothing for existing callers.
- Add `pin_source_urls` to `clawhub-publish.yml`. On a tag publish it rewrites raw GitHub URLs of the calling repository on `main`, `master` or `HEAD` in the published skill files to the release tag. Off by default.

## v0.58.0 (2026-11-27)

- Behavior change: `docker-image-workflow.yml` publishes from the default branch only on a `push` event. A scheduled or manual run there now skips the build, push and scan, so a weekly badge refresh can no longer rebuild `:latest` or overwrite the `sha-<commit>` tag a release promotes. Tags still publish from any event. Callers that already guard their docker job with `github.event_name == 'push'` see no change, and no caller needs to change anything.
- Validate SARIF tool and category pairs before uploading code-scanning results. Set `sarif_required: true` to fail CI on a missing or rejected report. Repeated runs of the same tool need distinct categories.
- Add `pages-workflow.yml` to build and publish static documentation. Callers can supply an existing JSON or YAML OpenAPI file to generate an API reference before the site build. Existing callers need no changes.

## v0.57.1 (2026-11-20)

- GitHub releases and ClawHub publication use separate concurrency groups from the calling pipeline. Each workflow still runs one publication at a time per repository and tag, including explicit tag inputs, without cancelling an active publication. Callers need no changes.

## v0.57.0 (2026-11-19)

- Behavior change: regeneration runs now validate unchanged trees and route generation, lint, test and security failures into the existing three-attempt repair loop. An unchanged spec no longer skips configured checks. Callers need no changes unless they explicitly disabled repairs or omitted a check command.
- Rejected repair attempts feed their guard failure back to the next attempt. Suppressions remain rejected across attempts and after regeneration, including in generated files. Scanner configuration and security/lint scripts are always protected.
- Repairs cannot introduce new literal HTTP(S) URLs unless they already exist in the repair baseline or are explicitly approved through the new `official_source_urls` input. Missing official sources remain failures instead of being replaced with unofficial mirrors.
- Manual regeneration failures now open or update the same failure issue as scheduled runs, and successful manual validation can close it.

## v0.56.0 (2026-11-17)

- Adds `apify-publish.yml`, which pushes an Apify Actor from the caller's `.actor/actor.json` and waits for its build. The Actor version is MAJOR.MINOR of the release tag unless `version` is set. With `base_image`, the Actor Dockerfile's `FROM` line for that image is pinned to the release tag and its digest before the push, so the Actor builds from exactly the promoted image. The job fails unless the build succeeds; pushes that failed before a build existed retry with backoff, and a failed build is never pushed again. The Apify CLI is pinned with `cli_version`. Callers opt in with one job and an `apify_token` secret.
- `regen-and-update-repo.yml` closes its failure issues after a successful scheduled regeneration, including runs with no changes. Recovery links the successful run and leaves issues for newer failures open. Callers need no change.

## v0.55.1 (2026-11-12)

- `archive.yml` stops attempts for a Wayback `error:too-many-daily-captures-host` refusal and warns that the host's daily cap was hit and nothing was archived, leaving capture to a later scheduled run without failing `fail_on_error`. The per-URL cap still produces a success notice, and other refusals still fail. Callers need no change.
- `git-mirror.yml` stops retrying Codeberg pushes rejected with Forgejo or Gitea quota exhaustion and fails immediately with an error naming the platform and asking for account storage to be freed or the quota raised. Ordinary push failures still retry with backoff. Callers need no change.

## v0.55.0 (2026-11-11)

- `code-workflow.yml` retries each command with backoff. Build, lint, test, sec and the generator now run up to `max_attempts` times (default 5), waiting `backoff_seconds` before the second attempt and doubling the wait after each failure (default 30, so 30s, 60s, 120s and 240s). A single runner network blip, such as a DNS failure while a test builds a Docker image, used to fail the run and the tag release waiting on it. A real failure still fails the step after its last attempt with that attempt's exit code, and a codegen drift check runs once, after the generator succeeds. Commands now reach the shell through the environment and run with `bash -eo pipefail -c`, the options a bash step already had. Set `max_attempts: 1` to keep the old single-attempt behavior. Callers need no other change.
- Adds `AGENTS.md` and `.agents/rules/workflows.md`, which describe this repository's layout, checks, and conventions for anyone changing it, with `CLAUDE.md` and `.claude` linking to them. Callers are unaffected.

## v0.54.5 (2026-11-09)

- `clawhub-publish.yml` no longer fails when the CLI's automatic patch bump collides with a version number that is already taken, for example by an earlier upload that never went public. The step used to report `Cannot verify publication without a valid skill slug and version` because it had no version to check. It now publishes the next free patch explicitly, up to five steps, then fails with a version-conflict error that includes the CLI's message. Explicit and tag-mirrored versions keep the existing visibility check, which now also prints the CLI's message when it fails. Callers need no change.

## v0.54.4 (2026-10-24)

- `clawhub-publish.yml` verifies anonymous access to each skill listing and exact version before reporting publication success, including retries of existing versions. Hidden or pending versions fail after a configurable deadline instead of passing on the CLI's upload confirmation. Dry runs do not perform publication checks.

## v0.54.3 (2026-10-20)

- `code-workflow.yml`, `go-workflow.yml`, `python-package-workflow.yml`, `make-checks.yml` and `docker-image-workflow.yml` add the triggering event to their concurrency group. A scheduled or manual run on the default branch used to share the push run's group and cancel it, so a tag release waiting on that push run through `wait-for-default-branch.yml` failed. Push runs still cancel older push runs on the same ref. Callers need no change.

## v0.54.2 (2026-10-19)

- `mcp-registry-publish.yml` sends the job's own `github.token` when it looks up the `mcp-publisher` release date for the age gate. The lookup used to be anonymous, which shares a 60-requests-per-hour limit per runner IP, so it failed with 403 whenever many workflows ran at once. Callers need no change.

## v0.54.1 (2026-10-17)

- `create-badges.yml` works again for callers that grant only `contents: write`, which is every existing caller. v0.54.0's new `fetch-remote-coverage` job requested `actions: read`, and GitHub checks every job's requested permissions when a run starts, skipped jobs included, so those pipelines failed at startup. The job now declares no permissions and inherits the calling job's grant, which a `coverage_run_id` caller extends with `actions: read`.
- The README's release-without-rebuilding example grants the promote job `contents: write` and `security-events: write`. The called workflow's release and scan jobs request them, and with only `contents: read` the run would fail at startup the same way.

## v0.54.0 (2026-10-17)

- New `wait-for-default-branch.yml` lets a tag's pipeline wait for the default branch's push run of the same commit to finish, then hands back its `run_id` so a tag release can reuse what that run built instead of rebuilding or retesting.
- `docker-image-workflow.yml` gains `push_sha_tag` (default `false`), `promote_on_tag` (default `false`) and `create_release` (default `true`). With `push_sha_tag: true`, a default-branch push also tags every target `<prefix>sha-<github.sha><suffix>`. With `promote_on_tag: true`, a tag push skips the build and re-points the release tag at that sha tag through `docker buildx imagetools create` instead of rebuilding; pair it with `wait-for-default-branch.yml`, and it fails clearly if the sha tag is missing. `create_release: false` turns off the built-in release job for callers that cut their release through `release-workflow.yml` instead. All three default to today's behavior.
- `release-workflow.yml` now reads release notes from the annotated tag's own message body when `changelog_file` is not set and the body is non-blank, before falling back to generated notes. A lightweight tag or a blank annotated body keeps the previous behavior. An existing release is now repaired with `gh release edit` when its notes came from `changelog_file` or the tag body, so a release another job created first, such as `docker-image-workflow.yml`'s built-in one, ends up with the right notes instead of being left alone; a release whose notes would come from generated notes is still left untouched.
- `create-badges.yml` gains `coverage_run_id` (default `""`), which reads the coverage artifact from another workflow run, such as the default-branch run a tag release promotes. It runs the cross-run download in a separate job that only starts when the input is set, so a caller that leaves it empty needs no new permission; a caller that sets it must grant `actions: read` on its own calling job.
- Every new input across these four workflows defaults to today's behavior, so a caller that sets none of them sees no change. The one exception is the annotated-tag-body precedence in `release-workflow.yml`, which is not behind a new input: it only affects callers using annotated tags with a non-blank body and no `changelog_file`. Lightweight tags and `changelog_file` callers are unaffected.

## v0.53.7 (2026-10-17)

- `regen-and-update-repo.yml` checks the result again on the current branch tip before it releases. After the checks pass, the new `scripts/regen-sync.sh` moves the regenerated tree onto the tip when commits landed during the run. The checks run again there, and when they fail or the move left conflict markers, Claude gets one more fix attempt, told that the branch moved, under the same guard as the fix loop. The run fails if conflict markers remain or the checks still fail. The job's `base_sha` output is the tip the patch was built against.

## v0.53.6 (2026-10-17)

- `regen-and-update-repo.yml` no longer fails when commits land on the branch while a regeneration runs. The `commit` job checks out the branch tip instead of the commit `regen` started from, applies the patch with `git apply --3way`, and computes the version and changelog against that tip. Only a real conflict with those commits, or a push in the seconds before the final push, still fails the run.

## v0.53.5 (2026-10-17)

- `actions/upload-artifact` moves from v4.6.2 to v7.0.1 and `actions/download-artifact` from v4.3.0 to v8.0.1. Both now run on Node 24 instead of the deprecated Node 20. Every workflow here uploads and downloads artifacts by name, so callers change nothing.
- `regen-and-update-repo.yml` reads its fix and review prompts from Markdown templates in `scripts/prompts/` instead of heredocs inside `regen-fix.sh` and `regen-context.sh`. `scripts/regen-prompt.sh` fills them in. The prompts Claude receives are unchanged.

## v0.53.4 (2026-10-17)

- Documentation only. The README's Pinning section tells callers to reference the workflows at `@master` instead of pinning a release tag or SHA.

## v0.53.3 (2026-10-17)

- Documentation only. The v0.52.0 entry now lists the `fix_timeout_minutes` input (default 30), which shipped in that release but was missing from its notes.

## v0.53.2 (2026-10-17)

- `regen-and-update-repo.yml` runs the claudebox action from `psyb0t/docker-claudebox@master` instead of a pinned commit, like every other first-party workflow and action here, so claudebox fixes reach regen runs without a release of this repository.

## v0.53.1 (2026-10-17)

- `regen-and-update-repo.yml` undoes the `CLAUDE.md` the claudebox image writes into the checkout during a fix attempt. It is removed when the repository had none and restored when it had one, so it never lands in the commit.
- The review prompt tells Claude the workflow prepends `vX.Y.Z: ` to the subject only when `tag: true`.

## v0.53.0 (2026-10-16)

**Breaking:** `regen-and-update-repo.yml` no longer publishes. The `github-release` and `clawhub` jobs, the `github_release`, `clawhub_publish`, `clawhub_skill_names` and `clawhub_plugin_names` inputs and the `CLAWHUB_TOKEN` secret are removed; callers must drop them. Pass the new `GH_PAT` secret instead, and the push runs the repository's own workflows, which do the publishing. Callers that want a version tag must set `tag: true`, because tagging now defaults to off.

- New `tag` input, default `false`. Without it, the regenerated code is committed with Claude's subject and the changelog text as the message body, with no version, changelog entry or tag. With `tag: true` it behaves as before.
- New optional `GH_PAT` secret. The job that pushes, renamed from `release` to `commit`, checks out with it, so the commit and tag count as a push by the token's owner and start the repository's push and tag workflows. Without it the push uses `GITHUB_TOKEN`. Only that job receives the token.
- The `describe` job is renamed `review` and its artifact `regen-review`, since it reviews the change and returns the verdict besides writing the changelog text.
- `fix_protected_paths` is now a list of globs, one per line, declared by each repository. The default is `.github/*` and `Makefile`; `.github/*`, `changelog_path` and `version_files` are always protected on top of it. The fix prompt lists the actual paths.

## v0.52.2 (2026-10-16)

- The claudebox action is pinned to v2.8.1, which trims whitespace from the Claude credentials. A secret saved with a leading space made every claudebox step fail before Claude started.

## v0.52.1 (2026-10-16)

- `regen-and-update-repo.yml` uploads every fix attempt's context, prompt, notes, diff and check logs as the `regen-fix` artifact, also when the run fails, and adds each attempt's changed files and summary to the job summary.
- The claudebox action is pinned to v2.8.0, which prints Claude's messages, tool calls and tool results to the job log while it runs.

## v0.52.0 (2026-10-16)

- `regen-and-update-repo.yml` fixes failing checks. When `check_commands` fail after regeneration, Claude edits the checkout through the claudebox action and the checks run again, up to `fix_attempts` times (default 3, `0` turns it off). Each attempt gets the latest check output, the diff so far, every earlier check log, each earlier attempt's summary and diff, and writing rules. The prompt makes Claude follow the repository's `AGENTS.md` and `.agents/rules/`, use its Make targets and fix causes at their source. Each attempt times out after `fix_timeout_minutes` (default 30).
- A guard fails the run when a fix attempt touches `fix_protected_paths` (workflows, agent rules, gitleaks, golangci and semgrep config, the lint and security scripts, the changelog), adds a check suppression such as `t.Skip`, `nolint` or `nosemgrep`, or adds AI attribution. The patch is built from the tree that passed the checks.
- `describe` gets the fix notes and diff, the writing rules and the repository rules, and writes `verdict.txt` (`ok` or `block: <reason>`). With `block_on_review: true` (the default) a block stops the release, and so does a missing verdict when the release includes fixes.
- The fix attempts use the same `ANTHROPIC_API_KEY` or `CLAUDE_CODE_OAUTH_TOKEN` secret as `describe`. Callers need no changes.
- The claudebox action is pinned to v2.7.0, which runs the latest minimal claudebox image.

## v0.51.0 (2026-10-16)

**Breaking:** `claudebox.yml` is removed. claudebox now ships its own GitHub Action, so callers of `claudebox.yml` switch to a job step with `uses: psyb0t/docker-claudebox@v2.6.0`. Download the context artifact, pass `context-path`, `prompt-file` or `prompt`, `output-path` and the Claude credential as inputs, and upload the output directory yourself. Set `timeout-minutes` on the job.

- `regen-and-update-repo.yml`'s `describe` job runs the `psyb0t/docker-claudebox@v2.6.0` action directly. It downloads `regen-context` and `regen-prompt`, sends the same prompt and uploads `regen-description` as before. The job still has `contents: read` and receives only `ANTHROPIC_API_KEY` and/or `CLAUDE_CODE_OAUTH_TOKEN`. Its inputs and secrets are unchanged.

## v0.50.2 (2026-10-16)

- `claudebox.yml` lets Claude run commands and install the tools it needs (apt-get, go install, pip, npm, Docker through the mounted socket) to inspect, build or test a change. The network is for package and image downloads only, and Claude still never sends repository content or credentials anywhere.

## v0.50.1 (2026-10-16)

- `regen-and-update-repo.yml` checks out its helper scripts inside the workspace and then moves them to the runner's temp directory. `actions/checkout` refuses paths outside the workspace, so every run failed at that step.

## v0.50.0 (2026-10-16)

Two new workflows keep generated code current: one runs a generator and releases the result, the other runs claudebox to describe it.

- `claudebox.yml` runs `psyb0t/claudebox` one-shot through its pinned, checksum-verified wrapper. The image is pinned by digest. A context artifact or checkout is mounted read-only at `/context`, and one output directory is uploaded as an artifact. The job has `contents: read` and receives only `ANTHROPIC_API_KEY` and/or `CLAUDE_CODE_OAUTH_TOKEN`. The wrapper mounts the runner's Docker socket, so use it only on ephemeral runners.
- `regen-and-update-repo.yml` runs `generate_command`. When the tree changes, it runs `check_commands`, asks claudebox for a changelog entry, a commit subject and a change kind (`fix`, `feature`, `breaking`), validates all of it with deterministic fallbacks, then commits, tags, pushes atomically and calls the release and ClawHub workflows with the new tag. The version comes from the last tag. Before 1.0.0, `breaking` bumps minor and anything else bumps patch. `go_apidiff: true` adds a Go exported-API report to Claude's context. A failed scheduled run opens or updates one issue.
- `release-workflow.yml` and `clawhub-publish.yml` accept an optional `tag` input, because a tag pushed with `GITHUB_TOKEN` starts no tag-triggered run. Without it, both behave as before.

## v0.49.1 (2026-10-13)

- Grype logs successful scans as `outcome=completed` rather than `outcome=clean`. Report-only scans still succeed with findings and retain their SARIF output for GitHub Security. Threshold and scanner-failure behavior is unchanged.

## v0.49.0 (2026-10-07)

- ClawHub callers can select exact skill and plugin folder names with `skill_names` and `plugin_names` JSON arrays. Defaults still discover every entry. Selection applies to validation, publication and plugin version updates; missing selected manifests and malformed lists fail before ClawHub is called.

## v0.48.0 (2026-09-24)

`docker-image-workflow.yml` now keeps build caches stable across main, tags, and retries. Multi-image callers can also provide separate registry cache refs for oversized variants.

- The default GitHub Actions cache scope now derives from the caller repository and image variant instead of the current ref.
- A multi-image target may set `cache_from` and `cache_to`. This lets a large CPU or CUDA build use its own max-mode registry cache without competing for the caller's GitHub Actions cache budget.

## v0.47.3 (2026-09-13)

Docker image metadata and MCP Registry reruns now handle the failure modes that
appeared in the Claudebox, Codexbox, and Pibox release jobs.

- Docker Hub short descriptions now use Docker Hub's 100 UTF-8 byte limit,
  rather than a character count. Both single-image and multi-image jobs keep
  whole Unicode characters and reject invalid direct input before
  authentication.
- MCP Registry publishing now reads the exact public version before OIDC login.
  A matching existing entry is a successful no-op. A different immutable entry
  fails. A duplicate response is accepted only after the Registry returns the
  exact expected metadata.

## v0.47.2 (2026-09-13)

Docker Hub description and visibility synchronization are release gates again.
They fail visibly when Docker Hub cannot update metadata. The reusable workflow
now calls Docker Hub's documented v2 API instead of a third party action. It
also downloads Grype from its official release, verifies the architecture
specific SHA256, and keeps the independent scan and SARIF reporting policy from
v0.47.1. GitHub Release creation also moves to a direct GitHub CLI tool that
retries transient API failures and accepts an existing published release. The
GitHub hosted runner disk cleanup moves to a direct tool with the same cleanup
set. It refuses self-hosted runners.

## v0.47.1 (2026-09-13)

`docker-image-workflow.yml` now treats image scanning and Docker Hub metadata
as reporting work, not release gates.

- Grype scan findings, scanner installation failures, and SARIF upload failures
  remain visible in the scan job and Security tab when a report exists, but can
  no longer block an image push, GitHub Release, or caller jobs that depend on
  the reusable workflow.
- Multi-image scan matrices no longer cancel the remaining targets when one
  scanner fails.
- Grype moves to `anchore/scan-action` v7.4.2, which fixes the action's
  release-specific installer selection.
- Docker Hub description and visibility synchronization are best-effort
  metadata tasks. An upstream metadata outage no longer makes a pushed image
  look unreleased.

## v0.47.0 (2026-09-02)

`docker-image-workflow.yml` publishes a downloadable SPDX SBOM for every pushed
image as a workflow artifact, alongside the existing registry attestation.

- New `sbom` and `sbom-multi` jobs generate an SPDX JSON SBOM from the pushed
  image with syft and upload one per image to the run's Actions artifacts. That
  artifact is a plain file reachable from the run page, unlike the `attestations`
  SBOM, which is attached to the image in the registry and needs registry tooling
  to read.
- New `sbom_artifact` input (boolean, default `true`) toggles the artifact. It is
  independent of `attestations`; leaving both on produces the registry attestation
  and the downloadable file. Every current caller starts uploading SBOM artifacts
  on its next run until it sets `sbom_artifact: false`.
- The jobs fetch syft as a pinned release binary (v1.51.0) and verify its tarball
  against a committed sha256 before running it, so a re-tagged or tampered release
  cannot execute on the runner. They add no third-party action; the GitHub-owned
  `actions/upload-artifact` publishes the SBOM.
- The SBOM jobs are best-effort. They do not gate the release, and a generation or
  upload failure does not fail an otherwise-green run.

## v0.46.0 (2026-08-22)

Reverts the `actions: read` grant added in v0.45.0 on `code-workflow.yml`'s
`Code` job. A reusable-workflow job may only request permissions the calling job
grants, so declaring `actions: read` made every caller that does not grant it an
invalid workflow ("nested job 'code' is requesting actions: read, but is only
allowed actions: none"). The SARIF upload works without it; on a private repo it
leaves a non-fatal "Resource not accessible by integration" annotation, which is
the accepted trade for not breaking callers.

- The `Code` job requests only `contents: read` and `security-events: write`
  again. Callers do not need to grant `actions: read`.

## v0.45.0 (2026-08-21)

`code-workflow.yml` grants `actions: read` on the `Code` job so the SARIF upload
can attach its analysis to the workflow run without a "Resource not accessible by
integration" annotation on private repositories.

- The `Code` job now requests `actions: read` alongside `contents: read` and
  `security-events: write`. `github/codeql-action/upload-sarif` reads the
  workflow run to attach the code-scanning analysis; on a private repo that call
  needs `actions: read` or it 403s (non-fatal, but it leaves a warning
  annotation). Callers that upload SARIF from a private repo must also grant
  `actions: read` on the calling job.

## v0.44.0 (2026-08-21)

`issue-pull.yml` now keeps confidential GitLab issues confidential when it
relays them to public GitHub repositories.

- A confidential source issue becomes a generic GitHub issue that links back
  to GitLab. It omits the source title, author, body, attachments, and reply
  contents. Source replies become generic bot comments with the same boundary.
- If an already-relayed public source issue becomes confidential, the next run
  replaces its copied title/body and removes only this workflow's old bot
  replies. Human GitHub comments remain untouched.

## v0.43.0 (2026-08-21)

`issue-pull.yml` now mirrors source issue replies, not just issue state.

- Imported issues and replies link to the source author's forge profile and to
  the original issue or reply. Existing mirrored content is updated in place.
  Hidden source markers keep the mapping stable without an external database,
  so repeated runs do not duplicate replies and interrupted runs resume safely.
- Root-relative Markdown links, including GitLab `/uploads/...` attachments,
  now resolve against the source forge instead of GitHub after mirroring.
- GitLab installations that restrict anonymous note reads now document the
  required `gitlab_token` with `api` scope. Issue and state synchronization
  still fall back to anonymous reads when available.
- The README now documents every callable workflow, including the deprecated
  `make-checks.yml` caller, and its inputs/defaults match the workflow files.

## v0.42.1 (2026-08-20)

Docs: `code-workflow.yml`'s caller must grant `security-events: write` even
without a `sec_command`, or the run fails at startup. The workflow declares that
permission for the SARIF upload, and a reusable workflow cannot exceed the
caller's grant.

## v0.42.0 (2026-08-20)

New `code-workflow.yml` and `release-workflow.yml`; `make-checks.yml` deprecated.

- `code-workflow.yml` supersedes `make-checks.yml`. It chains a repo's own build
  / lint / test / sec / generate commands (no toolchain setup), gates the rest on
  `build_command`, uploads the coverage artifact, uploads the security SARIF that
  `sec_command` writes to the Security tab, and fails on codegen drift after
  `generate_command`. All the real work stays in the repo's Makefile.
- `release-workflow.yml` cuts a tag's GitHub release (tag plus notes, no
  artifacts) via the `gh` CLI, for repos that split checks / image publish /
  release across separate flows.
- `make-checks.yml` is deprecated (superseded by `code-workflow.yml`) and will be
  removed in a later release once its callers migrate. New pipelines should use
  `code-workflow.yml`, setting `lint_command` / `test_command` explicitly since it
  defaults every command to empty.

## v0.41.4 — 2026-08-17

GitHub Releases created by `go-workflow.yml` are now titled with just the tag,
dropping the `Release ` prefix.

- The `Create GitHub Release` step now sets `name: ${{ tag_name }}` instead of
  `Release ${{ tag_name }}`, so a release shows e.g. `v1.2.3` rather than
  `Release v1.2.3`. The Docker and Python workflows already used the bare tag.

## v0.41.3 — 2026-08-17

Fix `:latest` going stale for repositories that build more than one image.

- `docker-image-workflow.yml`'s concurrency group now includes
  `inputs.repository_name`. A caller that invokes the workflow twice in one
  pipeline (e.g. an app image plus a sidecar image) previously shared a single
  `workflow-ref` group, so on a branch push the two calls cancelled each other
  and one image's `:latest` push — which only runs on the default branch — was
  killed. Both builds now run, so each image's `:latest` updates.

## v0.41.2 — 2026-08-17

Archive-provider outages no longer make caller release pipelines look broken.

- `mirror-and-archive.yml` now invokes the independent archive workflow with
  `fail_on_error: false`. Archive failures remain visible as workflow warnings,
  while source pushes, tests, and image releases retain their own real gates.
- `archive.yml` now handles an unavailable or non-JSON archive.org metadata
  response as an unknown item state instead of feeding an HTML error page to
  `jq` under `set -e`.

## v0.41.1 — 2026-08-16

ClawHub package metadata errors are now reported as repository errors, not
mislabelled as a temporary ClawHub outage.

- `clawhub-publish.yml` recognizes the specific missing
  `openclaw.extensions` declaration before matching generic `/convex/` stack
  paths. The publish job now fails immediately with the actionable package
  error instead of retrying it as infrastructure trouble.

## v0.41.0 — 2026-08-14

Multi-target image names can now be shaped from both sides of the moving or
release tag.

- `docker-image-workflow.yml` multi-target entries now accept an optional
  `tag_prefix`, so a companion image can publish `:cell-latest` and
  `:cell-vX.Y.Z` instead of only suffix-shaped tags. Entries can also provide
  non-secret `build_args`, passed only to that target's Docker build.

## v0.40.1 — 2026-08-08

README catch-up for v0.40.0. No workflow changed.

- The imported-by outcome table still said a cross-check disagreement was
  "a hard **error**", and the paragraph under it still said only "the third row
  warns rather than fails". v0.40.0 changed both: drift now renders `unknown`
  and warns, so **no row fails the job**.
- Shipping v0.40.0 without this was the same defect that release fixed, one
  layer up — a document describing behaviour the code no longer has. The table
  now states what the workflow does, and the paragraph explains why none of the
  rows fail: the other three badges are already rendered when the importers page
  is read, and the publish step runs once at the end.

## v0.40.0 — 2026-08-08

An unreadable importers page can no longer discard the other three badges.

- **`create-badges.yml`: the importers scrape-drift check now warns and renders
  `unknown` instead of exiting 1.** When the extracted link count disagreed with
  the count the page declares, the step failed the whole job — but coverage,
  version and license have **already been rendered to disk** by that point, and
  the publish step never runs, so all three were thrown away and CI went red
  over a badge that was not the subject of the run.

  This is the same reasoning the fetch-failed and no-section cases already
  followed, and the comment above the check already said so ("failing the job
  there would redden CI over a badge and block every OTHER badge in the same
  run"). The cross-check itself was the one path that still contradicted it.

  What has not changed is the thing the check exists for: a drifted scrape still
  never prints a number. `unknown` and a count are different claims, and the
  badge only ever makes the one it can support.

  Observed for real on `slogging v1.7.0`: coverage 95.9%, license MIT and
  version v1.7.0 all rendered, then the importers step exited and the run went
  red with nothing published from it.

## v0.39.0 — 2026-08-08

Mirroring and archiving skip Dependabot branches instead of failing on them.

- **`git-mirror.yml` and `archive.yml` now skip when the run came from
  Dependabot** — every job gained
  `github.actor != 'dependabot[bot]' && !startsWith(github.ref_name, 'dependabot/')`
  alongside its existing enable flag.

  GitHub withholds repository secrets from Dependabot-triggered runs by design,
  so the mirror and archive tokens arrive empty and the push is refused. Every
  dependency bump produced a red run, forever, for a reason no one could act on.
  Across the fleet that was the **only** remaining source of red on Dependabot
  branches — the test pipelines pass on those branches, which is the entire
  point of them.

  Skipping is the correct outcome rather than a workaround: there is nothing
  worth mirroring from a bump branch, and a job that fails on every bump trains
  people to ignore a red mirror — which is the one place a genuine mirror
  failure has to stay visible.

  The guard is on the actor *and* the branch prefix. The actor is what actually
  causes the secrets to be withheld; the branch prefix also covers a re-push of
  a bump branch by a human, where the run would otherwise proceed with the same
  broken assumptions.

- Corrected the README's `max_new_items_per_day` default from `10` to `5`, which
  is what `archive.yml` has declared since the rate-limit margin was widened.

## v0.38.4 — 2026-08-08

The README described the behaviour v0.38.3 replaced.

- The imported-by section still said a fetch failure, a missing section marker
  or an unreadable count all **fail the job**. As of v0.38.3 those warn and
  render `unknown`; only a declared-vs-extracted disagreement still fails. One
  release of drift, on the exact paragraph that explains why the thing can be
  trusted — the worst place to be wrong.
- Replaced with the three outcomes as a table, plus why the third warns rather
  than fails (the job is all-or-nothing, so failing over a badge takes the
  coverage, version and license badges with it).
- The release gate that was supposed to catch this only checks that every
  workflow INPUT appears in the README — input coverage, not behavioural
  accuracy. It now also asserts that the README mentions `unknown` whenever the
  workflow can render it. That is a narrow coupling rather than a general fix:
  behavioural drift is not something a grep can fully police, and pretending
  otherwise would be its own kind of lie.

## v0.38.3 — 2026-08-08

The imported-by badge failed the whole badges job on two perfectly normal
pages. Found the moment it ran against a second repository.

- **"No known importers" is a FACT, not a failure.** pkg.go.dev states a total
  in prose only when there IS one; a module nothing imports says
  `No known importers for this package` and no count at all. The first cut read
  that as an unreadable page and failed, so a zero-importer module could never
  get a badge.
- **A module pkg.go.dev has not crawled yet has no importedby section at all.**
  A fresh rename hits this. Failing there reddens CI over a badge and takes
  every OTHER badge in the run down with it, since the job is all-or-nothing.
- Three outcomes are now distinguished instead of two: a countable page renders
  the cross-checked number; `No known importers` renders **0**; anything else
  renders **`unknown`** in grey and emits a warning rather than failing. A
  fetch failure is also a warning now, not an error.
- What did NOT change is the thing worth keeping: `unknown` is never rendered
  as `0`. "Nothing imports this" and "I could not tell" are different facts,
  and printing the second as the first would look exactly like data. A declared
  count that disagrees with the extracted links is still a hard error, because
  that is real drift.
- Verified against all three shapes before shipping: a module with importers
  (renders the count), one with none (renders 0), and one not yet indexed
  (renders unknown).

## v0.38.2 — 2026-08-08

Documentation catch-up. The imported-by badge shipped across v0.37.0–v0.38.1
with its three inputs described only in the CHANGELOG and the workflow's own
header comment — the README's `create-badges.yml` section still said three badge
kinds and listed neither `importers`, `importers_module` nor
`importers_own_owners`. Anyone reading the README had no way to discover the
feature existed.

- The inputs table gains all three, including why `importers` is off by default
  and why owner matching is whole-segment.
- The section explains what the badge measures and, more importantly, what it
  does **not**: it is a blast-radius indicator, not an adoption metric. A library
  with no stars can be imported by dozens of packages that are all your own.
- Documents the self-checking scrape — reading the total twice and refusing to
  render on disagreement — because "why does this job fail instead of showing 0"
  is otherwise a surprise.
- New "Refreshing the count on a schedule" subsection covering the two traps: a
  badges-only refresh job deletes the badges it did not regenerate, and daily is
  wasteful against a crawl that lags by days. Includes the hash-derived cron
  slot, since GitHub cron has no randomness.

## v0.38.1 — 2026-08-08

Fixes the empty third column in `importers.md`.

- The external flag had a column to itself, which meant that whenever every
  importer belonged to you — the common case, and the one this ran against
  first — the table rendered a nameless column that was blank on every row. It
  read as a broken table rather than as "no strangers here".
- The table is now two columns, and the mark rides in the repository cell
  (`owner/repo — **external**`) so it only appears on rows it describes. The
  count of external importers was already stated in the line above the table, so
  nothing is lost when there are none.

## v0.38.0 — 2026-08-08

`create-badges.yml` gains `importers_own_owners`, so the external-importer flag
works for anyone publishing under more than one account.

- The "external" mark was already generic — it derives the owner from
  `github.repository`, so it has always meant "not YOUR org" rather than naming
  any particular one. What it was not is **multi**-owner: anyone publishing
  under both a personal account and an org would see their own second org
  flagged external. `importers_own_owners` takes a space- or comma-separated
  list; empty keeps the previous behaviour of using this repo's owner.
- Matching is on whole owner segments, not substrings, so `acme` does not
  swallow `acme-labs`.

## v0.37.0 — 2026-08-08

`create-badges.yml` gains an opt-in imported-by badge for Go modules, plus the
backlink list behind it.

- **New inputs `importers` (default `false`) and `importers_module`.** Enabled,
  the job reads `pkg.go.dev/<module>?tab=importedby`, renders `importers.svg`,
  and writes `importers.md` beside it — the importing repositories, grouped,
  package counts descending, and flagged when the owner differs from this repo's.
  Link the badge at the markdown so the count is one click from the names.
  Default-off deliberately: every caller pins this workflow at `@master`, so a
  default-on scrape would start firing from every repo at once.
- **The scrape self-checks instead of trusting one selector.** pkg.go.dev has no
  API for this, so the count only exists in HTML — which means every failure
  mode otherwise looks exactly like "nobody imports it". The job now reads the
  total twice: the links it extracts, and the total the page states in prose. If
  they disagree, or the page cannot be fetched, or the section marker is absent,
  it **fails and renders nothing**, leaving the previously committed badge in
  place. On a scheduled run a wrongly-rendered `0` would overwrite a real count
  and still look like data.
- Caught while building it: pkg.go.dev links the module's own current version as
  `github.com/<mod>@vX.Y.Z`, which a plain prefix test reads as a third-party
  importer and inflates the count by one. Version suffixes are stripped before
  the self-reference filter. Verified against a module where the two reads now
  agree exactly.
- `importers.md` states in the file that it lists only PUBLIC packages
  pkg.go.dev has crawled, and that the crawl lags — so a reader does not mistake
  it for a complete dependents list.
- The publish step copies `*.md` as well as `*.svg`. Note it still wipes the
  badges branch and republishes only what the run produced, so **a badges-only
  refresh would delete the badges it did not regenerate** — schedule the whole
  pipeline, not a badge-only job.

## v0.36.3 — 2026-08-03

Rejects the two remaining `server.json` shapes the MCP registry refuses, in the
same place and for the same reason as the description check in v0.36.2.

- **`mcp-registry-publish.yml` now fails on `registryBaseUrl` on an OCI
  package.** The registry answers `400 … OCI packages must not have
  'registryBaseUrl' field - use canonical reference in 'identifier' instead`.
  Both fields are in the file, so nothing about that verdict needs a network
  round trip to reach — but reaching it at publish time costs a version, since
  the image push, the GitHub Release and any ClawHub publish have all completed
  by then.
- **An OCI `identifier` without a registry host is rejected too.** The registry
  wants a canonical reference (`docker.io/owner/image:tag`); a bare
  `owner/image` is the other half of the same rejection. The check requires the
  first path segment to look like a host, which is the same rule Docker itself
  uses to tell a registry host from a namespace.

Both failures print every OCI identifier in the file, so a caller with several
packages sees which one is wrong.

## v0.36.2 — 2026-08-03

Catches an over-length `server.json` description before the publish call instead
of after everything else has shipped.

- **`mcp-registry-publish.yml` now fails on a description over 100 characters.**
  The registry enforces that cap and reports it as a `422` from the publish
  request — which runs after the image push, the GitHub Release and any ClawHub
  publish have already succeeded. By then the tag is spent: the artifacts exist
  under it, so the fix needs a new version rather than a re-run. The check reads
  the field straight out of the file and fails the job with the actual length,
  before anything is stamped or sent.

## v0.36.1 — 2026-08-02

Fixes `issue-pull.yml`, which had been failing on every scheduled run in all but
one caller repository since it shipped.

- **The call sites captured stderr into the payload.** `cb=$(read_issues … 2>&1)`
  merged the stream carrying the
  `::warning::authenticated read refused …; retrying anonymously` notice, so the
  captured value became that warning line followed by the JSON body. `jq` then
  failed with `parse error: Expected string key before ':' at line 1, column 1`
  and the job died. Only a repository whose *authenticated* read succeeded
  escaped it, because no warning was ever emitted. Both call sites now let
  stderr reach the log instead of the variable.
- **A non-JSON body no longer aborts the run.** A mirror answering `200` with an
  HTML error page, a rate-limit notice, or an empty body used to reach `jq`
  unchecked and kill the job under `set -e`. `read_issues` now verifies the
  payload parses as a JSON array and returns non-zero otherwise, so the existing
  warn-and-skip branch handles it: one unhealthy platform costs that platform's
  side of the relay for that run, not the whole job.

## v0.36.0 — 2026-08-02

Adds `make-checks.yml`, so a repo whose toolchain lives in its container can run
lint and tests without a language workflow installing a toolchain nothing uses.

- **New workflow: `make-checks.yml`.** Checks out the repo and runs
  `lint_command` then `test_command` — no `setup-go`, no `setup-python`, nothing
  language-specific. The runner already has a Docker daemon; the repo's
  `Makefile` owns everything past that. Inputs: `lint_command`, `test_command`,
  `dep_command`, `coverage_file`, `coverage_artifact`, `runs_on`. The three
  command inputs take `-` or `""` to skip a step, matching `go-workflow.yml`.
- **One job, not two.** Lint and test run as steps in a single `checks` job
  rather than in parallel jobs. Parallel jobs would each rebuild the repo's dev
  image from scratch — no layer cache is shared between runners — paying the
  dominant cost twice to save a step that is usually seconds.
- **`dep_command` defaults to empty**, unlike the language workflows. When the
  toolchain lives in a container, the dependency env is built inside that
  container and cannot be handed to a later step on the host, so a host-side
  dependency step has nothing to carry forward.
- **`coverage_file` uploads the artifact `create-badges.yml` reads**, so a caller
  wanting a coverage badge no longer hand-rolls an `upload-artifact` step and the
  `needs:` edge that keeps it from racing the badges job.
- Intended to be called as its own job with the build gated on it
  (`needs: [checks]`). Folding the same commands into `docker-image-workflow.yml`
  as extra steps would tie them to that workflow's ref gating — every build job
  there runs only on `master` / `main` / tags — so the checks would fire only
  when you are already publishing, and never on a feature branch.

## v0.35.2 — 2026-08-02

Documents the Docker Hub token scope, which nothing stated and which is not the
one most people would pick.

- **`dockerhub_token` needs Read, Write AND Delete.** Pushing an image only needs
  Write, but writing repository *metadata* — the description, the README, the
  visibility flag — sits behind the same scope Docker Hub uses for Delete, and
  there is no tier between them. A Read/Write token pushes images perfectly well
  and then fails every metadata call with `access denied: insufficient scope`,
  which reads like a broken workflow rather than a token problem.
- Nothing here ever issues a `DELETE`. The scope is required only because Docker
  Hub bundles it with metadata writes; the requirement is theirs, not this
  workflow's.
- Docs only. No input, behaviour or permission change.

## v0.35.1 — 2026-08-02

Keeps the Docker Hub credentials out of every process argument list.

- The visibility step added in v0.35.0 passed the access token to `jq` as
  `--arg`, and the resulting session token to `curl` as `-H`. Both land in a
  process's argv, which `/proc` exposes to anything else running on the machine
  — on a shared or self-hosted runner that is readable by another job.
- `jq` now reads both credentials out of the environment (`env.DOCKERHUB_TOKEN`)
  instead of taking them as arguments, and the session token goes into a `0600`
  file passed as `curl --config`, removed on exit. `printf` writing that file is
  a shell builtin, so the token never becomes another process's argv on the way
  in either.
- No input or behaviour changed. Anyone already on v0.35.0 should take this.

## v0.35.0 — 2026-08-02

Makes the Docker Hub side of a publish say what the GitHub side already says.

- **New `dockerhub_private`** (default `false`). Pushing to a repository that
  does not exist creates it, and its visibility comes from the account's default
  preference — so the outcome depended on a setting nobody looks at, and a repo
  that came out private still produced a green run with a successful push that
  nobody else could pull. The visibility is now read after every push and
  corrected when it differs.
- **New `sync_description`** (default `true`). The Docker Hub short description
  is set from the GitHub repository description, so the two cannot drift. Docker
  Hub caps it at 100 **characters**; anything longer is cut to end in `...`, and
  the cut counts codepoints rather than bytes — a byte-count slices a multi-byte
  character in half. Every existing image repo here had an empty short
  description and a GitHub one between 219 and 349 characters.
- **New `readme_url_header`** (default `true`). Docker Hub has no field for a
  link of any kind — the same gap GitLab has — so a source link, plus the
  project page when one is set, is prepended to the top of the long description.
  Only the copy pushed to Docker Hub is touched; the README in the repository is
  left alone.
- Not synced, because Docker Hub has nowhere to put them: topics (its
  `categories` are a fixed taxonomy, not free-form) and any project URL.

## v0.34.0 — 2026-08-01

Lets a caller suppress a CVE it has assessed, with the assessment written down.

- **New `scan_vex_file` on `docker-image-workflow.yml`** — a path in the repo to
  an [OpenVEX](https://openvex.dev) document, passed to Grype as `--vex`. An
  image on any real base carries upstream CVEs in code it never executes; the
  usual answer is an ignore list, which reads identically to having stopped
  looking. An OpenVEX statement names the CVE, asserts `not_affected`, and
  carries both a machine-readable justification and a human impact statement, in
  a file that gets reviewed like any other.
- **New `scan_only_fixed`** — pass `--only-fixed`, reporting only vulnerabilities
  with a published fix. Off by default: it is honest triage for a base image and
  it also hides genuinely unfixed problems.
- Both were already supported by the pinned `anchore/scan-action`; nothing here
  changes the scanner, it connects inputs that were never wired.
- **A VEX-suppressed finding leaves the Security tab too**, not just the build
  result. That is the intent, and it is also why a wrong assertion hides a real
  vulnerability with nothing left in the UI to catch it. Documented at the input
  and in the README.
- The scan jobs now grant `contents: read` and check the repository out **only**
  when `scan_vex_file` is set. Without that the VEX path resolved to nothing on a
  runner that had never cloned the repo, and Grype would have carried on
  suppressing nothing at all — a silent no-op rather than an error.

## v0.33.1 — 2026-08-01

Halves the daily ceiling on new archive.org items, from 10 to 5.

- The ceiling is per **day**, but what it guards against is a **burst**: creating
  roughly a dozen items inside an hour is what answers `503 SlowDown` with
  "appears to be spam". Ten a day can still be ten inside ten minutes when
  several repositories' schedules land together.
- It is counted by querying archive.org rather than by keeping a tally, and that
  search index lags by minutes — so the number actually in flight can exceed the
  ceiling before the count catches up. Five leaves margin for both.
- Nothing is lost by going slower. An item created a day later is still the same
  item, and `sourcerevision` means a repository whose tree has not changed
  uploads nothing at all, so the steady-state request volume is unaffected.

## v0.33.0 — 2026-08-01

Mirrors stop pretending to accept contributions, issues opened on them come back
here, and the repository itself gets archived somewhere a person can read it.

- **Breaking. `archive.yml`'s secrets are renamed** `wayback_access_key` →
  `archiveorg_access_key` and `wayback_secret_key` → `archiveorg_secret_key`.
  The old names described one caller; the pair is an account credential that
  signs Save Page Now, the S3 upload API and the metadata API alike, and naming
  it after Wayback made every other use look like it needed its own key. Callers
  passing the old names get an "invalid secret" startup failure — rename them:

  ```yaml
  secrets:
    archiveorg_access_key: ${{ secrets.ARCHIVEORG_ACCESS_KEY }}
    archiveorg_secret_key: ${{ secrets.ARCHIVEORG_SECRET_KEY }}
  ```

- **New `issue-pull.yml`** copies issues opened on the Codeberg and GitLab
  mirrors into GitHub, and closes the copy when the original closes — with a
  note saying where it was closed, how many comments it drew and how long it was
  open. Reopening propagates too. It only ever READS the mirrors and WRITES
  here, so no GitHub credential leaves the runner: relayed issues are opened
  with the built-in `GITHUB_TOKEN`. They are authored by `github-actions[bot]`,
  never the repo owner, and each carries a marker holding its source URL — that
  marker is the only state, so there is no cache to evict and an interrupted run
  resumes by simply running again. Comments are deliberately not synced.

- **`git-mirror.yml` turns pull requests off on the mirrors**, via the new
  `disable_pull_requests` input (default `true`). A mirror is force-pushed from
  its source, so anything merged on one is destroyed by the next sync. GitHub
  can leave a PR open and close it with an explanation; Codeberg and GitLab
  cannot refuse one, so the honest equivalent is removing the button — a
  contributor finds out before writing the patch rather than after. Issues stay
  enabled, and so does forking. Pair it with `issue-pull.yml`.

- **`archive.yml` uploads the repository to archive.org as an item of its own**,
  behind `item_upload_enabled` (default `true`). The Wayback Machine keeps the
  rendered page and Software Heritage keeps the git object graph; neither gives
  you a page a person can land on, read and download. This uploads the working
  tree with the description, topics, licence and links back to the repository
  and project page attached as real metadata. Two things make it cheap:
  it records the source commit as `sourcerevision` and skips entirely when HEAD
  already matches, and `max_new_items_per_day` (default 10) caps item creation,
  counted by asking archive.org rather than keeping a tally. Over the cap the
  job exits green — the work belongs to a later run.

- **Breaking-ish. `git-mirror.yml`'s `description_prefix` now defaults to empty**
  (was `"[mirror] "`). Mirrors that cannot accept pull requests do not also need
  their description shouting that they are copies. Set it explicitly to keep the
  old behaviour.

- **Fixed: `archive.yml` gave up on Save Page Now far too early.** Three
  failures compounded. A `404` was treated as terminal, but Save Page Now
  answers `404` when it is under load and abandons the fetch — and the URL is
  always the caller's own page, which exists. The per-URL daily capture cap
  (five, currently) arrives as HTTP 200 with `status_ext=error:too-many-daily-captures`
  and was read as "not archived", failing a run about a page archived five times
  that day. And the retry budget was 3 attempts on a 10s base, about 30 seconds,
  while an account's three concurrent Save Page Now sessions mean a queue that
  takes minutes to drain. Now: `404` retries, hitting the cap counts as
  archived, and the budget is 5 attempts on a 30s base — roughly seven minutes.

- **Fixed: item metadata was frozen at creation.** The `x-archive-meta-*`
  headers only apply when an item is created; every later upload accepts and
  ignores them, so a description would have drifted from the repository forever.
  Metadata now syncs through the archive.org metadata API on every upload.

- **Fixed: `docker-image-workflow.yml`'s `target_platforms` was `required: true`
  with a default**, so the default could never apply. It is optional now, which
  is what having a default meant. Existing callers pass it explicitly and are
  unaffected.

- **Five workflows gained a top-level `permissions: {}`** —
  `collaborators-only-workflow.yml`, `create-badges.yml`,
  `docker-image-workflow.yml`, `go-workflow.yml`,
  `python-package-workflow.yml`. Every job in them already declared its own, so
  this is defence in depth: a job added later without one would otherwise
  inherit the caller's.

- **README rewritten against the code.** Every input and secret in every
  workflow is now verified to appear with its actual default. It previously
  documented the old archive.org secret names, so copying an example produced a
  caller that fails.

## v0.32.2 — 2026-07-31

**Fixes `pip-audit` failing on every release.** Any repo calling
`python-package-workflow.yml` for a published package was affected.

- `pip-audit` ran with `--strict`, which fails the audit when a dependency
  merely could not be **audited** — and on a release the project's own package
  is exactly that. The version is bumped in the commit being released, the
  publish job has not run yet, so PyPI still serves the previous version and
  pip-audit reports `Dependency not found on PyPI and could not be audited`.
  Every release of every package here would have hit it, for a reason with
  nothing to do with security.
- `--strict` is dropped. pip-audit still exits non-zero when it **finds** a
  vulnerability, which is the thing worth failing on; it no longer fails because
  it could not look something up.

## v0.32.1 — 2026-07-31

- **`python-package-workflow.yml`: upgrade `pip` and `setuptools` before
  auditing.** `pip-audit` audits the whole environment, not just the project's
  dependencies — including the `setuptools` the runner image shipped with, which
  lags far enough behind to carry its own advisories (observed: `setuptools`
  65.5.0 flagged with a fix in 83.0.0, on a repo that never declared it).
  Upgrading first keeps the report about the project's own dependency tree
  instead of the runner's ambient one, which nobody can fix from a caller repo
  and which would otherwise fail every Python repo at once for the same reason.

## v0.32.0 — 2026-07-31

Backoff retries on the network operations across every workflow, and a
correction to how `archive.yml` reports failure.

- **`git-mirror.yml`** had 28 network operations and no retry at all — the most
  exposed workflow in the set. The bare clone and the force push now retry with
  exponential backoff on all three targets, via new `max_attempts` (default 3)
  and `backoff_seconds` (default 10) inputs. Losing an entire mirror to one
  registry blip was pure waste.
- **`go-workflow.yml`** retries the `govulncheck` install. **`python-package-workflow.yml`**
  retries the `pip` installs and the `pip-audit` install. In both cases only the
  INSTALL retries — the scanners themselves exit non-zero when they *find*
  something, so retrying them would re-run a real finding three times and report
  the same failure more slowly.
- **`create-badges.yml`** retries the badge push, and **`mcp-registry-publish.yml`**
  retries the release lookup and the publisher download. The age-gate is
  deliberately *not* softened: a transient API failure retries, but an empty
  `published_at` still aborts, because skipping a supply-chain gate * because the
  API was unreachable* defeats the point of having one.
- **Every one of these still fails the job if it never succeeds.** Retrying is
  for absorbing a blip, not for turning a real failure green.

- **Correction: `archive.yml`'s `fail_on_error` now defaults to `true`.** It
  shipped defaulting to `false`, which was wrong — a green run that archived
  nothing is a lie, and that contradicted the convention `clawhub-publish.yml`
  already set for exactly the same situation. The job is deliberately
  independent, nothing `needs:` it, so going red reports the truth without
  blocking the release or any other job. That is the split worth keeping: fail
  honestly, but never fail something that had no business being blocked.

## v0.31.0 — 2026-07-31

- **`docker-image-workflow.yml`: `scan_fail_build` now defaults to `false`.** An
  image built on any real base accumulates upstream CVEs continuously, most with
  no fix available, so failing the build on them turns the pipeline permanently
  red and the signal stops meaning anything — six repos here were red for exactly
  this. Findings are still uploaded to the Security tab, which is where they are
  meant to be read: the SARIF upload runs `if: always()` and never depended on
  the scan step passing. Set `scan_fail_build: true` on an image where a
  vulnerability genuinely must block the release.

  Every caller in this org that had an opinion already passed `false`
  explicitly; this makes the default match the practice instead of contradicting
  it.

## v0.30.1 — 2026-07-31

**Fixes every single-target caller of `docker-image-workflow.yml` failing.**
Anyone who calls it *without* `build_targets` should take this.

- `build-multi-wave1` gated on `needs.plan-multi.outputs.wave1 != '[]'` but not
  on `needs.plan-multi.result`. When a caller sets no `build_targets`,
  `plan-multi` is **skipped**, and every output of a skipped job is the **empty
  string** — so `'' != '[]'` evaluates TRUE, the job gets scheduled, and its
  matrix then tries `fromJson('')`, which is not valid JSON and cannot produce a
  matrix.
- The result is a run that **fails with no failed job, no step logs, and no
  retry offered** — every job reads `success` or `skipped` while the run
  conclusion is `failure`. Diagnosing it from the UI is close to impossible;
  the tell is that `build-multi-wave1` is *absent* from the job list rather than
  skipped, because it never instantiated.
- `build-multi` already gated on `plan-multi.result == 'success'` for exactly
  this reason. `build-multi-wave1` now does too. Multi-target callers were
  unaffected throughout, which is why the split was cleanly one path green and
  the other red.

## v0.30.0 — 2026-07-31

**Fixes mirrors silently freezing after their first run.** Anyone using
`git-mirror.yml` with GitLab should take this.

- **GitLab protects the default branch of a new project automatically**, with
  `allow_force_push: false`. A mirror force-pushes, so every run after the first
  was rejected with `You are not allowed to force push code to a protected
  branch (pre-receive hook declined)`.
- **The first run succeeds**, because it *creates* the branch rather than
  force-pushing over one — which is what makes this so nasty. Setup looks
  perfect, the project is there with all its refs, and the mirror then sits
  frozen at that initial snapshot while every later run fails. Observed in the
  wild: 46 repos green on their first mirror and failing on every push since.
- The job now **removes every protected-branch rule** on the target after
  ensuring the project exists. All of them, not just the default branch, because
  a wildcard rule like `release/*` rejects a force push the same way. Branch
  protection is meaningless on a read-only mirror. Wildcard names are URI-encoded
  so the slash does not 404 the request.
- Failing to unprotect is a warning rather than an error, and it names the branch
  whose force push will be rejected, so the cause shows up in the log instead of
  as a confusing push failure further down.

## v0.29.1 — 2026-07-31

This repo now archives itself, which it did not.

- **Added `.github/workflows/archive-self.yml`.** It could not be called
  `archive.yml` — that name belongs to the reusable definition this repo
  publishes — and the collision is exactly why the gap would have survived:
  anything checking "does this repo have an `archive.yml`" finds one and moves
  on. What it finds is a `workflow_call` definition, which never fires on its
  own. The identical collision hid the mirror gap in `v0.27.1`.
- Its cron slot was picked to not collide with any of the per-repo staggered
  slots, so it does not land on a rate-limited service at the same minute as
  another repo.

## v0.29.0 — 2026-07-31

`archive.yml` can now capture outlinks — the pages your README links to — which
turns out to need an archive.org account.

- **New optional `wayback_access_key` / `wayback_secret_key` secrets.** With
  them the Wayback job switches to the authenticated Save Page Now v2 API and
  the new `capture_outlinks` (default `true`) and `capture_screenshot` (default
  `false`) inputs take effect. Without them nothing breaks: it keeps using the
  keyless save exactly as before.
- **Why the keys are unavoidable, and why this is worth stating loudly:** the
  keyless path does not refuse `capture_outlinks`, it **silently ignores** it.
  Tested against the live service — a save with the flag returned HTTP 200, the
  page itself was archived, and a CDX query confirmed that not one linked page
  was. Outlink capture exists only on the v2 API, and an unauthenticated
  `POST /save` answers `You need to be logged in to use Save Page Now` even for
  a plain save with no options. The keyless `GET /save/<url>` is an older path
  that accepts no options at all.
- **The job warns when `capture_outlinks` is on but no keys are set**, so the
  gap is visible in the log rather than being a feature everyone assumes works.
- Bad keys are handled as a permanent failure: a `401` is classified
  not-retryable, so it fails fast instead of spending the backoff on an answer
  that will not change, and the step still exits 0 because archiving is best
  effort.

## v0.28.0 — 2026-07-31

New `archive.yml`: push a repo into public archives so it outlives the platform
it lives on.

- **Two targets, two failure modes.** The Wayback Machine archives the rendered
  page (README as HTML, the project homepage) — good against link rot, useless
  if what you need back is the code. Software Heritage archives the git object
  graph, every commit and blob, which is the one that matters if a host
  disappears entirely.
- **No API keys and no third-party actions.** Both are plain `curl`, so there is
  no marketplace action to SHA-pin and no supply-chain surface. Both services are
  anonymous-friendly and rate-limited rather than gated, which is what shapes the
  rest of this design. Verified against the live APIs: Software Heritage returns
  `save_request_status=accepted`, `save_task_status=pending` for an anonymous
  POST, and an unauthenticated Wayback save returns HTTP 200.
- **Exponential backoff on every request**, because the expected failure is
  "too many requests right now", not "no". `max_attempts` (default 3) and
  `backoff_seconds` (default 10) give 10s then 20s between tries. Only `429`,
  `5xx` and timeouts are retried — any other `4xx` means the URL itself is
  unacceptable, so it gives up at once instead of burning the backoff on an
  answer that will not change.
- **Best effort by default.** A throttled archive must never fail the release
  that triggered it, so refusals are warnings and the job still passes.
  `fail_on_error: true` inverts that.
- **Wayback is slow — a single save measured ~110s**, hence
  `url_timeout_seconds` defaulting to 180 and a deliberately short URL list. A
  timeout is not treated as a refusal: Wayback often completes the save after the
  client gives up, so the retry is a second chance rather than a correction.

## v0.27.1 — 2026-07-31

This repo now mirrors itself, which it never did.

- **Added `.github/workflows/mirror.yml`.** It could not be called
  `git-mirror.yml` — that name belongs to the reusable definition this repo
  publishes — and the collision is exactly why the gap survived: anything
  checking "does this repo have a `git-mirror.yml`" found one and moved on. What
  it found was a `workflow_call` definition, which never fires on a push, so
  nothing was ever mirrored and GitLab returned 404 for the project.

## v0.27.0 — 2026-07-31

`git-mirror.yml`: the project URL survives to GitLab, and a refused topic only
costs you that topic.

- **New `readme_url_header` input (default `true`).** GitLab is the only target
  with no writable project-URL field, and its README is the project landing
  page — so when the GitHub repo has a homepage set, it is now prepended as a
  markdown link at the top of the README on the mirror's default branch. Without
  this the URL simply had nowhere to go and was silently dropped.

  This is the one place a GitLab mirror deliberately differs from its source:
  that branch carries one extra commit. Every other branch, every tag and every
  other file stay byte-identical. The commit is authored by
  `git-mirror <git-mirror@noreply.invalid>` and **dated from the source tip
  rather than "now"**, which makes its hash stable — an unchanged source
  re-mirrors to the identical SHA, so the force-push is a no-op instead of
  rewriting the branch on every run and forcing everyone tracking the mirror to
  re-pull. A repo with no homepage, or no README, is untouched. Set
  `readme_url_header: false` to keep the mirror an exact copy.
- **Topics are now added incrementally when the bulk update is refused.**
  `v0.26.1` reacted to GitLab's all-or-nothing `422` by dropping the topics
  entirely; it now sets the description on its own and then grows the topic list
  one entry at a time, keeping everything accepted and skipping only what is
  actually refused. On the repo that surfaced this, 10 of 11 topics now land
  where previously all 11 were lost. The offenders are named in a warning. The
  bulk call is still attempted first, so the normal case is a single request.

## v0.26.1 — 2026-07-31

`git-mirror.yml`: a topic the target refuses no longer fails the whole mirror.

- **GitLab metadata sync now retries without topics.** GitLab validates the
  topic array as a unit and rejects the entire `PUT` with an opaque
  `422 Project could not be updated!` if it dislikes any single entry — and a
  topic that is perfectly legal on GitHub can be refused there, with nothing in
  the response saying which one. Observed on a repo whose only offending topic
  was `fileupload`, while `fileuploader` on the same repo was accepted. The sync
  now falls back to sending the description alone and emits a warning, so the
  mirror finishes.
- **Codeberg topic failures are a warning too.** The normalizer already covers
  Gitea's documented rules (lowercase, `[a-z0-9-]`, ≤35 chars, ≤25 topics), but
  a rejection it does not model would previously have failed the job after the
  description had already synced.
- The reasoning in both cases: mirroring refs is what the job is for. Metadata
  is a nicety, and losing the topics is not worth losing the mirror.

## v0.26.0 — 2026-07-31

`go-workflow.yml`: the codegen-drift gate is now opt-in, and the `-` skip
convention actually works for the lint and test jobs.

- **Breaking (behavior).** The `generate-check` job no longer runs by default.
  It is gated on a new **`has_codegen`** boolean input (default `false`) instead
  of on `generate_command`. When it shipped in `v0.19.0` the job defaulted to on,
  which meant every caller with no `generate` make target failed with
  `No rule to make target 'generate'` — and because the release job depends on
  it, the GitHub Release was skipped on those tags too. Defaulting a check on for
  repos that have nothing to check was the wrong call; a repo that generates
  nothing has no drift. Repos that DO commit generated files must now pass
  `has_codegen: true` to keep the check.
- **`generate_command` has no `-` escape.** `has_codegen` is the only switch for
  that job, so there is exactly one way to turn it off rather than two that can
  contradict each other. Callers that added `generate_command: "-"` to work
  around the `v0.19.0` default can drop the line — it is inert now, not an error.
- **Fixed: `-` did not skip the lint or test job.** The documented convention is
  that a `*_command` input set to `-` opts out of that step, but only
  `dep_command` was checked for it; `code-checks` and `test` gated on
  `!= ''` alone. A caller passing `lint_command: "-"` got a job that ran `-` as a
  shell command and failed, rather than a skipped job. Both now check for `-`.

## v0.25.0 — 2026-07-31

- **Breaking.** Dropped Bitbucket support from `git-mirror.yml`. The
  `bitbucket_enabled` input and the `bitbucket_user` / `bitbucket_token` /
  `bitbucket_workspace` secrets are gone, along with the job. A caller passing
  any of them now fails on an unknown input, so remove them from the `with:` and
  `secrets:` blocks. Callers that never enabled it are unaffected — nothing in
  this org did, so nothing breaks in practice.
- Mirroring targets Codeberg, GitLab and Gitee. It was the only target whose
  API shape was never verified against a live instance, and the only one whose
  account could not be logged into to get a token, so it shipped as untested
  code that would have gone stale unnoticed.

## v0.24.0 — 2026-07-31

- **Mirrored copies now announce themselves.** The synced description is
  prefixed with `[mirror] ` (`description_prefix`, set it to an empty string to
  disable) so someone landing on a copy can tell it from the original.
- **The description is capped so a long one cannot fail the sync.** Over
  `description_max_length` (default 2000) the text is cut and ends in `...`.
  GitLab and Gitee both reject anything past 2000 — Gitee answers `422` with
  `过长（最长为 2000 个字符）`, "too long (maximum 2000 characters)" — so an
  untruncated description silently failed the whole metadata sync.
- **The cap counts characters, not bytes.** Both platforms state their limit in
  characters, so the truncation runs through `jq`, which counts codepoints.
  Bash's `${#var}` counts bytes and would cut any description containing a
  multi-byte character (an em dash, an accent, CJK) well short of the real
  limit — or, worse, mid-sequence.

## v0.23.1 — 2026-07-31

Documentation only, no behavior change.

- The README's `git-mirror.yml` section was missing the concurrency behaviour
  added in v0.22.1: runs serialize per caller repository without cancelling,
  and repo creation tolerates losing a race. The shared-conventions list now
  names mirroring alongside the other workflows that serialize writers.
- Documented that a failed API call puts the response body in the error
  annotation, and why `-o /dev/null` was wrong: the first live failure reported
  only `curl: (22) ... error: 422`, with the message explaining it discarded.

## v0.23.0 — 2026-07-31

- **`git-mirror.yml` now syncs the GitHub homepage URL** to every target that
  has somewhere to put it. What each platform supports differs, and the
  workflow header documents the full matrix:

  | platform | description | topics | project URL |
  |---|---|---|---|
  | Codeberg | yes | yes | yes (`website`) |
  | GitLab | yes | yes | no |
  | Gitee | yes | no | yes (`homepage`) |
  | Bitbucket | yes | no | yes (`website`) |

  GitLab's project object exposes only derived URLs (`web_url`, `readme_url`,
  and friends), none of them writable, so the homepage has nowhere to go there.
- **Warn when Gitee creates the repository private.** Gitee requires a mobile
  number bound to the account before any repository can be public, and rather
  than refusing a `private: false` create it accepts the call and creates a
  PRIVATE repo — so the mirror runs green while the result is invisible to
  everyone. The Gitee job now re-reads visibility after creating and emits a
  warning naming the cause and the fix. Trying to flip such a repo afterwards
  returns `422` with `仓库转公开需绑定手机号码` ("making a repository public
  requires binding a phone number"), which is an account setting, not something
  a workflow can resolve.

## v0.22.1 — 2026-07-31

Fixes two defects in `git-mirror.yml` that the first live run surfaced.

- **A commit and its tag pushed together raced each other.** Both runs start
  about a second apart, both look the target up, both see 404, and both try to
  create it — one wins and the other dies on the duplicate. The workflow now
  serializes per caller repository (`concurrency`, without `cancel-in-progress`,
  since each run mirrors a real ref and the later one still has to push its
  own). Repo creation also tolerates losing the race directly: on a failed
  create it re-checks existence and continues if the repo is there, so a caller
  that starts two runs by other means still succeeds.
- **A failed API call hid the reason.** `--fail-with-body` correctly failed the
  step, but `-o /dev/null` discarded the very body that explains why — the first
  failure reported only `curl: (22) ... error: 422`, with the actual message
  (`已存在同地址仓库`, "a repo with the same address already exists") thrown away.
  Every create and metadata call now captures the response and puts it in the
  `::error::` annotation, naming the platform and the operation that failed.

## v0.22.0 — 2026-07-31

- **New `git-mirror.yml`.** Push-mirrors the caller repo to Codeberg, GitLab,
  Gitee and/or Bitbucket, creating the destination repo when it does not exist
  and syncing the GitHub description (plus topics, on the two platforms that
  have them). Each target is opt-in via `codeberg_enabled` / `gitlab_enabled` /
  `gitee_enabled` / `bitbucket_enabled` and runs as its own job with no `needs`
  between them, so a bad token on one platform cannot hold up the others.
- The mirror is one-way and authoritative: the push is forced, and with
  `prune: true` (default) refs deleted on GitHub are deleted on the target, so
  the copies stay identical. Set `prune: false` to leave stale branches alone.
- Two implementation choices that look unusual and are deliberate, both
  documented in the workflow header:
  - It bare-clones the source rather than using `actions/checkout` plus
    `git push --all`. A checkout creates exactly one local branch — every other
    branch stays a remote-tracking ref — so `--all` mirrors a single branch and
    silently drops the rest. The push uses explicit `+refs/heads/*` and
    `+refs/tags/*` refspecs off a bare clone instead.
  - Every API call passes `curl --fail-with-body`. Plain `curl -s` exits 0 on
    401/404/500, so `set -euo pipefail` does not catch a revoked token or a
    missing scope, and the step would go green having synced nothing.
- Platform differences worth knowing before enabling one: Gitea rejects the
  entire topics array if a single entry is invalid, so topics are lowercased,
  reduced to `[a-z0-9-]`, de-duplicated and capped at 25; GitLab project
  creation needs a token with `api` scope, not just `write_repository`; Gitee
  requires `name` on its repo-edit call and has no topics field; Bitbucket
  namespaces repos under a workspace and has no topics concept at all.

## v0.21.0 — 2026-07-31

- **`fail_on_upstream_error` now defaults to `true`.** v0.20.0 shipped it `false`,
  so a ClawHub outage produced a green run that had not published anything. That
  is the wrong trade: green reads as "shipped", and the silence is exactly how a
  package drifts versions behind the repo that owns it — `@psyb0t/mt5-httpapi`
  sat at `4.11.0` while the repo tagged `4.11.3`, and nothing said so. The
  retries still happen first (`publish_attempts`, default 4, quadratic backoff);
  what changed is that giving up is now loud. Set `fail_on_upstream_error: false`
  per caller to get the previous warning-and-defer behaviour back.
- A rejection of your own content is unaffected — it has always failed on the
  first attempt with no retries, whatever this input is set to.

## v0.20.0 — 2026-07-31

Two release-blocking bugs: Docker repos silently stopped cutting GitHub
Releases, and a ClawHub outage failed the whole pipeline.

### `docker-image-workflow.yml` — releases were silently never created

- **`release-multi`, `update-dockerhub-description` and `build-multi-wave1` now
  begin their conditions with `always()`.** Each already tried to tolerate an
  optional dependency being skipped (`|| needs.build-multi-wave1.result ==
  'skipped'`), but GitHub skips a job as soon as anything in its `needs` is
  skipped — *before* the `if` is evaluated — so that tolerance was dead code.
  A repo whose targets produce no wave-1 build therefore pushed its images and
  passed its scans while `release-multi` was quietly skipped: one consumer had
  tags through `v0.13.0` with GitHub Releases stopping at `v0.10.0`, and every
  one of those runs was green. `scan-multi` has carried this guard since it was
  written; these three were missing it.
- `build-multi-wave1` had the same defect one level up: a repo whose targets are
  all wave-1 skips `build-multi`, which skipped wave 1 with it, so nothing built.

### `clawhub-publish.yml` — an outage no longer fails a release

- **`clawhub-publish.yml` retries a publish that fails for ClawHub-side
  reasons**, `publish_attempts` times (default 4) with quadratic backoff. A real
  incident motivated this: `publish-plugins` failed two consecutive releases
  with `plugin-inspector-error: Plugin Inspector could not inspect
  @owner/pkg@x.y.z: ENOENT: no such file or directory, mkdir '/home/sbx_user…'`
  — a stack trace from ClawHub's own backend failing to create a sandbox home
  directory. Every test, lint and skill publish in those runs passed; the
  release went red for an outage the repo could not affect.
- **A ClawHub-side fault that never clears is now reported as deferred, not
  failed.** The item gets a `::warning::` and a `⏳` line in the summary, and the
  job succeeds. The tag is already cut and the artifact is unchanged, so
  re-running the job once their service recovers publishes it. Set the new
  `fail_on_upstream_error: true` to keep the old red-on-outage behavior.
- **A rejection of your own content still fails on the first attempt, with no
  retries.** The two cases are told apart by whether ClawHub's validator *ran*:
  findings reported against your skill or plugin ("blocked publish: N
  breakages", "validation failed") are yours and fail immediately; an inspector
  that could not start at all (`could not inspect`, `ENOENT` under
  `/home/sbx_user*`, Convex stack frames, HTTP 429/5xx, `ECONNRESET`,
  `socket hang up`, `fetch failed`) is theirs and is retried.
- Both halves of the workflow — skills and plugins — get the same handling.

## v0.19.1 — 2026-07-29

`create-badges.yml` now serializes updates to each caller's generated badge branch.

- **Fix — shared badge-branch writer lock.** Default-branch and tag invocations now use the same concurrency group for a caller repository and its selected `badges_branch`, with cancellation disabled. Concurrent invocations wait rather than racing a stale push to the mutable badge branch.

## v0.19.0 — 2026-07-28

`go-workflow.yml` gains a codegen-drift gate, and every `*_command` input can be switched off with `-`.

- **`go-workflow.yml`: new `generate-check` job.** Runs `generate_command` (default `make generate`), then fails if the working tree moved. This catches the two silent forms of codegen drift: a source change whose generator was never re-run, so stale generated output ships; and a hand-edit to a generated file, which the next regeneration wipes. Neither breaks the build, so only a diff finds them. The check uses `git status --porcelain` rather than `git diff --exit-code`, so a generator emitting a brand-new uncommitted file is caught too — `git diff` only sees tracked files. `.gitignore` is still respected. The job also gates the release job, so a drifted tree cannot cut a tag.
  - The gate assumes the generator is idempotent. One that stamps a timestamp or hostname, or iterates a map in random order, fails on every run — pin the generator version (for Go, the `go.mod` `tool` block) instead of disabling the job.
  - **Behavior change for existing callers:** because `generate_command` defaults to `make generate`, a caller that re-pins to this version and has no such target will see the new job fail. Set `generate_command: "-"` in repos that generate nothing.
- **`go-workflow.yml`: `-` disables any `*_command` input.** `dep_command`, `generate_command`, `lint_command` and `test_command` all treat `-` as "skip this step entirely". `""` keeps working for backwards compatibility, but `-` is the documented form — an empty string in a caller's YAML is indistinguishable from a templating accident, while `-` reads as a deliberate opt-out. `dep_command: "-"` skips dependency setup in every job, alongside the existing `is_vendored: true`.

## v0.18.0 — 2026-07-27

`create-badges.yml` coverage badge is now a dumb value-reader; `go-workflow.yml` can upload the coverage percentage.

- **`create-badges.yml`: the coverage badge no longer computes coverage.** It reads a percentage from a file (default `coverage-percent.txt`, downloaded from the `coverage` artifact) and bakes it into the SVG — no Go setup, no `go test`, no package selection. Producing the number is entirely the caller's pipeline job. If the coverage badge is enabled and the file is missing, the job fails. **Breaking:** the `go_version`, `is_vendored`, `dep_command`, `coverage_packages` inputs are removed; new inputs are `coverage_artifact` (default `coverage`) and `coverage_file` (default `coverage-percent.txt`), and `coverage` now defaults to `false`.
- **`go-workflow.yml`: new `coverage_file` + `coverage_artifact` inputs.** When `coverage_file` is set, the test job uploads that file (produced by `test_command`) as an artifact so a downstream `create-badges.yml` job can read the percentage. Off by default.

## v0.17.0 — 2026-07-27

New `create-badges.yml`: self-rendered SVG status badges with no third-party render service.

- **New reusable workflow `create-badges.yml`.** Renders coverage / license / version badges as flat SVGs directly in the job (no shields.io, no codecov, nothing external) and commits them to an orphan `badges` branch in the caller repo, so a README badge served from `raw.githubusercontent.com/<owner>/<repo>/badges/<name>.svg` renders for as long as the repo exists. Coverage is computed with `go test` + `go tool cover -func` and colored by threshold; license is the repo's SPDX id from the GitHub API; version is the latest SemVer tag. The publish commit is marked `[skip ci]` so badges never re-trigger a pipeline. Opt-in per badge via the `coverage` / `license` / `version` inputs; wire it on pushes to the default branch. Adding a new badge kind is a block in the workflow's "Render badges" step.

## v0.16.3 — 2026-07-27

`collaborators-only-workflow.yml`: allow-list trusted bot authors (Dependabot).

- **New `allow_authors` input** (default `dependabot[bot],dependabot-preview[bot]`). A PR whose author login is on this comma-separated list bypasses the collaborator check and is left **open** instead of being closed + locked. Dependabot's version/security-update PRs are meant to be reviewed and merged — and auto-closing them notified nobody anyway (a bot-opened, bot-closed PR generates no notification), so they vanished silently into the Closed tab. Human non-collaborator PRs are still closed as before. Callers that don't set the input get the Dependabot exemption by default.

## v0.16.2 — 2026-07-26

`go-workflow.yml`: removed the Codecov integration.

- **Removed the `codecov_enabled` and `coverage_file` inputs, the `codecov_token` secret, and the Codecov upload step** added in v0.16.0–v0.16.1. `go-workflow.yml` is back to its pre-v0.16.0 shape. Callers that referenced these inputs have had the wiring removed in the same change.

## v0.16.1 — 2026-07-26

`go-workflow.yml`: Codecov upload is now non-blocking.

- **`fail_ci_if_error` is now `false`** (was `true`). A Codecov-side problem — repository not activated, service outage, or a missing coverage file — is reported as a warning and no longer fails the `test` job, so it can never block the `release` (or a caller's publish) jobs that depend on the test job succeeding. This matches Codecov's recommended default.

## v0.16.0 — 2026-07-26

`go-workflow.yml`: optional Codecov coverage upload.

- **New `codecov_enabled` input (default `false`).** When set, the `test` job uploads the coverage profile that `test_command` leaves behind to Codecov after the tests run — no second test run. Requires the new `codecov_token` secret. Additive and opt-in: existing callers that don't set it are unchanged.
- **New `coverage_file` input (default `coverage.txt`).** Path to the coverage profile `test_command` writes, so a repo emitting a differently-named file (e.g. a mocks-filtered profile) can point at it.
- **New optional `codecov_token` secret (`required: false`).** Passed to `codecov/codecov-action` (SHA-pinned `v5.5.5`) as the upload token; the step runs under the `test` job's existing `contents: read` permission. If `codecov_enabled` is set but `test_command` produces no coverage file, the upload fails loudly (`fail_ci_if_error: true`) rather than passing silently.

## v0.15.1 — 2026-07-26

- README: documented `mcp-registry-publish.yml` — added it to the Contents list and the Workflows table, and gave it its own section with inputs + a usage example. Docs only; the v0.15.0 workflow shipped without the README entry.

## v0.15.0 — 2026-07-26

Added `mcp-registry-publish.yml` — publish a server to the official MCP Registry.

- **New reusable `mcp-registry-publish.yml`.** Publishes a `server.json` (default: caller repo root) to the official Model Context Protocol Registry (`registry.modelcontextprotocol.io`) on tag pushes. Secretless: authenticates via GitHub Actions OIDC to the `io.github.<owner>/*` namespace — no registry token. Before publishing it stamps the server `version` and each `oci` package's image tag from the git tag, so the entry references the exact image the same release built (the registry verifies the `io.modelcontextprotocol.server.name` LABEL on that image). `mcp-publisher` is exact-pinned (`publisher_version`, default `v1.8.0`) behind an age-gate; every Action is SHA-pinned; the calling job must grant `id-token: write`. Additive — no existing workflow changed.

## v0.14.0 — 2026-07-25

Removed the deprecated `clawhub-skills-publish-workflow.yml` compat shim.

- **Removed `clawhub-skills-publish-workflow.yml`.** The pass-through shim (added in v0.12.0 to preserve the pre-rename workflow name) is deleted — call `clawhub-publish.yml` directly. Its nested reusable-workflow call was also a startup-failure risk for callers. **Breaking** for any caller still referencing `clawhub-skills-publish-workflow.yml@…`: switch the `uses:` to `clawhub-publish.yml` — with the defaults it publishes both skills and plugins, and a repo missing one dir skips that half cleanly, so no `with:` block is needed for a skills-only repo.

## v0.13.0 — 2026-07-25

`clawhub-publish.yml`: both halves default ON, missing dirs skip cleanly, and a validate stage now gates every publish.

- **`publish_plugins` now defaults `true`** (was `false`). Skills and plugins both publish by default, so a caller that ships both no longer passes a `with:` block at all. `skills_dir` / `plugins_dir` keep their `.agents/skills` / `.agents/plugins` defaults.
- **Missing/empty dir = clean skip, not failure.** When `skills_dir` or `plugins_dir` is absent (or contains no `SKILL.md` / `openclaw.plugin.json`), that half logs and exits 0 instead of erroring — so a skills-only or plugin-only repo can safely leave both halves on.
- **New validate stage.** Each half runs `validate-*` → `publish-*`: `validate-skills` runs `clawhub skill publish --dry-run` per skill; `validate-plugins` runs the static `clawhub package validate` (Plugin Inspector — no `--runtime`, no token, no plugin code executed) per plugin. Each `publish-*` job `needs:` its matching validate job, so a malformed skill/plugin fails validation before anything is published.
- **Publish jobs are internally tag-gated.** `publish-skills` / `publish-plugins` now also require `startsWith(github.ref, 'refs/tags/')`. Validation runs whenever the workflow is *called*; publishing only fires on a tag ref. A caller can drop its own `if: tags` gate to get validation on every push while publishing stays tag-only. **Behavior note for existing callers:** publishing now requires a tag ref even if the caller doesn't gate — an intentional guardrail against publishing off a branch.

## v0.12.0 — 2026-07-25

New `clawhub-publish.yml` — one flow that publishes both **skills and plugins**. The old `clawhub-skills-publish-workflow.yml` name is retained as a thin pass-through shim.

- **New `clawhub-publish.yml`** is the canonical flow, with two independent jobs: `publish-skills` (unchanged behaviour; `publish_skills` input default `true`) and `publish-plugins` (new; `publish_plugins` default `false`).
- **Plugin path** — publishes every `<plugins_dir>/<name>/openclaw.plugin.json` (default `plugins_dir: .agents/plugins`) as a ClawHub plugin: `clawhub package validate` (STATIC only — no `--runtime`/`--allow-execute`, so no plugin code runs in CI) then `clawhub package publish`. On a tag push, the git tag is mirrored into each plugin's `package.json#version` (ClawHub takes the package version as the release version). The plugin path never installs a plugin's own dependencies in CI — `package publish` packs the source only.
- **New inputs:** `publish_skills`, `publish_plugins`, `plugins_dir`. Same supply-chain hardening as the skills path (exact-pinned, age-gated CLI; `npm install --ignore-scripts`; SHA-pinned actions; `contents: read`).
- **Backward compatible:** `clawhub-skills-publish-workflow.yml` now forwards to `clawhub-publish.yml` with plugins off, so existing `@master` callers keep working unchanged. Migrate to `clawhub-publish.yml` when convenient.

## v0.11.1 — 2026-07-25

`clawhub-skills-publish-workflow.yml`: fix the version-mirroring query so publishing a brand-new skill no longer fails.

- **Fix — first-time publish of a new skill.** The per-skill version check (`GET /api/v1/skills/<slug>`) ran under `curl -fsS`; for a skill that doesn't exist on ClawHub yet that request 404s, and with `-f` under `set -o pipefail` the step exited non-zero and aborted the whole publish. The query now tolerates the 404 (and any transient error) — the result is treated as an empty current version, so the new-skill / mirror-repo-tag branch runs as intended and the skill is created at the repo tag version. Publishing an existing skill is unchanged.

## v0.11.0 — 2026-07-24

`clawhub-skills-publish-workflow.yml`: the ClawHub version now follows the repo's git tag when it's ahead, instead of always blind patch-bumping.

- **Change — version mirrors the git tag.** On a tag push, each skill publishes at the git tag version (leading `v` stripped) — but only when that version is strictly higher than the skill's current ClawHub version. If ClawHub is already ahead (its version line drifted out in front of the repo, e.g. from earlier auto-patch publishes), it falls back to the CLI's automatic patch-bump until a repo tag finally exceeds it, then mirroring takes over. Off a tag or with a non-semver tag it auto patch-bumps as before. The per-skill decision queries `GET /api/v1/skills/<slug>` for the current version and compares with `sort -V`.
- **New `version` input** (default empty) to force an explicit ClawHub version, overriding the tag/auto logic.
- **A version that already exists is now treated as "already published"**, not a hard failure — so re-running a tag's pipeline no longer red-fails the publish job.

## v0.10.0 — 2026-07-24

`docker-image-workflow.yml`: Grype scan now uploads SARIF to the Security tab, plus a `scan_fail_build` toggle so a scan finding no longer has to fail the run.

- New `scan_fail_build` input (default `true`, backwards compatible). When `false`, Grype still scans + reports but a finding at/above `scan_severity` no longer fails the workflow — the right posture for images with known-unfixable upstream vulns, and what lets a downstream job `needs:` this workflow (a perpetually-red scan would otherwise block it forever).
- Both the single-image `scan` job and the multi-target `scan-multi` job now run Grype with `output-format: sarif` and upload the result to **Security → Code scanning** via `github/codeql-action/upload-sarif` (SHA-pinned `v4.37.1`). `scan-multi` uses a per-image `category` so matrix targets are tracked separately instead of overwriting each other. The SARIF upload is `continue-on-error` so a missing permission never fails an otherwise-green run.
- **Caller action needed for the Security tab:** the calling job must grant `permissions: security-events: write` (and `contents: write` if it also cuts a Release). Without it, scanning still runs but the Security tab isn't populated. README documents the pattern.
- Behavior change for existing callers: scan output moved from a log table to the Security tab (SARIF). Pass/fail behavior is unchanged by default (`scan_fail_build` defaults to `true`).

## v0.9.0 — 2026-07-24

New `clawhub-skills-publish-workflow.yml` — publishes skills to ClawHub via the official `clawhub` CLI.

- New reusable workflow that discovers every `<skills_dir>/<name>/SKILL.md` (default `skills_dir: .agents/skills`) and publishes each as its own ClawHub skill by driving the official `clawhub` CLI (`skill publish --json`). The CLI derives slug, display name, next version (auto patch-bump off the published version, `1.0.0` for new skills), summary, and file set. Records GitHub provenance via `--source-repo` / `--source-commit` / `--source-path` / `--source-ref`.
- **Read-only repo access** — the job runs with `contents: read` only; publishing authenticates with the `clawhub_token` secret written to a temp CLI config, not a repo-write scope.
- **Supply-chain hardened** — `cli_version` is exact-pinned (default `0.23.1`); an age-gate step queries the npm registry and refuses any CLI version published within `min_release_age_days` (default 7) days; install uses `npm install -g clawhub@<ver> --ignore-scripts`; `actions/checkout` and `actions/setup-node` are SHA-pinned.
- Inputs: `skills_dir`, `registry`, `site`, `tags`, `owner`, `cli_version`, `node_version`, `min_release_age_days`, `dry_run`, `runs_on`. Secret: `clawhub_token` (required). `dry_run: true` resolves + validates without publishing.
- Note: ClawHub licenses every published skill as `MIT-0` on its side (no per-skill override); the CLI sends the acceptance. The caller repo's own LICENSE is unaffected.

## v0.8.1 — 2026-07-22

GitHub Actions cache export is now best-effort for every Docker image build
path. A cache-service failure no longer cancels a successfully built and pushed
image.

## v0.8.0 — 2026-07-04

Ordered multi-target builds via optional per-target `stage`, so a variant that `FROM`s another target's tag builds after the base is pushed.

- New optional `stage` field on `build_targets` matrix entries (default `0`) in `docker-image-workflow.yml`. All stage-0 targets build+push before any stage-1 target starts. Use it for an image whose Dockerfile does `FROM <repo>:latest` — without ordering it would build in parallel with the base and inherit the *previously published* base instead of the one built in the same run.
- Multi-target path restructured into waves: a new `plan-multi` job splits `build_targets` into `wave0`/`wave1` with `jq`; `build-multi` builds wave 0, and a new `build-multi-wave1` job builds wave 1 gated on `needs: build-multi`. `release-multi`, `scan-multi`, and `update-dockerhub-description` now depend on both build jobs and tolerate `build-multi-wave1` being skipped.
- **Backwards compatible.** Targets without `stage` all land in wave 0 and build in parallel exactly as before; `build-multi-wave1` is skipped when no target sets `stage: 1`. Existing callers need no changes.
- README documents the `stage` field, adds an "Ordered builds" example, and notes stages run in ascending order while same-stage targets stay parallel.

## v0.7.0 — 2026-06-09

`free_disk_space` flipped to default-on, hand-written README, removed `update-readme.yml` auto-generator, dropped `actions/github-script` dependency, bumped pinned actions.

- **Breaking for self-hosted runner callers.** `free_disk_space` default flipped from `false` (as shipped in v0.6.0) to `true`. Any caller that targets a self-hosted runner MUST set `free_disk_space: false` — the cleanup wipes shared host directories (`/opt/ghc`, `/usr/local/lib/android`, `/usr/share/dotnet`, etc.) and will damage the host. GitHub-hosted runners get the ~25-30 GB freed by default.
- Removed `.github/workflows/update-readme.yml` + `update_readme.py`. README is now hand-written and documents every workflow's inputs, secrets, and example usage.
- `collaborators-only-workflow.yml`: replaced `actions/github-script@v7.0.1` with an inline shell script using the preinstalled `gh` CLI. Removes a third-party action dependency (and the associated SHA-pin maintenance) for the only workflow that used it. Behavior unchanged: 204 from `repos/.../collaborators/<user>` allows, 404 closes (with comment + optional lock), anything else fails.
- Bumped pinned actions to the latest releases ≥7 days old (OSV/GHSA scan clean on every prior pin): `actions/checkout` v6.0.2 → v6.0.3, `actions/setup-go` v6.3.0 → v6.4.0, `actions/setup-python` v6.1.0 → v6.2.0, `docker/build-push-action` v7.0.0 → v7.2.0, `docker/login-action` v4.0.0 → v4.2.0, `docker/setup-buildx-action` v4.0.0 → v4.1.0, `docker/setup-qemu-action` v4.0.0 → v4.1.0, `softprops/action-gh-release` v2.6.1 → v2.6.2, `pypa/gh-action-pypi-publish` `release/v1.12` branch SHA → `v1.14.0` (pin to a specific tag instead of a release branch).

## v0.6.0 — 2026-06-08

Opt-in runner disk cleanup for the docker image workflow.

- New input `free_disk_space` (default `false`) on `docker-image-workflow.yml`. Runs `jlumbroso/free-disk-space@v1.3.1` after checkout to free ~25-30 GB on GitHub-hosted runners (removes Android SDK, .NET, Haskell, large apt packages, preloaded docker images). Tool cache + swap left untouched.
- Applies to both single-image (`build`) and multi-target (`build-multi`) paths.
- Do NOT enable on self-hosted runners — wipes shared host directories.

## v0.5.0 — 2026-05-21

Multi-Dockerfile + per-target platform support for multi-target builds.

- `build_targets` matrix entries now accept optional `dockerfile` + `platforms` keys, so individual targets can use a different `Dockerfile` and/or override `target_platforms`.
- README documents the extended matrix entry shape.
- Tightened collaborators-only workflow: switched author identity check from `sender.login` to `pull_request.user.login`, moved templated inputs into `env:` for the github-script step (script injection trust boundary).

## v0.4.0 — 2026-04-22

Self-hosted runner support + cache mode control.

- New input `runs_on` (default `ubuntu-latest`) on `go-workflow.yml`, `python-package-workflow.yml`, `docker-image-workflow.yml`. Caller can pin jobs to a self-hosted runner label.
- New input `cache_mode` (default `max`) on `docker-image-workflow.yml`. Switch to `min` for very large images that fail to push the cache manifest.

## v0.3.2 — 2026-04-16

`update-readme.yml` watcher fix.

## v0.3.1 — 2026-04-16

Reordered docker pipeline so scan runs last.

- Push + GitHub Release now happen before the Grype scan; scan failure still surfaces in CI but no longer blocks the release artifact from being published. Caller sees the failure on the workflow summary.

## v0.3.0 — 2026-04-15

Security hardening pass.

- Added `collaborators-only-workflow.yml` — reusable PR gate that closes (and optionally locks) PRs from non-collaborators. Requires caller to trigger via `pull_request_target` so the token can comment/close fork PRs.
- Pinned every third-party action by full commit SHA (no floating tags).
- Added `govulncheck` job to the Go workflow + `pip-audit` job to the Python workflow.
- Added Grype image scan to the docker workflow with configurable severity threshold (`scan_severity`, default `medium`).
- Tightened workflow permissions away from blanket `write-all`.

## v0.2.1 — 2026-03-28

`build_targets` matrix fix.

## v0.2.0 — 2026-03-28

Multi-target docker builds.

- New input `build_targets` on `docker-image-workflow.yml`: JSON array of `{target, tag_suffix}` entries to build multiple Dockerfile stages from one repo into multiple tags in a single pipeline run.
- Empty `build_targets` keeps the original single-image behavior (backwards compatible).

## v0.1.0 — 2026-01-15

First tagged release.

- `go-workflow.yml` — Go test/lint/release reusable workflow with optional `is_vendored` input to skip the dep download step for vendored projects.
- `python-package-workflow.yml` — Python lint/test/build/publish reusable workflow with code-check matrix (bandit/pylint/flake8) and PyPI publish on tags.
- `docker-image-workflow.yml` — single-image Docker buildx pipeline with QEMU multi-arch, Docker Hub push, GitHub Release on tags.
- `update-readme.yml` — self-watcher that regenerates `README.md` from the workflow files in this repo.
