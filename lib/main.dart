import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/auth_provider.dart';
import 'services/notification_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/farmer_dashboard.dart';
import 'screens/home/owner_dashboard.dart';
import 'screens/admin/admin_dashboard.dart';
import 'utils/logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    // Attempting a default initialization. 
    // This will still fail on Web without specific options, 
    // but the catch block will prevent the red screen.
    await Firebase.initializeApp();
    await NotificationService().initialize();
  } catch (e) {
    logger.e("Firebase initialization skipped: $e");
    logger.i("Note: For Web, you MUST run 'flutterfire configure' to get firebase_options.dart");
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'AgriRent',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
          textTheme: GoogleFonts.latoTextTheme(Theme.of(context).textTheme),
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    if (authProvider.userModel != null) {
      switch (authProvider.userModel!.role) {
        case 'Owner':
          return const OwnerDashboard();
        case 'Admin':
          return const AdminDashboard();
        case 'Farmer':
        default:
          return const FarmerDashboard();
      }
    } else {
      return const LoginScreen();
    }
  }
}
