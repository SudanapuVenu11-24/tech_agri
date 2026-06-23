import 'package:flutter/material.dart';

class CropRecommendationScreen extends StatefulWidget {
  const CropRecommendationScreen({super.key});

  @override
  State<CropRecommendationScreen> createState() => _CropRecommendationScreenState();
}

class _CropRecommendationScreenState extends State<CropRecommendationScreen> {
  String _soilType = 'Alluvial';
  final _tempController = TextEditingController();
  final _waterController = TextEditingController();
  String _recommendation = '';

  void _getRecommendation() {
    if (_tempController.text.isEmpty || _waterController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter all details')),
      );
      return;
    }

    final double temp = double.tryParse(_tempController.text) ?? 0;
    final double water = double.tryParse(_waterController.text) ?? 0;

    setState(() {
      if (_soilType == 'Alluvial') {
        if (temp > 20 && water > 500) {
          _recommendation = 'Recommended Crops: Rice, Sugarcane, Jute';
        } else if (temp < 25 && water < 500) {
          _recommendation = 'Recommended Crops: Wheat, Barley, Mustard';
        } else {
          _recommendation = 'Recommended Crops: Maize, Pulses';
        }
      } else if (_soilType == 'Black') {
        if (temp > 25 && water < 800) {
          _recommendation = 'Recommended Crops: Cotton, Groundnut, Soyabean';
        } else {
          _recommendation = 'Recommended Crops: Jowar, Bajra, Linseed';
        }
      } else if (_soilType == 'Red') {
        if (water < 400) {
          _recommendation = 'Recommended Crops: Ragi, Groundnut, Tobacco';
        } else {
          _recommendation = 'Recommended Crops: Rice, Millets, Pulses';
        }
      } else if (_soilType == 'Laterite') {
        _recommendation = 'Recommended Crops: Cashew, Rubber, Tea, Coffee';
      } else {
        _recommendation = 'Recommended Crops: Seasonal Vegetables, Millets';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Crop Recommendation')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _soilType,
              items: ['Alluvial', 'Black', 'Red', 'Laterite']
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (val) => setState(() => _soilType = val!),
              decoration: const InputDecoration(labelText: 'Soil Type'),
            ),
            TextField(
              controller: _tempController,
              decoration: const InputDecoration(labelText: 'Temperature (°C)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _waterController,
              decoration: const InputDecoration(labelText: 'Water Availability (mm)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _getRecommendation,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
              child: const Text('Get AI Recommendation'),
            ),
            const SizedBox(height: 30),
            if (_recommendation.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.green),
                ),
                child: Text(
                  _recommendation,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
