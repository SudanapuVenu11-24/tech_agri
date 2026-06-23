import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/equipment_model.dart';
import '../../services/firebase_service.dart';
import 'add_equipment_screen.dart';

class OwnerDashboard extends StatelessWidget {
  const OwnerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final firebaseService = FirebaseService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Owner Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authProvider.logout(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddEquipmentScreen()),
          );
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.green.withValues(alpha: 0.1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('Active Rentals', '3'),
                _buildStatCard('Total Earnings', '₹12,400'),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('My Equipment', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: StreamBuilder<List<EquipmentModel>>(
              stream: firebaseService.getEquipment(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                // Filter equipment by ownerId (mocked for now)
                final myEquipment = snapshot.data?.where((e) => e.ownerId == authProvider.userModel?.userId).toList() ?? [];
                
                if (myEquipment.isEmpty) {
                  return const Center(child: Text('You haven\'t added any equipment yet.'));
                }

                return ListView.builder(
                  itemCount: myEquipment.length,
                  itemBuilder: (context, index) {
                    final item = myEquipment[index];
                    return ListTile(
                      leading: Image.network(item.image, width: 50, height: 50, errorBuilder: (ctx, err, stack) => const Icon(Icons.agriculture)),
                      title: Text(item.name),
                      subtitle: Text('Price: ₹${item.price}/day'),
                      trailing: Switch(value: item.availability, onChanged: (val) {}),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
