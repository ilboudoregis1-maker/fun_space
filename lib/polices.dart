import 'package:flutter/material.dart';
import 'commun.dart';

const _noms = ['Normal', 'Gras', 'Italique', 'Machine'];
const _bases = [
  null,
  [0x1D5D4, 0x1D5EE, 0x1D7EC],
  [0x1D608, 0x1D622, 0],
  [0x1D670, 0x1D68A, 0x1D7F6],
];

String styliser(String s, int k) {
  final b = _bases[k];
  if (b == null) return s;
  return String.fromCharCodes(s.runes.map((c) {
    if (c >= 65 && c <= 90) return b[0] + c - 65;
    if (c >= 97 && c <= 122) return b[1] + c - 97;
    if (c >= 48 && c <= 57 && b[2] != 0) return b[2] + c - 48;
    return c;
  }));
}

Future<void> saisirPublication(BuildContext context, void Function(String) ok) async {
  var s = '';
  var k = 0;
  await showDialog(
      context: context,
      builder: (d) => StatefulBuilder(
          builder: (_, maj) => AlertDialog(
                  title: Text(t('Nouvelle publication', 'New post')),
                  content: SingleChildScrollView(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                    TextField(autofocus: true, minLines: 2, maxLines: 5, onChanged: (v) => maj(() => s = v)),
                    const SizedBox(height: 8),
                    Wrap(spacing: 6, children: [
                      for (var i = 0; i < _noms.length; i++) ChoiceChip(label: Text(_noms[i]), selected: k == i, onSelected: (_) => maj(() => k = i)),
                    ]),
                    if (s.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text(styliser(s, k), style: TextStyle(fontSize: 16, color: Theme.of(d).colorScheme.onSurface))),
                  ])),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(d), child: Text(t('Annuler', 'Cancel'))),
                    FilledButton(
                        onPressed: () {
                          if (s.trim().isNotEmpty) ok(styliser(s.trim(), k));
                          Navigator.pop(d);
                        },
                        child: const Text('OK')),
                  ])));
}
