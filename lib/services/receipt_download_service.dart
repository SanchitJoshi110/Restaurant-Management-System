import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

import '../core/network/api_client.dart';

class ReceiptDownloadService {
  static Future<void> downloadAndOpenThermalReceipt({
    required int docId,
    String? fileNameHint,
  }) async {
    final response = await ApiClient.dio.get<List<int>>(
      "reports/generate_thermal.php",
      queryParameters: {"DocId": docId},
      options: Options(responseType: ResponseType.bytes),
    );

    final bytes = response.data;

    if (bytes == null || bytes.isEmpty) {
      throw Exception("Receipt could not be generated");
    }

    await openPdfBytes(
      bytes: bytes,
      fileNameHint: fileNameHint ?? "Bill_$docId",
    );
  }

  /// Saves already-generated PDF bytes to a local file and opens it with
  /// the device's default PDF viewer. Used instead of the OS print dialog
  /// (Printing.layoutPdf) because on Windows the "Print to PDF" virtual
  /// printer does not reliably honour a custom 80mm page size - it falls
  /// back to A4. Saving the PDF (which already has the correct thermal
  /// page size embedded) and opening it lets the PDF viewer print/save it
  /// at the correct size, the same way the server-generated receipt does.
  ///
  /// On web there is no filesystem/"default app" to save-and-open with, so
  /// this instead hands the bytes to Printing.layoutPdf(), which opens the
  /// browser's native print dialog directly.
  static Future<void> openPdfBytes({
    required List<int> bytes,
    required String fileNameHint,
  }) async {
    if (bytes.isEmpty) {
      throw Exception("Receipt could not be generated");
    }

    if (kIsWeb) {
      await Printing.layoutPdf(
        onLayout: (_) async => Uint8List.fromList(bytes),
        name: fileNameHint,
      );
      return;
    }

    final safeName =
        fileNameHint.replaceAll(RegExp(r'[\\/:*?"<>|]'), "_");

    final dir = await getTemporaryDirectory();
    final file = File("${dir.path}/$safeName.pdf");

    await file.writeAsBytes(bytes, flush: true);

    await OpenFilex.open(file.path);
  }
}
