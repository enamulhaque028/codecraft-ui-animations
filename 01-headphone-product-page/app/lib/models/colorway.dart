import 'package:flutter/painting.dart';

/// One colour of the headphones, with every shade the page needs for it.
class Colorway {
  const Colorway({
    required this.name,
    required this.background,
    required this.ink,
    required this.onInk,
    required this.body,
    required this.pad,
    required this.word,
  });

  final String name;
  final Color background;

  /// Text, icons and the button.
  final Color ink;

  /// Text on the button.
  final Color onInk;

  /// The headphones themselves.
  final Color body;
  final Color pad;

  /// The big word behind the headphones.
  final Color word;
}
