import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:myapp/ai/ai_handler.dart';
import 'package:myapp/widgets/widget_models.dart';
import 'package:myapp/widgets/widget_renderer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _promptController = TextEditingController();
  final _aiHandler = AIHandler();
  WidgetModel? _widgetModel;
  bool _isLoading = false;

  /// New: store Gemini’s raw response text to display on screen
  String? _rawResponse;

  Future<void> _generateWidget() async {
    final prompt = _promptController.text;
    if (prompt.isEmpty) return;

    setState(() {
      _isLoading = true;
      _widgetModel = null;
      _rawResponse = null;
    });

    try {
      print("📝 User prompt: $prompt");

      final model = await _aiHandler.generateWidget(prompt);

      setState(() {
        _widgetModel = model;
        // Get last response text from AIHandler for debugging
        _rawResponse = _aiHandler.lastResponseText;
      });
    } catch (e, s) {
      developer.log(
        'Error generating widget',
        name: 'HomeScreen',
        error: e,
        stackTrace: s,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to generate widget. Please try again.'),
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Widget Generator')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Describe the widget you want to create',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _promptController,
              decoration: const InputDecoration(
                hintText: 'e.g., "A blue elevated button with a rocket icon"',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _generateWidget(),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _generateWidget,
              child: const Text('Generate Widget'),
            ),
            const SizedBox(height: 32),

            // 🧩 Display area
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_widgetModel != null)
                            Center(child: WidgetRenderer(model: _widgetModel!))
                          else
                            const Center(
                              child: Text(
                                'Enter a prompt and tap "Generate Widget" to see the magic!',
                              ),
                            ),
                          const SizedBox(height: 24),

                          // 🧠 Show Gemini raw response (for debugging)
                          if (_rawResponse != null)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade900,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _rawResponse!,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  color: Colors.greenAccent,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
