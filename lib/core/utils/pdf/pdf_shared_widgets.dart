import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../strings/app_strings.dart';

class PdfSharedWidgets {
  PdfSharedWidgets._();

  static final PdfColor maroon = PdfColor.fromHex('#6E0D17');
  static final PdfColor green = PdfColor.fromHex('#137333');
  static final PdfColor red = PdfColor.fromHex('#C5221F');

  /// Pads [items] with nulls up to [minRows] so printed tables keep a
  /// consistent minimum height.
  static List<T?> padRows<T>(List<T> items, int minRows) {
    return <T?>[
      ...items,
      if (items.length < minRows)
        ...List<T?>.filled(minRows - items.length, null),
    ];
  }

  /// Full black border used by table headers.
  static pw.TableBorder outlinedTableBorder() {
    return pw.TableBorder.all(color: PdfColors.black, width: 0.9);
  }

  /// Cell grid border for data tables (open-top so header rows connect).
  static const pw.TableBorder dataTableBorder = pw.TableBorder(
    left: pw.BorderSide(color: PdfColors.black, width: 0.9),
    right: pw.BorderSide(color: PdfColors.black, width: 0.9),
    bottom: pw.BorderSide(color: PdfColors.black, width: 0.9),
    horizontalInside: pw.BorderSide(color: PdfColors.black, width: 0.9),
    verticalInside: pw.BorderSide(color: PdfColors.black, width: 0.9),
  );

  /// Border for stacked form tables without a top edge.
  static const pw.TableBorder openTopTableBorder = pw.TableBorder(
    left: pw.BorderSide(color: PdfColors.black, width: 0.9),
    right: pw.BorderSide(color: PdfColors.black, width: 0.9),
    bottom: pw.BorderSide(color: PdfColors.black, width: 0.9),
    verticalInside: pw.BorderSide(color: PdfColors.black, width: 0.9),
  );

  /// Box decoration for stacked form boxes.
  static pw.BoxDecoration stackedBoxDecoration({bool topBorder = false}) {
    return pw.BoxDecoration(
      border: pw.Border(
        top: topBorder
            ? const pw.BorderSide(color: PdfColors.black, width: 0.9)
            : pw.BorderSide.none,
        left: const pw.BorderSide(color: PdfColors.black, width: 0.9),
        right: const pw.BorderSide(color: PdfColors.black, width: 0.9),
        bottom: const pw.BorderSide(color: PdfColors.black, width: 0.9),
      ),
    );
  }

  /// Official form header followed by a centered underlined maroon title and
  /// extra form-specific content.
  static pw.Widget buildFormHeading({
    required String formCode,
    required String dated,
    required String retention,
    required String title,
    double titleFontSize = 15,
    Uint8List? logoBytes,
    required List<pw.Widget> children,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        buildOfficialFormHeader(
          formCode: formCode,
          dated: dated,
          retention: retention,
          logoBytes: logoBytes,
        ),
        pw.SizedBox(height: 8),
        formTitle(title, fontSize: titleFontSize),
        pw.SizedBox(height: 8),
        ...children,
      ],
    );
  }

  /// Centered underlined maroon form title.
  static pw.Widget formTitle(String title, {double fontSize = 15}) {
    return pw.Center(
      child: pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: fontSize,
          fontWeight: pw.FontWeight.bold,
          decoration: pw.TextDecoration.underline,
          color: maroon,
        ),
      ),
    );
  }

  /// Centered header cell used by printed tables.
  static pw.Widget tableHeaderCell(
    String text, {
    double fontSize = 9.5,
    double horizontalPadding = 6,
  }) {
    return pw.Container(
      height: 36,
      padding: pw.EdgeInsets.symmetric(horizontal: horizontalPadding),
      alignment: pw.Alignment.center,
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: fontSize,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.black,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  /// Body cell used by printed tables.
  static pw.Widget tableDataCell(
    String text, {
    pw.TextAlign align = pw.TextAlign.right,
    double fontSize = 9,
    double horizontalPadding = 6,
    double verticalPadding = 5,
  }) {
    return pw.Container(
      constraints: const pw.BoxConstraints(minHeight: 24),
      padding: pw.EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      alignment: align == pw.TextAlign.center
          ? pw.Alignment.center
          : pw.Alignment.centerRight,
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: fontSize, color: PdfColors.black),
        textAlign: align,
      ),
    );
  }

  /// Two-level column header: a titled cell over split sub-cells.
  static pw.Widget splitTableHeaderCell({
    required String title,
    required List<pw.Widget> cells,
    double titleFontSize = 9,
    double subHeaderHeight = 18,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Container(
          height: subHeaderHeight,
          alignment: pw.Alignment.center,
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(color: PdfColors.black, width: 0.9),
            ),
          ),
          child: pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: titleFontSize,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.black,
            ),
          ),
        ),
        pw.Table(
          border: const pw.TableBorder(
            verticalInside: pw.BorderSide(color: PdfColors.black, width: 0.9),
          ),
          columnWidths: {
            for (var i = 0; i < cells.length; i++)
              i: const pw.FlexColumnWidth(1),
          },
          children: [
            pw.TableRow(
              children: [
                for (final cell in cells)
                  pw.Container(
                    height: subHeaderHeight,
                    alignment: pw.Alignment.center,
                    child: cell,
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget buildOfficialFormHeader({
    required String formCode,
    required String dated,
    required String retention,
    Uint8List? logoBytes,
  }) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.black, width: 1),
      columnWidths: const {
        0: pw.FlexColumnWidth(2),
        1: pw.FlexColumnWidth(3),
        2: pw.FlexColumnWidth(4),
      },
      children: [
        pw.TableRow(
          children: [
            _buildLogoCell(logoBytes),
            _buildFormCodeCell(
              formCode: formCode,
              dated: dated,
              retention: retention,
            ),
            _buildCompanyCell(),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildLogoCell(Uint8List? logoBytes) {
    if (logoBytes != null) {
      return pw.Container(
        height: 56,
        padding: const pw.EdgeInsets.all(5),
        alignment: pw.Alignment.center,
        child: pw.Image(pw.MemoryImage(logoBytes), fit: pw.BoxFit.contain),
      );
    }

    return pw.Container(
      height: 56,
      padding: const pw.EdgeInsets.all(6),
      alignment: pw.Alignment.center,
      child: pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.Container(
            width: 38,
            height: 22,
            alignment: pw.Alignment.center,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: maroon, width: 1.5),
            ),
            child: pw.Text(
              'GIZA',
              style: pw.TextStyle(
                fontSize: 10.5,
                fontWeight: pw.FontWeight.bold,
                color: maroon,
              ),
              textDirection: pw.TextDirection.ltr,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            'SPINNING & WEAVING',
            style: const pw.TextStyle(fontSize: 5.5, color: PdfColors.black),
            textDirection: pw.TextDirection.ltr,
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFormCodeCell({
    required String formCode,
    required String dated,
    required String retention,
  }) {
    return pw.SizedBox(
      height: 56,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(
            height: 28,
            alignment: pw.Alignment.center,
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                bottom: pw.BorderSide(color: PdfColors.black, width: 1),
              ),
            ),
            child: pw.Text(
              formCode,
              style: pw.TextStyle(
                fontSize: 10.5,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.black,
              ),
              textDirection: pw.TextDirection.ltr,
            ),
          ),
          pw.Table(
            border: const pw.TableBorder(
              verticalInside: pw.BorderSide(color: PdfColors.black, width: 1),
            ),
            columnWidths: const {
              0: pw.FlexColumnWidth(2),
              1: pw.FlexColumnWidth(1),
            },
            children: [
              pw.TableRow(
                children: [
                  pw.Container(
                    height: 27,
                    alignment: pw.Alignment.center,
                    padding: const pw.EdgeInsets.symmetric(horizontal: 4),
                    child: pw.Text(
                      dated,
                      style: const pw.TextStyle(
                        fontSize: 8.5,
                        color: PdfColors.black,
                      ),
                      textDirection: pw.TextDirection.ltr,
                    ),
                  ),
                  pw.Container(
                    height: 27,
                    alignment: pw.Alignment.center,
                    padding: const pw.EdgeInsets.symmetric(horizontal: 4),
                    child: pw.Text(
                      retention,
                      style: const pw.TextStyle(
                        fontSize: 8.5,
                        color: PdfColors.black,
                      ),
                      textDirection: pw.TextDirection.ltr,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildCompanyCell() {
    return pw.Container(
      height: 56,
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      alignment: pw.Alignment.center,
      child: pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.Text(
            AppStrings.companyBranch,
            style: pw.TextStyle(
              fontSize: 10.5,
              fontWeight: pw.FontWeight.bold,
              color: maroon,
            ),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            AppStrings.integratedSystems,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.black,
            ),
            textAlign: pw.TextAlign.center,
          ),
        ],
      ),
    );
  }

  static pw.Widget checkMarkPainter({PdfColor? color}) {
    final stroke = color ?? green;
    return pw.CustomPaint(
      size: const PdfPoint(9, 9),
      painter: (canvas, size) {
        canvas
          ..setStrokeColor(stroke)
          ..setLineWidth(1.5)
          ..moveTo(1.5, size.y * 0.45)
          ..lineTo(size.x * 0.42, 1.5)
          ..lineTo(size.x - 1, size.y - 1.5)
          ..strokePath();
      },
    );
  }

  static pw.Widget crossMarkPainter({PdfColor? color}) {
    final stroke = color ?? red;
    return pw.CustomPaint(
      size: const PdfPoint(8, 8),
      painter: (canvas, size) {
        canvas
          ..setStrokeColor(stroke)
          ..setLineWidth(1.5)
          ..moveTo(1.5, 1.5)
          ..lineTo(size.x - 1.5, size.y - 1.5)
          ..moveTo(size.x - 1.5, 1.5)
          ..lineTo(1.5, size.y - 1.5)
          ..strokePath();
      },
    );
  }
}
