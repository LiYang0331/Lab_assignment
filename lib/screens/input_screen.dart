import 'package:flutter/material.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'dart:convert';
import 'package:lab_assignment/services/image_generation_service.dart';
import 'package:lab_assignment/screens/poster_screen.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key, required this.title});
  final String title;

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController durationController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();
  final TextEditingController participantController = TextEditingController();
  final TextEditingController destinationController = TextEditingController();

  String? selectedTripType = 'Mid-Range';
  bool isGenerating = false;

  final Color primaryColor = const Color(0xFF1A237E); 
  final Color accentColor = const Color(0xFF3949AB);  

  final model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-2.5-flash',
    generationConfig: GenerationConfig(temperature: 0.8),
  );

  @override
  void dispose() {
    durationController.dispose();
    budgetController.dispose();
    participantController.dispose();
    destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle("Basic Details"),
              _buildCard([
                _buildTextField(durationController, 'Days', Icons.calendar_today, isNumber: true),
                const SizedBox(height: 16),
                _buildTextField(budgetController, 'Budget (RM)', Icons.account_balance_wallet, isNumber: true),
              ]),
              const SizedBox(height: 20),
              _buildSectionTitle("Travelers & Type"),
              _buildCard([
                _buildTextField(participantController, 'People Count', Icons.person_add_alt_1, isNumber: true),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedTripType,
                  decoration: InputDecoration(
                    labelText: 'Trip Style',
                    prefixIcon: Icon(Icons.explore, color: accentColor),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  items: ['Budget', 'Mid-Range', 'Luxury']
                      .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                      .toList(),
                  onChanged: (value) => setState(() => selectedTripType = value),
                ),
              ]),
              const SizedBox(height: 20),
              _buildSectionTitle("Where are we going?"),
              _buildCard([
                _buildTextField(destinationController, 'Enter Destination', Icons.location_on),
              ]),
              const SizedBox(height: 32),
              
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: isGenerating ? null : _handleGenerate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 5,
                    shadowColor: primaryColor.withOpacity(0.5),
                  ),
                  child: isGenerating 
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('GENERATE TRAVEL PLAN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(title.toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey, letterSpacing: 1.2)),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isNumber = false}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      validator: (value) => value == null || value.isEmpty ? 'Required' : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: accentColor),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }

  Future<void> _handleGenerate() async {
    if (!_formKey.currentState!.validate()) return;
    
    FocusScope.of(context).unfocus();
    setState(() => isGenerating = true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: primaryColor),
            const SizedBox(height: 20),
            const Text("AI is drafting your itinerary...", style: TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );

    try {
      String prompt = """
      You are a professional travel blogger. Plan a trip to ${destinationController.text}.
      User details: ${durationController.text} days, Budget: RM${budgetController.text}, Style: $selectedTripType, Travelers: ${participantController.text}.
      Return ONLY valid JSON. 
      {
        "title": "Short catchy title",
        "hotel": "Hotel name & one-line reason",
        "activities": ["Title\\nDescription", "Title\\nDescription", "Title\\nDescription"],
        "tips": "2 helpful tips"
      }
      """;

      final response = await model.generateContent([Content.text(prompt)]);
      
      String rawResponse = response.text!.trim();
      if (rawResponse.startsWith('```')) {
        rawResponse = rawResponse.replaceAll(RegExp(r'```json|```'), '').trim();
      }
      
      final recommendation = jsonDecode(rawResponse);

      String imagePrompt = "Travel poster of ${destinationController.text}, breathtaking view, 4k, wanderlust style.";
      final imageBytes = await ImageGenerationService.generateImage(imagePrompt);

      if (!mounted) return;
      Navigator.pop(context); // 关闭 Dialog

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PosterScreen(image: imageBytes, recommendation: recommendation),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => isGenerating = false);
    }
  }
}