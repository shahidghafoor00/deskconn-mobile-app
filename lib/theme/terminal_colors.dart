import 'package:flutter/material.dart';

/// The terminal's colours. The terminal stays dark in both app themes, as terminals usually do, so
/// these have one value each; change them here and every terminal screen follows.
class DeskconnTerminal {
  const DeskconnTerminal._();

  static const background = Color(0xFF000000);
  static const bar = Color(0xFF0F141C);
  static const surface = Color(0xFF1A212C);
  static const border = Color(0xFF2A3341);
  static const text = Color(0xFFE5E7EB);
  static const muted = Color(0xFF8B95A5);

  /// Links, the active tab, selection handles and spinners.
  static const accent = Color(0xFF4285F4);
  static const selection = Color(0x664285F4);

  /// Text and icons straight on [background], from strongest to faintest.
  static const foreground = Color(0xFFFFFFFF);
  static const foregroundSoft = Color(0xB3FFFFFF);
  static const foregroundMuted = Color(0x8AFFFFFF);
  static const outline = Color(0x61FFFFFF);
  static const placeholder = Color(0x3DFFFFFF);

  static const error = Color(0xFFFF5252);

  /// The close badge on a tab preview, and its shadow.
  static const closeBadge = Color(0xFF3A4352);
  static const shadow = Color(0x8A000000);

  /// Keys of the extra-keys toolbar: a held modifier (active) or a plain key (idle).
  static const keyActive = Color(0xFFFFFFFF);
  static const keyActivePressed = Color(0xFFCCCCCC);
  static const keyIdle = Color(0xDD000000);
  static const keyIdlePressed = Color(0xFFBABABA);
  static const keyTextActive = Color(0xFF000000);
  static const keyTextIdle = Color(0xFFFFFFFF);
}
