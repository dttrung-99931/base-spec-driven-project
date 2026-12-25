---
target: specs/features/<feature>/SPEC.md
base_version: 0.0.1     # the SPEC version this delta was written against
bump: minor             # patch = clarify, minor = new or changed behavior, major = breaking
merged: false           # the script writes the new SPEC version here
---

# Spec delta: <Title>

What this plan changes in the feature SPEC. Approving the plan's IMPLEMENTATION approves this file too. `/implement` builds against `SPEC-NEXT.md` (SPEC + delta) and merges it into the SPEC when every task is closed. Delete the sections that are empty. Product language only, as in the SPEC.

## ADDED

* **AC-n (<Scenario Name>):**
  **Given** <initial precondition>,
  **When** <user action or event>,
  **Then** <observable, verifiable outcome>.

## MODIFIED

Write the whole AC as it should read afterwards.

* **AC-n (<Scenario Name>):**
  **Given** <initial precondition>,
  **When** <user action or event>,
  **Then** <new outcome>.
  > Before: <what it said>

## REMOVED

* **AC-n**: <why>

## OTHER SECTIONS

* **2. User Flows:** <what changes>
* **5. Business Rules:** <what changes>
