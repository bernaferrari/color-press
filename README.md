# Color Studio

Build a four-color palette and see how it works on a record sleeve, a poster, a music player and a record shop.

![Color Studio with the Orbit record sleeve and live color controls](docs/studio.png)

## Work with a palette

Select a swatch and turn the hue dial. The picker starts in **OKLCH**. Open the color space menu beside the swatch name to switch to **HCT** for Material tone controls or **HSLuv** for relative saturation. Changing models keeps all four sRGB colors intact. The palette and your preferred model stay on this device.

The upper slider runs from gray to the most chromatic sRGB color available at the selected hue and lightness. The lower slider shows how much chroma is available at each lightness or tone. Taller bars mean more room for color. As you drag through a narrow part of that range, the picker remembers the requested chroma and restores it where possible.

Tab to a control and use the arrow keys for fine adjustments, or enter hex and RGB values directly. The preview and contrast samples update together. One drag counts as one change.

- **Templates** builds light and dark Material 3 palettes from the selected swatch. Choose a style to preview it, then apply the whole palette or close to keep your colors. Primary and Secondary use their corresponding Material roles. Background and Surface use Material’s surface and on-surface colors for paper and ink.
- **Curated** offers six starting palettes. Shuffle in the popover to try another combination, or press Space in the editor for an immediate shuffle.
- **Browse designs** with the arrows above the artwork. Each of the five releases has a sleeve, poster, player and shop page. Try selecting a format and adding it to the bag to compare button states. The shop is a local preview.
- **Swap** the selected color with another role. Link Secondary to the Primary hue, tint Background with Primary or derive Surface from Background. Editing a linked color makes it independent.
- **Compare** the selected text color against the other three. Open a row to see which WCAG text targets it meets and apply a suggested color. The thresholds are 3 for AA large text, 4.5 for AA normal text and 7 for AAA normal text.
- **Preview** offers eight color vision simulations. They affect the artwork alone, so the exported values and contrast checks stay tied to your actual palette.
- **Export** copies hex values, CSS variables or Flutter colors. More formats includes Android XML, Swift and Objective-C.
- **Undo** with Cmd/Ctrl+Z. Add Shift to redo.

The [OKLCH conversion](lib/studio/oklch_color.dart) is adapted from Chroma Folio under its [MIT license](third_party/chroma_folio/LICENSE).

The menu beside Export opens the HSLuv and HSV library, templates, advanced comparisons and shuffle settings.

## Run locally

Use Flutter main with Dart primary constructor support. The [CI workflow](.github/workflows/main.yml) pins the tested Flutter revision.

```sh
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
```

### History

First and foremost, but not exclusively, this app follows Material Design, with a special emphasis in dark mode. While
dark mode is trending nowadays, the idea came when
writing [Change Detection](https://github.com/bernaferrari/ChangeDetection). Back then it was hard to make a coherent
dark theme. In [May 2019](https://github.com/material-components/material-components-android/releases/tag/1.1.0-alpha06)
, Material Design Components for Android started receiving dark mode support. Material Dark Theme,
however, [has a twist](https://material.io/design/color/dark-theme.html#properties): it applies a white overlay as a
surface gets higher (more elevated). Back then, as far as I remember, this was mandatory (now it is optional) and
instantly broke half my app. I started using more and more `elevation = 0`, but then it made the light theme worse.
Choosing colors, which was already hard, became trial and error. I relied a lot
on [Color Hexa](https://www.colorhexa.com/), but as my projects got more complex, it got insufficient and became a pain.
Suddenly, I was already developing my own tool.

## Reporting Issues

It is not easy to develop alone. I am a developer, not a designer. If you have any design suggestions, feature requests
or would like to integrate your own color specs, issues and pull requests are welcome. You can
report [here](https://github.com/bernaferrari/color-studio/issues).

## License

    Copyright 2021 Bernardo Ferrari

    Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
