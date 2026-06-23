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
import '../booking/drone_request_screen.dart';

class FarmerDashboard extends StatelessWidget {
  const FarmerDashboard({super.key});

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
              onTap: () {},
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
                children: const [
                  CategoryCard(title: 'Drones', icon: Icons.flight),
                  CategoryCard(title: 'Tractors', icon: Icons.agriculture),
                  CategoryCard(title: 'Irrigation', icon: Icons.water_drop),
                  CategoryCard(title: 'Harvesting', icon: Icons.cut),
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
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    return EquipmentItem(equipment: snapshot.data![index]);
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
