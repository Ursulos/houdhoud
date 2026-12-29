import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef Article = ({String nom, int quantite, int prix, int remise});

Future<void> partagerRecu(
    List<Article> articles, String paiement, DateTime date) async {
  final total = articles.fold<int>(0, (s, a) => s + a.prix * a.quantite - a.remise);
  final prefs = SharedPreferencesAsync();
  var nomCommerce = await prefs.getString('commerce_nom') ?? '';
  if (nomCommerce.isEmpty) nomCommerce = 'Mon commerce';
  final contacts = [
    await prefs.getString('commerce_telephone') ?? '',
    await prefs.getString('commerce_adresse') ?? '',
  ].where((t) => t.isNotEmpty).toList();
  String deux(int n) => '$n'.padLeft(2, '0');
  final doc = pw.Document()
    ..addPage(pw.Page(
      pageFormat: PdfPageFormat.roll80,
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Text(nomCommerce,
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          for (final c in contacts) pw.Text(c),
          pw.Text('${deux(date.day)}/${deux(date.month)}/${date.year} '
              '${deux(date.hour)}:${deux(date.minute)}'),
          pw.Divider(),
          for (final a in articles) ...[
            pw.Row(children: [
              pw.Expanded(child: pw.Text('${a.quantite} x ${a.nom}')),
              pw.Text('${a.quantite * a.prix} Ar'),
            ]),
            if (a.remise != 0) pw.Text('  Prix de gros : -${a.remise} Ar'),
          ],
          pw.Divider(),
          pw.Text('Total : $total Ar',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text('Paiement : $paiement'),
        ],
      ),
    ));
  await Printing.sharePdf(bytes: await doc.save(), filename: 'recu.pdf');
}
