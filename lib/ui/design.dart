import 'dart:math' as math;
import 'package:flutter/material.dart';

const ink = Color(0xff242038);
const grape = Color(0xff6144db);
const lilac = Color(0xffdcd4ff);
const peach = Color(0xffffaf84);
const mint = Color(0xff92dec7);
const sun = Color(0xffffda77);
const swatches = [
  lilac,
  mint,
  peach,
  sun,
  Color(0xffa8d4fc),
  Color(0xffffb7cf),
];

ThemeData theme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors = ColorScheme.fromSeed(seedColor: grape, brightness: brightness)
      .copyWith(
        primary: dark ? const Color(0xffc6b6ff) : grape,
        surface: dark ? const Color(0xff191725) : const Color(0xfffbfaff),
        onSurface: dark ? Colors.white : ink,
        surfaceContainerLowest: dark ? const Color(0xff262336) : Colors.white,
      );
  final base = ThemeData(colorScheme: colors, useMaterial3: true);
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineLarge: base.textTheme.headlineLarge!.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
      ),
      titleLarge: base.textTheme.titleLarge!.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -.6,
      ),
      titleMedium: base.textTheme.titleMedium!.copyWith(
        fontWeight: FontWeight.w700,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLowest,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: base.textTheme.labelLarge!.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surfaceContainerLowest,
      elevation: 0,
      indicatorColor: colors.primaryContainer,
      height: 76,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

class Wordmark extends StatelessWidget {
  const Wordmark({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: grape,
          borderRadius: BorderRadius.circular(11),
        ),
        child: CustomPaint(painter: _Mark()),
      ),
      const SizedBox(width: 9),
      Text(
        'Notesy',
        style: Theme.of(context).textTheme.titleLarge!.copyWith(
          letterSpacing: -1,
          fontWeight: FontWeight.w900,
        ),
      ),
    ],
  );
}

class _Mark extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 36);
    canvas.drawPath(
      Path()
        ..moveTo(9, 26)
        ..lineTo(9, 10)
        ..lineTo(13, 10)
        ..lineTo(22, 19)
        ..lineTo(22, 15)
        ..lineTo(27, 15)
        ..lineTo(27, 26)
        ..lineTo(23, 26)
        ..lineTo(14, 17)
        ..lineTo(14, 26)
        ..close(),
      Paint()..color = Colors.white,
    );
    canvas.drawPath(
      Path()
        ..moveTo(24.5, 4)
        ..quadraticBezierTo(25, 9, 30, 9.5)
        ..quadraticBezierTo(25, 10, 24.5, 15)
        ..quadraticBezierTo(24, 10, 19, 9.5)
        ..quadraticBezierTo(24, 9, 24.5, 4),
      Paint()..color = sun,
    );
  }

  @override
  bool shouldRepaint(_Mark old) => false;
}

/// A small stack of textbooks and an open exercise book.
class BookArt extends StatelessWidget {
  const BookArt({super.key, this.width = 180});
  final double width;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size(width, width * .8), painter: _Books()),
  );
}

class _Books extends CustomPainter {
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 200);
    final pen = Paint()
      ..color = ink
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    void shape(Path path, Color color) {
      c.drawPath(path, Paint()..color = color);
      c.drawPath(path, pen);
    }

    void line(double x, double y, double u, double v) =>
        c.drawLine(Offset(x, y), Offset(u, v), pen);
    void star(double x, double y, double r) {
      c.save();
      c.translate(x, y);
      shape(
        Path()
          ..moveTo(0, -r)
          ..quadraticBezierTo(1, -1, r, 0)
          ..quadraticBezierTo(1, 1, 0, r)
          ..quadraticBezierTo(-1, 1, -r, 0)
          ..quadraticBezierTo(-1, -1, 0, -r),
        sun,
      );
      c.restore();
    }

    c.drawOval(
      const Rect.fromLTWH(17, 129, 169, 17),
      Paint()..color = const Color(0x20000050),
    );
    void book(double x, double y, double tilt, Color color) {
      c.save();
      c.translate(x, y);
      c.rotate(tilt);
      shape(
        Path()..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(0, 0, 132, 25),
            const Radius.circular(7),
          ),
        ),
        color,
      );
      shape(
        Path()
          ..moveTo(129, 5)
          ..lineTo(84, 5)
          ..quadraticBezierTo(75, 12, 84, 20)
          ..lineTo(129, 20)
          ..quadraticBezierTo(125, 12, 129, 5),
        const Color(0xfffff9e9),
      );
      line(12, 1, 12, 24);
      line(18, 1, 18, 24);
      line(34, 12, 61, 12);
      c.restore();
    }

    book(35, 110, .015, mint);
    book(26, 91, -.06, peach);
    c.save();
    c.translate(98, 91);
    c.rotate(-.055);
    shape(
      Path()
        ..moveTo(-75, -39)
        ..lineTo(-66, -4)
        ..quadraticBezierTo(-27, -13, 0, 3)
        ..quadraticBezierTo(25, -11, 68, -3)
        ..lineTo(78, -39)
        ..close(),
      grape,
    );
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      shape(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(21, -19, 62, -10)
          ..lineTo(70, -49)
          ..quadraticBezierTo(31, -60, 0, -36)
          ..close(),
        const Color(0xfffffbec),
      );
      for (int i = 0; i < 3; i++) {
        final y = -28.0 + i * 7;
        c.drawPath(
          Path()
            ..moveTo(12, y)
            ..quadraticBezierTo(33, y - 13, 53, y - 10),
          pen,
        );
      }
      c.restore();
    }
    shape(
      Path()
        ..moveTo(33, -13)
        ..lineTo(45, -13)
        ..lineTo(44, 13)
        ..lineTo(38, 8)
        ..lineTo(32, 13)
        ..close(),
      sun,
    );
    c.restore();
    star(24, 23, 11);
    star(177, 77, 10);
    star(133, 15, 7);
    for (int i = -1; i <= 1; i++) {
      final angle = i * math.pi / 5;
      line(
        95 + math.sin(angle) * 15,
        45 - math.cos(angle) * 15,
        95 + math.sin(angle) * 25,
        45 - math.cos(angle) * 25,
      );
    }
  }

  @override
  bool shouldRepaint(_Books old) => false;
}
