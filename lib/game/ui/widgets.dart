import 'package:flutter/material.dart';

import '../../models/currency.dart';
import '../data/materials.dart';
import '../models/defs.dart';
import '../models/player.dart';
import '../models/rarity.dart';
import 'pixel/icon_map.dart';
import 'pixel/palette.dart';
import 'pixel/pixel_icons.dart';
import 'pixel/pixel_widgets.dart';

export 'pixel/icon_map.dart';
export 'pixel/palette.dart';
export 'pixel/pixel_icons.dart';
export 'pixel/pixel_widgets.dart';

// Tema e componenti condivisi, tutti in stile pixel art.

ThemeData buildGameTheme() {
  const scheme = ColorScheme.dark(
    primary: Px.orange,
    onPrimary: Px.white,
    secondary: Px.gold,
    onSecondary: Px.ink,
    surface: Px.night,
    onSurface: Px.parch,
    error: Px.red,
  );
  final square = RoundedRectangleBorder(
    borderRadius: BorderRadius.zero,
    side: const BorderSide(color: Px.ink, width: 3),
  );
  ButtonStyle buttonStyle(Color bg, Color fg) => ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? Px.night : bg),
        foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? Px.steel : fg),
        overlayColor: WidgetStatePropertyAll(Px.white.withValues(alpha: 0.08)),
        shape: WidgetStatePropertyAll(square),
        elevation: const WidgetStatePropertyAll(0),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
        textStyle: const WidgetStatePropertyAll(
            TextStyle(fontFamily: Px.fontTitle, fontSize: 8, height: 1.5)),
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: Px.fontBody,
    scaffoldBackgroundColor: Px.ink,
    splashFactory: NoSplash.splashFactory,
    textTheme: const TextTheme(
      bodyLarge: TextStyle(fontSize: 22, color: Px.parch),
      bodyMedium: TextStyle(fontSize: 20, color: Px.parch),
      bodySmall: TextStyle(fontSize: 17, color: Px.mist),
      titleMedium: TextStyle(fontSize: 22, color: Px.parch),
      titleSmall: TextStyle(fontSize: 20, color: Px.parch),
      labelLarge: TextStyle(fontFamily: Px.fontTitle, fontSize: 8),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Px.ink,
      foregroundColor: Px.gold,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: Px.fontTitle,
        fontSize: 11,
        color: Px.gold,
        shadows: [Shadow(color: Px.darkBrown, offset: Offset(2, 2))],
      ),
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => PixelIcon('indietro', scale: 2.5),
    ),
    cardTheme: CardThemeData(
      color: Px.night,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: const BorderSide(color: Px.steel, width: 3),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(style: buttonStyle(Px.orange, Px.white)),
    elevatedButtonTheme: ElevatedButtonThemeData(style: buttonStyle(Px.orange, Px.white)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: buttonStyle(Px.slate, Px.parch)),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: const WidgetStatePropertyAll(Px.gold),
        shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
        textStyle: const WidgetStatePropertyAll(
            TextStyle(fontFamily: Px.fontTitle, fontSize: 8, height: 1.5)),
        overlayColor: WidgetStatePropertyAll(Px.gold.withValues(alpha: 0.1)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Px.night,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: const BorderSide(color: Px.steel, width: 3),
      ),
      titleTextStyle: Px.title(10, color: Px.gold, shadow: true),
      contentTextStyle: Px.body(20),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Px.night,
      shape: Border(top: BorderSide(color: Px.steel, width: 3)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Px.slate,
      contentTextStyle: Px.body(20),
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: Px.ink, width: 3),
      ),
      behavior: SnackBarBehavior.floating,
    ),
    tabBarTheme: TabBarThemeData(
      labelStyle: Px.title(7),
      unselectedLabelStyle: Px.title(7),
      labelColor: Px.gold,
      unselectedLabelColor: Px.mist,
      indicator: const UnderlineTabIndicator(borderSide: BorderSide(color: Px.gold, width: 3)),
      dividerColor: Px.slate,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Px.ink,
      labelStyle: Px.body(20, color: Px.mist),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: Px.steel, width: 3),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: Px.steel, width: 3),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: Px.gold, width: 3),
      ),
    ),
    listTileTheme: ListTileThemeData(
      titleTextStyle: Px.body(21),
      subtitleTextStyle: Px.body(17, color: Px.mist),
      iconColor: Px.gold,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Px.night,
      textStyle: Px.body(20),
      shape: const RoundedRectangleBorder(side: BorderSide(color: Px.steel, width: 3)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: Px.gold),
    dividerTheme: const DividerThemeData(color: Px.slate, thickness: 3),
    iconTheme: const IconThemeData(color: Px.gold),
  );
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Finestra di dialogo in stile pixel.
Future<T?> showPixelDialog<T>(
  BuildContext context, {
  required String title,
  required Widget body,
  required List<Widget> actions,
  bool dismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierColor: Px.ink.withValues(alpha: 0.75),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(20),
      child: PixelPanel(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title.toUpperCase(), style: Px.title(10, color: Px.gold, shadow: true)),
            const SizedBox(height: 12),
            Flexible(child: SingleChildScrollView(child: DefaultTextStyle(style: Px.body(20), child: body))),
            const SizedBox(height: 14),
            Row(
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(child: actions[i]),
                ],
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Foglio dal basso in stile pixel.
Future<void> showPixelSheet(BuildContext context, {required String title, required List<Widget> children}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.8),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
          children: [PixelHeading(title), ...children],
        ),
      ),
    ),
  );
}

// ─── Alias per compatibilità con il resto del codice ──────────────────────

class GameColors {
  static const background = Px.ink;
  static const surface = Px.night;
  static const surfaceHigh = Px.slate;
  static const gold = Px.gold;
  static const text = Px.parch;
  static const textDim = Px.mist;
  static const hp = Px.red;
  static const xp = Px.blue;
  static const silver = Px.silver;
  static const copper = Px.ochre;
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => PixelHeading(text, trailing: trailing);
}

class StatBar extends StatelessWidget {
  final int value;
  final int max;
  final Color color;
  final String? label;
  final double height;
  final int segments;

  const StatBar({
    super.key,
    required this.value,
    required this.max,
    required this.color,
    this.label,
    this.height = 9,
    this.segments = 12,
  });

  @override
  Widget build(BuildContext context) => PixelBar(
        value: value,
        max: max,
        color: color,
        label: label,
        height: height,
        segments: segments,
      );
}

class RarityChip extends StatelessWidget {
  final Rarity rarity;
  const RarityChip(this.rarity, {super.key});

  @override
  Widget build(BuildContext context) => PixelTag(rarity.label, rarity.color);
}

class ElementChips extends StatelessWidget {
  final List<Elemento> elements;
  const ElementChips(this.elements, {super.key});

  @override
  Widget build(BuildContext context) {
    if (elements.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 8,
      children: [
        for (final e in elements)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelIcon(iconForElement(e), scale: 1.5),
              const SizedBox(width: 3),
              Text(e.label, style: Px.body(17, color: e.color)),
            ],
          ),
      ],
    );
  }
}

// ─── Monete ─────────────────────────────────────────────────────────────────

const _silverTint = {'g': Px.mist, 'y': Px.silver, 'o': Px.steel};
const _copperTint = {'g': Px.rust, 'y': Px.ochre, 'o': Px.brown};

/// Monete in oro, argento e rame (stessa valuta del copilota).
class CoinsText extends StatelessWidget {
  final int copper;
  final double fontSize;
  const CoinsText(this.copper, {super.key, this.fontSize = 20});

  @override
  Widget build(BuildContext context) {
    final c = CurrencyDisplay.fromCopper(copper);
    Widget coin(int n, Map<String, Color>? tint) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PixelIcon('moneta', scale: 1.4, tint: tint),
            const SizedBox(width: 2),
            Text('$n', style: Px.body(fontSize)),
          ],
        );
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (c.gold > 0) coin(c.gold, null),
        if (c.silver > 0) coin(c.silver, _silverTint),
        if (c.copper > 0 || (c.gold == 0 && c.silver == 0)) coin(c.copper, _copperTint),
      ],
    );
  }
}

String formatCoins(int copper) {
  final c = CurrencyDisplay.fromCopper(copper);
  final parts = <String>[
    if (c.gold > 0) '${c.gold} oro',
    if (c.silver > 0) '${c.silver} arg',
    if (c.copper > 0 || (c.gold == 0 && c.silver == 0)) '${c.copper} rame',
  ];
  return parts.join(' ');
}

// ─── Riquadro icona ─────────────────────────────────────────────────────────

/// Un'icona a pixel dentro un piccolo riquadro incassato.
class IconSlot extends StatelessWidget {
  final String icon;
  final Color border;
  final double size;
  final PixelGrid? grid;

  const IconSlot(this.icon, {super.key, this.border = Px.slate, this.size = 44, this.grid});

  @override
  Widget build(BuildContext context) {
    final g = grid ?? pixelIcons[icon] ?? pixelIcons['stella']!;
    final scale = (size - 10) / (g.first.length + 2);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Px.ink,
        border: Border.all(color: border, width: 3),
      ),
      alignment: Alignment.center,
      child: PixelIcon.grid(g, scale: scale.floorToDouble().clamp(1, 8)),
    );
  }
}

// ─── Materiali e oggetti ────────────────────────────────────────────────────

class MaterialRow extends StatelessWidget {
  final String materialId;
  final int count;
  final Widget? trailing;
  final VoidCallback? onTap;

  const MaterialRow({
    super.key,
    required this.materialId,
    required this.count,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final m = materialById(materialId);
    if (m == null) return const SizedBox.shrink();
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            IconSlot(iconForCategory(m.category), border: m.rarity.color, size: 40),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.name, style: Px.body(20)),
                  Text(
                    '${m.category.label} · ${m.rarity.label}${m.element != null ? ' · ${m.element!.label}' : ''}',
                    style: Px.body(16, color: m.rarity.color),
                  ),
                ],
              ),
            ),
            trailing ?? Text('x$count', style: Px.title(8)),
          ],
        ),
      ),
    );
  }
}

/// Riepilogo compatto di una lista di materiali (es. bottino).
class MaterialsSummary extends StatelessWidget {
  final Map<String, int> materials;
  final String emptyText;
  const MaterialsSummary(this.materials, {super.key, this.emptyText = 'Niente.'});

  @override
  Widget build(BuildContext context) {
    final list = materials.entries.where((e) => materialById(e.key) != null).toList();
    if (list.isEmpty) {
      return Text(emptyText, style: Px.body(18, color: Px.mist));
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final e in list)
          Container(
            padding: const EdgeInsets.fromLTRB(4, 2, 8, 2),
            decoration: BoxDecoration(
              color: Px.ink,
              border: Border.all(color: materialById(e.key)!.rarity.color, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PixelIcon(iconForCategory(materialById(e.key)!.category), scale: 1.5),
                const SizedBox(width: 4),
                Text('${materialById(e.key)!.name} x${e.value}', style: Px.body(17)),
              ],
            ),
          ),
      ],
    );
  }
}

class ItemTile extends StatelessWidget {
  final GameItem item;
  final bool equipped;
  final VoidCallback? onTap;
  final Widget? trailing;

  const ItemTile({
    super.key,
    required this.item,
    this.equipped = false,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconSlot(iconForItem(item.template), border: item.rarity.color, size: 46),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          item.stackable && item.quantity > 1
                              ? '${item.name} x${item.quantity}'
                              : item.name,
                          style: Px.body(21, color: item.rarity.color),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (item.template.unique) ...[
                        const SizedBox(width: 6),
                        PixelIcon('stella', scale: 1.4),
                      ],
                      if (equipped) ...[
                        const SizedBox(width: 6),
                        PixelIcon('spunta', scale: 1.4),
                      ],
                    ],
                  ),
                  Text(item.summary, style: Px.body(17, color: Px.silver)),
                  if (item.elements.isNotEmpty) ElementChips(item.elements),
                ],
              ),
            ),
            const SizedBox(width: 6),
            trailing ?? RarityChip(item.rarity),
          ],
        ),
      ),
    );
  }
}

/// Lo sprite del personaggio in un riquadro.
class HeroPortrait extends StatelessWidget {
  final String classId;
  final String raceId;
  final double size;
  const HeroPortrait({super.key, required this.classId, required this.raceId, this.size = 64});

  @override
  Widget build(BuildContext context) => IconSlot('', grid: heroSprite(classId, raceId), size: size, border: Px.steel);
}

/// Sprite di un mostro (file a pixel), con l'icona di riserva.
class MonsterSprite extends StatelessWidget {
  final String id;
  final double size;
  const MonsterSprite(this.id, {super.key, this.size = 96});

  @override
  Widget build(BuildContext context) => PixelSprite(
        asset: 'assets/game/monsters/$id.png',
        size: size,
        fallback: PixelIcon('teschio', scale: 3),
      );
}
