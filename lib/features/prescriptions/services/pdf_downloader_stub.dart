/// Fallback stub for PDF downloading in VM, native, and unit testing environments.
void downloadPdfFile(List<int> bytes, String filename) {
  // Handled cleanly without requiring browser DOM APIs during testing or non-web execution.
}
