#!/usr/bin/env python3
"""Python runner and input validator for llm-browser-computer-use-workflows."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "199",
  "slug": "llm-browser-computer-use-workflows",
  "title": "Reliable Browser Automation and Verification for Web Agents",
  "description": "Engineers resilient browser-use web agents combining accessibility-tree/DOM grounding, deterministic Playwright actions, explicit post-action verification, and human handoff gates.",
  "category": "AI, LLM & Agent Engineering",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Target Web Flow",
      "detail": "Starting URL, sequence of user goals, and success criteria."
    },
    {
      "field": "Auth & Safety Policy",
      "detail": "How sessions are authenticated and which actions require human confirmation."
    },
    {
      "field": "Runtime Environment",
      "detail": "Playwright / browser automation driver, viewport size, and network/origin allowlist."
    },
    {
      "field": "Failure & Retry Budget",
      "detail": "Max steps per task and screenshot/DOM trace retention for debugging."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Enforce Origin Allowlists and Sensitive-Page Gates",
      "actions": [
        "Restrict browser navigation to approved domains/origins for the task.",
        "Detect login walls, 2FA prompts, CAPTCHAs, and checkout/payment pages and immediately pause for human completion."
      ]
    },
    {
      "stepTitle": "Ground Actions in Accessibility Tree + Visual Context",
      "actions": [
        "Extract interactive elements with stable identifiers (ARIA role, accessible name, bounding box) and pair with a viewport screenshot when visual layout matters.",
        "Wait for network idle or target element readiness before dispatching clicks or typing."
      ]
    },
    {
      "stepTitle": "Execute Atomic Actions with Post-Action Assertions",
      "actions": [
        "Perform one logical action (click, fill, select) and immediately inspect the updated DOM/URL/screenshot to confirm the expected state transition.",
        "Handle modals, cookie banners, and validation error banners explicitly."
      ]
    },
    {
      "stepTitle": "Recover Boundedly from Stale Elements or Timeouts",
      "actions": [
        "On stale element or obscured-click errors, re-snapshot the page state and retry at most 2 times (scrolling into view if needed).",
        "Abort and report the exact blocking UI state if the same step fails 3 times."
      ]
    },
    {
      "stepTitle": "Capture Verification Evidence on Completion",
      "actions": [
        "Verify the final confirmation state (order/ticket ID, saved status badge) in the live DOM before reporting success.",
        "Save final screenshot and action trace for auditability."
      ]
    }
  ],
  "rules": [
    "Read-Verify-Act Loop: Every mutating browser step must follow `Observe State -> Act -> Verify Transition`.",
    "Zero-Bypass Rule: Never attempt to solve or circumvent CAPTCHAs, bot challenges, or unauthorized auth boundaries; stop and notify the user.",
    "Step & Time Cap: Enforce `max_browser_steps` (for example, 25) and per-action timeout (`<= 15s`) to prevent infinite scrolling or stalled tabs."
  ],
  "pitfalls": [
    "Using fragile nth-child CSS selectors (`div > div:nth-child(4) > button`) that break on minor UI updates.",
    "Clicking 'Submit' and immediately declaring success without checking for inline form validation errors.",
    "Dumping raw 100 KB HTML `document.body.innerHTML` into the LLM prompt instead of a compact interactive element tree."
  ],
  "checklist": [
    "Origin-allowlisted Playwright/browser controller with CAPTCHA/payment pause gates.",
    "Compact accessibility-tree + screenshot state serializer.",
    "Post-action verification assertions and bounded retry logic.",
    "End-to-end trace log with final confirmation screenshot."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
