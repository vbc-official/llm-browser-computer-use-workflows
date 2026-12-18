import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
