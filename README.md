# Reliable Browser Automation and Verification for Web Agents (Tự động hóa trình duyệt và xác minh đáng tin cậy cho Web Agent)

> **Category / Danh mục:** AI, LLM & Agent Engineering | **Repository:** `vbc-official/llm-browser-computer-use-workflows` | **License:** MIT

- **EN:** Engineers resilient browser-use web agents combining accessibility-tree/DOM grounding, deterministic Playwright actions, explicit post-action verification, and human handoff gates.
- **VI:** **Tự động hóa trình duyệt và xác minh đáng tin cậy cho Web Agent** - Thiết kế web agent điều khiển trình duyệt bền bỉ kết hợp neo theo accessibility-tree/DOM, thao tác Playwright tất định, kiểm chứng sau hành động và cổng bàn giao cho người dùng.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Reliable Browser Automation and Verification for Web Agents** (**Tự động hóa trình duyệt và xác minh đáng tin cậy cho Web Agent**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Automating web workflows across SaaS dashboards, portals, or legacy web apps that lack public APIs.
- Fixing flaky vision-only or brittle CSS-selector web agents that click wrong elements or miss dynamic loading states.
- Adding safety boundaries for logins, CAPTCHAs, payments, and destructive form submissions.

**Sample Prompts (EN / VI):**
- *"Use `llm-browser-computer-use-workflows` to execute Reliable Browser Automation and Verification for Web Agents for my current project."*
- *"Áp dụng skill `llm-browser-computer-use-workflows` (Tự động hóa trình duyệt và xác minh đáng tin cậy cho Web Agent) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Reliable Browser Automation and Verification for Web Agents."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Prefer structured accessibility tree / semantic locators (`role`, `label`, `test-id`) over raw pixel coordinates whenever DOM access is available.
- Verify state after every critical action (URL change, toast message, DOM element state) rather than assuming a click succeeded.
- Never automate bypassing CAPTCHAs, MFA, or payment gates; pause cleanly and hand control to the user.
- Use deterministic scripted steps for fixed parts of a flow and reserve LLM reasoning for dynamic navigation or extraction.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Target Web Flow** | Starting URL, sequence of user goals, and success criteria. |
| **Auth & Safety Policy** | How sessions are authenticated and which actions require human confirmation. |
| **Runtime Environment** | Playwright / browser automation driver, viewport size, and network/origin allowlist. |
| **Failure & Retry Budget** | Max steps per task and screenshot/DOM trace retention for debugging. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Target Web Flow": "<Starting URL, sequence of user goals, and succes>",
  "Auth & Safety Policy": "<How sessions are authenticated and which actions>",
  "Runtime Environment": "<Playwright / browser automation driver, viewport>",
  "Failure & Retry Budget": "<Max steps per task and screenshot/DOM trace rete>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Enforce Origin Allowlists and Sensitive-Page Gates
  - Restrict browser navigation to approved domains/origins for the task.
  - Detect login walls, 2FA prompts, CAPTCHAs, and checkout/payment pages and immediately pause for human completion.

### Step 2: Ground Actions in Accessibility Tree + Visual Context
  - Extract interactive elements with stable identifiers (ARIA role, accessible name, bounding box) and pair with a viewport screenshot when visual layout matters.
  - Wait for network idle or target element readiness before dispatching clicks or typing.

### Step 3: Execute Atomic Actions with Post-Action Assertions
  - Perform one logical action (click, fill, select) and immediately inspect the updated DOM/URL/screenshot to confirm the expected state transition.
  - Handle modals, cookie banners, and validation error banners explicitly.

### Step 4: Recover Boundedly from Stale Elements or Timeouts
  - On stale element or obscured-click errors, re-snapshot the page state and retry at most 2 times (scrolling into view if needed).
  - Abort and report the exact blocking UI state if the same step fails 3 times.

### Step 5: Capture Verification Evidence on Completion
  - Verify the final confirmation state (order/ticket ID, saved status badge) in the live DOM before reporting success.
  - Save final screenshot and action trace for auditability.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Read-Verify-Act Loop: Every mutating browser step must follow `Observe State -> Act -> Verify Transition`.
- Zero-Bypass Rule: Never attempt to solve or circumvent CAPTCHAs, bot challenges, or unauthorized auth boundaries; stop and notify the user.
- Step & Time Cap: Enforce `max_browser_steps` (for example, 25) and per-action timeout (`<= 15s`) to prevent infinite scrolling or stalled tabs.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Using fragile nth-child CSS selectors (`div > div:nth-child(4) > button`) that break on minor UI updates.
- [!] Clicking 'Submit' and immediately declaring success without checking for inline form validation errors.
- [!] Dumping raw 100 KB HTML `document.body.innerHTML` into the LLM prompt instead of a compact interactive element tree.

### Verification Checklist
- [ ] Origin-allowlisted Playwright/browser controller with CAPTCHA/payment pause gates.
- [ ] Compact accessibility-tree + screenshot state serializer.
- [ ] Post-action verification assertions and bounded retry logic.
- [ ] End-to-end trace log with final confirmation screenshot.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/llm-browser-computer-use-workflows.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\llm-browser-computer-use-workflows` (Windows) or `~/.gemini/config/plugins/llm-browser-computer-use-workflows` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/llm-browser-computer-use-workflows/` into `.agents/skills/llm-browser-computer-use-workflows` or `.claude/skills/llm-browser-computer-use-workflows`.

### Repository Layout / Cấu trúc tệp
```text
llm-browser-computer-use-workflows/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/llm-browser-computer-use-workflows/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
