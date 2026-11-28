import 'package:flutter/material.dart';

/// Palette unica del gioco: 32 colori (Endesga 32).
/// Ogni colore dell'interfaccia, delle icone e degli sprite viene da qui.
class Px {
  Px._();

  static const ink = Color(0xFF181425); // contorni, fondo più scuro
  static const night = Color(0xFF262B44); // pannelli
  static const slate = Color(0xFF3A4466); // pannelli chiari, pulsanti secondari
  static const steel = Color(0xFF5A6988); // bordi
  static const mist = Color(0xFF8B9BB4); // testo secondario
  static const silver = Color(0xFFC0CBDC);
  static const white = Color(0xFFFFFFFF);
  static const parch = Color(0xFFEAD4AA); // testo principale
  static const sand = Color(0xFFE4A672);
  static const gold = Color(0xFFFEAE34); // accento
  static const yellow = Color(0xFFFEE761);
  static const orange = Color(0xFFF77622); // pulsante principale
  static const rust = Color(0xFFBE4A2F);
  static const ochre = Color(0xFFD77643);
  static const red = Color(0xFFE43B44); // Vita
  static const crimson = Color(0xFFA22633);
  static const salmon = Color(0xFFF6757A);
  static const green = Color(0xFF63C74D);
  static const forest = Color(0xFF3E8948);
  static const pine = Color(0xFF265C42);
  static const teal = Color(0xFF193C3E);
  static const blue = Color(0xFF0099DB); // esperienza
  static const navy = Color(0xFF124E89);
  static const cyan = Color(0xFF2CE8F5);
  static const brown = Color(0xFF733E39);
  static const darkBrown = Color(0xFF3E2731);
  static const tan = Color(0xFFB86F50);
  static const clay = Color(0xFFC28569);
  static const peach = Color(0xFFE8B796);
  static const purple = Color(0xFF68386C);
  static const pink = Color(0xFFB55088);

  /// Lettere usate nelle griglie delle icone e degli sprite.
  static const Map<String, Color> key = {
    'k': ink,
    'n': night,
    's': slate,
    't': steel,
    'm': mist,
    'v': silver,
    'w': white,
    'p': parch,
    'a': sand,
    'g': gold,
    'y': yellow,
    'o': orange,
    'R': rust,
    'd': ochre,
    'r': red,
    'c': crimson,
    'S': salmon,
    'G': green,
    'f': forest,
    'F': pine,
    'b': blue,
    'B': navy,
    'C': cyan,
    'h': brown,
    'H': darkBrown,
    'T': tan,
    'l': clay,
    'e': peach,
    'u': purple,
    'P': pink,
  };

  // Font
  static const fontTitle = 'PressStart';
  static const fontBody = 'VT323';

  /// Titoli e pulsanti (font a blocchi). Le misure sono piccole perché
  /// l'app ingrandisce tutto il testo per il font dei paragrafi.
  static TextStyle title(double size, {Color color = parch, bool shadow = false}) => TextStyle(
        fontFamily: fontTitle,
        fontSize: size,
        color: color,
        height: 1.5,
        shadows: shadow ? const [Shadow(color: ink, offset: Offset(2, 2))] : null,
      );

  static TextStyle body(double size, {Color color = parch}) =>
      TextStyle(fontFamily: fontBody, fontSize: size, color: color, height: 1.1);
}
