---
name: llm-browser-computer-use-workflows
description: >-
  Use when: Automating web workflows across SaaS dashboards, portals, or legacy web apps that lack public APIs. Engineers resilient browser-use web agents combining accessibility-tree/DOM grounding, deterministic Playwright actions, explicit post-action verification, and human handoff gates. Produces: Origin-allowlisted Playwright/browser controller with CAPTCHA/payment pause gates. | Kích hoạt khi cần: Tự động hóa trình duyệt và xác minh đáng tin cậy cho Web Agent - Thiết kế web agent điều khiển trình duyệt bền bỉ kết hợp neo theo accessibility-tree/DOM, thao tác Playwright tất định, kiểm chứng sau hành động và cổng bàn giao cho người dùng..
---

# Reliable Browser Automation and Verification for Web Agents (Tự động hóa trình duyệt và xác minh đáng tin cậy cho Web Agent)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** AI, LLM & Agent Engineering | **Repository:** `vbc-official/llm-browser-computer-use-workflows`
> **VI Summary:** Thiết kế web agent điều khiển trình duyệt bền bỉ kết hợp neo theo accessibility-tree/DOM, thao tác Playwright tất định, kiểm chứng sau hành động và cổng bàn giao cho người dùng.

## 1. When to Use / Khi nào kích hoạt
- Automating web workflows across SaaS dashboards, portals, or legacy web apps that lack public APIs.
- Fixing flaky vision-only or brittle CSS-selector web agents that click wrong elements or miss dynamic loading states.
- Adding safety boundaries for logins, CAPTCHAs, payments, and destructive form submissions.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Prefer structured accessibility tree / semantic locators (`role`, `label`, `test-id`) over raw pixel coordinates whenever DOM access is available.
- Verify state after every critical action (URL change, toast message, DOM element state) rather than assuming a click succeeded.
- Never automate bypassing CAPTCHAs, MFA, or payment gates; pause cleanly and hand control to the user.
- Use deterministic scripted steps for fixed parts of a flow and reserve LLM reasoning for dynamic navigation or extraction.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Target Web Flow** | Starting URL, sequence of user goals, and success criteria. |
| **Auth & Safety Policy** | How sessions are authenticated and which actions require human confirmation. |
| **Runtime Environment** | Playwright / browser automation driver, viewport size, and network/origin allowlist. |
| **Failure & Retry Budget** | Max steps per task and screenshot/DOM trace retention for debugging. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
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

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Read-Verify-Act Loop: Every mutating browser step must follow `Observe State -> Act -> Verify Transition`.
- Zero-Bypass Rule: Never attempt to solve or circumvent CAPTCHAs, bot challenges, or unauthorized auth boundaries; stop and notify the user.
- Step & Time Cap: Enforce `max_browser_steps` (for example, 25) and per-action timeout (`<= 15s`) to prevent infinite scrolling or stalled tabs.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Using fragile nth-child CSS selectors (`div > div:nth-child(4) > button`) that break on minor UI updates.
- [!] Clicking 'Submit' and immediately declaring success without checking for inline form validation errors.
- [!] Dumping raw 100 KB HTML `document.body.innerHTML` into the LLM prompt instead of a compact interactive element tree.

### Verification Checklist
- [ ] Origin-allowlisted Playwright/browser controller with CAPTCHA/payment pause gates.
- [ ] Compact accessibility-tree + screenshot state serializer.
- [ ] Post-action verification assertions and bounded retry logic.
- [ ] End-to-end trace log with final confirmation screenshot.
