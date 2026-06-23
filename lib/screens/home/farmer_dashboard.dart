import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/category_card.dart';
import '../../widgets/equipment_item.dart';
import '../../models/equipment_model.dart';
import '../../services/firebase_service.dart';
import '../profile/profile_screen.dart';
import 'map_screen.dart';
import 'weather_screen.dart';
import 'crop_recommendation_screen.dart';
import 'disease_detection_screen.dart';
import '../booking/my_bookings_screen.dart';
import '../booking/drone_request_screen.dart';

class FarmerDashboard extends StatefulWidget {
  const FarmerDashboard({super.key});

  @override
  State<FarmerDashboard> createState() => _FarmerDashboardState();
}

class _FarmerDashboardState extends State<FarmerDashboard> {
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final firebaseService = FirebaseService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('AgriRent Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authProvider.logout(),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(authProvider.userModel?.name ?? 'User'),
              accountEmail: Text(authProvider.userModel?.email ?? ''),
              currentAccountPicture: const CircleAvatar(child: Icon(Icons.person)),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('My Bookings'),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const MyBookingsScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.cloud),
              title: const Text('Weather'),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const WeatherScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.psychology),
              title: const Text('Crop Recommendation'),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const CropRecommendationScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.bug_report),
              title: const Text('Disease Detection'),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const DiseaseDetectionScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.map),
              title: const Text('Nearby Map'),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const MapScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.flight_takeoff),
              title: const Text('Request Drone Service'),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const DroneRequestScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {},
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                onChanged: (val) {
                  setState(() => _searchQuery = val.toLowerCase());
                },
                decoration: InputDecoration(
                  hintText: 'Search equipment...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                  filled: true,
                  fillColor: Colors.grey[200],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Categories',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(
              height: 120,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildCategoryItem('All', Icons.grid_view),
                  _buildCategoryItem('Drones', Icons.flight),
                  _buildCategoryItem('Tractors', Icons.agriculture),
                  _buildCategoryItem('Irrigation', Icons.water_drop),
                  _buildCategoryItem('Harvesting', Icons.cut),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Nearby Equipment',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            StreamBuilder<List<EquipmentModel>>(
              stream: firebaseService.getEquipment(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No equipment available nearby.'));
                }

                final filtered = snapshot.data!.where((e) {
                  final matchesSearch = e.name.toLowerCase().contains(_searchQuery);
                  final matchesCategory = _selectedCategory == 'All' || e.category == _selectedCategory;
                  return matchesSearch && matchesCategory;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No equipment matches your search.'));
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    return EquipmentItem(equipment: filtered[index]);
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(String title, IconData icon) {
    final isSelected = _selectedCategory == title;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = title),
      child: Container(
        width: 100,
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.green : Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(color: Colors.grey.withValues(alpha: 0.2), blurRadius: 5, spreadRadius: 2),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? Colors.white : Colors.green),
            const SizedBox(height: 5),
            Text(title, style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
