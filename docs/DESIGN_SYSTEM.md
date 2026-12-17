# Design System Guidelines (`docs/DESIGN_SYSTEM.md`)

All UI screens and feature widgets must consume theme tokens via `AppDesignTokens.of(context)` (`ThemeExtension`) instead of hardcoding colors, spacing, or typography.

- **Palette & Contrast:** Enforce WCAG 2.1 AA contrast (`>= 4.5:1`) for primary and secondary text in both light and dark modes (`AppDesignTokens.light` and `AppDesignTokens.dark`).
- **Touch Targets:** Minimum `48dp` interactive control height (`AppDesignTokens.minTouchTarget`) on compact mobile viewports.
- **Responsive Breakpoints:**
  - `compact`: `< 600px` (`NavigationBar` mobile shell)
  - `medium`: `600px .. 1023px` (collapsed `NavigationRail` tablet/narrow desktop shell)
  - `expanded`: `>= 1024px` (extended `NavigationRail` desktop & wide web shell)
- **Reduced Motion:** Respect `MediaQuery.disableAnimationsOf(context)` via `AppDesignTokens.motionDuration(context, base)`.
