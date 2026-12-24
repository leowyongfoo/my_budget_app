import 'dart:convert';
import 'dart:io';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'models/category_enum.dart';
import 'models/parsed_receipt.dart';

class ReceiptParserService {
  static final _receiptSchema = Schema.object(
    properties: {
      'merchant': Schema.string(description: "Store or restaurant name"),
      'amount': Schema.string(description: 'final amount including tax'),
      'date': Schema.string(description: "Transaction date in yyyy-MM-dd format"),
      'time': Schema.string(description: 'Transaction time in hh:mm 24 hour format'),
      'day': Schema.string(description: 'Transaction date weekday in number'),
      'category': Schema.enumString(
        enumValues: CategoryEnum.values.map((e) => e.name).toList(),
        description: 'Best matching expenses category',
      ),
    },
  );

  final _model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-3.5-flash-lite',
    generationConfig: GenerationConfig(
      responseMimeType: 'application/json',
      responseSchema: _receiptSchema,
    ),
  );

  Future<String> scanReceiptText(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

    final recognizeText = await textRecognizer.processImage(inputImage);
    await textRecognizer.close();
    final cleanText = extractReceiptKeyLines(recognizeText);
    return cleanText;
  }

  Future<ParsedReceipt> scanAndParse(File imageFile) async {
    String receiptText = await scanReceiptText(imageFile);

    if (receiptText.trim().isEmpty) {
      throw Exception('No readable text found on the receipt.');
    }

    final prompt = '''
Extract the expense details from this raw receipt OCR text.
If the year is missing, assume ${DateTime.now().year}.
Ignore subtotals and return only the final grand total paid.
    
Receipt Text:
$receiptText
''';

    final response = await _model.generateContent([Content.text(prompt)]);
    final jsonText = response.text;

    if (jsonText == null) {
      throw Exception('Empty response from Gemini.');
    }

    return ParsedReceipt.fromJson(jsonDecode(jsonText) as Map<String, dynamic>);

  }

  String extractReceiptKeyLines(RecognizedText recognizedText) {
    final allLines = <TextLine>[
      for (final block in recognizedText.blocks) ...block.lines,
    ];
    if (allLines.isEmpty) return '';

    // Sort top-to-bottom, group same-Y rows, sort left-to-right
    allLines.sort((a, b) => a.boundingBox.top.compareTo(b.boundingBox.top));
    final rows = <List<TextLine>>[];
    const double rowThreshold = 20.0;

    for (final line in allLines) {
      if (rows.isEmpty ||
          (line.boundingBox.top - rows.last.first.boundingBox.top).abs() >
              rowThreshold) {
        rows.add([line]);
      } else {
        rows.last.add(line);
      }
    }

    final lines = rows.map((row) {
      row.sort((a, b) => a.boundingBox.left.compareTo(b.boundingBox.left));
      return row.map((l) => l.text.trim()).join(' ').trim();
    }).where((l) => l.isNotEmpty).toList();

    final dateRegex = RegExp(r'\b\d{1,2}[/\-.]\d{1,2}[/\-.]\d{2,4}\b');
    final totalRegex = RegExp(
      r'\b(total|subtotal|sub-total|grand\s+total|rounding|amount\s+due|net|sst|gst)\b',
      caseSensitive: false,
    );

    final kept = <String>{};

    // Top 3 lines for merchant name
    kept.addAll(lines.take(3));

    // Only date and total-related lines from the rest of the receipt
    for (final line in lines.skip(3)) {
      if (dateRegex.hasMatch(line) || totalRegex.hasMatch(line)) {
        kept.add(line);
      }
    }

    return kept.join('\n');
  }

}