---
name: alex-ux
description: Alex's personal UI/UX rulebook, a checklist of motion, interaction, layout and depth principles to apply when building or reviewing any interface. Covers success pulses, same-element expansion, blurred icon crossfades, rubber-banding, mask reveals, staging focus, animation by frequency of use, Fitts's, Hick's and Doherty's laws, concentric border radius, the 4-point spacing system, three-layer shadows, dark-mode surface elevation and the 60:30:10 colour rule, plus perceived speed (skeletons, optimistic updates, stale-while-revalidate, prerendering, view transitions), control and forgiveness (command menu, shortcut hints, undo toasts, interruptible animation, idempotency keys), mobile and touch (swipe-to-dismiss sheets, predictive back, safe areas, one-time-code autofill), type and corner polish (tabular numbers, balanced headlines, continuous corners) and the submenu safe triangle. Use when designing, building, polishing or reviewing UI, when a screen feels flat, cluttered, slow or "off", or when choosing spacing, radii, shadows, colours, motion, loading states, target sizes or form inputs. For deeper motion work use animate, choreograph, gestures or apple-design.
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
- Tap targets are bigger than the icon: a 20 to 24 px icon sits inside a 44 px or larger hit area. Extend the hit area beyond the visible shape (padding or a `::after` with negative inset) instead of shrinking spacing between targets.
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

## D. Perceived speed

Rule 10 sets the budget; these rules are how to meet it.

### 16. Skeleton loaders instead of spinners
For content areas (lists, cards, profiles, tables), show a skeleton shaped like the final layout. It tells people what is coming and keeps the page from jumping when data lands. Match the real dimensions (fixed heights, `aspect-ratio`) so nothing shifts. Keep any shimmer slow and faint (about 1.5 to 2 s per sweep) or skip it. If loads are usually fast, wait about 150 to 300 ms before showing the skeleton to avoid a flash. A small inline spinner is still right for a button that is submitting or for an unknown-shape wait.

### 17. Optimistic updates
Change the UI immediately and reconcile when the server answers. Use it for actions that almost always succeed and are reversible: likes, toggles, reordering, adding or renaming an item, marking as read. On failure, roll back and say so (toast with a retry). Do not use it for payments, irreversible or server-validated actions; show a pending state there instead. React 19 `useOptimistic` and TanStack Query's `onMutate` handle the rollback bookkeeping.

### 18. Stale-while-revalidate
Show cached data instantly, refetch in the background, then swap in the fresh result without a jump (no layout shift, no spinner over existing content). HTTP has it as `Cache-Control: max-age=60, stale-while-revalidate=600`; in apps use SWR or TanStack Query (`staleTime`). Show how fresh the data is when it matters, and don't serve stale data blindly for balances, stock or anything where a wrong number costs money.

### 19. Prerender the pages people open most
Make the most-visited routes instant: static generation or ISR, link prefetching on hover or when visible (Next.js `<Link>` does this), and the Speculation Rules API for full prerendering:
```html
<script type="speculationrules">
{"prerender":[{"where":{"href_matches":"/*"},"eagerness":"moderate"}]}
</script>
```
Speculation rules work in Chrome and Edge (109+, document rules from 121) and are ignored elsewhere, so treat them as progressive enhancement. Browsers cap and may skip prerenders. Never prerender URLs with side effects (logout, add-to-cart links, one-time tokens) and check that analytics don't count a prerender as a visit.

### 20. Blurred image placeholders
While an image loads, show a tiny blurred version in the same box instead of an empty hole. Reserve the space with `aspect-ratio` or width/height, use a BlurHash, ThumbHash or a 20 to 40 px base64 preview scaled up with CSS blur (Next.js `placeholder="blur"` does this), and fade to the sharp image over about 200 to 400 ms. Fall back to a dominant-colour fill.

### 21. View transitions between pages
Use the View Transitions API so page and state changes morph instead of cutting: `document.startViewTransition(() => update())` in the same document, and `@view-transition { navigation: auto; }` for multi-page navigations (check current browser support). Give matching elements the same `view-transition-name` so they travel between pages (rule 3). Keep it short (about 200 to 350 ms), skip it for navigation people do constantly (rule 1), and turn it off under `prefers-reduced-motion`.

## E. Control and forgiveness

### 22. Command menu (Cmd/Ctrl+K)
Give power users one keyboard door to everything: Cmd+K (Ctrl+K on Windows and Linux) opens a searchable palette of actions, navigation and recent items, with fuzzy matching and the shortcut shown beside each action. Also add a visible button or hint so it can be discovered. Build on `cmdk` or a similar accessible combobox with a focus trap. Open it instantly (rule 1).

### 23. Keyboard shortcut hints
Show shortcuts where people already look: in tooltips (after a short hover delay), menu items and the command menu, using `<kbd>` with platform-aware symbols (Cmd on Mac, Ctrl elsewhere). Don't override browser or OS shortcuts. Single-key shortcuts must be switchable or remappable (WCAG 2.1.4).

### 24. Undo toasts instead of "are you sure" pop-ups
Do the action right away and offer "Undo" in a toast for about 5 to 8 seconds (soft-delete, commit when it expires). Pause the timer on hover and focus, make Undo keyboard-reachable, and announce the toast with `role="status"`. Confirmation dialogs are for the truly irreversible (permanent delete, payments, sending to others); there, name the consequence and use a verb button ("Delete project", not "OK").

### 25. Interruptible animations
Any animation can be interrupted mid-way and reverses or retargets from its current position and velocity. Prefer CSS transitions (they retarget by default) or springs over fire-and-forget keyframes for state changes. Never lock input for the length of an animation, and a quick double toggle must not queue up. See `animate` and `gestures`.

### 26. Idempotency keys
A double tap, a retry or a flaky network must never charge twice or create two orders. The client generates one unique key (UUID) per user intent and sends it as an `Idempotency-Key` header; the server stores the key with its result for a period (for example 24 h) and returns the same result on a repeat. Reuse the key for network retries of the same intent, create a new one for a new intent, and reject the same key with a different payload. Also disable the button and show a pending state in the UI, because the key is the safety net, not the feedback.

## F. Mobile and touch

### 27. Swipe-to-dismiss sheets
Bottom sheets follow the finger 1:1, show a drag handle, dismiss on a fling or past about half the distance, snap to defined points, fade the scrim with progress, and rubber-band when pulled past the top (rule 5). Also provide a close button and Escape for people who can't swipe. Use `touch-action` and `overscroll-behavior: contain` so the sheet and page don't fight. Prefer Base UI's Drawer or Vaul over hand-rolling; see `gestures`.

### 28. Predictive back gestures
On Android (13+), the back swipe previews where it will go before the user commits; in native apps, opt in and implement it (`OnBackInvokedCallback`, Compose predictive back, `BackHandler` in React Native) so screens animate with the swipe. I found no web API for the animation itself. On the web the rule is: make back behave. Every real navigation, and any full-screen sheet or modal, gets a history entry so back closes it instead of leaving the app. Never trap the back button. Test the system back swipe on a real Android phone.

### 29. Safe area insets
Content must not sit under notches, rounded corners or the home indicator. Add `viewport-fit=cover` to the viewport meta tag, then pad fixed bars and sheets: `padding-bottom: max(16px, env(safe-area-inset-bottom))`, with the top, left and right insets for landscape and notches. Use `dvh` or `svh`, not `100vh`. See `mobile-native`.

### 30. One-time code autofill
Make verification codes one tap. Use `autocomplete="one-time-code"`, `inputmode="numeric"` and `pattern="[0-9]*"`; iOS then offers the SMS code above the keyboard. Prefer one input (or make sure autofill and paste spread across segmented boxes), allow paste, and submit automatically when the last digit arrives. For Android, end the SMS with `@your-domain #123456` so the WebOTP API (`navigator.credentials.get({ otp: { transport: ["sms"] } })`) can read it. The `input-otp` library covers the box UI.

## G. Type and corner polish

### 31. Tabular numbers
Anything that changes or lines up (prices, counters, timers, tables, stats) uses `font-variant-numeric: tabular-nums` (Tailwind `tabular-nums`) so digits have equal width and nothing jiggles as values change. Needs a font with the `tnum` feature (Inter has it). Right-align numeric columns. Leave body text proportional. Animated counters pair well with NumberFlow.

### 32. Balanced headlines
No single word alone on the last line. Use `text-wrap: balance` on headings and other short blocks, and `text-wrap: pretty` on body paragraphs to avoid orphans. Browsers limit balancing to a few lines, so don't apply it to long text. For older browsers, put a non-breaking space between the last two words.

### 33. Smooth continuous corners
A plain `border-radius` is a circular arc that meets the straight edge abruptly; iOS-style continuous corners (squircles) blend in smoothly. In CSS: `corner-shape: squircle` next to `border-radius` (Chromium 139+; other browsers ignore it, so wrap it in `@supports (corner-shape: squircle)` and let them fall back to the round corner). SwiftUI: `RoundedRectangle(cornerRadius:style: .continuous)`. Figma: corner smoothing. It only shows on larger radii (about 12 px and up), so use it on cards, sheets and app icons. Keep rule 11: nested corners still follow outer minus padding, then adjust by eye.

## H. Pointer

### 34. Safe triangle for submenus
When the pointer moves diagonally from a menu item toward its open submenu, other items it crosses must not close or switch the submenu. Treat the triangle between the pointer and the submenu's near corners as safe, or use a short close delay (about 100 to 300 ms). Radix UI and React Aria already do this; use them rather than hand-rolling. Disable it for touch, make the arrow keys open and close submenus, and don't leave a dead gap between menu and submenu.

## Review checklist

Before calling UI done, ask:
1. Is each animation justified by how often it runs (1), can it be interrupted (25), and does it respect reduced motion?
2. Do growing things keep their identity (3), do icon swaps blur-crossfade (4), and do page changes use view transitions where it pays off (21)?
3. Do drags and scrolls resist at the edges (5), do sheets dismiss by swipe (27), and does exactly one thing hold focus (7)?
4. Are targets big enough, bigger than their icons, and the primary action close (8), with few choices on screen (9)?
5. Does every input get feedback fast (10), using skeletons (16), optimistic updates (17), cached data (18), prerendering (19) and blurred image placeholders (20)?
6. Can power users go fast (22, 23), and can mistakes be undone (24) or repeated safely (26)?
7. On phones: safe areas (29), code autofill (30), back behaving (28)?
8. Are nested radii concentric (11), spacing on the 4-point scale (12), depth three-layered (13), dark surfaces stepped (14) and colour roughly 60:30:10 (15)?
9. Are changing numbers tabular (31), headlines balanced (32), big corners continuous (33), and submenus safe to reach (34)?

Report which rules were applied, which were skipped and why.
