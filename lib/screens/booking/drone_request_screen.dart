import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/firebase_service.dart';
import '../../models/drone_request_model.dart';
import '../../providers/auth_provider.dart';

class DroneRequestScreen extends StatefulWidget {
  const DroneRequestScreen({super.key});

  @override
  State<DroneRequestScreen> createState() => _DroneRequestScreenState();
}

class _DroneRequestScreenState extends State<DroneRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _villageController = TextEditingController();
  final _cropController = TextEditingController();
  final _areaController = TextEditingController();
  DateTime? _preferredDate;
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final firebaseService = FirebaseService();

    return Scaffold(
      appBar: AppBar(title: const Text('Drone Service Request')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Farmer Name'),
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _villageController,
                decoration: const InputDecoration(labelText: 'Village'),
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _cropController,
                decoration: const InputDecoration(labelText: 'Crop Type'),
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _areaController,
                decoration: const InputDecoration(labelText: 'Land Area (Acres)'),
                keyboardType: TextInputType.number,
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              ListTile(
                title: const Text('Preferred Date'),
                subtitle: Text(_preferredDate == null
                    ? 'Select Date'
                    : _preferredDate.toString().split(' ')[0]),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (picked != null) setState(() => _preferredDate = picked);
                },
              ),
              const SizedBox(height: 30),
              _isSubmitting
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate() && _preferredDate != null) {
                          setState(() => _isSubmitting = true);
                          try {
                            final request = DroneRequestModel(
                              requestId: DateTime.now().millisecondsSinceEpoch.toString(),
                              userId: authProvider.userModel?.userId ?? 'guest',
                              farmerName: _nameController.text,
                              village: _villageController.text,
                              cropType: _cropController.text,
                              landArea: double.parse(_areaController.text),
                              preferredDate: _preferredDate!,
                            );

                            await firebaseService.createDroneRequest(request);

                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Request Submitted Successfully')),
                              );
                              Navigator.pop(context);
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
                          } finally {
                            if (mounted) setState(() => _isSubmitting = false);
                          }
                        } else if (_preferredDate == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please select a preferred date')),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: const Text('Submit Request'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
