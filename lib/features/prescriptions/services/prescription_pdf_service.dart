import 'dart:convert';
import 'dart:typed_data';

import '../../auth/presentation/controllers/auth_controller.dart';
import '../data/models/prescription_model.dart';
import 'pdf_downloader.dart';

/// Pure-Dart standard PDF generator service for Arunivo Digital Prescriptions.
///
/// Complies with %PDF-1.4 specification without requiring external packages.
/// Generates an A4 medical prescription document with full doctor credentials,
/// patient vitals, symptoms, structured medications, advice, and digital verification seal.
class PrescriptionPdfService {
  /// Generates valid PDF bytes for the given [prescription].
  static Uint8List generatePdfBytes(PrescriptionModel prescription) {
    final buffer = StringBuffer();
    final offsets = <int>[];

    void write(String s) => buffer.write(s);
    int currentOffset() => utf8.encode(buffer.toString()).length;

    write('%PDF-1.4\n');
    write('%âãÏÓ\n'); // Binary marker for robust PDF reader detection

    // Object 1: Catalog
    offsets.add(currentOffset());
    write('1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n');

    // Object 2: Pages
    offsets.add(currentOffset());
    write('2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n');

    // Page dimensions: Standard A4 in points (595.28 x 841.89)
    const pageWidth = 595.28;
    const pageHeight = 841.89;

    // Content stream assembly
    final contentBuffer = StringBuffer();
    void writeContent(String cmd) => contentBuffer.write('$cmd\n');

    String escapePdf(String text) {
      return text
          .replaceAll('\\', '\\\\')
          .replaceAll('(', '\\(')
          .replaceAll(')', '\\)')
          .replaceAll('\r', '')
          .replaceAll('\n', ' ');
    }

    void drawText(String text, double x, double y, String font, double size, [double r = 0.08, double g = 0.12, double b = 0.20]) {
      writeContent('BT');
      writeContent('/$font $size Tf');
      writeContent('$r $g $b rg');
      writeContent('$x $y Td');
      writeContent('(${escapePdf(text)}) Tj');
      writeContent('ET');
    }

    void drawLine(double x1, double y1, double x2, double y2, [double r = 0.85, double g = 0.88, double b = 0.92, double width = 1.0]) {
      writeContent('$r $g $b RG');
      writeContent('$width w');
      writeContent('$x1 $y1 m');
      writeContent('$x2 $y2 l');
      writeContent('S');
    }

    void drawRect(double x, double y, double w, double h, [double r = 0.96, double g = 0.97, double b = 0.99, bool fill = true, bool stroke = true]) {
      writeContent('$r $g $b rg');
      writeContent('0.85 0.88 0.92 RG');
      writeContent('1 w');
      writeContent('$x $y $w $h re');
      if (fill && stroke) {
        writeContent('B');
      } else if (fill) {
        writeContent('f');
      } else {
        writeContent('S');
      }
    }

    // 1. Decorative Header Background (Navy-to-White gradient banner area)
    drawRect(36, pageHeight - 110, pageWidth - 72, 80, 0.97, 0.98, 1.0, true, true);

    // Arunivo Branding Left
    drawText('ARUNIVO HEALTHCARE', 50, pageHeight - 54, 'F2', 15, 0.05, 0.43, 0.99); // Primary Blue
    drawText('VERIFIED DIGITAL PRESCRIPTION', 50, pageHeight - 68, 'F2', 8.5, 0.08, 0.12, 0.25);
    drawText('Government & BMDC Certified Healthcare Platform • Nationwide Bangladesh', 50, pageHeight - 80, 'F1', 7.5, 0.40, 0.45, 0.52);

    // Doctor Credentials Right
    drawText(prescription.doctorName, 330, pageHeight - 52, 'F2', 12.5, 0.08, 0.12, 0.25);
    drawText(prescription.doctorDesignation, 330, pageHeight - 65, 'F1', 8, 0.20, 0.25, 0.35);
    drawText('${prescription.doctorSpecialty} • ${prescription.doctorBmdc}', 330, pageHeight - 78, 'F2', 8, 0.05, 0.43, 0.99);
    drawText(prescription.doctorHospital, 330, pageHeight - 90, 'F1', 7.5, 0.40, 0.45, 0.52);

    // Header divider line
    drawLine(36, pageHeight - 118, pageWidth - 36, pageHeight - 118, 0.05, 0.43, 0.99, 1.5);

    // 2. Patient & Vitals Information Strip
    double currentY = pageHeight - 132;
    drawRect(36, currentY - 56, pageWidth - 72, 60, 0.96, 0.97, 0.99, true, true);

    // Row 1: Patient Name, Age, Gender, Date, Reference Number
    final resolvedPatientName = (prescription.patientName.isNotEmpty &&
            prescription.patientName != 'Patient Guest')
        ? prescription.patientName
        : (AuthController.instance.currentUser?.fullName.isNotEmpty == true
            ? AuthController.instance.currentUser!.fullName
            : prescription.patientName);
    drawText('Patient Name:', 48, currentY - 14, 'F1', 8.5, 0.40, 0.45, 0.52);
    drawText('$resolvedPatientName (${prescription.patientAge}, ${prescription.patientGender})', 112, currentY - 14, 'F2', 9, 0.08, 0.12, 0.25);

    drawText('Date:', 330, currentY - 14, 'F1', 8.5, 0.40, 0.45, 0.52);
    final dt = prescription.prescriptionDate;
    final dateStr = '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    drawText(dateStr, 360, currentY - 14, 'F2', 9, 0.08, 0.12, 0.25);

    drawText('Prescription ID:', 430, currentY - 14, 'F1', 8.5, 0.40, 0.45, 0.52);
    drawText(prescription.referenceNumber, 502, currentY - 14, 'F2', 8.5, 0.05, 0.43, 0.99);

    // Row 2: Symptoms
    drawText('Symptoms:', 48, currentY - 30, 'F1', 8.5, 0.40, 0.45, 0.52);
    drawText(prescription.patientSymptoms, 112, currentY - 30, 'F1', 8.5, 0.15, 0.20, 0.28);

    // Row 3: Vitals
    if (prescription.patientVitals != null) {
      drawText('Vitals Record:', 48, currentY - 46, 'F1', 8.5, 0.40, 0.45, 0.52);
      drawText(prescription.patientVitals!, 112, currentY - 46, 'F2', 8.5, 0.05, 0.60, 0.45);
    }

    currentY -= 76;

    // 3. Clinical Impression Box
    drawText('CLINICAL IMPRESSION / DIAGNOSIS', 48, currentY, 'F2', 9, 0.08, 0.12, 0.25);
    currentY -= 14;
    drawText(prescription.clinicalImpression, 48, currentY, 'F1', 8.5, 0.20, 0.25, 0.35);

    currentY -= 22;
    drawLine(36, currentY, pageWidth - 36, currentY, 0.88, 0.90, 0.94, 0.75);
    currentY -= 18;

    // 4. Rx Symbol & Medicines Section
    drawText('Rx', 46, currentY, 'F2', 20, 0.05, 0.43, 0.99);
    drawText('MEDICATIONS & SCHEDULE', 76, currentY + 3, 'F2', 10, 0.08, 0.12, 0.25);
    drawText('(Follow prescribed timings carefully)', 230, currentY + 3, 'F1', 8, 0.45, 0.50, 0.58);

    currentY -= 18;

    // Table Header
    drawRect(46, currentY - 14, pageWidth - 92, 18, 0.92, 0.94, 0.98, true, false);
    drawText('#', 54, currentY - 10, 'F2', 8, 0.20, 0.25, 0.35);
    drawText('Medicine & Dosage', 76, currentY - 10, 'F2', 8, 0.20, 0.25, 0.35);
    drawText('Frequency / Timing', 270, currentY - 10, 'F2', 8, 0.20, 0.25, 0.35);
    drawText('Duration', 430, currentY - 10, 'F2', 8, 0.20, 0.25, 0.35);

    currentY -= 20;

    for (int i = 0; i < prescription.medications.length; i++) {
      final med = prescription.medications[i];
      final itemY = currentY;

      drawText('${i + 1}', 54, itemY - 10, 'F2', 8.5, 0.05, 0.43, 0.99);
      drawText('${med.medicineName} (${med.dosageForm})', 76, itemY - 10, 'F2', 9, 0.08, 0.12, 0.25);
      drawText(med.instructions, 270, itemY - 10, 'F1', 8.5, 0.15, 0.20, 0.28);
      drawText(med.duration, 430, itemY - 10, 'F2', 8.5, 0.05, 0.43, 0.99);

      if (med.note != null && med.note!.isNotEmpty) {
        drawText('Note: ${med.note!}', 76, itemY - 22, 'F1', 7.5, 0.45, 0.50, 0.58);
        currentY -= 30;
      } else {
        currentY -= 20;
      }

      drawLine(46, currentY + 6, pageWidth - 46, currentY + 6, 0.92, 0.94, 0.96, 0.5);
    }

    currentY -= 12;

    // 5. Clinical Advice & Guidelines
    drawText('CLINICAL ADVICE & LIFESTYLE GUIDELINES', 48, currentY, 'F2', 9, 0.08, 0.12, 0.25);
    currentY -= 14;

    for (final advice in prescription.clinicalAdvice) {
      drawText('• $advice', 54, currentY, 'F1', 8.5, 0.20, 0.25, 0.35);
      currentY -= 13;
    }

    currentY -= 10;

    // 6. Next Follow-up Highlight Box
    drawRect(46, currentY - 18, pageWidth - 92, 24, 0.96, 0.99, 0.96, true, true);
    drawText('Next Follow-up:', 58, currentY - 12, 'F2', 8.5, 0.05, 0.55, 0.35);
    drawText(prescription.nextFollowUp ?? prescription.followUpNote, 140, currentY - 12, 'F1', 8.5, 0.10, 0.25, 0.18);

    // 7. Footer & Digital Signature Stamp Area
    const footerY = 60.0;
    drawLine(36, footerY + 54, pageWidth - 36, footerY + 54, 0.85, 0.88, 0.92, 1.0);

    // Left Footer
    drawText('Digitally Certified & Timestamped', 48, footerY + 40, 'F2', 7.5, 0.05, 0.43, 0.99);
    drawText('Generated via Arunivo Verified Telehealth Bangladesh • Ref: ${prescription.referenceNumber}', 48, footerY + 28, 'F1', 7.0, 0.45, 0.50, 0.58);
    drawText('Valid for all authorized pharmacies across Bangladesh • Non-clinical demo sandbox', 48, footerY + 16, 'F1', 6.5, 0.60, 0.64, 0.70);

    // Right Doctor Signature Stamp
    drawRect(pageWidth - 210, footerY + 8, 160, 40, 0.98, 0.99, 1.0, true, true);
    drawText('Digitally Signed by:', pageWidth - 200, footerY + 38, 'F1', 7, 0.40, 0.45, 0.52);
    drawText(prescription.doctorName, pageWidth - 200, footerY + 26, 'F2', 8.5, 0.05, 0.43, 0.99);
    drawText('Verified BMDC • ${prescription.doctorBmdc}', pageWidth - 200, footerY + 15, 'F1', 7, 0.20, 0.25, 0.35);

    final contentStr = contentBuffer.toString();
    final contentLength = utf8.encode(contentStr).length;

    // Object 4: Content Stream
    offsets.add(currentOffset());
    write('4 0 obj\n<< /Length $contentLength >>\nstream\n$contentStr\nendstream\nendobj\n');

    // Object 5: Font F1 (Helvetica Normal)
    offsets.add(currentOffset());
    write('5 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n');

    // Object 6: Font F2 (Helvetica Bold)
    offsets.add(currentOffset());
    write('6 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>\nendobj\n');

    // Object 3: Page Definition (references fonts and stream)
    offsets.insert(2, currentOffset()); // insert at index 2 for Object 3
    write('3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 $pageWidth $pageHeight] /Contents 4 0 R /Resources << /Font << /F1 5 0 R /F2 6 0 R >> >> >>\nendobj\n');

    // Cross-Reference Table
    final startXref = currentOffset();
    write('xref\n0 7\n');
    write('0000000000 65535 f \n');
    for (int i = 0; i < 6; i++) {
      final off = offsets[i].toString().padLeft(10, '0');
      write('$off 00000 n \n');
    }

    // Trailer
    write('trailer\n<< /Size 7 /Root 1 0 R >>\n');
    write('startxref\n$startXref\n%%EOF\n');

    return Uint8List.fromList(utf8.encode(buffer.toString()));
  }

  /// Generates the PDF bytes and triggers platform download with user feedback.
  static void downloadPrescription(PrescriptionModel prescription) {
    final bytes = generatePdfBytes(prescription);
    final filename = 'Arunivo_Prescription_${prescription.referenceNumber}.pdf';
    downloadPrescriptionPdf(bytes, filename);
  }
}
