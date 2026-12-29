import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'format.dart';

/// Asks for a number with the keyboard, for whoever finds it quicker than
/// − and +. Null when it was left as it was.
Future<double?> typeNumber(
  BuildContext context, {
  required String label,
  required String text,
  String unit = '',
  bool decimal = false,
}) async {
  final controller = TextEditingController(text: text);
  controller.selection = TextSelection(baseOffset: 0, extentOffset: text.length);
  final typed = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(label),
      content: TextField(
        key: const Key('number.typed'),
        controller: controller,
        autofocus: true,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(decimal ? '[0-9.,]' : '[0-9]'))],
        decoration: InputDecoration(suffixText: unit),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
        TextButton(
          key: const Key('number.typedOk'),
          onPressed: () => Navigator.pop(context, controller.text),
          child: Text(context.l10n.ok),
        ),
      ],
    ),
  );
  // The dialog still shows it while it closes.
  Timer(const Duration(seconds: 1), controller.dispose);
  return double.tryParse((typed ?? '').replaceAll(',', '.'));
}
