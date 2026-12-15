# DEMO-1 — Add password strength rules to signup

**Type:** Story  **Component:** signup  **Priority:** Medium

## Description
Users sign up with weak passwords. Signup must reject weak passwords and tell the user exactly what to fix.

## Acceptance criteria
1. Password must be at least 12 characters.
2. Password must contain at least one letter and at least one digit.
3. Password must not be the same as the email (any letter case).
4. When a password fails, the error lists **every** rule it broke, not just the first one.
5. Existing behavior (email checks, duplicate check) keeps working.

## Out of scope
Password reset, login, UI changes.
