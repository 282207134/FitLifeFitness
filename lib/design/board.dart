import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum Edition { main, light }

class BoardCatalog {
  BoardCatalog._(this._screens, this._boards);

  final Map<String, dynamic> _screens;
  final List<dynamic> _boards;

  static Future<BoardCatalog> load() async {
    final json = jsonDecode(
      await rootBundle.loadString('assets/design/boards.json'),
    ) as Map<String, dynamic>;
    return BoardCatalog._(
      json['screens'] as Map<String, dynamic>,
      json['boards'] as List<dynamic>,
    );
  }

  Iterable<String> get routes => _screens.keys;

  Board screen(String route, Edition edition) {
    final entry = _screens[route] as Map<String, dynamic>;
    return Board(
      entry['name'] as String,
      _boards[entry[edition.name] as int] as Map<String, dynamic>,
    );
  }
}

class Board {
  Board(this.name, Map<String, dynamic> json)
    : size = Size(_number(json['w']), _number(json['h'])),
      layers = (json['layers'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(BoardLayer.new)
          .toList(growable: false);

  final String name;
  final Size size;
  final List<BoardLayer> layers;

  Color get background => _color(layers.first.data['c']) ?? Colors.white;
}

class BoardLayer {
  BoardLayer(this.data) : bounds = _rect(data['b'] as List<dynamic>);

  final Map<String, dynamic> data;
  final Rect bounds;

  String get kind => data['k'] as String;
  String get name => data['n'] as String? ?? '';
  String get text => kind == 'text'
      ? (data['v'] as List<dynamic>).map((run) => run['v']).join()
      : '';
  String? get asset => kind == 'image' ? data['src'] as String : null;

  TextStyle styleAt({int index = 0}) {
    final runs = data['v'] as List<dynamic>;
    return _style(runs[index] as Map<String, dynamic>);
  }

  Widget positioned({String? replacement, bool dark = false}) {
    Widget child = switch (kind) {
      'text' => _label(replacement, dark),
      'image' => Image.asset(
        asset!,
        fit: BoxFit.fill,
        excludeFromSemantics: true,
      ),
      'line' => ColoredBox(color: _color(data['s']) ?? Colors.transparent),
      _ => _shape(dark),
    };
    if (data['rot'] case final List<dynamic> rotation) {
      child = OverflowBox(
        minWidth: _number(rotation[1]),
        maxWidth: _number(rotation[1]),
        minHeight: _number(rotation[2]),
        maxHeight: _number(rotation[2]),
        child: Transform.rotate(
          angle: _number(rotation[0]) * math.pi / 180,
          child: child,
        ),
      );
    }
    if (data['o'] case final num opacity) {
      child = Opacity(opacity: opacity.toDouble().clamp(0, 1), child: child);
    }
    if (data['q'] case final List<dynamic> clips) {
      child = ClipPath(
        clipper: _LayerClipper(clips.cast<List<dynamic>>(), bounds.topLeft),
        child: child,
      );
    }
    final minHeight = kind == 'line' ? _number(data['w'], fallback: 1) : 0.0;
    return Positioned(
      left: bounds.left,
      top: bounds.top,
      width: bounds.width,
      height: math.max(bounds.height, minHeight),
      child: child,
    );
  }

  Widget _shape(bool dark) {
    final stroke = _color(data['s']);
    final fill = _color(data['c']);
    final ellipse = kind == 'oval';
    final paint = CustomPaint(
      painter: _ShapePainter(
        fill: dark ? _surface(fill) : fill,
        stroke: dark ? _surface(stroke) : stroke,
        strokeWidth: _number(data['w'], fallback: 1),
        radii: ellipse ? null : _radii(data['r']),
      ),
    );
    if (data['blur'] case final num blur) {
      return ClipRRect(
        borderRadius: _radii(data['r']),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: blur.toDouble(),
            sigmaY: blur.toDouble(),
          ),
          child: paint,
        ),
      );
    }
    return paint;
  }

  Widget _label(String? replacement, bool dark) {
    final align = switch (data['a']) {
      'CENTER' => TextAlign.center,
      'RIGHT' => TextAlign.right,
      'JUSTIFIED' => TextAlign.justify,
      _ => TextAlign.left,
    };
    final runs = (data['v'] as List<dynamic>).cast<Map<String, dynamic>>();
    final span = replacement == null
        ? TextSpan(
            children: [
              for (final run in runs)
                TextSpan(
                  text: _case(run),
                  style: _style(run, dark: dark),
                ),
            ],
          )
        : TextSpan(
            text: replacement,
            style: _style(runs.first, dark: dark),
          );
    return Align(
      alignment: switch (data['va']) {
        'CENTER' => Alignment.center,
        'BOTTOM' => Alignment.bottomCenter,
        _ => Alignment.topCenter,
      },
      child: OverflowBox(
        alignment: switch (data['va']) {
          'CENTER' => Alignment.center,
          'BOTTOM' => Alignment.bottomCenter,
          _ => Alignment.topCenter,
        },
        minWidth: bounds.width + 1.2,
        maxWidth: bounds.width + 1.2,
        minHeight: 0,
        maxHeight: double.infinity,
        child: Text.rich(
          span,
          textAlign: align,
          textDirection: TextDirection.ltr,
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
  }
}

double _number(Object? value, {double fallback = 0}) =>
    (value as num?)?.toDouble() ?? fallback;

Rect _rect(List<dynamic> values) => Rect.fromLTWH(
  _number(values[0]),
  _number(values[1]),
  _number(values[2]),
  _number(values[3]),
);

Color? _color(Object? value) =>
    value is String ? Color(int.parse(value, radix: 16)) : null;

BorderRadius _radii(Object? value) {
  if (value is List<dynamic>) {
    return BorderRadius.only(
      topLeft: Radius.circular(_number(value[0])),
      topRight: Radius.circular(_number(value[1])),
      bottomRight: Radius.circular(_number(value[2])),
      bottomLeft: Radius.circular(_number(value[3])),
    );
  }
  return BorderRadius.circular(_number(value));
}

String _case(Map<String, dynamic> run) {
  final text = run['v'] as String;
  return switch (run['tc']) {
    'UPPER' => text.toUpperCase(),
    'LOWER' => text.toLowerCase(),
    _ => text,
  };
}

Color? _surface(Color? color) {
  if (color == null || color.computeLuminance() < .68) return color;
  final surface = color.computeLuminance() > .96
      ? const Color(0xff171923)
      : const Color(0xff343844);
  return surface.withValues(alpha: color.a);
}

TextStyle _style(Map<String, dynamic> run, {bool dark = false}) {
  final size = _number(run['z']);
  final weightName = (run['s'] as String).toLowerCase().replaceAll(' ', '');
  final weight = switch (weightName) {
    'bold' || 'bolditalic' => FontWeight.w700,
    'semibold' || 'semibolditalic' => FontWeight.w600,
    'medium' || 'mediumitalic' => FontWeight.w500,
    'extrabold' || 'black' => FontWeight.w800,
    'light' => FontWeight.w300,
    _ => FontWeight.w400,
  };
  final color = _color(run['c']);
  return TextStyle(
    inherit: false,
    color: dark && color != null && color.computeLuminance() < .22
        ? const Color(0xffeef0f4).withValues(alpha: color.a)
        : color,
    fontFamily: run['f'] as String,
    fontFamilyFallback: const ['Satoshi', 'Roboto'],
    fontWeight: weight,
    fontStyle: weightName.contains('italic')
        ? FontStyle.italic
        : FontStyle.normal,
    fontSize: size,
    textBaseline: TextBaseline.alphabetic,
    height: run['h'] == null || size <= 0 ? null : _number(run['h']) / size,
    letterSpacing: (run['l'] as num?)?.toDouble(),
    decoration: switch (run['d']) {
      1 => TextDecoration.underline,
      2 => TextDecoration.lineThrough,
      _ => TextDecoration.none,
    },
  );
}

class _ShapePainter extends CustomPainter {
  const _ShapePainter({
    required this.fill,
    required this.stroke,
    required this.strokeWidth,
    required this.radii,
  });

  final Color? fill;
  final Color? stroke;
  final double strokeWidth;
  final BorderRadius? radii;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = Path();
    if (radii case final BorderRadius corners) {
      path.addRRect(corners.toRRect(rect));
    } else {
      path.addOval(rect);
    }
    if (fill case final Color color) {
      canvas.drawPath(path, Paint()..color = color);
    }
    if (stroke case final Color color) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
    }
  }

  @override
  bool shouldRepaint(_ShapePainter oldDelegate) =>
      fill != oldDelegate.fill ||
      stroke != oldDelegate.stroke ||
      strokeWidth != oldDelegate.strokeWidth ||
      radii != oldDelegate.radii;
}

class _LayerClipper extends CustomClipper<Path> {
  const _LayerClipper(this.clips, this.origin);

  final List<List<dynamic>> clips;
  final Offset origin;

  @override
  Path getClip(Size size) {
    var path = Path()..addRect(Offset.zero & size);
    for (final clip in clips) {
      final rect = _rect(clip).shift(-origin);
      final mask = Path()..addRRect(_radii(clip[4]).toRRect(rect));
      path = Path.combine(PathOperation.intersect, path, mask);
    }
    return path;
  }

  @override
  bool shouldReclip(_LayerClipper oldClipper) =>
      clips != oldClipper.clips || origin != oldClipper.origin;
}
