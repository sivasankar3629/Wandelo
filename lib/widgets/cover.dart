import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/models.dart';

/// A destination's photo, or a painted mountain scene when it has none.
class Cover extends StatelessWidget {
  const Cover({super.key, required this.destination, this.seed = 0});

  final Destination destination;

  /// Varies the painted ridgelines between posts in the same place.
  final int seed;

  @override
  Widget build(BuildContext context) {
    final photo = destination.photo;
    final painted = CustomPaint(
      painter: _ScenePainter(
        destination.scene,
        destination.id.codeUnits.fold(seed * 31, (a, b) => a + b),
      ),
      child: const SizedBox.expand(),
    );
    if (photo == null) return ExcludeSemantics(child: painted);
    return Image.asset(
      photo,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      semanticLabel: 'View of ${destination.name}',
      errorBuilder: (_, _, _) => painted,
    );
  }
}

class _Palette {
  const _Palette(this.sky, this.horizon, this.far, this.near, {this.sun});

  final Color sky;
  final Color horizon;
  final Color far;
  final Color near;
  final Color? sun;

  static _Palette of(CoverScene scene) => switch (scene) {
    CoverScene.mist => const _Palette(
      Color(0xFFBFD3DC),
      Color(0xFFEFF2EC), //
      Color(0xFFA9C2C0),
      Color(0xFF1B4A38),
    ),
    CoverScene.dawn => const _Palette(
      Color(0xFFF3C99B),
      Color(0xFFFBEBD3), //
      Color(0xFFD9B79B),
      Color(0xFF2C5140),
      sun: Color(0xFFFFF4DC),
    ),
    CoverScene.dusk => const _Palette(
      Color(0xFF6D7FA6),
      Color(0xFFF1C7B0), //
      Color(0xFF9A93AE),
      Color(0xFF21403C),
      sun: Color(0xFFFFE3C4),
    ),
    CoverScene.snow => const _Palette(
      Color(0xFF8FB4D3),
      Color(0xFFE9F1F5), //
      Color(0xFFDCE7EE),
      Color(0xFF274F52),
    ),
    CoverScene.river => const _Palette(
      Color(0xFFA5D0CF),
      Color(0xFFF2F1DE), //
      Color(0xFF93BFAE),
      Color(0xFF17513E),
      sun: Color(0xFFFFFBE8),
    ),
  };
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.scene, this.seed);

  final CoverScene scene;
  final int seed;

  static const _ridges = 5;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final palette = _Palette.of(scene);
    final random = math.Random(seed);
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRect(rect);

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.sky, palette.horizon],
          stops: const [0, 0.65],
        ).createShader(rect),
    );

    if (palette.sun case final sun?) {
      final centre = Offset(
        size.width * (0.58 + random.nextDouble() * 0.24),
        size.height * 0.27,
      );
      final radius = size.shortestSide * 0.09;
      canvas.drawCircle(
        centre,
        radius * 3.2,
        Paint()
          ..shader = RadialGradient(
            colors: [sun.withValues(alpha: 0.75), sun.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: centre, radius: radius * 3.2)),
      );
      canvas.drawCircle(centre, radius, Paint()..color = sun);
    }

    for (var i = 0; i < _ridges; i++) {
      final depth = i / (_ridges - 1);
      _paintRidge(canvas, size, palette, depth, random);
    }
    canvas.restore();
  }

  void _paintRidge(
    Canvas canvas,
    Size size,
    _Palette palette,
    double depth,
    math.Random random,
  ) {
    final base = size.height * (0.44 + depth * 0.42);
    final amplitude = size.height * (0.17 - depth * 0.09);
    // Far ridges are jagged, near ones are rolling hills.
    final waves = [
      for (var k = 0; k < 4; k++)
        (
          frequency: (1.3 + k * 1.9) * (0.8 + random.nextDouble() * 0.5),
          phase: random.nextDouble() * math.pi * 2,
          weight: math.pow(depth < 0.5 ? 0.55 : 0.34, k).toDouble(),
        ),
    ];
    double heightAt(double x) {
      final t = x / size.width;
      var y = 0.0;
      for (final w in waves) {
        final wave = math.sin(t * w.frequency * math.pi + w.phase);
        y += (depth < 0.5 ? 1 - 2 * wave.abs() : wave) * w.weight;
      }
      return base + y * amplitude;
    }

    final path = Path()..moveTo(0, size.height);
    final step = math.max(1.0, size.width / 160);
    for (var x = 0.0; x <= size.width + step; x += step) {
      path.lineTo(x, heightAt(x));
    }
    path
      ..lineTo(size.width, size.height)
      ..close();

    final colour = Color.lerp(palette.far, palette.near, depth)!;
    final top = base - amplitude * 1.6;
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          // Fades into haze at the foot, so layers read as distance.
          colors: [
            colour,
            Color.lerp(colour, palette.horizon, 0.55 * (1 - depth))!,
          ],
        ).createShader(Rect.fromLTRB(0, top, size.width, size.height)),
    );

    if (depth < 0.7) return;
    final treePaint = Paint()
      ..color = Color.lerp(colour, Colors.black, depth == 1 ? 0.22 : 0.05)!;
    final unit = size.height * (depth == 1 ? 0.17 : 0.085);
    var x = -unit * random.nextDouble();
    while (x < size.width + unit) {
      final height = unit * (0.65 + random.nextDouble() * 0.7);
      _paintPine(
        canvas,
        Offset(x, heightAt(x) + height * 0.25),
        height,
        treePaint,
      );
      x += unit * (0.22 + random.nextDouble() * (depth == 1 ? 0.75 : 0.5));
    }
  }

  void _paintPine(Canvas canvas, Offset foot, double height, Paint paint) {
    final path = Path();
    const tiers = 4;
    for (var i = 0; i < tiers; i++) {
      final top = foot.dy - height + height * 0.19 * i;
      final bottom = top + height * 0.36;
      final half = height * (0.09 + 0.055 * i);
      path
        ..moveTo(foot.dx, top)
        ..lineTo(foot.dx + half, bottom)
        ..lineTo(foot.dx - half, bottom)
        ..close();
    }
    path.addRect(
      Rect.fromLTRB(
        foot.dx - height * 0.025,
        foot.dy - height * 0.12,
        foot.dx + height * 0.025,
        foot.dy,
      ),
    );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.scene != scene || old.seed != seed;
}
