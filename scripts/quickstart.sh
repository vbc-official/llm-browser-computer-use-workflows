#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="199"
SKILL_SLUG="llm-browser-computer-use-workflows"
REPO_URL="https://github.com/vbc-official/llm-browser-computer-use-workflows.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Target Web Flow" "Starting URL, sequence of user goals, and success criteria."
  printf '  - %s: %s\n' "Auth & Safety Policy" "How sessions are authenticated and which actions require human confirmation."
  printf '  - %s: %s\n' "Runtime Environment" "Playwright / browser automation driver, viewport size, and network/origin allowlist."
  printf '  - %s: %s\n' "Failure & Retry Budget" "Max steps per task and screenshot/DOM trace retention for debugging."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Origin-allowlisted Playwright/browser controller with CAPTCHA/payment pause gates."
  printf '%s\n' "2. [ ] Compact accessibility-tree + screenshot state serializer."
  printf '%s\n' "3. [ ] Post-action verification assertions and bounded retry logic."
  printf '%s\n' "4. [ ] End-to-end trace log with final confirmation screenshot."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Enforce Origin Allowlists and Sensitive-Page Gates"
  printf '   - %s\n' "Restrict browser navigation to approved domains/origins for the task."
  printf '   - %s\n' "Detect login walls, 2FA prompts, CAPTCHAs, and checkout/payment pages and immediately pause for human completion."
  printf '%s\n' "2. Ground Actions in Accessibility Tree + Visual Context"
  printf '   - %s\n' "Extract interactive elements with stable identifiers (ARIA role, accessible name, bounding box) and pair with a viewport screenshot when visual layout matters."
  printf '   - %s\n' "Wait for network idle or target element readiness before dispatching clicks or typing."
  printf '%s\n' "3. Execute Atomic Actions with Post-Action Assertions"
  printf '   - %s\n' "Perform one logical action (click, fill, select) and immediately inspect the updated DOM/URL/screenshot to confirm the expected state transition."
  printf '   - %s\n' "Handle modals, cookie banners, and validation error banners explicitly."
  printf '%s\n' "4. Recover Boundedly from Stale Elements or Timeouts"
  printf '   - %s\n' "On stale element or obscured-click errors, re-snapshot the page state and retry at most 2 times (scrolling into view if needed)."
  printf '   - %s\n' "Abort and report the exact blocking UI state if the same step fails 3 times."
  printf '%s\n' "5. Capture Verification Evidence on Completion"
  printf '   - %s\n' "Verify the final confirmation state (order/ticket ID, saved status badge) in the live DOM before reporting success."
  printf '   - %s\n' "Save final screenshot and action trace for auditability."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Read-Verify-Act Loop: Every mutating browser step must follow `Observe State -> Act -> Verify Transition`."
  printf '  * %s\n' "Zero-Bypass Rule: Never attempt to solve or circumvent CAPTCHAs, bot challenges, or unauthorized auth boundaries; stop and notify the user."
  printf '  * %s\n' "Step & Time Cap: Enforce `max_browser_steps` (for example, 25) and per-action timeout (`<= 15s`) to prevent infinite scrolling or stalled tabs."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
