import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Renvoie le premier code lu.
class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  bool _lu = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Scanner')),
        body: MobileScanner(
          onDetect: (capture) {
            for (final b in capture.barcodes) {
              final code = b.rawValue;
              if (!_lu && code != null && code.isNotEmpty) {
                _lu = true;
                Navigator.pop(context, code);
              }
            }
          },
        ),
      );
}
