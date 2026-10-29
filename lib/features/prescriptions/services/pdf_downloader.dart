import 'pdf_downloader_stub.dart'
    if (dart.library.html) 'pdf_downloader_web.dart';

/// Triggers platform-aware download of generated PDF file.
void downloadPrescriptionPdf(List<int> bytes, String filename) {
  downloadPdfFile(bytes, filename);
}
