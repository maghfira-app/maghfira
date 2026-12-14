import 'package:flutter/material.dart';

import '../../core/arabic.dart';
import '../../data/app_data.dart';
import '../theme.dart';

/// قائمة اختيار القارئ — واحدة لكل الشاشات، وفيها بحث.
Future<int?> showReciterPicker(BuildContext context) {
  return showDialog<int>(
    context: context,
    builder: (_) => const _ReciterDialog(),
  );
}

class _ReciterDialog extends StatefulWidget {
  const _ReciterDialog();

  @override
  State<_ReciterDialog> createState() => _ReciterDialogState();
}

class _ReciterDialogState extends State<_ReciterDialog> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final muted = AppTheme.muted(context);
    final list = AppData.instance.reciters
        .where((r) =>
            _q.isEmpty ||
            normalizeArabic(r.name).contains(normalizeArabic(_q)))
        .toList();
    return SimpleDialog(
      title: const Text('اختر القارئ',
          style: TextStyle(fontFamily: AppFonts.display, fontSize: 15)),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
          child: TextField(
            textAlign: TextAlign.right,
            onChanged: (v) => setState(() => _q = v.trim()),
            style: const TextStyle(fontFamily: AppFonts.ui, fontSize: 13),
            decoration: InputDecoration(
              isDense: true,
              hintText: 'ابحث باسم القارئ',
              hintStyle: TextStyle(fontFamily: AppFonts.ui, color: muted),
              prefixIcon: Icon(Icons.search, size: 18, color: muted),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        SizedBox(
          width: 300,
          height: 340,
          child: list.isEmpty
              ? Center(
                  child: Text('مفيش قارئ بالاسم ده',
                      style: TextStyle(
                          fontFamily: AppFonts.ui, fontSize: 12, color: muted)),
                )
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final r = list[i];
                    return SimpleDialogOption(
                      onPressed: () => Navigator.pop(context, r.id),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.name,
                              style: const TextStyle(
                                  fontFamily: AppFonts.display, fontSize: 13)),
                          Text(r.style,
                              style:
                                  TextStyle(fontSize: 10, color: muted)),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
