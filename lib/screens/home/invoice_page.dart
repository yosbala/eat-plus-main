import 'dart:typed_data';
import 'package:eat_plus/l10n/app_localizations.dart';
import 'package:eat_plus/network/api_service.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class InvoicePage extends StatelessWidget {
  final int saleId;

  const InvoicePage({super.key, required this.saleId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final api = ApiService();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.invoice),
      ),
      body: FutureBuilder<Uint8List?>(
        future: api.getSalesInvoice(saleId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(l10n.failedLoadInvoice));
          }

          final data = snapshot.data;

          if (data == null || data.isEmpty) {
            return Center(child: Text(l10n.noInvoiceAvailable));
          }

          return SfPdfViewer.memory(data);
        },
      ),
    );
  }
}