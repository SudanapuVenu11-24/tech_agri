import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../services/map_service.dart';
import '../../services/firebase_service.dart';
import '../../models/equipment_model.dart';
import '../../utils/logger.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapService _mapService = MapService();
  final FirebaseService _firebaseService = FirebaseService();
  LatLng? _currentPosition;
  List<EquipmentModel> _equipment = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    try {
      final pos = await _mapService.getCurrentLocation();
      setState(() {
        _currentPosition = LatLng(pos.latitude, pos.longitude);
      });
      
      _firebaseService.getEquipment().listen((data) {
        if (mounted) {
          setState(() {
            _equipment = data;
          });
        }
      });
    } catch (e) {
      logger.e(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    Set<Marker> markers = {
      if (_currentPosition != null)
        Marker(
          markerId: const MarkerId('current'),
          position: _currentPosition!,
          infoWindow: const InfoWindow(title: 'You are here'),
        ),
    };

    // Add markers for equipment (using mock coordinates for now as equipment model only has string 'location')
    for (var item in _equipment) {
      // In a real app, EquipmentModel would have latitude/longitude
      // For demo, we'll place them slightly offset from current position
      final double latOffset = (item.name.length % 10) * 0.005;
      final double lngOffset = (item.category.length % 10) * 0.005;

      markers.add(
        Marker(
          markerId: MarkerId(item.equipmentId),
          position: LatLng(
            (_currentPosition?.latitude ?? 0) + latOffset,
            (_currentPosition?.longitude ?? 0) + lngOffset,
          ),
          infoWindow: InfoWindow(
            title: item.name,
            snippet: '₹${item.price}/day - ${item.category}',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Equipment')),
      body: _currentPosition == null
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _currentPosition!,
                zoom: 12,
              ),
              myLocationEnabled: true,
              markers: markers,
            ),
    );
  }
}
