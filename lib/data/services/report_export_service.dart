import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Pure-Dart offline CSV and PDF 1.4 report generator.
/// Saves generated reports to the local application documents/exports directory.
class ReportExportService {
  ReportExportService._();

  static Future<Directory> _getExportDir() async {
    final docDir = await getApplicationDocumentsDirectory();
    final exportDir = Directory(p.join(docDir.path, 'exports'));
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }
    return exportDir;
  }

  static String _escapeCsv(String val) {
    if (val.contains(',') || val.contains('"') || val.contains('\n')) {
      return '"${val.replaceAll('"', '""')}"';
    }
    return val;
  }

  static Future<String> exportCsv({
    required String fileNamePrefix,
    required List<String> headers,
    required List<List<String>> rows,
  }) async {
    final dir = await _getExportDir();
    final ts = DateTime.now().millisecondsSinceEpoch;
    final filePath = p.join(dir.path, '${fileNamePrefix}_$ts.csv');

    final buffer = StringBuffer();
    buffer.writeln(headers.map(_escapeCsv).join(','));
    for (final row in rows) {
      buffer.writeln(row.map(_escapeCsv).join(','));
    }

    await File(filePath).writeAsString(buffer.toString(), flush: true);
    return filePath;
  }

  static String _escapePdfText(String text) {
    final normalized = text
        .replaceAll('€', 'EUR ')
        .replaceAll('£', 'GBP ')
        .replaceAll('₹', 'INR ')
        .replaceAll('¥', 'JPY ')
        .replaceAll('—', '-')
        .replaceAll('–', '-')
        .replaceAll('→', '->')
        .replaceAll('•', '-');
    return normalized
        .replaceAll(r'\', r'\\')
        .replaceAll('(', r'\(')
        .replaceAll(')', r'\)')
        .replaceAll(RegExp(r'[^\x20-\x7E]'), ' ');
  }

  /// Generates a valid single-or-multi-page PDF 1.4 document locally without external packages.
  static Future<String> exportPdf({
    required String fileNamePrefix,
    required String title,
    required List<String> lines,
  }) async {
    final dir = await _getExportDir();
    final ts = DateTime.now().millisecondsSinceEpoch;
    final filePath = p.join(dir.path, '${fileNamePrefix}_$ts.pdf');

    const firstPageMaxLines = 44;
    const subsequentPageMaxLines = 48;
    final pages = <List<String>>[];
    if (lines.isEmpty) {
      pages.add(const []);
    } else {
      var idx = 0;
      pages.add(lines.sublist(0, lines.length < firstPageMaxLines ? lines.length : firstPageMaxLines));
      idx = pages.first.length;
      while (idx < lines.length) {
        final end = (idx + subsequentPageMaxLines) < lines.length
            ? idx + subsequentPageMaxLines
            : lines.length;
        pages.add(lines.sublist(idx, end));
        idx = end;
      }
    }

    // Object numbering:
    // 1: Catalog, 2: Pages, 3: Font
    // For page pIdx: pageObj = 4 + pIdx*2, contentObj = 5 + pIdx*2
    final pageIds = <int>[];
    final pageObjects = <String>[];
    for (int pIdx = 0; pIdx < pages.length; pIdx++) {
      final pageObjId = 4 + pIdx * 2;
      final contentObjId = pageObjId + 1;
      pageIds.add(pageObjId);

      final contentLines = <String>['BT'];
      if (pIdx == 0) {
        contentLines.add('/F1 14 Tf');
        contentLines.add('50 760 Td');
        contentLines.add('(${_escapePdfText(title)}) Tj');
        contentLines.add('/F1 10 Tf');
        contentLines.add('0 -22 Td');
      } else {
        contentLines.add('/F1 9 Tf');
        contentLines.add('50 760 Td');
        contentLines.add('(${_escapePdfText('$title (Page ${pIdx + 1}/${pages.length})')}) Tj');
        contentLines.add('/F1 10 Tf');
        contentLines.add('0 -20 Td');
      }

      for (final rawLine in pages[pIdx]) {
        contentLines.add('(${_escapePdfText(rawLine)}) Tj');
        contentLines.add('0 -14 Td');
      }
      contentLines.add('ET');

      final streamData = contentLines.join('\n');
      final streamLen = utf8.encode(streamData).length;
      pageObjects.add(
        '$pageObjId 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents $contentObjId 0 R /Resources << /Font << /F1 3 0 R >> >> >>\nendobj\n',
      );
      pageObjects.add(
        '$contentObjId 0 obj\n<< /Length $streamLen >>\nstream\n$streamData\nendstream\nendobj\n',
      );
    }

    final kidsRef = pageIds.map((id) => '$id 0 R').join(' ');
    final objects = <String>[
      '1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n',
      '2 0 obj\n<< /Type /Pages /Kids [$kidsRef] /Count ${pageIds.length} >>\nendobj\n',
      '3 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n',
      ...pageObjects,
    ];

    final pdfBytes = <int>[];
    final header = utf8.encode('%PDF-1.4\n');
    pdfBytes.addAll(header);
    final offsets = <int>[0];
    for (final obj in objects) {
      offsets.add(pdfBytes.length);
      pdfBytes.addAll(utf8.encode(obj));
    }
    final xrefPos = pdfBytes.length;
    final xref = StringBuffer('xref\n0 ${objects.length + 1}\n');
    xref.write('0000000000 65535 f \n');
    for (int i = 1; i <= objects.length; i++) {
      xref.write('${offsets[i].toString().padLeft(10, '0')} 00000 n \n');
    }
    xref.write('trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n$xrefPos\n%%EOF');
    pdfBytes.addAll(utf8.encode(xref.toString()));

    await File(filePath).writeAsBytes(pdfBytes, flush: true);
    return filePath;
  }
}
