import 'dart:convert';
import 'dart:io';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'models/parsed_receipt.dart';

class ReceiptParserService {
  static final _receiptSchema = Schema.object(
    properties: {
      'merchant': Schema.string(description: "Store or restaurant name"),
      'amount': Schema.string(description: 'final amount including tax'),
      'date': Schema.string(description: "Transaction date in yyyy-MM-dd format"),
      'time': Schema.string(description: 'Transaction time in hh:mm 24 hour format'),
      'category': Schema.enumString(
        enumValues: ['food & dining', 'Groceries', 'Transport', 'Shopping', 'Bills'],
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

  Future<ParsedReceipt> scanAndParse(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    String rawText;

    final recognizeText = await textRecognizer.processImage(inputImage);
    rawText = recognizeText.text;
    await textRecognizer.close();

    if (rawText.trim().isEmpty) {
      throw Exception('No readable text found on the receipt.');
    }

    final prompt = '''
Extract the expense details from this raw receipt OCR text.
If the year is missing, assume ${DateTime.now().year}.
Ignore subtotals and return only the final grand total paid.
    
Receipt Text:
$rawText
''';

    final response = await _model.generateContent([Content.text(prompt)]);
    final jsonText = response.text;

    if (jsonText == null) {
      throw Exception('Empty response from Gemini.');
    }

    return ParsedReceipt.fromJson(jsonDecode(jsonText) as Map<String, dynamic>);

  }
}