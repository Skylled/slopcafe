// SPDX-FileCopyrightText: 2026 Skylled / Kyle Bradshaw
// SPDX-License-Identifier: Apache-2.0

/// Making other people's text safe to print on a terminal.
///
/// Titles, snippets, notes and diffs are written by whoever holds a key (or by
/// a document's own script). Printed raw, an escape sequence in them can move
/// the cursor, rewrite earlier lines or set the window title, and a bidi
/// override can make a line read differently from what it says.
///
/// Such characters are replaced by a visible `<U+001B>` marker rather than
/// dropped: the terminal never receives them, and the reader still learns that
/// something was there. Pipes and `-o` files get the exact bytes, and JSON
/// carries the exact text with such characters escaped (`Output.encodeJson`).
library;

/// C0 controls except tab and newline, DEL and C1 controls, and the bidi
/// embeddings, overrides and isolates. Zero-width joiners and the plain
/// directional marks stay: emoji and right-to-left prose need them.
final _unsafe = RegExp(
  r'[\u0000-\u0008\u000b-\u001f\u007f-\u009f\u202a-\u202e\u2066-\u2069]',
);

/// [_unsafe] plus everything else that renders as nothing. For review output
/// (`diff`), where an invisible change has to be visible.
final _invisible = RegExp(
  r'[\u0000-\u0008\u000b-\u001f\u007f-\u009f\u00ad\u034f\u061c\u115f\u1160'
  r'\u180b-\u180e\u200b-\u200f\u2028-\u202e\u2060-\u206f\u3164\ufe00-\ufe0e'
  r'\ufeff\uffa0\ufff9-\ufffb\u{e0000}-\u{e0fff}]',
  unicode: true,
);

/// [text] with every terminal-affecting character drawn as a `<U+XXXX>` marker.
/// [showInvisible] also marks zero-width and other blank-rendering characters.
String terminalSafe(String text, {bool showInvisible = false}) =>
    text.replaceAllMapped(showInvisible ? _invisible : _unsafe, (m) {
      final code = m[0]!.runes.single.toRadixString(16).toUpperCase();
      return '<U+${code.padLeft(4, '0')}>';
    });
