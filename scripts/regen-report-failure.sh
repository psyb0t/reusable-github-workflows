#!/usr/bin/env bash
# Open or update the failure issue for a failed regeneration run. Called by
# regen-and-update-repo.yml's report-failure job.
#
# The first line of the report stays "Regeneration or validation failed in this
# run: <run URL>", which regen-report-recovery.sh reads. When the fix loop ran,
# the report quotes Claude's last answer in a code block, so the issue says why
# the repair failed without opening the run log. The code block keeps the
# answer from rendering mentions, links or HTML.
#
# Environment:
#   GH_TOKEN, GH_REPO  read by gh
#   RUN_URL            this run's URL
#   REGEN_RESULT       result of the regen job
#   COMMIT_RESULT      result of the commit job
#   TITLE              the failure issue title
#   FIX_RESULT         Claude's last fix answer, may be empty
#   GH_BIN             overridable for tests (default gh)
set -euo pipefail
trap 'printf "{\"level\":\"ERROR\",\"file\":\"%s\",\"line\":%d,\"msg\":\"command failed exit=%d\"}\n" "${BASH_SOURCE[0]##*/}" "${LINENO}" "$?" >&2' ERR

readonly FAILURE_PREFIX='Regeneration or validation failed in this run: '
readonly MAX_FIX_RESULT_CHARS=4000
readonly MIN_FENCE_LENGTH=3

log() {
	local level=$1
	shift

	jq -cn \
		--arg time "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" \
		--arg level "${level}" \
		--arg file "${BASH_SOURCE[1]##*/}" \
		--argjson line "${BASH_LINENO[0]}" \
		--arg func "${FUNCNAME[1]:-main}" \
		--arg msg "$*" \
		'{time: $time, level: $level, file: $file, line: $line, func: $func, msg: $msg}' >&2
}

require_env() {
	local name
	for name in "$@"; do
		if [[ -z "${!name:-}" ]]; then
			log ERROR "required environment variable is empty name=${name}"
			exit 1
		fi
	done
}

# fence_for TEXT prints a backtick fence longer than any backtick run in TEXT,
# so the text cannot close the code block early.
fence_for() {
	local text=$1 longest

	longest="$(awk '{
		line = $0
		while (match(line, /`+/)) {
			if (RLENGTH > n) n = RLENGTH
			line = substr(line, RSTART + RLENGTH)
		}
	} END { print n + 0 }' <<<"${text}")"
	if ((longest < MIN_FENCE_LENGTH)); then
		longest=$((MIN_FENCE_LENGTH - 1))
	fi
	printf '%*s' "$((longest + 1))" '' | tr ' ' '`'
}

# fix_section prints the quoted fix answer, or nothing when FIX_RESULT is empty.
fix_section() {
	local text=${FIX_RESULT:-} fence

	[[ -n "${text}" ]] || return 0
	if ((${#text} > MAX_FIX_RESULT_CHARS)); then
		text="${text:0:MAX_FIX_RESULT_CHARS}
[truncated, the full answer is in the run log]"
	fi
	fence="$(fence_for "${text}")"
	printf '\nThe last automatic fix attempt reported:\n\n%stext\n%s\n%s\n' "${fence}" "${text}" "${fence}"
}

report_body() {
	printf '%s%s\n\nJob results: regen=%s, commit=%s.\n' \
		"${FAILURE_PREFIX}" "${RUN_URL}" "${REGEN_RESULT}" "${COMMIT_RESULT}"
	fix_section
	printf '\nNothing was pushed by the failed job. I need to read the run log, fix the cause without suppressing checks or substituting unofficial sources, and close this issue once validation passes again.\n'
}

main() {
	local number body_file

	GH_BIN="${GH_BIN:-gh}"
	require_env GH_REPO RUN_URL REGEN_RESULT COMMIT_RESULT TITLE

	body_file="$(mktemp)"
	# shellcheck disable=SC2064 # expand body_file now, the local is gone when EXIT fires
	trap "rm -f -- '${body_file}'" EXIT
	report_body >"${body_file}"

	number="$("${GH_BIN}" issue list --state open --search "in:title \"${TITLE}\"" --json number,title \
		--jq '[.[] | select(.title == env.TITLE)][0].number // empty')"

	if [[ -n "${number}" ]]; then
		"${GH_BIN}" issue comment "${number}" --body-file "${body_file}"
		log INFO "commented on failure issue number=${number}"
		if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
			echo "Commented on issue #${number}." >>"${GITHUB_STEP_SUMMARY}"
		fi
		return 0
	fi
	"${GH_BIN}" issue create --title "${TITLE}" --body-file "${body_file}"
	log INFO "opened failure issue"
	if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
		echo "Opened a failure issue." >>"${GITHUB_STEP_SUMMARY}"
	fi
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
	main "$@"
fi
