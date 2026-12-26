import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/entities/prayer_query.dart';
import '../../domain/entities/ramadan_timetable.dart';
import '../pages/explore_common.dart';

// Picked to sit on the ivory, olive and gold of the background artwork.
final _olive = PdfColor.fromHex('#2F5238');
final _gold = PdfColor.fromHex('#A67C2E');
final _ink = PdfColor.fromHex('#2B2A22');
final _stripe = PdfColor.fromHex('#F6EBD3');
final _highlight = PdfColor.fromHex('#E9EBD6');
final _line = PdfColor.fromHex('#DCC38C');

/// The whole month as an A4 calendar on the Islamic frame artwork.
Future<Uint8List> ramadanPdf(RamadanTimetable t, PrayerQuery query) async {
  Future<pw.Font> font(String name) async =>
      pw.Font.ttf(await rootBundle.load('assets/fonts/$name.ttf'));
  final regular = await font('Amiri-Regular');
  final bold = await font('Amiri-Bold');
  final display = await font('CinzelDecorative-Bold');
  final art = await rootBundle.load('assets/backgrouds/pdf_background.jpg');
  final background = pw.MemoryImage(art.buffer.asUint8List());
  final loc = query.location;

  final doc = pw.Document(title: 'Ramadan ${t.hijriYear} AH');
  doc.addPage(
    pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        // Keeps everything inside the frame, clear of lanterns and leaves.
        margin: const pw.EdgeInsets.fromLTRB(91, 62, 91, 46),
        theme: pw.ThemeData.withFont(base: regular, bold: bold),
        buildBackground: (_) => pw.FullPage(
          ignoreMargins: true,
          child: pw.Image(background, fit: pw.BoxFit.fill),
        ),
      ),
      build: (_) => [
        pw.Center(
          child: pw.Text(
            'رمضان كريم',
            textDirection: pw.TextDirection.rtl,
            style: pw.TextStyle(font: bold, fontSize: 25, color: _gold),
          ),
        ),
        pw.Center(
          // The display font's digits read like letters, so the year is Amiri.
          child: pw.RichText(
            text: pw.TextSpan(
              style: pw.TextStyle(font: display, fontSize: 23, color: _olive),
              children: [
                const pw.TextSpan(text: 'Ramadan '),
                pw.TextSpan(
                  text: '${t.hijriYear} AH',
                  style: pw.TextStyle(font: bold, fontSize: 25),
                ),
              ],
            ),
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Center(
          child: pw.Text(
            '${shortDate(t.start)} - ${shortDate(t.end)} '
            '${DateTime.tryParse(t.start)?.year ?? ''}  |  '
            '${t.totalDays} days',
            style: pw.TextStyle(font: bold, fontSize: 11, color: _ink),
          ),
        ),
        pw.Center(
          child: pw.Text(
            '${loc.name} (${loc.lat}, ${loc.lng})  |  ${query.method}, '
            '${query.madhab}',
            style: pw.TextStyle(fontSize: 8.5, color: _gold),
          ),
        ),
        pw.SizedBox(height: 9),
        _table(t, bold),
        pw.SizedBox(height: 6),
        pw.Center(
          child: pw.Text(
            'Times are in ${loc.timezone}. Dates follow Umm al-Qura and may '
            'differ from local moon sighting.',
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(fontSize: 7.5, color: _olive),
          ),
        ),
      ],
    ),
  );
  return doc.save();
}

pw.Widget _table(RamadanTimetable t, pw.Font bold) {
  const headers = [
    'Roza',
    'Date',
    'Day',
    'Suhoor',
    'Sunrise',
    'Dhuhr',
    'Asr',
    'Iftar',
    'Isha',
  ];
  // Suhoor and Iftar are what people look up, so their columns stand out.
  bool isKey(int column) => column == 3 || column == 7;
  pw.Widget cell(
    String text,
    int column, {
    bool header = false,
    PdfColor? fill,
  }) => pw.Container(
    color: header ? (isKey(column) ? _gold : _olive) : fill,
    alignment: pw.Alignment.center,
    padding: const pw.EdgeInsets.symmetric(vertical: 1.7),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        font: header || isKey(column) ? bold : null,
        fontSize: 8.4,
        color: header ? PdfColors.white : (isKey(column) ? _olive : _ink),
      ),
    ),
  );
  return pw.Table(
    border: pw.TableBorder.all(color: _line, width: 0.5),
    columnWidths: const {
      0: pw.FlexColumnWidth(0.8),
      1: pw.FlexColumnWidth(1),
      2: pw.FlexColumnWidth(0.75),
    },
    defaultColumnWidth: const pw.FlexColumnWidth(1.2),
    children: [
      pw.TableRow(
        repeat: true,
        children: [
          for (final (i, h) in headers.indexed) cell(h, i, header: true),
        ],
      ),
      for (final (row, d) in t.days.indexed)
        pw.TableRow(
          children: [
            for (final (i, value) in [
              '${d.day}',
              shortDate(d.date),
              weekdayName(d.date),
              for (final time in [
                d.suhoorEnds,
                d.sunrise,
                d.dhuhr,
                d.asr,
                d.iftar,
                d.isha,
              ])
                format12Hour(time),
            ].indexed)
              cell(
                value,
                i,
                fill: isKey(i) ? _highlight : (row.isOdd ? _stripe : null),
              ),
          ],
        ),
    ],
  );
}
