import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/activos/colmena_model.dart';

/// AF-190 (2b, 18/12/2026): hoja de etiquetas para las colmenas.
///
/// Hoja A4 con 24 etiquetas (3 columnas x 8 filas, el formato común de
/// etiquetas autoadhesivas). Cada una lleva el QR, el número grande
/// ("MONTE-07"), el apiario y un renglón para escribir el RENAPA.
/// Es un número de Agro Fields: no es oficial.
///
/// El QR guarda un texto simple que la cámara del celular puede leer:
/// `Agro Fields · Colmena MONTE-07 · id:ID`. Más adelante, el
/// lector de la app usa el id para abrir la ficha de esa colmena.
String textoQrColmena(Colmena c) =>
    'Agro Fields · Colmena ${c.codigo} · id:${c.colmenaId}';

Future<Uint8List> hojaEtiquetasColmenas({
  required List<Colmena> colmenas,
  required String nombreApiario,
  String? renapa,
}) async {
  final doc = pw.Document(
    title: 'Etiquetas de colmenas',
    author: 'Agro Fields',
  );

  const columnas = 3;
  const filas = 8;
  const porHoja = columnas * filas;
  final margen = 8 * PdfPageFormat.mm;

  for (var inicio = 0; inicio < colmenas.length; inicio += porHoja) {
    final tanda = colmenas.sublist(
        inicio,
        inicio + porHoja > colmenas.length
            ? colmenas.length
            : inicio + porHoja);
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(margen),
        // Medidas fijas: cada etiqueta ocupa 1/3 del ancho y 1/8 del alto.
        build: (context) {
          final ancho = (PdfPageFormat.a4.width - 2 * margen) / columnas;
          final alto = (PdfPageFormat.a4.height - 2 * margen) / filas;
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              for (var f = 0; f * columnas < tanda.length; f++)
                pw.Row(
                  children: [
                    for (var k = f * columnas;
                        k < tanda.length && k < (f + 1) * columnas;
                        k++)
                      pw.SizedBox(
                        width: ancho,
                        height: alto,
                        child: _etiqueta(tanda[k],
                            nombreApiario: nombreApiario, renapa: renapa),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
  return doc.save();
}

pw.Widget _etiqueta(Colmena c,
    {required String nombreApiario, String? renapa}) {
  return pw.Container(
    margin: const pw.EdgeInsets.all(3),
    padding: const pw.EdgeInsets.all(5),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: PdfColors.grey600, width: 0.5),
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
    ),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.BarcodeWidget(
          barcode: pw.Barcode.qrCode(),
          data: textoQrColmena(c),
          width: 22 * PdfPageFormat.mm,
          height: 22 * PdfPageFormat.mm,
        ),
        pw.SizedBox(width: 5),
        pw.Expanded(
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                c.codigo,
                style: pw.TextStyle(
                    fontSize: 15, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 2),
              pw.Text(nombreApiario,
                  style: const pw.TextStyle(fontSize: 8), maxLines: 1),
              pw.SizedBox(height: 3),
              pw.Text(
                renapa == null || renapa.isEmpty
                    ? 'RENAPA: ____________'
                    : 'RENAPA: $renapa',
                style: const pw.TextStyle(fontSize: 7),
              ),
              pw.SizedBox(height: 3),
              pw.Text('Agro Fields · no oficial',
                  style: const pw.TextStyle(
                      fontSize: 6, color: PdfColors.grey700)),
            ],
          ),
        ),
      ],
    ),
  );
}
