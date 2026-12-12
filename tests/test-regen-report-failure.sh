#!/usr/bin/env bash
# Tests for scripts/regen-report-failure.sh with a fake gh.
#
# Run: bash tests/test-regen-report-failure.sh
# Needs: bash, jq, awk. No token or network access.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
REPOSITORY_DIR="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
readonly REPOSITORY_DIR
readonly SCRIPT="${REPOSITORY_DIR}/scripts/regen-report-failure.sh"
readonly RECOVERY_SCRIPT="${REPOSITORY_DIR}/scripts/regen-report-recovery.sh"
readonly PREFIX='https://github.com/o/r/actions/runs/'
readonly RUN=700
readonly ISSUE_TITLE='Scheduled regeneration failed'
readonly FIRST_LINE="Regeneration or validation failed in this run: ${PREFIX}${RUN}"

failures=0
work_directory="$(mktemp -d)"
readonly work_directory
trap 'rm -r -- "${work_directory}"' EXIT

fail() {
	printf 'FAIL: %s\n' "$*" >&2
	failures=$((failures + 1))
}

# setup DIR OPEN_NUMBER: writes a fake gh. "issue list" prints OPEN_NUMBER
# (empty means no open issue). "issue comment" and "issue create" copy their
# body file to DIR/body and record the action in DIR/action.
setup() {
	local dir=$1 open_number=$2
	mkdir -p "${dir}/bin"
	cat >"${dir}/bin/gh" <<EOF
#!/usr/bin/env bash
[ "\$1" = issue ] || exit 1
case "\$2" in
list) printf '%s\n' "${open_number}" ;;
comment) printf 'comment %s\n' "\$3" >"${dir}/action" ;;
create) printf 'create\n' >"${dir}/action" ;;
*) exit 1 ;;
esac
while [ \$# -gt 0 ]; do
	if [ "\$1" = --body-file ]; then cp "\$2" "${dir}/body"; fi
	shift
done
EOF
	chmod +x "${dir}/bin/gh"
}

# run DIR FIX_RESULT
run() {
	local dir=$1 fix_result=$2
	GH_BIN="${dir}/bin/gh" GH_REPO=o/r RUN_URL="${PREFIX}${RUN}" REGEN_RESULT=failure \
		COMMIT_RESULT=skipped TITLE="${ISSUE_TITLE}" FIX_RESULT="${fix_result}" \
		bash "${SCRIPT}" 2>"${dir}/err"
}

# An open issue gets a comment that quotes the fix answer and keeps the first
# line the recovery script parses.
dir="${work_directory}/comment"
setup "${dir}" 5
run "${dir}" 'The spec URL returns HTTP 403. @someone <b>x</b>' || fail "comment case failed: $(cat "${dir}/err")"
[[ "$(cat "${dir}/action")" == "comment 5" ]] || fail "should comment on issue 5"
[[ "$(head -n1 "${dir}/body")" == "${FIRST_LINE}" ]] || fail "first line changed: $(head -n1 "${dir}/body")"
grep -qx '```text' "${dir}/body" || fail "fix answer should open a text code block"
grep -qF 'The spec URL returns HTTP 403. @someone <b>x</b>' "${dir}/body" || fail "fix answer missing"
grep -q 'Job results: regen=failure, commit=skipped.' "${dir}/body" || fail "job results missing"
if grep -qE 'I need to|Nothing was pushed' "${dir}/body"; then
	fail "report should hold only the run link, job results and fix answer"
fi

# The first line still parses in the recovery script's format.
first_line_run="$(head -n1 "${dir}/body" | sed -n "s#^Regeneration or validation failed in this run: ${PREFIX}##p")"
[[ "${first_line_run}" == "${RUN}" ]] || fail "recovery format broken: ${first_line_run:-empty}"
grep -qF "VALIDATION_FAILURE_PREFIX='Regeneration or validation failed in this run: '" "${RECOVERY_SCRIPT}" ||
	fail "recovery script prefix changed, update this test and the report script together"

# No open issue: a new issue is opened, and no fix section without an answer.
dir="${work_directory}/create"
setup "${dir}" ""
run "${dir}" "" || fail "create case failed: $(cat "${dir}/err")"
[[ "$(cat "${dir}/action")" == "create" ]] || fail "should open a new issue"
if grep -q 'automatic fix attempt' "${dir}/body"; then
	fail "empty fix answer should add no fix section"
fi

# Backtick runs in the answer get a longer fence, so the block cannot close early.
dir="${work_directory}/fence"
setup "${dir}" 5
# shellcheck disable=SC2016 # literal backticks are the input under test
run "${dir}" 'run ````make generate```` again' || fail "fence case failed: $(cat "${dir}/err")"
grep -qx '`````text' "${dir}/body" || fail "fence should be five backticks: $(grep '^`' "${dir}/body" | head -n1)"

# A long answer is cut and says so.
dir="${work_directory}/long"
setup "${dir}" 5
run "${dir}" "$(printf 'x%.0s' {1..5000})" || fail "long case failed: $(cat "${dir}/err")"
grep -q 'truncated, the full answer is in the run log' "${dir}/body" || fail "long answer should be truncated"
longest_line="$(awk '{ if (length($0) > n) n = length($0) } END { print n }' "${dir}/body")"
((longest_line <= 4000)) || fail "body line longer than the cap: ${longest_line}"

# Missing environment fails.
dir="${work_directory}/missing"
setup "${dir}" 5
if GH_BIN="${dir}/bin/gh" GH_REPO=o/r bash "${SCRIPT}" 2>/dev/null; then
	fail "missing environment should fail"
fi

if ((failures > 0)); then
	printf '%d failure(s)\n' "${failures}" >&2
	exit 1
fi
printf 'ok\n'
