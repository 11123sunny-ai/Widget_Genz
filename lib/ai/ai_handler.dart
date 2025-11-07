import 'dart:convert';
import 'dart:developer' as developer;
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/material.dart';
import 'package:myapp/widgets/widget_models.dart';

class AIHandler {
  String? lastResponseText; // 👈 add this line

  // Initialize Gemini 1.5 Flash model
  final model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-2.5-flash',
    generationConfig: GenerationConfig(temperature: 0.2, maxOutputTokens: 500),
  );

  /// Generates a WidgetModel from a natural language prompt
  Future<WidgetModel?> generateWidget(String prompt) async {
    final logName = 'AIHandler.generateWidget';
    developer.log('Prompt: "$prompt"', name: logName);

    try {
      print("📩 Sending to Gemini: $prompt");

      // Call Gemini model
      final response = await model.generateContent([Content.text(prompt)]);

      // Print raw response for debugging
      print("🧠 GEMINI raw response: ${response.toString()}");

      // Extract text safely
      final rawText = _extractTextFromResponse(response).trim();

      print("✅ GEMINI extracted text:\n$rawText");

      if (rawText.isEmpty) {
        developer.log('Empty response from Gemini', name: logName);
        return null;
      }
      lastResponseText = rawText;

      // Parse JSON into WidgetModel
      return _parseResponseToWidgetModel(rawText);
    } catch (e, s) {
      developer.log('Gemini API Error', name: logName, error: e, stackTrace: s);
      print("❌ Gemini error: $e");
      return null;
    }
  }

  /// Extract JSON-like text from the Gemini response
  String _extractTextFromResponse(dynamic resp) {
    if (resp == null) return '';

    try {
      // If the SDK exposes .text directly (usually the case)
      final text = (resp as dynamic).text;
      if (text != null && text is String && text.trim().isNotEmpty) {
        return text.trim();
      }
    } catch (_) {}

    try {
      // Try accessing candidates
      final candidates = (resp as dynamic).candidates;
      if (candidates != null && candidates is Iterable) {
        final buffer = StringBuffer();
        for (final c in candidates) {
          try {
            final ct = (c as dynamic).text ?? c.toString();
            if (ct != null) buffer.writeln(ct.toString());
          } catch (_) {}
        }
        return buffer.toString().trim();
      }
    } catch (_) {}

    // Fallback: just print everything
    return resp.toString();
  }

  /// Parses Gemini's JSON response into a WidgetModel
  WidgetModel? _parseResponseToWidgetModel(String rawText) {
    try {
      final jsonString = _extractJsonFromText(rawText);
      if (jsonString == null) return null;

      final Map<String, dynamic> json = jsonDecode(jsonString);
      final String? type = json['type'] as String?;
      final Map<String, dynamic>? props =
          json['properties'] as Map<String, dynamic>?;

      if (type == null || props == null) return null;

      return _createWidgetModel(type, props);
    } catch (e, s) {
      developer.log('Parse Error', name: 'AIHandler', error: e, stackTrace: s);
      print("❌ JSON Parse error: $e");
      return null;
    }
  }

  /// Extract JSON block from AI response (handles code blocks or text noise)
  String? _extractJsonFromText(String text) {
    final jsonRegex = RegExp(r'\{.*\}', dotAll: true);
    final match = jsonRegex.firstMatch(text);
    return match?.group(0);
  }

  /// Factory: Create correct WidgetModel based on type
  WidgetModel _createWidgetModel(String type, Map<String, dynamic> props) {
    switch (type) {
      case 'ElevatedButton':
        final model = ElevatedButtonModel();
        _applyCommonButtonProps(model, props);
        if (props['elevation'] != null) {
          model.elevation = double.tryParse(props['elevation'].toString()) ?? 6;
        }
        return model;

      default:
        developer.log('Unsupported widget type: $type', name: 'AIHandler');
        return ElevatedButtonModel()..label = 'Unsupported Widget';
    }
  }

  /// Shared button properties
  void _applyCommonButtonProps(dynamic model, Map<String, dynamic> props) {
    if (model is ButtonModelBase) {
      model.label = props['label']?.toString() ?? 'Button';
      model.backgroundColor = _parseColor(props['backgroundColor']);
      model.foregroundColor = _parseColor(props['foregroundColor']);
      model.icon = _parseIcon(props['icon']);
      model.borderRadius =
          double.tryParse(props['borderRadius']?.toString() ?? '8') ?? 8;
      model.padding = _parseEdgeInsets(props['padding']);
    }
  }

  /// Helper: Parse color string → Color
  Color? _parseColor(dynamic value) {
    if (value == null) return null;
    final str = value.toString().trim();
    final parts = str.split('.');
    if (parts.length < 2 || parts[0] != 'Colors') return null;

    final colorName = parts[1];
    final Map<String, Color> colorMap = {
      'red': Colors.red,
      'blue': Colors.blue,
      'green': Colors.green,
      'yellow': Colors.yellow,
      'purple': Colors.purple,
      'orange': Colors.orange,
      'pink': Colors.pink,
      'black': Colors.black,
      'white': Colors.white,
      'grey': Colors.grey,
      'brown': Colors.brown,
      'cyan': Colors.cyan,
      'lime': Colors.lime,
      'indigo': Colors.indigo,
      'teal': Colors.teal,
      'amber': Colors.amber,
      'deepOrange': Colors.deepOrange,
      'deepPurple': Colors.deepPurple,
      'lightBlue': Colors.lightBlue,
      'lightGreen': Colors.lightGreen,
      'pinkAccent': Colors.pinkAccent,
    };

    return colorMap[colorName];
  }

  /// Helper: Parse icon string → IconData
  IconData? _parseIcon(dynamic value) {
    if (value == null) return null;
    final str = value.toString().trim();
    final parts = str.split('.');
    if (parts.length != 2 || parts[0] != 'Icons') return null;

    final iconName = parts[1];

    final Map<String, IconData> iconMap = {
      'favorite': Icons.favorite,
      'add': Icons.add,
      'search': Icons.search,
      'home': Icons.home,
      'settings': Icons.settings,
      'person': Icons.person,
      'shopping_cart': Icons.shopping_cart,
      'star': Icons.star,
      'arrow_back': Icons.arrow_back,
      'arrow_forward': Icons.arrow_forward,
      'camera_alt': Icons.camera_alt,
      'check_circle': Icons.check_circle,
      'delete': Icons.delete,
      'edit': Icons.edit,
      'email': Icons.email,
      'info': Icons.info,
      'menu': Icons.menu,
      'notifications': Icons.notifications,
      'phone': Icons.phone,
      'send': Icons.send,
      'thumb_up': Icons.thumb_up,
      'rocket': Icons.rocket_launch,
    };

    return iconMap[iconName] ?? Icons.smart_button;
  }

  /// Helper: Parse padding string → EdgeInsets
  EdgeInsets _parseEdgeInsets(dynamic value) {
    if (value == null) return EdgeInsets.zero;
    final num = double.tryParse(value.toString());
    return num != null ? EdgeInsets.all(num) : EdgeInsets.zero;
  }
}
