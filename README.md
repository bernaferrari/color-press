# Color Press

Build a four-color palette and see it at work on a record sleeve, a poster, a music player and a shop page. Switch between five releases to try the same colors with different artwork and typography.

[**Open Color Press in your browser ↗**](https://bernaferrari.github.io/color-press/)

[![Color Press showing the Orbit record sleeve, an OKLCH hue dial and live contrast ratios](docs/studio.png)](https://bernaferrari.github.io/color-press/)

## Try it

Start with a curated palette or generate a Material 3 theme. Pick a swatch, turn the hue dial, then drag across the dot grid to adjust chroma and lightness together. The preview and contrast ratios update as you drag.

- **Fine-tune a color** in HCT, OKLCH, HSLuv, HSV or HSL, or enter exact hex or RGB values.
- **Check readability** by comparing text against each background, adjusting contrast to meet WCAG targets and simulating color vision differences.
- **Export your palette** as Android XML, Swift or Objective-C, including matching foreground colors.

Your palette is [saved locally](privacy_policy.md).

## Use with agents

Build four-color palettes for artwork and check paper and ink contrast from a terminal with Node and npm.

```sh
npx --yes https://raw.githubusercontent.com/bernaferrari/color-press/main/web/color-press.tgz generate --seed E8A317 --variant expressive --brightness dark --json
```

Open **Export** to copy a link or import a palette. The hosted demo updates separately. See the [CLI and MCP guide](web/agents.md), [input schemas](web/agent-manifest.json) and [agent skill](skills/color-press/SKILL.md). For Codex, copy the skill folder to `~/.codex/skills/color-press`.

## Run locally

Use Flutter with Dart 3.14 or newer. This project was tested with [Flutter revision a7332952da](https://github.com/flutter/flutter/commit/a7332952da911b544f42896b000fd1362565f7d0).

```sh
git clone https://github.com/bernaferrari/color-press.git
cd color-press
flutter pub get
flutter run -d chrome
```

## License and credits

Color Press is released under the [MIT License](LICENSE). It grew out of [Color Studio](https://github.com/bernaferrari/color-studio) by Bernardo Ferrari.

The OKLCH implementation comes from [Chroma Folio](https://github.com/bernaferrari/chroma-folio). [Plus Jakarta Sans](assets/fonts/OFL-PlusJakartaSans.txt), [JetBrains Mono](assets/fonts/OFL-JetBrainsMono.txt) and [B612 Mono](assets/fonts/OFL-B612Mono.txt) are distributed under the SIL Open Font License.
