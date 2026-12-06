# Fallbacks when a skill is missing

Use the installed skill when it exists; it may have changed since this was written. If it is not
installed on this device, do the step this way and write "fallback" next to its name in the Anchor.

- **zero-sleep:** write the north star, constraints and decisions down first (the Anchor). Keep a living
  ledger of done, running and next. Re-read it before every major step. Record any change to an earlier
  decision before making it. Checkpoint so the work can resume without re-deriving anything.
- **autopilot-chaos:** plan the whole task, then run it without asking. Take a sensible default at every
  fork and log it. When a step fails, find the cause and retry. Stop only for destructive or
  irreversible actions, which the hard lines already rule out. Verify as you go.
- **find-skills:** search the open skills directory (`DISABLE_TELEMETRY=1 npx skills@<pinned version>
  find <query>`; check the current version first). Prefer known publishers and widely used skills.
  An independent agent reads every file before install, and nothing from the skill runs before that;
  install with the pinned CLI; compare the installed files with the reviewed ones. The conditions in
  SKILL.md Phase 1 apply.
- **crackhead-energy:** generate many ideas fast (about 50), one line each, across the obvious, the
  odd, the cheap, the ambitious and the contrarian. No filtering at this stage.
- **llm-council:** five advisors in parallel, each locked to one angle: the Contrarian (what fails),
  First Principles (what is the real problem), the Expansionist (what upside is missed), the Outsider
  (what is confusing to someone new), the Executor (what to do first). Then five anonymous peer reviews
  (strongest answer, biggest blind spot, what all missed), then a chairman who writes where they agree,
  where they clash, the blind spots, a clear recommendation and the first step.
- **67:** one brief, six agents in parallel, each locked to a lens: minimalist, maximalist, first
  principles, prior art, adversarial, wildcard. A seventh agent scores each 1 to 10 on correctness,
  completeness and taste, ranks them and names each one's strongest part. Build the final on the
  winner and graft in the best parts of the others; record what came from where.
- **aura-farming:** name one visual direction in a sentence; two typefaces with assigned jobs; one
  dominant colour, one accent, neutrals; one grid. Banned: purple-to-blue gradients, gradient text,
  glassmorphism, emoji bullets, everything centred, identical icon cards, stock AI imagery, shadows
  everywhere, filler words, fake testimonials. Audit: one loudest element, one spacing scale, real
  type scale, AA contrast.
- **unslop-anything:** review the UI for the signs of AI-made design (the banned list above, nested
  cards, pill badges everywhere, fake status dots, over-explaining microcopy, extra UI nobody asked
  for) and fix each one.
- **weaponized-autism:** read every relevant file, check every edge case, question every assumption,
  and confirm facts with web search and primary sources before relying on them.
- **code-review:** review the diff from the run's starting point: every changed line for wrong
  conditions, off-by-one, missing awaits and swallowed errors; every removed line for the guard it
  enforced; every changed function's callers; and the CLAUDE.md rules. Fix each finding with a test
  that fails on the old code.
