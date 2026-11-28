import 'dart:math';

import 'package:flutter/material.dart';

import 'palette.dart';
import 'pixel_icons.dart';

// Mattoni dell'interfaccia a pixel: pannelli, pulsanti, barre, etichette e scenari.

const double _u = 3; // lato di un "pixel" dell'interfaccia, in punti

/// Pannello con cornice doppia a gradini, luce in alto a sinistra e ombra in basso.
class PixelPanel extends StatelessWidget {
  final Widget child;
  final Color fill;
  final Color border;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final VoidCallback? onTap;

  const PixelPanel({
    super.key,
    required this.child,
    this.fill = Px.night,
    this.border = Px.steel,
    this.padding = const EdgeInsets.all(10),
    this.margin = const EdgeInsets.symmetric(vertical: 6),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget panel = CustomPaint(
      painter: _PanelPainter(fill, border),
      child: Padding(
        padding: padding + const EdgeInsets.all(_u * 3),
        child: child,
      ),
    );
    if (onTap != null) {
      panel = GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: panel);
    }
    return Padding(padding: margin, child: panel);
  }
}

class _PanelPainter extends CustomPainter {
  final Color fill;
  final Color border;
  _PanelPainter(this.fill, this.border);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..isAntiAlias = false;
    final r = Offset.zero & size;
    // contorno scuro con gli angoli smussati di un pixel
    p.color = Px.ink;
    canvas.drawRect(Rect.fromLTRB(r.left + _u, r.top, r.right - _u, r.bottom), p);
    canvas.drawRect(Rect.fromLTRB(r.left, r.top + _u, r.right, r.bottom - _u), p);
    p.color = border;
    canvas.drawRect(r.deflate(_u), p);
    p.color = Px.ink;
    canvas.drawRect(r.deflate(_u * 2), p);
    final inner = r.deflate(_u * 3);
    p.color = fill;
    canvas.drawRect(inner, p);
    // luce e ombra interne
    p.color = Color.lerp(fill, Px.white, 0.10)!;
    canvas.drawRect(Rect.fromLTWH(inner.left, inner.top, inner.width, _u), p);
    canvas.drawRect(Rect.fromLTWH(inner.left, inner.top, _u, inner.height), p);
    p.color = Color.lerp(fill, Px.ink, 0.45)!;
    canvas.drawRect(Rect.fromLTWH(inner.left, inner.bottom - _u, inner.width, _u), p);
    canvas.drawRect(Rect.fromLTWH(inner.right - _u, inner.top, _u, inner.height), p);
  }

  @override
  bool shouldRepaint(_PanelPainter old) => old.fill != fill || old.border != border;
}

enum PixelButtonStyle { primary, secondary, danger, gold }

/// Pulsante a placca: si abbassa quando lo premi.
class PixelButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final PixelButtonStyle style;
  final String? icon;
  final double height;
  final bool expand;

  const PixelButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.style = PixelButtonStyle.primary,
    this.icon,
    this.height = 50,
    this.expand = true,
  });

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _down = false;

  ({Color fill, Color light, Color dark, Color text}) get _colors {
    if (widget.onPressed == null) {
      return (fill: Px.night, light: Px.slate, dark: Px.ink, text: Px.steel);
    }
    return switch (widget.style) {
      PixelButtonStyle.primary => (fill: Px.orange, light: Px.gold, dark: Px.rust, text: Px.white),
      PixelButtonStyle.secondary => (fill: Px.slate, light: Px.steel, dark: Px.night, text: Px.parch),
      PixelButtonStyle.danger => (fill: Px.crimson, light: Px.red, dark: Px.darkBrown, text: Px.white),
      PixelButtonStyle.gold => (fill: Px.gold, light: Px.yellow, dark: Px.ochre, text: Px.ink),
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors;
    final enabled = widget.onPressed != null;
    final down = _down && enabled;
    final label = Text(
      widget.label.toUpperCase(),
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: Px.title(8, color: c.text, shadow: c.text == Px.white),
    );
    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          PixelIcon(widget.icon!, scale: 2),
          const SizedBox(width: 8),
        ],
        if (widget.expand) Flexible(child: label) else label,
      ],
    );
    final face = SizedBox(
      height: widget.height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: widget.expand ? Center(child: content) : Align(widthFactor: 1, child: content),
      ),
    );
    Widget button = CustomPaint(
      painter: _ButtonPainter(c.fill, c.light, c.dark, down),
      child: Padding(
        padding: EdgeInsets.only(top: down ? _u * 2 : 0, bottom: down ? 0 : _u * 2),
        child: face,
      ),
    );
    if (widget.expand) button = SizedBox(width: double.infinity, child: button);
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapUp: enabled ? (_) => setState(() => _down = false) : null,
      onTapCancel: enabled ? () => setState(() => _down = false) : null,
      onTap: widget.onPressed,
      child: button,
    );
  }
}

class _ButtonPainter extends CustomPainter {
  final Color fill, light, dark;
  final bool down;
  _ButtonPainter(this.fill, this.light, this.dark, this.down);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..isAntiAlias = false;
    // ombra sotto la placca
    p.color = Px.ink;
    canvas.drawRect(Rect.fromLTWH(0, _u * 2, size.width, size.height - _u * 2), p);
    final top = down ? _u * 2 : 0.0;
    final r = Rect.fromLTWH(0, top, size.width, size.height - _u * 2);
    canvas.drawRect(r, p);
    final inner = r.deflate(_u);
    p.color = fill;
    canvas.drawRect(inner, p);
    p.color = light;
    canvas.drawRect(Rect.fromLTWH(inner.left, inner.top, inner.width, _u), p);
    canvas.drawRect(Rect.fromLTWH(inner.left, inner.top, _u, inner.height), p);
    p.color = dark;
    canvas.drawRect(Rect.fromLTWH(inner.left, inner.bottom - _u, inner.width, _u), p);
    canvas.drawRect(Rect.fromLTWH(inner.right - _u, inner.top, _u, inner.height), p);
  }

  @override
  bool shouldRepaint(_ButtonPainter old) =>
      old.fill != fill || old.light != light || old.dark != dark || old.down != down;
}

/// Barra a segmenti, come quelle dei giochi a 16 bit.
class PixelBar extends StatelessWidget {
  final int value;
  final int max;
  final Color color;
  final int segments;
  final double height;
  final String? label;

  const PixelBar({
    super.key,
    required this.value,
    required this.max,
    required this.color,
    this.segments = 12,
    this.height = 9,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0).toDouble();
    final full = value <= 0 ? 0 : (ratio * segments).ceil();
    final bar = Container(
      color: Px.ink,
      padding: const EdgeInsets.all(2),
      child: Row(
        children: [
          for (var i = 0; i < segments; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: i < full ? color : Px.night,
                  border: i < full
                      ? Border(
                          top: BorderSide(color: Color.lerp(color, Px.white, 0.35)!, width: 2),
                          bottom: BorderSide(color: Color.lerp(color, Px.ink, 0.35)!, width: 2),
                        )
                      : null,
                ),
              ),
            ),
          ],
        ],
      ),
    );
    if (label == null) return bar;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Text(label!, style: Px.body(13, color: Px.silver)),
        ),
        bar,
      ],
    );
  }
}

/// Etichetta colorata (rarità, tipo di commissione...).
class PixelTag extends StatelessWidget {
  final String text;
  final Color color;
  const PixelTag(this.text, this.color, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Color.lerp(color, Px.ink, 0.75),
        border: Border.all(color: color, width: 2),
      ),
      child: Text(text.toUpperCase(), style: Px.title(6, color: color)),
    );
  }
}

/// Titolo di sezione: "— LUOGHI —".
class PixelHeading extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const PixelHeading(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 18, 2, 8),
      child: Row(
        children: [
          Container(width: 9, height: 3, color: Px.gold),
          const SizedBox(width: 8),
          Flexible(child: Text(text.toUpperCase(), style: Px.title(8, color: Px.gold, shadow: true))),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 3, color: Px.slate)),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

// ─── Scenari ────────────────────────────────────────────────────────────────

class _SceneDef {
  final List<Color> sky;
  final List<Color> ground;
  final double hills;
  final List<PixelGrid> props;
  final bool stars;
  final Color? sun;

  const _SceneDef({
    required this.sky,
    required this.ground,
    required this.props,
    this.hills = 1.5,
    this.stars = false,
    this.sun,
  });
}

const _tree = ['..GGG...', '.GGfGG..', 'GGGGGfG.', 'GfGGGGG.', '.GGGfG..', '...h....', '...h....', '...h....'];
const _pine = ['...f....', '..fFf...', '.fFfFf..', '..fFf...', '.fFfFf..', 'fFfFfFf.', '...h....', '...h....'];
const _reed = ['.h...h..', '.f..hf..', '.f..f.f.', '.f.ff.f.', 'ff.f..f.'];
const _crystal = ['...C....', '..CwC...', '..CCC.C.', '.bCCb.CC', '.bCbb.bC', '.bbbb.bb'];
const _column = ['pppp', '.pe.', '.pe.', '.pe.', '.pe.', '.pe.', '.pe.', 'pppp'];
const _ruin = ['pp..', '.pe.', '.pe.', '.pe.', 'pppp'];
const _house = ['...RR...', '..RRRR..', '.RRRRRR.', 'RRRRRRRR', '.pppppp.', '.pphpHp.', '.pyphHp.', '.pppphp.'];
const _rock = ['..tt..', '.tmmt.', 'tmmmst', 'tssssn'];
const _snowPine = ['...v....', '..vfv...', '.vFfFv..', '..fFf...', '.vfFfv..', 'vFfFfFv.', '...h....', '...h....'];
const _lavaRock = ['..ss..', '.sRss.', 'ssRRss', 'sRsosR', 'ssssss'];
const _palm = ['..GG.GG.', '.GfGGfGG', 'G..hh..G', '...hh...', '...hh...', '...hh...', '..hhhh..'];
const _tomb = ['.ttt..', 'tmmmt.', 'tmvmt.', 'tvvvt.', 'tmvmt.', 'tmmmt.'];
const _cloud = ['..vvv...', '.vwwwvv.', 'vwwwwwwv', 'vmmmmmmv'];

const Map<String, _SceneDef> _scenes = {
  'prateria': _SceneDef(
    sky: [Px.navy, Px.blue, Px.cyan],
    ground: [Px.green, Px.forest, Px.pine],
    props: [_tree, _rock, _tree],
    sun: Px.yellow,
  ),
  'foresta': _SceneDef(
    sky: [Px.teal, Px.pine, Px.forest],
    ground: [Px.forest, Px.pine, Px.teal],
    props: [_pine, _pine, _tree, _pine],
    hills: 1,
  ),
  'palude': _SceneDef(
    sky: [Px.ink, Px.night, Px.slate],
    ground: [Px.navy, Px.teal, Px.ink],
    props: [_reed, _reed, _reed],
    hills: 0.4,
    stars: true,
  ),
  'caverne': _SceneDef(
    sky: [Px.ink, Px.night, Px.ink],
    ground: [Px.steel, Px.slate, Px.night],
    props: [_crystal, _rock, _crystal],
    hills: 1,
  ),
  'rovine': _SceneDef(
    sky: [Px.purple, Px.pink, Px.salmon],
    ground: [Px.sand, Px.clay, Px.tan],
    props: [_column, _ruin, _column],
    sun: Px.yellow,
    hills: 0.8,
  ),
  'tundra': _SceneDef(
    sky: [Px.navy, Px.steel, Px.mist],
    ground: [Px.white, Px.silver, Px.mist],
    props: [_snowPine, _rock, _snowPine],
    hills: 1.6,
  ),
  'vulcano': _SceneDef(
    sky: [Px.ink, Px.darkBrown, Px.crimson],
    ground: [Px.brown, Px.darkBrown, Px.ink],
    props: [_lavaRock, _rock, _lavaRock],
    hills: 1.8,
    stars: true,
  ),
  'giungla': _SceneDef(
    sky: [Px.teal, Px.pine, Px.forest],
    ground: [Px.forest, Px.pine, Px.teal],
    props: [_palm, _tree, _palm],
    hills: 0.8,
  ),
  'cripta': _SceneDef(
    sky: [Px.ink, Px.purple, Px.night],
    ground: [Px.slate, Px.night, Px.ink],
    props: [_tomb, _column, _tomb],
    hills: 0.3,
    stars: true,
  ),
  'cielo': _SceneDef(
    sky: [Px.blue, Px.cyan, Px.silver],
    ground: [Px.white, Px.silver, Px.mist],
    props: [_column, _cloud, _column],
    hills: 1.2,
    sun: Px.yellow,
  ),
  'citta': _SceneDef(
    sky: [Px.ink, Px.navy, Px.blue],
    ground: [Px.tan, Px.brown, Px.darkBrown],
    props: [_house, _tree, _house, _house],
    stars: true,
    hills: 0.3,
  ),
};

/// Sfondo a pixel di un luogo: cielo a fasce, colline e qualche elemento del bioma.
class PixelScene extends StatelessWidget {
  final String biome;
  final double height;
  final Widget? child;
  const PixelScene({super.key, required this.biome, this.height = 140, this.child});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _ScenePainter(_scenes[biome] ?? _scenes['prateria']!, biome.hashCode),
        child: child,
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  final _SceneDef d;
  final int seed;
  _ScenePainter(this.d, this.seed);

  @override
  void paint(Canvas canvas, Size size) {
    const u = 4.0;
    final cols = (size.width / u).ceil();
    final rows = (size.height / u).ceil();
    final p = Paint()..isAntiAlias = false;
    final rng = Random(seed);
    final horizon = (rows * 0.62).floor(); // dove inizia il terreno

    // cielo a fasce con passaggio a scacchiera tra una fascia e l'altra
    final band = max(1, horizon ~/ d.sky.length);
    // il cielo scende fin sotto le colline più basse, così non restano buchi
    final skyRows = min(rows, horizon + (d.hills * 2).ceil() + 2);
    for (var y = 0; y < skyRows; y++) {
      final i = min(d.sky.length - 1, y ~/ band);
      final edge = (y % band == 0 && i > 0);
      for (var x = 0; x < cols; x++) {
        final c = edge && (x + y).isOdd ? d.sky[i - 1] : d.sky[i];
        p.color = c;
        canvas.drawRect(Rect.fromLTWH(x * u, y * u, u, u), p);
      }
    }
    if (d.stars) {
      p.color = Px.silver;
      for (var i = 0; i < cols ~/ 3; i++) {
        canvas.drawRect(
            Rect.fromLTWH(rng.nextInt(cols) * u, rng.nextInt(max(1, horizon - 4)) * u, u, u), p);
      }
    }
    final sun = d.sun;
    if (sun != null) {
      final sx = cols * 0.78, sy = horizon * 0.35, r = 3.5;
      p.color = sun;
      for (var y = -4; y <= 4; y++) {
        for (var x = -4; x <= 4; x++) {
          if (x * x + y * y <= r * r) {
            canvas.drawRect(Rect.fromLTWH((sx + x).floor() * u, (sy + y).floor() * u, u, u), p);
          }
        }
      }
    }

    // terreno con colline
    final phase = rng.nextDouble() * 6;
    int top(int x) => horizon + (sin(x * 0.12 + phase) * d.hills + sin(x * 0.05) * d.hills).round();
    for (var x = 0; x < cols; x++) {
      final t = top(x);
      for (var y = t; y < rows; y++) {
        final depth = (y - t) / max(1, rows - horizon);
        final i = min(d.ground.length - 1, (depth * d.ground.length).floor());
        p.color = d.ground[i];
        canvas.drawRect(Rect.fromLTWH(x * u, y * u, u, u), p);
      }
      // bordo chiaro del terreno
      p.color = Color.lerp(d.ground.first, Px.white, 0.18)!;
      canvas.drawRect(Rect.fromLTWH(x * u, t * u, u, u), p);
    }

    // elementi del paesaggio appoggiati sul terreno
    if (d.props.isNotEmpty) {
      final n = max(3, cols ~/ 18);
      for (var i = 0; i < n; i++) {
        final grid = d.props[i % d.props.length];
        final gx = ((i + 0.5) / n * cols + rng.nextInt(5) - 2).round();
        final gy = top(gx.clamp(0, cols - 1)) - grid.length;
        paintPixelGrid(canvas, grid, Offset((gx - 1) * u, (gy - 1) * u), u);
      }
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.d != d;
}

/// Sprite da file (mostri), sempre nitido: niente sfocature quando lo ingrandisci.
class PixelSprite extends StatelessWidget {
  final String asset;
  final double size;
  final Widget fallback;
  const PixelSprite({super.key, required this.asset, required this.size, required this.fallback});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: size,
      height: size,
      filterQuality: FilterQuality.none,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => SizedBox(width: size, height: size, child: Center(child: fallback)),
    );
  }
}
