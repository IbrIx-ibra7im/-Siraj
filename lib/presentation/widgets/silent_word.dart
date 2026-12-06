import 'package:flutter/material.dart';

/// Matches the exact `SilentWord` specification from Section 4.3 (Pages 11–12):
/// renders silent letters at zero-based indices in grey with strikethrough.
class SilentWord extends StatelessWidget {
  const SilentWord({
    super.key,
    required this.word,
    required this.silent,
    this.textStyle,
  });

  final String word;
  final Set<int> silent; // zero-based indexes of silent letters
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < word.length; i++)
            TextSpan(
              text: word[i],
              style: silent.contains(i)
                  ? const TextStyle(
                      color: Colors.grey,
                      decoration: TextDecoration.lineThrough,
                      decorationThickness: 2.2,
                    )
                  : null,
            ),
        ],
      ),
      textDirection: TextDirection.ltr,
      style: textStyle ??
          Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
    );
  }
}
