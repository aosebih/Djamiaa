import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/student_model.dart';

class PdfHelper {
  static Future<void> generateStudentsPdf(List<Student> students, String title) async {
    final pdf = pw.Document();
    
    // Load Arabic font that supports RTL and Arabic characters properly
    final fontData = await PdfGoogleFonts.cairoRegular();
    final fontBoldData = await PdfGoogleFonts.cairoBold();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(
          base: fontData,
          bold: fontBoldData,
        ),
        textDirection: pw.TextDirection.rtl,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('جمعية العلماء المسلمين الجزائريين', style: pw.TextStyle(fontSize: 12)),
                pw.Text(title, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['الرقم', 'اسم الطالب', 'رقم التسجيل', 'المستوى', 'الأجزاء'],
            data: List.generate(students.length, (index) {
              final s = students[index];
              return [
                '${index + 1}',
                s.fullName,
                s.registrationNumber,
                s.level,
                '${s.juzCompleted}',
              ];
            }),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellAlignment: pw.Alignment.centerRight,
            columnWidths: {
              0: const pw.FixedColumnWidth(30),
              1: const pw.FlexColumnWidth(3),
              2: const pw.FlexColumnWidth(2),
              3: const pw.FlexColumnWidth(2),
              4: const pw.FixedColumnWidth(40),
            },
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'قائمة_الطلاب.pdf',
    );
  }
}
