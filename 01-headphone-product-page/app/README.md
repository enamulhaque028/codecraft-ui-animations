# Loma One: headphone product page

CodeCraft Mobile · UI animations 01

- Pick a colour: it grows out of the button and fills the page, while the headphones spin once into their new colour.
- Drag the headphones to turn them. Let go and they spring back.
- "Add to bag" changes shape and the bag counts up.

Made with Flutter only, no animation packages.

```bash
flutter run
```

| File | What it shows |
|---|---|
| `lib/product_screen.dart` | One `AnimationController`, many `Interval`s |
| `lib/widgets/reveal_painter.dart` | The growing circle |
| `lib/widgets/headphone_stage.dart` | 3D turn, drag and `SpringSimulation` |
| `lib/widgets/headphone_painter.dart` | The headphones, drawn with `CustomPainter` |
| `lib/widgets/add_to_bag_button.dart` | Shape change with `TweenAnimationBuilder` |

Fonts: Onest and Unbounded, SIL Open Font License (see `assets/fonts`).
