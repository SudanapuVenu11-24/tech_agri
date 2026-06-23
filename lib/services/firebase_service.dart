import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_model.dart';
import '../models/equipment_model.dart';
import '../models/booking_model.dart';
import '../models/drone_request_model.dart';
import '../utils/logger.dart';

class FirebaseService {
  bool get isInitialized {
    try {
      Firebase.app();
      return true;
    } catch (_) {
      return false;
    }
  }

  // Auth methods
  Future<User?> signUp(String email, String password, UserModel userModel) async {
    if (!isInitialized) {
      logger.w("MOCK MODE: Firebase not initialized. Simulating success.");
      return null; 
    }
    try {
      UserCredential result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email, password: password);
      User? user = result.user;
      if (user != null) {
        UserModel updatedUser = UserModel(
          userId: user.uid,
          name: userModel.name,
          phone: userModel.phone,
          email: userModel.email,
          role: userModel.role,
          location: userModel.location,
        );
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set(updatedUser.toMap());
      }
      return user;
    } on FirebaseAuthException catch (e) {
      logger.e(e.message);
      rethrow;
    } catch (e) {
      logger.e(e.toString());
      rethrow;
    }
  }

  Future<User?> signIn(String email, String password) async {
    if (!isInitialized) return null;
    try {
      UserCredential result = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email, password: password);
      return result.user;
    } on FirebaseAuthException catch (e) {
      logger.e(e.message);
      rethrow;
    } catch (e) {
      logger.e(e.toString());
      rethrow;
    }
  }

  Future<void> signOut() async {
    if (isInitialized) await FirebaseAuth.instance.signOut();
  }

  // User methods
  Future<UserModel?> getUserData(String uid) async {
    if (!isInitialized) return null;
    DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  // Equipment methods
  Stream<List<EquipmentModel>> getEquipment() {
    if (!isInitialized) {
      // Return mock data if Firebase is not connected
      return Stream.value([
        EquipmentModel(
          equipmentId: '1',
          name: 'Pesticide Drone X1',
          category: 'Drones',
          price: 1500,
          image: 'https://images.unsplash.com/photo-1508614589041-895b83967a4f',
          location: 'Delhi',
          availability: true,
          ownerId: 'owner1',
          description: 'High precision spraying drone.',
        ),
        EquipmentModel(
          equipmentId: '2',
          name: 'John Deere Tractor',
          category: 'Tractors',
          price: 3000,
          image: 'https://images.unsplash.com/photo-1594411133574-e35049c63283',
          location: 'Punjab',
          availability: true,
          ownerId: 'owner1',
          description: 'Reliable heavy duty tractor.',
        ),
      ]);
    }
    return FirebaseFirestore.instance.collection('equipment').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => EquipmentModel.fromMap(doc.data())).toList());
  }

  Future<void> addEquipment(EquipmentModel equipment) async {
    if (isInitialized) {
      await FirebaseFirestore.instance.collection('equipment').doc(equipment.equipmentId).set(equipment.toMap());
    }
  }

  // Booking methods
  Future<void> createBooking(BookingModel booking) async {
    if (isInitialized) {
      await FirebaseFirestore.instance.collection('bookings').doc(booking.bookingId).set(booking.toMap());
    }
  }

  Future<void> createDroneRequest(DroneRequestModel request) async {
    if (isInitialized) {
      await FirebaseFirestore.instance.collection('drone_requests').doc(request.requestId).set(request.toMap());
    } else {
      logger.i("MOCK: Drone request saved: ${request.farmerName}");
    }
  }

  Stream<List<BookingModel>> getUserBookings(String userId) {
    if (!isInitialized) return Stream.value([]);
    return FirebaseFirestore.instance
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => BookingModel.fromMap(doc.data())).toList());
  }
}
