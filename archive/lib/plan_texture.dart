import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// 購入カードの濃い色の部分 (アイコン・バッジ・購入ボタン) に敷く、動く模様。
enum PlanTextureKind {
  /// Premium: 金の上を斜めに光が流れ、小さな星がきらめきながら降る
  gold,

  /// Pro: 水面のように光がゆらめく (shaders/water.frag)
  water,
}

/// [child] の背後に動く模様を描き、[borderRadius] で切り抜く。
///
/// 端末で「アニメーションを減らす」が有効なときは止まった模様を出す。
/// 画面が隠れている間は TickerMode により自動で止まる。
class PlanTexture extends StatefulWidget {
  final PlanTextureKind kind;

  /// 下地のグラデーション。[PlanTextureKind.water] では先頭を濃い色、
  /// 末尾を明るい色として使う
  final List<Color> colors;
  final BorderRadius borderRadius;
  final Widget child;

  const PlanTexture({
    super.key,
    required this.kind,
    required this.colors,
    required this.borderRadius,
    required this.child,
  });

  @override
  State<PlanTexture> createState() => _PlanTextureState();
}

class _PlanTextureState extends State<PlanTexture>
    with SingleTickerProviderStateMixin {
  /// 経過秒。ループの継ぎ目で模様が飛ばないよう、周期ではなく連続した時間を使う
  final _time = ValueNotifier<double>(0);
  late final Ticker _ticker;
  ui.FragmentShader? _shader;

  /// シェーダーは 1 度だけ読み込み、全カードで使い回す
  static Future<ui.FragmentProgram>? _waterProgram;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      _time.value = elapsed.inMicroseconds / 1e6;
    });
    if (widget.kind == PlanTextureKind.water) _loadShader();
  }

  Future<void> _loadShader() async {
    try {
      _waterProgram ??= ui.FragmentProgram.fromAsset('shaders/water.frag');
      final program = await _waterProgram!;
      if (!mounted) return;
      setState(() => _shader = program.fragmentShader());
    } catch (_) {
      // 読み込めない端末では金と同じ光の帯だけの模様で代用する
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      if (_ticker.isActive) _ticker.stop();
      // 止めるときも光の帯が見える位置で固定する
      _time.value = 1.2;
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final painter =
        widget.kind == PlanTextureKind.water && _shader != null
            ? _WaterPainter(_shader!, widget.colors, _time)
            : _GoldPainter(
              widget.colors,
              _time,
              withStars: widget.kind == PlanTextureKind.gold,
            );
    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: CustomPaint(painter: painter, child: widget.child),
    );
  }
}

/// グラデーションの上を光の帯が流れ、星がきらめきながらゆっくり降る
class _GoldPainter extends CustomPainter {
  final List<Color> colors;
  final ValueNotifier<double> time;
  final bool withStars;

  _GoldPainter(this.colors, this.time, {required this.withStars})
    : super(repaint: time);

  /// 光の帯が 1 回流れる周期 (秒)。後半は帯が画面外にあり、休みになる
  static const _sweepPeriod = 3.6;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final t = time.value;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(rect),
    );

    // 光の帯: 左上から右下へ斜めに横切る
    final p = (t % _sweepPeriod) / (_sweepPeriod * 0.6) * 1.6 - 0.3;
    if (p + 0.18 > 0 && p - 0.18 < 1) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: 0.38),
              Colors.white.withValues(alpha: 0),
            ],
            // stops は 0〜1 に収める (端にかかっている間は帯の一部だけが見える)
            stops: [
              (p - 0.18).clamp(0.0, 1.0),
              p.clamp(0.0, 1.0),
              (p + 0.18).clamp(0.0, 1.0),
            ],
          ).createShader(rect),
      );
    }

    if (withStars) _paintStars(canvas, size, t);
  }

  void _paintStars(Canvas canvas, Size size, double t) {
    // 大きさに応じて数を決め、位置は毎フレーム同じ乱数列から作る
    final count = (size.width * size.height / 700).clamp(3, 16).round();
    final rand = Random(7);
    final paint = Paint()..color = Colors.white;
    for (var i = 0; i < count; i++) {
      final x = rand.nextDouble() * size.width;
      final y0 = rand.nextDouble() * size.height;
      final speed = 4 + rand.nextDouble() * 6; // px/秒
      final phase = rand.nextDouble() * pi * 2;
      final twinkle = 1.2 + rand.nextDouble() * 1.6;
      final r = 1.6 + rand.nextDouble() * 1.8;

      // 上から下へゆっくり降り、下端を出たら上に戻る
      final y = (y0 + t * speed) % (size.height + r * 2) - r;
      // sin を 4 乗して、光っている時間を短くする (またたき)
      final a = pow(max(0.0, sin(t * twinkle + phase)), 4).toDouble();
      if (a < 0.02) continue;
      paint.color = Colors.white.withValues(alpha: 0.9 * a);
      _drawSparkle(canvas, Offset(x, y), r * (0.7 + 0.3 * a), paint);
    }
  }

  /// 4 方向に尖ったきらめき
  void _drawSparkle(Canvas canvas, Offset c, double r, Paint paint) {
    final s = r * 0.28;
    final path =
        Path()
          ..moveTo(c.dx, c.dy - r)
          ..lineTo(c.dx + s, c.dy - s)
          ..lineTo(c.dx + r, c.dy)
          ..lineTo(c.dx + s, c.dy + s)
          ..lineTo(c.dx, c.dy + r)
          ..lineTo(c.dx - s, c.dy + s)
          ..lineTo(c.dx - r, c.dy)
          ..lineTo(c.dx - s, c.dy - s)
          ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_GoldPainter old) =>
      old.colors != colors || old.withStars != withStars;
}

/// shaders/water.frag で水面のゆらめきを描く
class _WaterPainter extends CustomPainter {
  final ui.FragmentShader shader;
  final List<Color> colors;
  final ValueNotifier<double> time;

  _WaterPainter(this.shader, this.colors, this.time) : super(repaint: time);

  @override
  void paint(Canvas canvas, Size size) {
    final deep = colors.first;
    final light = colors.last;
    // uniform の並びは water.frag の宣言順と一致させる
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, time.value)
      ..setFloat(3, deep.r)
      ..setFloat(4, deep.g)
      ..setFloat(5, deep.b)
      ..setFloat(6, deep.a)
      ..setFloat(7, light.r)
      ..setFloat(8, light.g)
      ..setFloat(9, light.b)
      ..setFloat(10, light.a);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_WaterPainter old) =>
      old.shader != shader || old.colors != colors;
}
