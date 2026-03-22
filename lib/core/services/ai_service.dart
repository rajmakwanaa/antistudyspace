import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

class AiService {
  static final AiService _instance = AiService._internal();
  factory AiService() => _instance;
  AiService._internal();

  GenerativeModel? _model;
  ChatSession? _chatSession;

  bool get isInitialized => _model != null && _chatSession != null;

  void initialize() {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty || apiKey == "your_api_key_here") {
      debugPrint("Warning: GEMINI_API_KEY not found in .env or is a placeholder.");
      return;
    }

    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: apiKey,
      systemInstruction: Content.system("You are a friendly, concise, and motivating AI Study Coach for a Gen-Z high school/college student. Provide practical study tips, help them focus, and use modern slang but keep it helpful and non-cringy. Keep responses under 3 sentences unless specifically asked for details."),
    );

    _chatSession = _model!.startChat();
  }

  Future<String> sendMessage(String message) async {
    if (!isInitialized) {
      // Fallback for when API key lacks setup
      await Future.delayed(const Duration(seconds: 1));
      return "I'm offline! Please add a valid Gemini API Key to your `.env` file to chat with me. (Hint: get yours at [Google AI Studio](https://aistudio.google.com/app/apikey)!)";
    }

    try {
      final response = await _chatSession!.sendMessage(Content.text(message));
      return response.text ?? "Sorry, I couldn't process that. Try again.";
    } catch (e) {
      debugPrint("Gemini Error: $e");
      return "Oops! I encountered an error connecting to my brain. Please try again.";
    }
  }
}
