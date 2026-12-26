part of '../colors.dart';

/// The brand hue: a deep teal, the colour of the dukan side.
abstract final class _Brand {
  static const Color s50 = Color(0xFFE3F1EF);
  static const Color s300 = Color(0xFF6CC4B8);
  static const Color s500 = Color(0xFF0E7C6F);
  static const Color s600 = Color(0xFF0B6358);
  static const Color s900 = Color(0xFF12332F);
}

/// Brown eggshell, the colour of the farm side.
abstract final class _Shell {
  static const Color s50 = Color(0xFFFAEDE2);
  static const Color s300 = Color(0xFFE5A671);
  static const Color s600 = Color(0xFF96501F);
  static const Color s900 = Color(0xFF3A2414);
}

/// What the painted eggs are made of.
abstract final class _Egg {
  static const Color hen = Color(0xFFE0A878);
  static const Color duck = Color(0xFFBFDCD9);
  static const Color other = Color(0xFFEDE3CF);
  static const Color yolk = Color(0xFFF7B52C);
  static const Color speckle = Color(0xFF8B6F4E);
}

/// WhatsApp's green, darkened until white text on it is easy to read.
abstract final class _WhatsApp {
  static const Color s50 = Color(0xFFE2F5E9);
  static const Color s300 = Color(0xFF63D68B);
  static const Color s600 = Color(0xFF14803F);
  static const Color s900 = Color(0xFF12301D);
}

/// The gray ramp both modes are built from.
abstract final class _Neutral {
  static const Color s0 = Color(0xFFFFFFFF);
  static const Color s100 = Color(0xFFF1F3F5);
  static const Color s200 = Color(0xFFE1E5E9);
  static const Color s300 = Color(0xFFDEE2E6);
  static const Color s400 = Color(0xFFADB5BD);
  static const Color s600 = Color(0xFF5C6670);
  static const Color s700 = Color(0xFF495057);
  static const Color s800 = Color(0xFF343A40);
  static const Color s900 = Color(0xFF212529);
  static const Color s950 = Color(0xFF16181B);
}

/// Success. The strong shades are dark enough to read as text.
abstract final class _Green {
  static const Color s50 = Color(0xFFE8F6EA);
  static const Color s300 = Color(0xFF7BD88F);
  static const Color s600 = Color(0xFF217A34);
  static const Color s900 = Color(0xFF132A1B);
}

/// Warning.
abstract final class _Amber {
  static const Color s50 = Color(0xFFFFF4D6);
  static const Color s300 = Color(0xFFF7C948);
  static const Color s700 = Color(0xFF8A5A00);
  static const Color s900 = Color(0xFF2E2510);
}

/// Danger.
abstract final class _Red {
  static const Color s50 = Color(0xFFFFEDED);
  static const Color s300 = Color(0xFFFF9C9C);
  static const Color s600 = Color(0xFFC22A2A);
  static const Color s900 = Color(0xFF2C1517);
}

/// Information.
abstract final class _Blue {
  static const Color s50 = Color(0xFFE7F5FF);
  static const Color s300 = Color(0xFF74C0FC);
  static const Color s600 = Color(0xFF1971C2);
  static const Color s900 = Color(0xFF11293C);
}
