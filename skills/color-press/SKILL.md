---
name: color-press
description: Build four-color palettes for artwork and check paper and ink contrast with Color Press. Use for Color Press links, palette recipes, color comparison, accessibility checks and palette exports.
---

# Color Press

Use this app's MCP tools if connected. Otherwise use the CLI from the source repository with Node and npm.

```sh
npx --yes https://raw.githubusercontent.com/bernaferrari/color-press/main/web/color-press.tgz generate --seed E8A317 --variant expressive --brightness dark --json
```

Keep exactly four swatches in order. Primary and secondary are accents, background is paper and surface is ink. For a seed, choose tonalSpot (default), vibrant, expressive, fidelity, neutral or monochrome and light (default) or dark brightness. Compare returns all six styles using the seed or the first color. Start with the background/surface pair at indices 2 and 3 for body text. Android, Swift and Objective-C exports include black or white foreground tokens for each role.

Use generate_palette to inspect colors and compare_palettes for alternatives. Preserve user-supplied colors instead of generating from a seed when matching an existing palette. Pass an ordered colors array of six-digit hex strings. Use audit_contrast to report failing pairs in their intended context. Check text against its actual background and review compositing separately.

Use create_preview_url for an editable link. Preview links need a demo build that supports recipe import. Include the swatches as a fallback. For export_palette, choose from hex, css, flutter, android (colors.xml), styles (Android theme items), swift, objc. Keep the recipe for further edits.

[Command guide](https://raw.githubusercontent.com/bernaferrari/color-press/main/web/agents.md) · [Input schemas](https://raw.githubusercontent.com/bernaferrari/color-press/main/web/agent-manifest.json)
