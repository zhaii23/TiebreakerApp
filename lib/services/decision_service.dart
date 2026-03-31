import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/decision_result.dart';
import 'package:flutter/foundation.dart';

class DecisionService extends ChangeNotifier {
  DecisionResult? currentResult;
  bool isLoading = false;
  String? errorMessage;


  final String _apiKey = '';

  Future<void> analyzeDecision(String decisionPrompt) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {

      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);

      final prompt = '''
You are an expert decision-making assistant. The user is trying to make a decision "$decisionPrompt".
Please provide exactly 3 sections of markdown using these specific headers:

### Pros and Cons
Provide a detailed pros and cons list.

### Comparison Table
If applicable, provide a markdown comparison table comparing the main alternatives.

### SWOT Analysis
Provide a SWOT (Strengths, Weaknesses, Opportunities, Threats) Analysis for the decision.

Ensure the markdown is well-formatted and easy to read. Do not include extra text outside of the headers.
''';

      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';

      if (text.isEmpty) {
        throw Exception("The AI returned an empty response.");
      }

      currentResult = _parseResponse(text, decisionPrompt);
    } catch (e) {
      errorMessage = 'Failed to analyze: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  DecisionResult _parseResponse(String text, String decision) {

    final parts = text.split('###');

    String pros = "No Pros/Cons found";
    String table = "No Table found";
    String swot = "No SWOT found";

    if (parts.length > 1) pros = parts[1].replaceFirst('Pros and Cons', '').trim();
    if (parts.length > 2) table = parts[2].replaceFirst('Comparison Table', '').trim();
    if (parts.length > 3) swot = parts[3].replaceFirst('SWOT Analysis', '').trim();

    return DecisionResult(
      decision: decision,
      prosAndCons: pros,
      comparisonTable: table,
      swotAnalysis: swot,
    );
  }
}