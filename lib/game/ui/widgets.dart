import 'package:flutter/material.dart';

import '../../models/currency.dart';
import '../data/materials.dart';
import '../models/defs.dart';
import '../models/player.dart';
import '../models/rarity.dart';

// Palette e componenti condivisi del gioco.

class GameColors {
  static const background = Color(0xFF14121C);
  static const surface = Color(0xFF1F1B2B);
  static const surfaceHigh = Color(0xFF2A2539);
  static const gold = Color(0xFFE0B35A);
  static const text = Color(0xFFEDE6D6);
  static const textDim = Color(0xFFA59D8E);
  static const hp = Color(0xFFD9534F);
  static const xp = Color(0xFF6C9BE8);
  static const silver = Color(0xFFC9CED6);
  static const copper = Color(0xFFC77B4A);
}

ThemeData buildGameTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: GameColors.gold,
    brightness: Brightness.dark,
  ).copyWith(
    primary: GameColors.gold,
    surface: GameColors.surface,
    onSurface: GameColors.text,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: GameColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: GameColors.background,
      foregroundColor: GameColors.text,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: GameColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
      ),
    ),
  );
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Immagine del gioco con ripiego su icona finché la grafica non c'è.
/// Le immagini vanno in assets/game/... e dichiarate nel pubspec.
class GameArt extends StatelessWidget {
  final String asset;
  final IconData fallbackIcon;
  final Color color;
  final double size;
  final double radius;

  const GameArt({
    super.key,
    required this.asset,
    required this.fallbackIcon,
    required this.color,
    this.size = 56,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.45),
            color.withValues(alpha: 0.15),
          ],
        ),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Icon(fallbackIcon, color: color, size: size * 0.55),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}

class StatBar extends StatelessWidget {
  final int value;
  final int max;
  final Color color;
  final String? label;
  final double height;

  const StatBar({
    super.key,
    required this.value,
    required this.max,
    required this.color,
    this.label,
    this.height = 10,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Text(
              label!,
              style: const TextStyle(fontSize: 12, color: GameColors.textDim),
            ),
          ),
        ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: height,
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            color: color,
          ),
        ),
      ],
    );
  }
}

class RarityChip extends StatelessWidget {
  final Rarity rarity;
  const RarityChip(this.rarity, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: rarity.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: rarity.color.withValues(alpha: 0.6)),
      ),
      child: Text(
        rarity.label,
        style: TextStyle(fontSize: 11, color: rarity.color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class ElementChips extends StatelessWidget {
  final List<Elemento> elements;
  const ElementChips(this.elements, {super.key});

  @override
  Widget build(BuildContext context) {
    if (elements.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      children: [
        for (final e in elements)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(e.icon, size: 14, color: e.color),
              const SizedBox(width: 2),
              Text(e.label, style: TextStyle(fontSize: 12, color: e.color)),
            ],
          ),
      ],
    );
  }
}

/// Monete in oro, argento e rame (stessa valuta del copilota).
class CoinsText extends StatelessWidget {
  final int copper;
  final double fontSize;
  const CoinsText(this.copper, {super.key, this.fontSize = 14});

  @override
  Widget build(BuildContext context) {
    final c = CurrencyDisplay.fromCopper(copper);
    Widget coin(int n, Color color, String unit) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, size: fontSize * 0.75, color: color),
            const SizedBox(width: 3),
            Text('$n $unit', style: TextStyle(fontSize: fontSize)),
          ],
        );
    final parts = <Widget>[
      if (c.gold > 0) coin(c.gold, GameColors.gold, 'oro'),
      if (c.silver > 0) coin(c.silver, GameColors.silver, 'arg'),
      if (c.copper > 0 || (c.gold == 0 && c.silver == 0))
        coin(c.copper, GameColors.copper, 'rame'),
    ];
    return Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: parts);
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

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: const TextStyle(
                fontSize: 12,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w700,
                color: GameColors.gold,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Riga di un materiale con icona di categoria e colore di rarità.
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
    return ListTile(
      dense: true,
      onTap: onTap,
      leading: GameArt(
        asset: 'assets/game/materials/${m.id}.png',
        fallbackIcon: m.category.icon,
        color: m.rarity.color,
        size: 36,
        radius: 8,
      ),
      title: Text(m.name),
      subtitle: Text(
        '${m.category.label} · ${m.rarity.label}${m.element != null ? ' · ${m.element!.label}' : ''}',
        style: TextStyle(fontSize: 12, color: m.rarity.color),
      ),
      trailing: trailing ?? Text('x$count', style: const TextStyle(fontSize: 15)),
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
    if (materials.isEmpty) {
      return Text(emptyText, style: const TextStyle(color: GameColors.textDim));
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final e in materials.entries)
          if (materialById(e.key) != null)
            Chip(
              visualDensity: VisualDensity.compact,
              avatar: Icon(materialById(e.key)!.category.icon,
                  size: 16, color: materialById(e.key)!.rarity.color),
              label: Text('${materialById(e.key)!.name} x${e.value}'),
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
    return ListTile(
      onTap: onTap,
      leading: GameArt(
        asset: 'assets/game/items/${item.templateId}.png',
        fallbackIcon: item.kind.icon,
        color: item.rarity.color,
        size: 42,
        radius: 10,
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              item.stackable && item.quantity > 1
                  ? '${item.name} x${item.quantity}'
                  : item.name,
              style: TextStyle(color: item.rarity.color, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (item.template.unique) ...[
            const SizedBox(width: 6),
            Tooltip(
              message: 'Oggetto unico',
              child: Icon(Icons.star, size: 16, color: item.rarity.color),
            ),
          ],
          if (equipped) ...[
            const SizedBox(width: 6),
            const Icon(Icons.check_circle, size: 16, color: GameColors.gold),
          ],
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.summary, style: const TextStyle(fontSize: 12)),
          if (item.elements.isNotEmpty) ElementChips(item.elements),
        ],
      ),
      trailing: trailing ?? RarityChip(item.rarity),
    );
  }
}
