  import 'package:flutter/material.dart';
  import 'package:mobile_scanner/mobile_scanner.dart';
  import 'dart:io';

  class QrScannerPage extends StatefulWidget {
    const QrScannerPage({super.key});

    @override
    State<QrScannerPage> createState() => _QrScannerPageState();
  }

  class _QrScannerPageState extends State<QrScannerPage> {
    bool _hasScanned = false;

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('QR Scanner'),
        ),

        body: Center(
          child: SizedBox(
            width: 280,
            height: 280,
          
            child: MobileScanner(
              onDetect: (capture){
               
                if (_hasScanned) return;// Prevent multiple scans
                final barcodes = capture.barcodes;
                

                if (barcodes.isNotEmpty) {
                  final barcode = barcodes.first;
                  final String? code = barcode.rawValue;
                  

                  if (code != null && code.isNotEmpty) {
                    final parsedAddress = InternetAddress.tryParse(code.trim());
                    

                    if (parsedAddress != null && parsedAddress.type == InternetAddressType.IPv4) {
                      _hasScanned = true; 

                      Navigator.pop(context, code);
                      print('Barcode found! $code');
                    }
                  }
                }
              },
            ),
          ),
        ),
      );
    }
  }