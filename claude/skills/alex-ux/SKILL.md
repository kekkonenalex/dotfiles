---
name: alex-ux
description: Alex's personal UI/UX rulebook, a checklist of motion, interaction, layout and depth principles to apply when building or reviewing any interface. Covers success pulses, same-element expansion, blurred icon crossfades, rubber-banding, mask reveals, staging focus, animation by frequency of use, Fitts's, Hick's and Doherty's laws, concentric border radius, the 4-point spacing system, three-layer shadows, dark-mode surface elevation and the 60:30:10 colour rule. Use when designing, building, polishing or reviewing UI, when a screen feels flat, cluttered, slow or "off", or when choosing spacing, radii, shadows, colours, motion or target sizes. For deeper motion work use animate, choreograph, gestures or apple-design.
---

# Alex's UX rules

A checklist, not a lecture. When building or reviewing UI, go through the sections that apply, apply what fits, and say which rules you used. Numbers are starting points: tune them by eye and keep the intent. Never apply a rule against the product's existing design system without saying so.

Related installed skills: `animate` (one animation, step by step), `choreograph` (several elements together), `gestures` (drag, swipe, sheets), `apple-design` (physical, fluid motion), `animation-performance` (dropped frames).

## A. Motion

### 1. Frequency of use decides how much to animate
The more often someone does it, the less it should animate.

| Use | Motion |
|---|---|
| Constant or keyboard-driven (typing, shortcuts, list navigation, command menu) | None |
| Many times a day (toggles, tabs, hovers, dropdowns) | Minimal, 100 ms or less, or just a state change |
| A few times a session (modals, sheets, toasts) | 150 to 250 ms |
| Rare or first-time (onboarding, empty states, success moments) | Up to 300 to 500 ms, room for delight |

If you are unsure, animate less. Check this rule first, because it can cancel every rule below.

### 2. Pulse to confirm success
After an action succeeds, give a brief pulse on the thing that was acted on: a quick scale of 1 to about 1.05 and back, or a ring or glow that expands and fades, about 300 to 400 ms, played once. Pair it with a checkmark or label change so it is not colour-only. Do not pulse on every keystroke or on frequent actions (rule 1). Honour `prefers-reduced-motion`: replace the pulse with an instant colour or icon change.

### 3. Expand the same element, don't swap it
When something grows (a button into a panel, a card into a detail view, a pill into a player), animate that one element from its old size and position to its new one, so the eye never loses it. Do not unmount one thing and mount another.
- Same element, shared identity: Motion `layout` / `layoutId`, or the View Transitions API with a shared `view-transition-name`.
- Animate with transforms or clip-path where possible. Animating `width`/`height` on large trees causes layout cost (see `animation-performance`).
- Content inside crossfades while the container resizes. Do not let text stretch: counter-scale it or fade it out and in.

### 4. Crossfade icons with blur
A hard icon swap looks like a glitch; a blurred crossfade reads as a morph. Stack both icons in the same box. Outgoing: opacity 1 to 0, scale 1 to about 0.25, blur 0 to about 4 px. Incoming: the reverse. About 150 to 250 ms with ease-out, both running at once, not one after the other. Works for play/pause, copy/check, menu/close and similar. Under `prefers-reduced-motion`, drop the scale and keep a plain fade.

### 5. Rubber band past the edge
A hard stop at a boundary feels broken; resistance feels real. When a drag, scroll or sheet goes past its limit, let it keep moving but with diminishing returns, then spring back on release, carrying the release velocity.
- Simple resistance: `displayed = overshoot * 0.3` to `0.5`.
- Asymptotic (iOS-like): `displayed = (1 - 1 / (overshoot * c / range + 1)) * range`, with `c` around 0.55. It approaches the range and never reaches it.
- Return with a spring, not a linear tween. Use `overscroll-behavior` to stop the browser's own bounce from fighting yours. Details live in `gestures`.

### 6. Reveal with masks
Fades are fine; a wipe makes it a real entrance. Reveal text blocks, images, panels and hero elements with `clip-path: inset(...)` (for example `inset(0 100% 0 0)` to `inset(0 0 0 0)`) or a moving `mask-image` gradient, about 300 to 500 ms with ease-out. Line-by-line text reveals: wrap each line in an `overflow: hidden` box and slide the text up inside it. Use for entrances (rule 1 applies), not for things seen constantly.

### 7. Stage the focus
If everything is loud, nothing is. When one thing matters (a modal, a tutorial step, a new feature, a destructive confirm), dim or mute everything else: a scrim of about 40 to 60 % black, or lower the other elements' opacity or saturation, and keep the focus element at full strength and raised. Mark the rest `inert` so keyboard focus matches the visual focus. One focal point per view at a time.

## B. Laws

### 8. Fitts's law: big and close beats tiny and far
Time to hit a target grows with distance and shrinks with size.
- Minimum touch target: 44 x 44 pt (Apple), 48 x 48 dp (Material). WCAG 2.2 AA floor is 24 x 24 CSS px; treat that as the floor, not the goal.
- Make primary actions bigger and closer to where the pointer or thumb already is. Put them in thumb reach on phones.
- Extend the hit area beyond the visible shape (padding or a `::after` with negative inset) instead of shrinking spacing between targets.
- Screen edges and corners are effectively infinite targets for a mouse pointer.
- Keep destructive actions away from frequent ones and give targets breathing room so near-misses don't hit the wrong thing.
- The law was built around mouse pointing. On touch use it as a guide, not arithmetic.

### 9. Hick's law: fewer choices, faster decisions
Each extra choice slows the decision. Cut options, group them into chunks, hide advanced ones behind progressive disclosure, split long forms into steps, and pre-select a sensible default or mark one option as recommended. Do not overdo it: familiar, well-organised menus are fine, and hiding things people need often (rule 8) costs more than it saves. There is no magic number of items; judge by how similar and familiar the options are.

### 10. Doherty threshold: respond in under 400 ms
Respond within about 400 ms or the interface feels broken, and the user and system stop keeping pace with each other.
- Acknowledge every input immediately: pressed state, spinner or optimistic update inside about 100 ms.
- If real work takes longer than 400 ms, show something: skeletons for content, a progress indicator after about a second (determinate if you can).
- Prefer optimistic UI with rollback for reversible actions, and prefetch what the user is likely to need next.
- It is a heuristic from a 1982 IBM paper, not a physiological limit. Use it as a budget.

## C. Layout and depth

### 11. Concentric border radius
When a rounded element sits inside another with padding, the inner radius is the outer radius minus the padding: `inner = max(0, outer - padding)`. Example: outer 24, padding 8, inner 16. If the gap is a border, subtract the border width instead. Don't count both, because the browser already narrows a border's inner curve. If padding is at least the outer radius, the inner radius becomes 0 (square). In CSS: `border-radius: max(0px, calc(var(--outer-radius) - var(--padding)))`, with the padding in a variable. Check cards with an image inside, buttons inside pill containers, and segmented controls.

### 12. 4-point spacing
Use multiples of 4 for spacing, sizes and line heights: 4, 8, 12, 16, 20, 24, 32, 40, 48, 64, 96. This gives a consistent rhythm and avoids arbitrary 13 px and 27 px values. Use 4 for tight internal gaps (icon to label), 8 and up for layout. Define the scale once as tokens (CSS variables or the Tailwind scale) and use only those. Hairline borders (1 px) are the exception.

### 13. Three-layer depth
Give flat elements depth with three stacked layers instead of one blurry shadow:
1. Ambient shadow: large blur, big offset, very low opacity.
2. Contact shadow: tight blur, small offset, a bit darker, where it touches the surface.
3. Edge highlight: a 1 px inner top highlight (`inset 0 1px 0 rgb(255 255 255 / 0.1)`) or a thin ring, like light catching the edge.

```css
box-shadow:
  0 1px 0 rgb(255 255 255 / 0.08) inset,   /* edge highlight */
  0 1px 2px rgb(0 0 0 / 0.12),             /* contact */
  0 8px 24px rgb(0 0 0 / 0.08);            /* ambient */
```

Tint the shadow toward the background hue rather than pure black, and lower opacity as the blur grows. Raise the values for floating elements (menus, modals). In dark mode shadows barely show, so lean on rule 14 and the highlight.

### 14. Surface elevation in dark interfaces
In dark UI, higher surfaces get lighter, so hierarchy comes from tone, not heavy shadows. Start from a dark grey base (not pure black unless you mean OLED black), then step each level lighter: background, card, raised card, popover, modal. Material 2 did this with a white overlay that grew with elevation (about 5 % at the lowest level to about 16 % at the highest); Material 3 uses a surface tint. Practical recipe: 3 to 5 steps, each about 3 to 6 % lighter, plus a subtle 1 px border or the rule 13 highlight. Check text contrast on the lightest surface (WCAG 4.5:1 for body text).

### 15. 60:30:10 colour
Split the colour by visual area: 60 % dominant (usually a neutral: page background and large surfaces), 30 % secondary (cards, navigation, headers, supporting areas), 10 % accent (the primary action and the few things that must stand out). Keep the accent scarce; its power comes from being rare. Extend the palette with tints and shades of the same hues, not a fourth colour. Semantic colours (error, success, warning) sit outside the ratio. It is a guideline, not a measurement. Works with rule 7: the accent is staged focus in colour form.

## Review checklist

Before calling UI done, ask:
1. Is each animation justified by how often it runs (1), and does it respect reduced motion?
2. Do growing things keep their identity (3), and do icon swaps blur-crossfade (4)?
3. Do drags and scrolls resist at the edges (5), and does exactly one thing hold focus (7)?
4. Are targets big enough and the primary action close (8), with few choices on screen (9)?
5. Does every input get feedback fast (10)?
6. Are nested radii concentric (11), spacing on the 4-point scale (12), depth three-layered (13), dark surfaces stepped (14) and colour roughly 60:30:10 (15)?

Report which rules were applied, which were skipped and why.
