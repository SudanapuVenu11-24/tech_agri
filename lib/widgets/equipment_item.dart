import 'package:flutter/material.dart';
import '../models/equipment_model.dart';
import '../screens/booking/booking_details_screen.dart';

class EquipmentItem extends StatelessWidget {
  final EquipmentModel equipment;

  const EquipmentItem({super.key, required this.equipment});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            equipment.image,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.image, size: 60),
          ),
        ),
        title: Text(equipment.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('₹${equipment.price} / day'),
        trailing: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BookingDetailsScreen(equipment: equipment),
              ),
            );
          },
          child: const Text('Book'),
        ),
      ),
    );
  }
}
