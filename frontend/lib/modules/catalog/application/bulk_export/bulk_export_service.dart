import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:frontend/modules/catalog/application/item/item_read_model.dart';

enum BulkExportFormat {
  csv('csv', 'CSV'),
  json('json', 'JSON');

  const BulkExportFormat(this.extension, this.label);

  final String extension;
  final String label;
}

const bulkExportHeaders = [
  'title',
  'creator',
  'publisher',
  'category',
  'format',
  'tags',
  'topic',
  'year',
  'description',
  'language',
  'imageUrl',
  'completed',
  'reference',
];

final _exportCsv = Csv(addBom: true);

/// Builds the export bytes in the same column layout the bulk importer
/// reads, so an exported file can be re-imported without remapping.
Uint8List buildBulkExportCsvBytes(List<ItemReadModel> items) {
  final rows = <List<dynamic>>[
    bulkExportHeaders,
    for (final item in items)
      [
        item.title,
        item.creator.join(', '),
        item.publisher,
        item.category,
        item.format.join(', '),
        item.tags.join(', '),
        item.topic,
        item.year > 0 ? item.year : '',
        item.description,
        item.language.join(', '),
        item.imageUrl,
        item.completed ? 'true' : 'false',
        item.reference,
      ],
  ];
  return Uint8List.fromList(utf8.encode(_exportCsv.encode(rows)));
}

const _exportJson = JsonEncoder.withIndent('  ');

/// Builds the export as a pretty-printed JSON array, one object per item,
/// using the same fields as the CSV export but with native JSON types:
/// lists stay arrays, `year` is a number (or null when unset) and
/// `completed` is a boolean.
Uint8List buildBulkExportJsonBytes(List<ItemReadModel> items) {
  final data = [
    for (final item in items)
      {
        'title': item.title,
        'creator': item.creator,
        'publisher': item.publisher,
        'category': item.category,
        'format': item.format,
        'tags': item.tags,
        'topic': item.topic,
        'year': item.year > 0 ? item.year : null,
        'description': item.description,
        'language': item.language,
        'imageUrl': item.imageUrl,
        'completed': item.completed,
        'reference': item.reference,
      },
  ];
  return Uint8List.fromList(utf8.encode(_exportJson.convert(data)));
}

String buildBulkExportFileName(
  String scope, {
  BulkExportFormat format = BulkExportFormat.csv,
}) {
  final slug = scope
      .toLowerCase()
      .trim()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final now = DateTime.now();
  final stamp =
      '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';
  return 'vaniabase-$slug-$stamp.${format.extension}';
}

/// Opens a save dialog (or triggers a browser download on web) with the
/// items encoded in [format]. Returns whether the file was actually written.
Future<bool> exportItemsToFile(
  List<ItemReadModel> items, {
  required String scope,
  BulkExportFormat format = BulkExportFormat.csv,
}) async {
  final bytes = switch (format) {
    BulkExportFormat.csv => buildBulkExportCsvBytes(items),
    BulkExportFormat.json => buildBulkExportJsonBytes(items),
  };
  final savedPath = await FilePicker.platform.saveFile(
    dialogTitle: 'Export collection',
    fileName: buildBulkExportFileName(scope, format: format),
    type: FileType.custom,
    allowedExtensions: [format.extension],
    bytes: bytes,
  );
  return savedPath != null || kIsWeb;
}
