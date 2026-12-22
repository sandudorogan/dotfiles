---
name: frontend-design-system
description: Produce production-grade UI designs using clear design tokens, layout rules, motion guidance, and accessibility checks for consistent, scalable frontend development.
tags: [frontend, design, ui, ux, typography, animation, design-tokens, accessibility]
platforms: [Claude, ChatGPT, Gemini, Codex]
allowed-tools:
  - Write
  - Read
---

# Frontend Design System

A skill for production-grade UI design. Supports consistent, scalable frontend development through clear design tokens, layout rules, motion guidelines, and accessibility checks.

## When to use this skill

- **Production-quality UI needed**: Generate high-quality UI from prompts
- **Consistent design language**: Maintain a unified visual language across screens
- **Typography/layout/motion guidance**: Systematic design system

---

## Instructions

Build the UI that the brief asks for on a small token system.

- Put the color, type, spacing, radius, shadow and motion values in one token file, and use only those values in components. If the project already has tokens, use them. If not, choose values for this product and its audience.
- Settle the page type, the primary action, the section order and the small-screen behavior before you write components.
- Animate only meaningful transitions.

Accessibility floor (WCAG 2.1 AA):

- Contrast: 4.5:1 for normal text, 3:1 for large text and UI components
- Keyboard: every interactive element is focusable, in a logical order, with a visible focus indicator and skip links
- Screen reader: semantic HTML, alt text, form labels, ARIA labels where needed
- Text: body at least 16px, line height at least 1.5, paragraphs under 80 characters wide, no text in images
- Touch targets: at least 44px

---

## Output format

Deliver the code, then a short report: the tokens used, the section layout, the components with their variants, and the result of each accessibility check. For each check, say how you tested it, or that you did not.

---

