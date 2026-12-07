import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/l10n/l10n_extension.dart';

class _HarakaCol {
  const _HarakaCol({
    required this.vowel,
    required this.vowelSpeak,
    required this.harakaAr,
    required this.bSyllable,
    required this.bSpeak,
    required this.bAr,
    required this.fSyllable,
    required this.fSpeak,
    required this.fAr,
  });

  final String vowel;
  final String vowelSpeak;
  final String harakaAr;
  final String bSyllable;
  final String bSpeak;
  final String bAr;
  final String fSyllable;
  final String fSpeak;
  final String fAr;
}

/// Interactive visual diagram comparing the 5 English vowels (`a e i o u`) to
/// Arabic diacritics (حركات اللغة العربية) with live `ba..bu` and `fa..fu` audio.
class VowelHarakatGuideCard extends StatelessWidget {
  const VowelHarakatGuideCard({
    super.key,
    required this.onSpeak,
    this.activeSyllable,
  });

  final ValueChanged<String> onSpeak;
  final String? activeSyllable;

  static const List<_HarakaCol> _columns = [
    _HarakaCol(
      vowel: 'a',
      vowelSpeak: 'ah',
      harakaAr: 'ـَ الفتحة',
      bSyllable: 'ba',
      bSpeak: 'bah',
      bAr: 'بَـ / با',
      fSyllable: 'fa',
      fSpeak: 'fah',
      fAr: 'فَـ / فا',
    ),
    _HarakaCol(
      vowel: 'e',
      vowelSpeak: 'eh',
      harakaAr: 'ـِ إهـ',
      bSyllable: 'be',
      bSpeak: 'beh',
      bAr: 'بِه',
      fSyllable: 'fe',
      fSpeak: 'feh',
      fAr: 'فِه',
    ),
    _HarakaCol(
      vowel: 'i',
      vowelSpeak: 'ih',
      harakaAr: 'ـِ الكسرة',
      bSyllable: 'bi',
      bSpeak: 'bih',
      bAr: 'بِـ',
      fSyllable: 'fi',
      fSpeak: 'fih',
      fAr: 'فِـ',
    ),
    _HarakaCol(
      vowel: 'o',
      vowelSpeak: 'aw',
      harakaAr: 'ـُ الضمة',
      bSyllable: 'bo',
      bSpeak: 'baw',
      bAr: 'بو',
      fSyllable: 'fo',
      fSpeak: 'faw',
      fAr: 'فو',
    ),
    _HarakaCol(
      vowel: 'u',
      vowelSpeak: 'uh',
      harakaAr: 'خفيفة',
      bSyllable: 'bu',
      bSpeak: 'buh',
      bAr: 'بَـ',
      fSyllable: 'fu',
      fSpeak: 'fuh',
      fAr: 'فَـ',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.lightBlue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                context.l10n.vowelsLikeHarakatTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryDark,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Colors.pink.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                context.l10n.vowelsLikeHarakatDesc,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.primaryDark,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            const SizedBox(height: 14),

            // Highlighted a e i o u + diverging arrows + columns
            Directionality(
              textDirection: TextDirection.ltr,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.shade300),
                    ),
                    child: const Text(
                      'a   e   i   o   u',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 36,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _DivergingArrowsPainter(
                        color: Colors.pink.shade400,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (final col in _columns)
                        Expanded(
                          child: Column(
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () => onSpeak(col.vowelSpeak),
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.amber.shade100,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        col.vowel,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.primaryDark,
                                        ),
                                      ),
                                      Text(
                                        col.harakaAr,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey.shade800,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              _SyllableTapTile(
                                text: col.bSyllable,
                                approxAr: col.bAr,
                                active: activeSyllable?.toLowerCase() ==
                                    col.bSyllable,
                                onTap: () => onSpeak(col.bSpeak),
                              ),
                              const SizedBox(height: 6),
                              _SyllableTapTile(
                                text: col.fSyllable,
                                approxAr: col.fAr,
                                active: activeSyllable?.toLowerCase() ==
                                    col.fSyllable,
                                onTap: () => onSpeak(col.fSpeak),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.touch_app,
                  size: 16,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 6),
                Text(
                  context.l10n.harakatTapToHear,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.grey.shade700,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SyllableTapTile extends StatelessWidget {
  const _SyllableTapTile({
    required this.text,
    required this.approxAr,
    required this.active,
    required this.onTap,
  });

  final String text;
  final String approxAr;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active
          ? AppTheme.primaryIndigo.withValues(alpha: 0.14)
          : Colors.pink.shade50.withValues(alpha: 0.65),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: active ? AppTheme.primaryIndigo : Colors.pink.shade100,
            ),
          ),
          child: Column(
            children: [
              Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryDark,
                ),
              ),
              Text(
                approxAr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DivergingArrowsPainter extends CustomPainter {
  const _DivergingArrowsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final colWidth = size.width / 5;
    final topSpread = size.width * 0.24;
    final topStart = (size.width - topSpread) / 2;

    for (var i = 0; i < 5; i++) {
      final startX = topStart + (topSpread / 4) * i;
      final endX = colWidth * (i + 0.5);
      final start = Offset(startX, 2);
      final end = Offset(endX, size.height - 4);
      canvas.drawLine(start, end, paint);

      // Small arrowhead at bottom
      final dir = (end - start);
      final len = dir.distance;
      if (len > 0) {
        final ux = dir.dx / len;
        final uy = dir.dy / len;
        const arrowLen = 6.0;
        const angle = 0.55;
        final leftX =
            end.dx - arrowLen * (ux * 0.85 - uy * angle);
        final leftY =
            end.dy - arrowLen * (uy * 0.85 + ux * angle);
        final rightX =
            end.dx - arrowLen * (ux * 0.85 + uy * angle);
        final rightY =
            end.dy - arrowLen * (uy * 0.85 - ux * angle);
        canvas.drawLine(end, Offset(leftX, leftY), paint);
        canvas.drawLine(end, Offset(rightX, rightY), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DivergingArrowsPainter oldDelegate) =>
      oldDelegate.color != color;
}
