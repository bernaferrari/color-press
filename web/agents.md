# Color Press for agents

Build four-color palettes for artwork and check paper and ink contrast. Use Node and npm to run the packaged CLI from this repository without Flutter.

```sh
npx --yes https://raw.githubusercontent.com/bernaferrari/color-press/main/web/color-press.tgz generate --seed E8A317 --variant expressive --brightness dark --json > palette.json
npx --yes https://raw.githubusercontent.com/bernaferrari/color-press/main/web/color-press.tgz compare palette.json --json
npx --yes https://raw.githubusercontent.com/bernaferrari/color-press/main/web/color-press.tgz audit palette.json --json
npx --yes https://raw.githubusercontent.com/bernaferrari/color-press/main/web/color-press.tgz preview palette.json
npx --yes https://raw.githubusercontent.com/bernaferrari/color-press/main/web/color-press.tgz export palette.json --format css
npx --yes https://raw.githubusercontent.com/bernaferrari/color-press/main/web/color-press.tgz manifest --json
```

## Palette inputs

Keep exactly four swatches in order. Primary and secondary are accents, background is paper and surface is ink. For a seed, choose tonalSpot (default), vibrant, expressive, fidelity, neutral or monochrome and light (default) or dark brightness. Compare returns all six styles using the seed or the first color. Start with the background/surface pair at indices 2 and 3 for body text. Android, Swift and Objective-C exports include black or white foreground tokens for each role.

Pass a six-digit seed or an explicit palette. Use `--colors 304BEB,FF5935,FFF1CE,191923`, a file path, a quoted URL or `--input -` for stdin. JSON can be an array, a recipe or a generated result containing a recipe. Here is a four-color recipe.

```json
{"colors":["#304BEB","#FF5935","#FFF1CE","#191923"]}
```

The four-color form works in both Chroma Folio and Color Press. Shared links encode visible 8-bit sRGB swatches in the URL. They omit editing history and any extra channel precision. Opening a link sends the URL to the web host. In a build with link support, use **Export → Copy link** or **Import palette**. The public demo is deployed separately from this repository.

## Outputs

Preview prints the URL and export prints source by default. With `--json`, read the url and content fields. Invalid inputs produce a JSON error on stderr and exit code 64. Available formats are hex, css, flutter, android (colors.xml), styles (Android theme items), swift, objc.

Audit compares each unique pair of positions. It reports unrounded ratios and flags for large AA text (3 to 1), normal AA (4.5 to 1) and normal AAA (7 to 1). It also suggests black or white ink per swatch. These checks apply to opaque colors. Review gradients, translucent layers and actual text sizes separately.

## Native CLI and MCP

From the repository root with a Dart SDK supporting primary constructors, run these commands.

```sh
cd core
dart pub get
dart compile exe bin/color_press.dart -o color-press
./color-press --help
```

Connect an MCP client over standard I/O using the absolute executable path.

```json
{"mcpServers":{"color-press":{"command":"/absolute/path/to/color-press/core/color-press","args":["mcp"]}}}
```

The read-only tools are generate_palette, compare_palettes, audit_contrast, export_palette and create_preview_url. Send inline arguments like `{"seed":"E8A317"}`. [Input schemas](https://raw.githubusercontent.com/bernaferrari/color-press/main/web/agent-manifest.json) describe each tool. Rebuild the Node package and schemas with `bash core/build.sh` from the root. This also tests both CLIs and starts a real MCP session.
