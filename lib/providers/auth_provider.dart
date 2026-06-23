import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  UserModel? _userModel;
  bool _isLoading = false;

  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _checkCurrentUser();
  }

  Future<void> _checkCurrentUser() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _userModel = await _firebaseService.getUserData(user.uid);
        notifyListeners();
      }
    } catch (e) {
      // Firebase not initialized or no user
      notifyListeners();
    }
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      if (!_firebaseService.isInitialized) {
        // MOCK LOGIN FOR TESTING
        _userModel = UserModel(
          userId: 'mock_id',
          name: 'Demo Farmer',
          phone: '9876543210',
          email: email,
          role: 'Farmer',
          location: 'Hyderabad',
        );
        _isLoading = false;
        notifyListeners();
        return null;
      }
      User? user = await _firebaseService.signIn(email, password);
      if (user != null) {
        _userModel = await _firebaseService.getUserData(user.uid);
        _isLoading = false;
        notifyListeners();
        return null; // Success
      }
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.message;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
    _isLoading = false;
    notifyListeners();
    return "Login Failed";
  }

  Future<String?> register(String email, String password, UserModel userModel) async {
    _isLoading = true;
    notifyListeners();
    try {
      if (!_firebaseService.isInitialized) {
        // MOCK SUCCESS
        _userModel = userModel;
        _isLoading = false;
        notifyListeners();
        return null;
      }
      User? user = await _firebaseService.signUp(email, password, userModel);
      if (user != null) {
        // Since we update the UID in the service, let's fetch it or just use the local model
        _userModel = await _firebaseService.getUserData(user.uid);
        _isLoading = false;
        notifyListeners();
        return null; // Success
      }
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.message;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
    _isLoading = false;
    notifyListeners();
    return "Registration Failed";
  }

  Future<void> logout() async {
    await _firebaseService.signOut();
    _userModel = null;
    notifyListeners();
  }
}
