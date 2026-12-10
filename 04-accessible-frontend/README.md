# 04 — Accessible front-end (WCAG 2.1 AA)

**Skills:** HTML5, CSS, Sass, JavaScript, WCAG 2.1 AA accessibility

## Files

- `index.html` — a self-contained demo page: permit application status lookup. Open it in any browser, no build step needed.
- The CSS is in a `<style>` block in the page so it runs as-is; in a real project it would live in Sass partials (`_base.scss`, `_forms.scss`, `_components.scss`).

## What this proves

- **Semantic HTML:** `<header>`, `<nav>`, `<main>`, `<h1>`–`<h2>`, real `<label>`, `<button>`, and `<table>` with `<th scope>` — no divs pretending to be controls
- **Keyboard:** every control is reachable by Tab, focus is visible, and the results table is reachable
- **Forms:** labels are associated, required fields use `aria-required` only where needed, errors are linked with `aria-describedby` and announced with `role="alert"`
- **Contrast / zoom:** body text contrast 7:1, large text 4.5:1+, layout works at 200% zoom and 320px width, no horizontal scrolling for text
- **No ARIA overuse:** ARIA is used only for live results (`aria-live="polite"`), not to fix bad HTML

## Accessibility checklist — WCAG 2.1 AA

- [ ] 1.1.1 Non-text Content — status is text, not colour alone
- [ ] 1.3.1 Info and Relationships — headings, labels, table headers are real
- [ ] 1.4.3 Contrast (Minimum) — 4.5:1 for text, checked
- [ ] 1.4.10 Reflow — works at 320px / 200% zoom
- [ ] 2.1.1 Keyboard — all actions keyboard-operable
- [ ] 2.4.7 Focus Visible — visible focus indicator on all controls
- [ ] 3.3.1 / 3.3.3 Error Identification & Suggestions — errors name the field and how to fix it
- [ ] 4.1.3 Status Messages — results announced via `aria-live`
