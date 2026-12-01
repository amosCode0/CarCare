import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/cupertino.dart';
import 'dart:math';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/gestures.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "YOUR_API_KEY",
      authDomain: "YOUR_AUTH_DOMAIN",
      projectId: "YOUR_PROJECT_ID",
      storageBucket: "YOUR_STORAGE_BUCKET",
      messagingSenderId: "YOUR_MESSAGING_SENDER_ID",
      appId: "YOUR_APP_ID",
      measurementId: "YOUR_MEASUREMENT_ID"
    ),
  );

  const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
  
  await flutterLocalNotificationsPlugin.initialize(
    settings: initializationSettings,
  );

  final prefs = await SharedPreferences.getInstance();
  final bool hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
  final String? savedGarageId = prefs.getString('savedGarageId');

  runApp(MyVehicleApp(
    showOnboarding: !hasSeenOnboarding, 
    initialGarageId: savedGarageId
  ));
}

final Map<String, Map<String, String>> lang = {
  'premium_management': {'gr': 'Premium Διαχείριση', 'en': 'Premium Management'},
  'onboarding_1_desc': {'gr': 'Όλα τα οχήματά σου οργανωμένα σε ένα ψηφιακό γκαράζ, πάντα στην τσέπη σου.', 'en': 'All your vehicles organized in a digital garage, always in your pocket.'},
  'smart_reminders': {'gr': 'Έξυπνες Υπενθυμίσεις', 'en': 'Smart Reminders'},
  'onboarding_2_desc': {'gr': 'Αυτόματες ειδοποιήσεις για service, ασφάλεια και ΚΤΕΟ βάσει των χιλιομέτρων σου.', 'en': 'Automatic notifications for service, insurance, and MOT based on your mileage.'},
  'instant_service': {'gr': 'Άμεση Εξυπηρέτηση', 'en': 'Instant Service'},
  'onboarding_3_desc': {'gr': 'Βρες τα καλύτερα εξουσιοδοτημένα συνεργεία ακριβώς τη στιγμή που τα χρειάζεσαι.', 'en': 'Find the best authorized repair shops exactly when you need them.'},
  'skip': {'gr': 'Παράλειψη', 'en': 'Skip'},
  'start': {'gr': 'Ξεκινάμε', 'en': 'Get Started'},
  'next': {'gr': 'Επόμενο', 'en': 'Next'},
  
  'register_title': {'gr': 'Δημιουργήστε έναν κωδικό', 'en': 'Create a password'},
  'register_desc': {'gr': 'Ο κωδικός αυτός θα προστατεύει το ψηφιακό σας γκαράζ.', 'en': 'This password will protect your digital garage.'},
  'login_title': {'gr': 'Εισάγετε τον κωδικό σας', 'en': 'Enter your password'},
  'login_desc': {'gr': 'Καλώς ήρθατε ξανά στο ψηφιακό σας γκαράζ.', 'en': 'Welcome back to your digital garage.'},
  'secret_code': {'gr': 'Κωδικός Πρόσβασης', 'en': 'Password'},
  'btn_register': {'gr': 'Δημιουργία', 'en': 'Create'},
  'btn_login': {'gr': 'Είσοδος', 'en': 'Login'},
  'code_required': {'gr': 'Απαιτείται κωδικός', 'en': 'Password is required'},

  'home': {'gr': 'Αρχική', 'en': 'Home'},
  'garage': {'gr': 'Γκαράζ', 'en': 'Garage'},
  'settings': {'gr': 'Ρυθμίσεις', 'en': 'Settings'},
  'contact': {'gr': 'Επικοινωνία', 'en': 'Contact'},
  'dark_mode': {'gr': 'Σκοτεινή Λειτουργία', 'en': 'Dark Mode'},
  'dark_mode_desc': {'gr': 'Ξεκούραστο για τα μάτια', 'en': 'Easy on the eyes'},
  'language': {'gr': 'Γλώσσα (Language)', 'en': 'Language (Γλώσσα)'},
  'logout': {'gr': 'Αποσύνδεση', 'en': 'Log Out'},
  
  'my_vehicle': {'gr': 'Το Όχημά μου', 'en': 'My Vehicle'},
  'empty_garage': {'gr': 'Το Γκαράζ είναι άδειο.\nΠροσθέστε το πρώτο σας όχημα!', 'en': 'The Garage is empty.\nAdd your first vehicle!'},
  'mileage': {'gr': 'Χιλιόμετρα', 'en': 'Mileage'},
  'history': {'gr': 'Ιστορικό Συντήρησης', 'en': 'Service History'},
  'reminders': {'gr': 'Εκκρεμότητες & Υπενθυμίσεις', 'en': 'Pending Tasks & Reminders'},
  'oil_filter': {'gr': 'Λάδια & Φίλτρο', 'en': 'Oil & Filter'},
  'timing_belt': {'gr': 'Ιμάντας Χρονισμού', 'en': 'Timing Belt'},
  'hybrid_battery': {'gr': 'Υβριδική Μπαταρία', 'en': 'Hybrid Battery'},
  'ev_battery': {'gr': 'Μπαταρία Υ.Τ. (EV)', 'en': 'HV Battery (EV)'},
  'brake_fluid': {'gr': 'Υγρά Φρένων', 'en': 'Brake Fluid'},
  'tires': {'gr': 'Ελαστικά', 'en': 'Tires'},
  'insurance': {'gr': 'Ασφάλεια', 'en': 'Insurance'},
  'mot': {'gr': 'ΚΤΕΟ', 'en': 'MOT'},
  'annual_check': {'gr': 'Συνιστάται ετήσιος έλεγχος', 'en': 'Annual check recommended'},
  'in_km': {'gr': 'Σε', 'en': 'In'}, 
  'km': {'gr': 'χλμ', 'en': 'km'},
  'not_set': {'gr': 'Δεν ορίστηκε', 'en': 'Not set'},
  'expired': {'gr': 'Έχει λήξει!', 'en': 'Expired!'},
  'expires_today': {'gr': 'Λήγει ΣΗΜΕΡΑ!', 'en': 'Expires TODAY!'},
  'expires_in_months': {'gr': 'Λήγει σε περίπου', 'en': 'Expires in about'},
  'months': {'gr': 'μήνες', 'en': 'months'},
  'expires_in_days': {'gr': 'Λήγει σε', 'en': 'Expires in'},
  'days': {'gr': 'μέρες', 'en': 'days'},
  'my_vehicles': {'gr': 'Τα Οχήματά μου', 'en': 'My Vehicles'},
  'add': {'gr': 'Προσθήκη', 'en': 'Add'},
  'edit_vehicle': {'gr': 'Επεξεργασία', 'en': 'Edit'},
  'new_vehicle': {'gr': 'Νέο Όχημα', 'en': 'New Vehicle'},
  'brand_model': {'gr': 'Μοντέλο Οχήματος', 'en': 'Vehicle Model'},
  'fuel_type': {'gr': 'Τύπος Καυσίμου', 'en': 'Fuel Type'},
  'fuel_locked': {'gr': 'Τύπος Καυσίμου (Αυτόματο Κλείδωμα)', 'en': 'Fuel Type (Auto-Locked)'},
  'plate': {'gr': 'Πινακίδα', 'en': 'License Plate'},
  'ins_expiry': {'gr': 'Λήξη Ασφάλειας', 'en': 'Insurance Expiry'},
  'mot_expiry': {'gr': 'Λήξη ΚΤΕΟ', 'en': 'MOT Expiry'},
  'save': {'gr': 'Αποθήκευση', 'en': 'Save'},
  'new_task': {'gr': 'Νέα Εργασία', 'en': 'New Task'},
  'description': {'gr': 'Περιγραφή', 'en': 'Description'},
  'cost': {'gr': 'Κόστος (€)', 'en': 'Cost (€)'},
  'cancel': {'gr': 'Ακύρωση', 'en': 'Cancel'},
  'total_expenses': {'gr': 'Συνολικά Έξοδα:', 'en': 'Total Expenses:'},
  'no_history': {'gr': 'Δεν υπάρχει καταγεγραμμένο ιστορικό.', 'en': 'No recorded history.'},
  'partners': {'gr': 'CarCare Service', 'en': 'CarCare Service'},
  'call': {'gr': 'Κλήση', 'en': 'Call'},
  'pdf_title': {'gr': 'Ψηφιακό Service Book', 'en': 'Digital Service Book'},
  'pdf_vehicle': {'gr': 'Όχημα:', 'en': 'Vehicle:'},
  'pdf_plate': {'gr': 'Πινακίδα:', 'en': 'License Plate:'},
  'pdf_mileage': {'gr': 'Χιλιόμετρα:', 'en': 'Mileage:'},
  'pdf_date': {'gr': 'Ημερομηνία', 'en': 'Date'},
  'pdf_task': {'gr': 'Εργασία / Περιγραφή', 'en': 'Task / Description'},
  'pdf_cost': {'gr': 'Κόστος', 'en': 'Cost'},
  'pdf_total': {'gr': 'Συνολικό Κόστος:', 'en': 'Total Cost:'},
  'unknown': {'gr': 'Άγνωστο', 'en': 'Unknown'},
  'petrol': {'gr': 'Βενζίνη', 'en': 'Petrol'},
  'diesel': {'gr': 'Diesel', 'en': 'Diesel'},
  'hybrid': {'gr': 'Υβριδικό', 'en': 'Hybrid'},
  'electric': {'gr': 'Ηλεκτρικό', 'en': 'Electric'},
  'update_mileage': {'gr': 'Ενημέρωση Χιλιομέτρων', 'en': 'Update Mileage'},
  'update_mileage_desc': {'gr': 'Για τον σωστό υπολογισμό των service, παρακαλούμε εισάγετε τα τρέχοντα χιλιόμετρα.', 'en': 'For accurate service calculations, please enter the current mileage.'},
  'update_btn': {'gr': 'Ενημέρωση', 'en': 'Update'},
  'tap_to_view_map': {'gr': 'Πατήστε για διαδραστικό χάρτη', 'en': 'Tap to view interactive map'},
  'partner_location': {'gr': 'CarCare HQ', 'en': 'CarCare HQ'},
  'daily_km': {'gr': 'Ημερήσια Χιλιόμετρα (Μέσος Όρος)', 'en': 'Daily Mileage (Average)'},
  
  // Nees metafraseis
  '3d_unavailable': {'gr': 'Το 3D μοντέλο δεν βρέθηκε\nστη βάση για αυτό το όχημα.', 'en': '3D model not found\nin database for this vehicle.'},
  'add_photo': {'gr': 'Προσθήκη Φωτογραφίας', 'en': 'Add Photo'},
  'take_photo': {'gr': 'Πατήστε για να ανεβάσετε το όχημά σας', 'en': 'Tap to upload your vehicle'},

  'info_oil_filter': {'gr': 'Η τακτική αλλαγή λαδιών προστατεύει τον κινητήρα σας από φθορές. Χρησιμοποιούμε μόνο λιπαντικά κορυφαίας ποιότητας.', 'en': 'Regular oil changes protect your engine from wear. We use only premium quality lubricants.'},
  'info_timing_belt': {'gr': 'Κρίσιμη εργασία για την ασφάλεια του κινητήρα. Αντικατάσταση ιμάντα χρονισμού με αξιόπιστα ανταλλακτικά.', 'en': 'Critical for engine safety. Replacement with premium parts.'},
  'info_hybrid_battery': {'gr': 'Διαγνωστικός έλεγχος υγείας της υβριδικής μπαταρίας για να διατηρήσετε τη μέγιστη απόδοση.', 'en': 'Hybrid battery health check for maximum performance and economy.'},
  'info_ev_battery': {'gr': 'Πλήρης έλεγχος του συστήματος υψηλής τάσης και της υγείας (SOH) της μπαταρίας του ηλεκτρικού σας οχήματος.', 'en': 'High voltage system and battery health check for your EV.'},
  'info_brake_fluid': {'gr': 'Αλλαγή υγρών φρένων για την απόλυτη ασφάλεια στο φρενάρισμα. Η αντικατάσταση απαιτείται κάθε 2 χρόνια.', 'en': 'Brake fluid change for absolute braking safety. Required every 2 years.'},
  'info_tires': {'gr': 'Έλεγχος φθοράς, ευθυγράμμισης και πίεσης ελαστικών. Αντικατάσταση αν απαιτείται για ασφαλές κράτημα στον δρόμο.', 'en': 'Tire wear and pressure check. Replacement if necessary for safe road grip.'},
  'info_insurance': {'gr': 'Μην ξεχάσετε την ανανέωση του ασφαλιστηρίου συμβολαίου σας για να είστε νόμιμοι και ασφαλείς.', 'en': "Don't forget to renew your insurance policy to stay legal and safe."},
  'info_mot': {'gr': 'Προγραμματισμός ελέγχου ΚΤΕΟ εγκαίρως για την αποφυγή προστίμων.', 'en': 'MOT scheduling to avoid fines and ensure proper vehicle operation.'},
  'book_appointment': {'gr': 'Κλείστε Ραντεβού', 'en': 'Book Appointment'},
  'est_time': {'gr': 'Εκτιμώμενος Χρόνος Εργασίας:', 'en': 'Estimated Work Time:'},
};

class AppProvider extends ChangeNotifier {
  ThemeMode themeMode = ThemeMode.dark;
  bool isEnglish = false;

  void toggleTheme(bool isDark) {
    themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void toggleLanguage(bool english) {
    isEnglish = english;
    notifyListeners();
  }
}

final appProvider = AppProvider();

String t(String key) {
  return lang[key]?[appProvider.isEnglish ? 'en' : 'gr'] ?? key;
}

String translateFuel(String greekFuel) {
  if (!appProvider.isEnglish) return greekFuel;
  if (greekFuel == 'Βενζίνη') return 'Petrol';
  if (greekFuel == 'Diesel') return 'Diesel';
  if (greekFuel == 'Υβριδικό') return 'Hybrid';
  if (greekFuel == 'Ηλεκτρικό') return 'Electric';
  return greekFuel;
}

class MyVehicleApp extends StatefulWidget {
  final bool showOnboarding;
  final String? initialGarageId;
  const MyVehicleApp({super.key, required this.showOnboarding, this.initialGarageId});

  @override
  State<MyVehicleApp> createState() => _MyVehicleAppState();
}

class _MyVehicleAppState extends State<MyVehicleApp> {
  @override
  void initState() {
    super.initState();
    appProvider.addListener(() {
      setState(() {}); 
    });
  }

 @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // --- PROTHESE AUTO TO KOMMATI ---
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {PointerDeviceKind.mouse, PointerDeviceKind.touch, PointerDeviceKind.stylus},
      ),
      // --------------------------------
      debugShowCheckedModeBanner: false,
      title: 'CarCare Demo',
      // ... o ypoloipos kwdikas menei idios
      themeMode: appProvider.themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFF2563EB), 
        scaffoldBackgroundColor: const Color(0xFFF3F4F6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent, 
          elevation: 0,
          foregroundColor: Color(0xFF1E293B),
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        fontFamily: 'Roboto',
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF3B82F6), 
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        cardColor: const Color(0xFF1E293B),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent, 
          elevation: 0,
          foregroundColor: Colors.white,
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        fontFamily: 'Roboto',
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800), 
    );
    
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic)
    );
    
    _controller.forward();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(const Duration(milliseconds: 3500));
    
    final prefs = await SharedPreferences.getInstance();
    final bool hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
    final String? savedGarageId = prefs.getString('savedGarageId');

    if (!mounted) return;
    
    Navigator.pushReplacement(
      context, 
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => (savedGarageId != null && savedGarageId.isNotEmpty)
            ? MainScreen(garageId: savedGarageId)
            : (hasSeenOnboarding ? const LoginScreen() : const OnboardingScreen()),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child); 
        },
      )
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), 
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 5))
                    ]
                  ),
                  child: Image.asset(
                    'assets/car.png', 
                    width: 80,
                    height: 80,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.directions_car, size: 80, color: Color(0xFF2563EB)), 
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'CARCARE', 
                  style: TextStyle(
                    color: Colors.white, 
                    fontSize: 32, 
                    fontWeight: FontWeight.w900, 
                    letterSpacing: 4.0
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Premium Service Book', 
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6), 
                    fontSize: 14, 
                    fontWeight: FontWeight.w500, 
                    letterSpacing: 1.5
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _codeController = TextEditingController();
  bool _isLoginMode = false;

  Future<void> _submit() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('code_required'))));
      return;
    }

    try {
      final docRef = FirebaseFirestore.instance.collection('carcare_demo').doc(code);
      final doc = await docRef.get();

      if (!_isLoginMode) {
        if (doc.exists) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ο κωδικός δεν είναι διαθέσιμος. Δοκιμάστε άλλον.'))
          );
          return;
        } else {
          await docRef.set({'vehicles': []});
        }
      } else {
        if (!doc.exists) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ο κωδικός δεν βρέθηκε. Μήπως πρέπει να κάνετε "Δημιουργία";'))
          );
          return;
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Σφάλμα σύνδεσης. Δοκιμάστε ξανά.'))
      );
      return;
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('savedGarageId', code);

    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => MainScreen(garageId: code)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))
                  ]
                ),
                child: Image.asset(
                  'assets/car.png', 
                  width: 70,
                  height: 70,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, size: 70, color: Color(0xFF2563EB)),
                ),
              ),
              const SizedBox(height: 35),
              
              Text(
                _isLoginMode ? t('login_title') : t('register_title'), 
                textAlign: TextAlign.center, 
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 10),
              Text(
                _isLoginMode ? t('login_desc') : t('register_desc'), 
                textAlign: TextAlign.center, 
                style: const TextStyle(color: Colors.grey, fontSize: 15)
              ),
              const SizedBox(height: 40),
              
              TextField(
                controller: _codeController,
                decoration: InputDecoration(
                  labelText: t('secret_code'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none
                  ),
                  prefixIcon: const Icon(Icons.lock_outline),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  contentPadding: const EdgeInsets.symmetric(vertical: 18)
                ),
                obscureText: true,
              ),
              const SizedBox(height: 30),
              
              Container(
                width: double.infinity,
                height: 55,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF1E3A8A)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2563EB).withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 5)
                    )
                  ]
                ),
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))
                  ),
                  child: Text(
                    _isLoginMode ? t('btn_login') : t('btn_register'), 
                    style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.0)
                  ),
                ),
              ),
              
              const SizedBox(height: 25),
              
              TextButton(
                onPressed: () {
                  setState(() {
                    _isLoginMode = !_isLoginMode;
                  });
                },
                child: Text(
                  _isLoginMode ? "Δεν έχετε κωδικό; Δημιουργία" : "Έχετε ήδη κωδικό; Είσοδος",
                  style: const TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.bold),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> pages = [
      {'icon': Icons.directions_car_filled_outlined, 'title': t('premium_management'), 'description': t('onboarding_1_desc'), 'color': const Color(0xFF2563EB)},
      {'icon': Icons.notifications_active_outlined, 'title': t('smart_reminders'), 'description': t('onboarding_2_desc'), 'color': const Color(0xFF00B0F0)},
      {'icon': Icons.handyman_outlined, 'title': t('instant_service'), 'description': t('onboarding_3_desc'), 'color': const Color(0xFF1E293B)}
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (int page) => setState(() => _currentPage = page),
                itemCount: pages.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(30),
                          decoration: BoxDecoration(shape: BoxShape.circle, color: pages[index]['color'].withOpacity(0.1)),
                          child: Icon(pages[index]['icon'], size: 100, color: pages[index]['color']),
                        ),
                        const SizedBox(height: 50),
                        Text(pages[index]['title'], textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 20),
                        Text(pages[index]['description'], textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.grey, height: 1.5)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(onPressed: _finishOnboarding, child: Text(t('skip'), style: const TextStyle(color: Colors.grey))),
                  Row(children: List.generate(pages.length, (index) => _buildDot(index, pages))),
                  ElevatedButton(
                    onPressed: () {
                      if (_currentPage == pages.length - 1) {
                        _finishOnboarding();
                      } else {
                        _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: pages[_currentPage]['color'], 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                    ),
                    child: Text(_currentPage == pages.length - 1 ? t('start') : t('next'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDot(int index, List<Map<String, dynamic>> pages) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 8, width: _currentPage == index ? 24 : 8,
      margin: const EdgeInsets.only(right: 6),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: _currentPage == index ? pages[_currentPage]['color'] : Colors.grey.withOpacity(0.3)),
    );
  }
}

class ServiceRecord {
  String date; String title; String cost;
  ServiceRecord({required this.date, required this.title, required this.cost});
  Map<String, dynamic> toJson() => {'date': date, 'title': title, 'cost': cost};
  factory ServiceRecord.fromJson(Map<String, dynamic> json) => ServiceRecord(date: json['date'], title: json['title'], cost: json['cost']);
}

class Vehicle {
  String id; String brand; String plate; String mileage;
  String kteoDate; String insuranceDate; String fuelType;
  List<ServiceRecord> history;
  String lastMileageUpdateDate;
  int dailyKm;
  String photoBase64; // Neo pedio gia ti fwtografia

  Vehicle({
    required this.id, required this.brand, required this.plate, required this.mileage,
    required this.kteoDate, required this.insuranceDate, required this.fuelType, this.history = const [],
    this.lastMileageUpdateDate = '', this.dailyKm = 30, this.photoBase64 = '',
  });

  String get dynamicMileage {
    if (lastMileageUpdateDate.isEmpty || mileage.isEmpty) return mileage.isEmpty ? '0' : mileage;
    try {
      DateTime lastDate = DateTime.parse(lastMileageUpdateDate);
      DateTime now = DateTime.now();
      
      DateTime start = DateTime(lastDate.year, lastDate.month, lastDate.day);
      DateTime current = DateTime(now.year, now.month, now.day);
      int daysPassed = current.difference(start).inDays;
      
      if (daysPassed <= 0) return mileage;

      int extraKm = 0;
      for (int i = 1; i <= daysPassed; i++) {
        if (i % 14 == 0) {
          extraKm += (dailyKm * 2); 
        } else if (i % 7 == 0) {
          extraKm += (dailyKm ~/ 2); 
        } else {
          extraKm += dailyKm; 
        }
      }

      int total = (int.tryParse(mileage) ?? 0) + extraKm;
      return total.toString();
    } catch (e) {
      debugPrint('Error: $e');
      return mileage;
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'brand': brand, 'plate': plate, 'mileage': mileage,
    'kteoDate': kteoDate, 'insuranceDate': insuranceDate, 'fuelType': fuelType, 
    'history': history.map((e) => e.toJson()).toList(),
    'lastMileageUpdateDate': lastMileageUpdateDate,
    'dailyKm': dailyKm,
    'photoBase64': photoBase64,
  };
  factory Vehicle.fromJson(Map<String, dynamic> json) => Vehicle(
    id: json['id'], brand: json['brand'], plate: json['plate'],
    mileage: json['mileage'] ?? '0', kteoDate: json['kteoDate'] ?? '', insuranceDate: json['insuranceDate'] ?? '',
    fuelType: json['fuelType'] ?? 'Βενζίνη', 
    history: json['history'] != null ? (json['history'] as List).map((i) => ServiceRecord.fromJson(i)).toList() : [],
    lastMileageUpdateDate: json['lastMileageUpdateDate'] ?? '',
    dailyKm: json['dailyKm'] ?? 30,
    photoBase64: json['photoBase64'] ?? '',
  );
}

class VehicleCarouselCard extends StatefulWidget {
  final Vehicle vehicle;
  final VoidCallback onHistoryTap;
  final VoidCallback onMileageTap;
  final VoidCallback onVehicleUpdated;

  const VehicleCarouselCard({super.key, required this.vehicle, required this.onHistoryTap, required this.onMileageTap, required this.onVehicleUpdated});

  @override
  State<VehicleCarouselCard> createState() => _VehicleCarouselCardState();
}

class _VehicleCarouselCardState extends State<VehicleCarouselCard> {
  final PageController _pageController = PageController();
  int _currentSlide = 0;

  // H EXYPNH LOGIKH TOU 3D MODEL (Fuzzy Search & Validation)
  Future<String?> _fetch3DModelUrl() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    
    // 1. Pairnoume auto pou egrapse o xrhsths, ta kanoume ola mikra kai kovoyme ta kena gyrw gyrw
    String userInput = widget.vehicle.brand.trim().toLowerCase();
    
    // 2. Lhsta me "apagoreymena" genika onomata
    List<String> genericNames = [
      'vw', 'volkswagen', 'toyota', 'audi', 'bmw', 'mercedes', 
      'nissan', 'honda', 'ford', 'fiat', 'peugeot', 'renault',
      'golf', 'yaris', 'polo', 'corolla', 'civic'
    ];

    // An egrapse mono "vw" h "golf" klp...
    if (genericNames.contains(userInput)) {
      return 'NEEDS_SPECIFIC_MODEL'; // Stelnei shma sto UI na zhtisei akrives modelo
    }

    // 3. Katharismos gia eksypnh anazhthsh (Svhnei OLA ta kena)
    // To "Golf MK8" ginetai "golfmk8"
    String cleanInput = userInput.replaceAll(' ', '');

    // 4. Psaksimo sti Vash Dedomennwn (Firebase)
    try {
      // Travaei OLA ta montela apo th vash sou gia na ta tsekarei
      final querySnapshot = await FirebaseFirestore.instance.collection('3d_models').get();
      
      for (var doc in querySnapshot.docs) {
        // Pairnei to onoma toy arxeiou apo to Firebase, ta kanei ola mikra kai svhnei kena
        // Px an to onomases "MK 8" ginetai "mk8"
        String dbModelName = doc.id.toLowerCase().replaceAll(' ', '');
        
        // EKSYPNO FILTRO: An to onoma ths vashs yparxei mesa s' auto pou egrapse o xrhsths
        // (px. user: "volkswagen golf mk8", vash: "mk8" -> TAIPIAZOUN!)
        if (cleanInput.contains(dbModelName) || dbModelName.contains(cleanInput)) {
           return doc.data()['url']; // Vrike to amaxi, fernei to link
        }
      }
    } catch (e) {
      debugPrint('Sfalma anazhthshs 3D sto Firebase: $e');
    }

    // 5. Fallback topiko (gia na douleyei h Lotus stis parousiaseis sou)
    if (cleanInput.contains('lotuseletre')) {
      return 'assets/lotus_eletre.glb';
    }

    // 6. Den vrethike pouthena (To standard minima)
    return null;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    try {
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          widget.vehicle.photoBase64 = base64Encode(bytes);
        });
        widget.onVehicleUpdated(); // Sothike sti vash
      }
    } catch (e) {
      debugPrint("Sfalma kameras: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
            begin: Alignment.topLeft, 
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.transparent, width: 0),
          boxShadow: [
            BoxShadow(color: const Color(0xFF2563EB).withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10)),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.vehicle.brand, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                      child: Text('${widget.vehicle.plate} • ${translateFuel(widget.vehicle.fuelType)}', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12, fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: widget.onMileageTap,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Text(t('mileage'), style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
                          const SizedBox(width: 4),
                          Icon(Icons.edit, size: 12, color: Colors.white.withOpacity(0.6)),
                        ],
                      ),
                      Text(widget.vehicle.dynamicMileage, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // CAROUSEL VIEW (SLIDES)
            SizedBox(
              height: 250, 
              width: double.infinity,
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() { _currentSlide = index; });
                },
                children: [
                  // SLIDE 1: AUTOMATIC 3D MODEL
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: FutureBuilder<String?>(
                      future: _fetch3DModelUrl(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CupertinoActivityIndicator(radius: 15, color: Colors.white));
                        }
                        
                        if (snapshot.hasData) {
                          // An to systhma epiase poly geniko onoma (px sketo "VW")
                          if (snapshot.data == 'NEEDS_SPECIFIC_MODEL') {
                            return Center(
                              child: Text(
                                'Παρακαλώ καταχωρήστε\nακριβές μοντέλο (π.χ. Golf MK8)\nγια την προβολή 3D',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14, height: 1.5)
                              )
                            );
                          }
                          
                          // An to vrike kanonika, deikse to 3D
                          return ModelViewer(
                            src: snapshot.data!,
                            alt: '3D Vehicle Model',
                            autoRotate: true,
                            cameraControls: true, 
                            disableZoom: false,
                            backgroundColor: Colors.transparent,
                            cameraOrbit: '250deg 85deg 2m', 
                            fieldOfView: '60deg', 
                            shadowIntensity: 1, 
                            interactionPrompt: InteractionPrompt.none,
                            environmentImage: 'neutral',
                            exposure: 1.5,
                          );
                        }
                        
                        // An den yparxei katholou sth vash sou
                        return Center(
                          child: Text(
                            t('3d_unavailable'),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14)
                          )
                        );
                      }
                    ),
                  ),

                  // SLIDE 2: USER PHOTO
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        color: Colors.black.withOpacity(0.2),
                        child: widget.vehicle.photoBase64.isNotEmpty
                            ? Image.memory(base64Decode(widget.vehicle.photoBase64), fit: BoxFit.cover, width: double.infinity, height: double.infinity)
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.add_a_photo, color: Colors.white54, size: 40),
                                  const SizedBox(height: 10),
                                  Text(t('add_photo'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 5),
                                  Text(t('take_photo'), style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 15),

            // DOTS INDICATORS
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(2, (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentSlide == index ? 16 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentSlide == index ? Colors.white : Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4)
                ),
              )),
            ),

            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.history, color: Colors.white),
                label: Text(t('history'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.white.withOpacity(0.3)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Colors.white.withOpacity(0.05),
                ),
                onPressed: widget.onHistoryTap,
              ),
            )
          ],
        ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  final String garageId;
  const MainScreen({super.key, required this.garageId});
  
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  int _activeVehicleIndex = 0;
  List<Vehicle> myVehicles = [];

  @override
  void initState() {
    super.initState();
    _loadVehicles().then((_) {
      _autoRenewDates(); 
      _checkMileagePrompt(); 
      _checkAndTriggerPushNotifications(); 
    });
  }

  void _autoRenewDates() {
    bool updated = false;
    for (var car in myVehicles) {
      if (car.insuranceDate.isNotEmpty) {
        try {
          List<String> parts = car.insuranceDate.split('/');
          DateTime insDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          if (insDate.isBefore(DateTime.now())) {
            insDate = DateTime(insDate.year, insDate.month + 6, insDate.day);
            car.insuranceDate = '${insDate.day.toString().padLeft(2, '0')}/${insDate.month.toString().padLeft(2, '0')}/${insDate.year}';
            updated = true;
          }
        } catch (e) {
          debugPrint('Error updating insurance: $e');
        }
      }
      if (car.kteoDate.isNotEmpty) {
        try {
          List<String> parts = car.kteoDate.split('/');
          DateTime kteoDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          if (kteoDate.isBefore(DateTime.now())) {
            kteoDate = DateTime(kteoDate.year + 2, kteoDate.month, kteoDate.day);
            car.kteoDate = '${kteoDate.day.toString().padLeft(2, '0')}/${kteoDate.month.toString().padLeft(2, '0')}/${kteoDate.year}';
            updated = true;
          }
        } catch (e) {
          debugPrint('Error updating KTEO: $e');
        }
      }
    }
    if (updated) {
      _saveVehicles();
    }
  }

  Future<void> _checkAndTriggerPushNotifications() async {
    if (myVehicles.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();

    flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    
    for (var car in myVehicles) {
      int currentKm = int.tryParse(car.dynamicMileage) ?? 0;
      
      int oilInterval = car.fuelType == 'Diesel' ? 20000 : 15000;
      int remainingOil = oilInterval - (currentKm % oilInterval);
      
      if (remainingOil <= 1000 && currentKm > 0) {
        int targetKm = currentKm + remainingOil;
        String notifKey = 'oil_notif_${car.id}_$targetKm';
        bool alreadySent = prefs.getBool(notifKey) ?? false;
        
        if (!alreadySent) {
          _sendLocalPushNotification(
            'CarCare: Ώρα για Service', 
            'Το ${car.brand} πλησιάζει τα ${formatMileage(targetKm.toString())} χλμ. Απομένουν $remainingOil χλμ για αλλαγή λαδιών.'
          );
          await prefs.setBool(notifKey, true);
        }
      }

      if (car.kteoDate.isNotEmpty) {
        try {
          List<String> parts = car.kteoDate.split('/');
          DateTime targetDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          int daysDiff = targetDate.difference(DateTime.now()).inDays;
          
          if (daysDiff > 0 && daysDiff <= 15) {
            String kteoKey = 'kteo_notif_${car.id}_${targetDate.year}';
            bool alreadySent = prefs.getBool(kteoKey) ?? false;
            if (!alreadySent) {
              _sendLocalPushNotification(
                'CarCare: Λήξη ΚΤΕΟ', 
                'Το ΚΤΕΟ για το ${car.brand} λήγει σε $daysDiff ημέρες. Μην το ξεχάσετε!'
              );
              await prefs.setBool(kteoKey, true);
            }
          }
        } catch (e) {
          debugPrint('Sfalma KTEO notification: $e');
        }
      }
    }
  }

  Future<void> _sendLocalPushNotification(String titleStr, String bodyStr) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'carcare_channel', 'CarCare Reminders',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      color: Color(0xFF2563EB),
    );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
    
    await flutterLocalNotificationsPlugin.show(
        id: Random().nextInt(1000), 
        title: titleStr, 
        body: bodyStr, 
        notificationDetails: platformChannelSpecifics,
    );
  }

  void _checkMileagePrompt() {
    if (myVehicles.isEmpty) return;
    Vehicle currentCar = myVehicles[_activeVehicleIndex];
    bool needsUpdate = false;
    
    if (currentCar.lastMileageUpdateDate.isEmpty) {
      needsUpdate = true;
    } else {
      try {
        DateTime lastDate = DateTime.parse(currentCar.lastMileageUpdateDate);
        if (DateTime.now().difference(lastDate).inDays > 365) {
          needsUpdate = true;
        }
      } catch (e) {
        needsUpdate = true;
        debugPrint('Error mileage update date: $e');
      }
    }

    if (needsUpdate) {
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          _showMileageUpdateDialog(currentCar);
        }
      });
    }
  }

  void _showMileageUpdateDialog(Vehicle car) {
    TextEditingController mileageController = TextEditingController(text: car.dynamicMileage);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.speed, color: Color(0xFF2563EB), size: 28),
              const SizedBox(width: 10),
              Expanded(child: Text(t('update_mileage'), style: const TextStyle(fontWeight: FontWeight.bold))),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t('update_mileage_desc'), style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 20),
              TextField(
                controller: mileageController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: t('mileage'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.edit_road),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: Text(t('cancel'), style: const TextStyle(color: Colors.grey))
            ),
            ElevatedButton(
              onPressed: () {
                if (mileageController.text.isNotEmpty) {
                  setState(() {
                    car.mileage = mileageController.text;
                    car.lastMileageUpdateDate = DateTime.now().toIso8601String();
                  });
                  _saveVehicles();
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: Text(t('update_btn'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          ],
        );
      }
    );
  }

  Future<void> _loadVehicles() async {
    try {
      final doc = await FirebaseFirestore.instance.collection('carcare_demo').doc(widget.garageId).get();
      if (doc.exists && doc.data() != null) {
        final List<dynamic> vehiclesJson = doc.data()!['vehicles'] ?? [];
        if (mounted) {
          setState(() {
            myVehicles = vehiclesJson.map<Vehicle>((item) => Vehicle.fromJson(item)).toList();
          });
        }
      }
    } catch (e) {
      debugPrint('Σφάλμα φόρτωσης από Firebase: $e');
    }
  }

  Future<void> _saveVehicles() async {
    try {
      await FirebaseFirestore.instance.collection('carcare_demo').doc(widget.garageId).set({
        'vehicles': myVehicles.map((v) => v.toJson()).toList(),
      });
    } catch (e) {
      debugPrint('Σφάλμα αποθήκευσης στο Firebase: $e');
    }
  }

  String formatMileage(String mileage) {
    if (mileage.isEmpty) return '0';
    return mileage.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
  }

  String calculateTimeRemaining(String dateStr) {
    if (dateStr.isEmpty) return t('not_set');
    try {
      List<String> parts = dateStr.split('/');
      DateTime targetDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
      Duration diff = targetDate.difference(DateTime.now());
      if (diff.isNegative) return t('expired'); 
      if (diff.inDays == 0) return t('expires_today');
      if (diff.inDays > 30) return '${t('expires_in_months')} ${diff.inDays ~/ 30} ${t('months')}';
      return '${t('expires_in_days')} ${diff.inDays} ${t('days')}';
    } catch (e) {
      debugPrint('Error date parsing: $e');
      return t('not_set');
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('savedGarageId');
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [_buildDashboard(), _buildGarage(), _buildSettings(), _buildContact()];
    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)]),
        child: BottomNavigationBar(
          elevation: 0,
          backgroundColor: Theme.of(context).cardColor,
          currentIndex: _currentIndex,
          selectedItemColor: const Color(0xFF2563EB), 
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          onTap: (index) => setState(() => _currentIndex = index),
          items: [
            BottomNavigationBarItem(icon: const Icon(Icons.dashboard_rounded), label: t('home')),
            BottomNavigationBarItem(icon: const Icon(Icons.directions_car), label: t('garage')),
            BottomNavigationBarItem(icon: const Icon(Icons.settings_rounded), label: t('settings')),
            BottomNavigationBarItem(icon: const Icon(Icons.location_on), label: t('contact')),
          ],
        ),
      ),
    );
  }

  Widget _buildContact() {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: Text(t('contact'), style: const TextStyle(fontWeight: FontWeight.bold)), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipOval(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(8),
                child: Image.asset(
                  'assets/car.png', 
                  width: 80, height: 80, fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.store, size: 80),
                ),
              ),
            ),
            const SizedBox(height: 15),
            const Text('CARCARE HQ', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            const Text('Λεωφ. Κηφισίας 1, Αθήνα 115 23', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 30),
            
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: const LatLng(37.9866, 23.7545),
                    initialZoom: 16.0,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
                      userAgentPackageName: 'com.carcare.demo',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: const LatLng(37.9866, 23.7545),
                          width: 80,
                          height: 80,
                          child: const Icon(Icons.location_on, color: Colors.red, size: 50),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            
            Container(
              width: double.infinity,
              height: 55,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                gradient: const LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF1E3A8A)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2563EB).withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5)
                  )
                ]
              ),
              child: ElevatedButton.icon(
                onPressed: () async {
                  final Uri phoneUri = Uri(scheme: 'tel', path: '2100000000'); 
                  if (await canLaunchUrl(phoneUri)) {
                    await launchUrl(phoneUri);
                  }
                }, 
                icon: const Icon(Icons.call, color: Colors.white), 
                label: const Text('Καλέστε μας: 210-0000000', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSettings() {
    bool isDark = appProvider.themeMode == ThemeMode.dark;
    
    return Scaffold(
      appBar: AppBar(title: Text(t('settings'), style: const TextStyle(fontWeight: FontWeight.bold)), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
            ),
            child: SwitchListTile(
              title: Text(t('dark_mode'), style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(t('dark_mode_desc')),
              secondary: Icon(Icons.dark_mode, color: isDark ? Colors.amber : Colors.blueGrey),
              value: isDark,
              onChanged: (value) => appProvider.toggleTheme(value),
              activeThumbColor: Colors.white,
              activeTrackColor: const Color(0xFF2563EB),
            ),
          ),
          const SizedBox(height: 15),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
            ),
            child: ListTile(
              leading: const Icon(Icons.language, color: Colors.blueGrey),
              title: Text(t('language'), style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(appProvider.isEnglish ? 'English' : 'Ελληνικά'),
              trailing: const Icon(Icons.swap_horiz, color: Colors.grey),
              onTap: () {
                appProvider.toggleLanguage(!appProvider.isEnglish);
              },
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: _logout, 
            icon: const Icon(Icons.logout, color: Colors.white), 
            label: Text(t('logout'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    bool isDark = appProvider.themeMode == ThemeMode.dark;

    if (myVehicles.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipOval(
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(2),
                  child: Image.asset(
                    'assets/car.png', 
                    width: 28, height: 28, fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Icon(Icons.directions_car, color: isDark ? Colors.white : const Color(0xFF2563EB)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text('CARCARE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, color: isDark ? Colors.white : const Color(0xFF1E293B))),
            ],
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.time_to_leave_rounded, size: 80, color: Colors.grey.withOpacity(0.5)),
              const SizedBox(height: 20),
              Text(t('empty_garage'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    Vehicle currentVehicle = myVehicles[_activeVehicleIndex];
    int currentKm = int.tryParse(currentVehicle.dynamicMileage) ?? 0;
    bool isElectric = currentVehicle.fuelType == 'Ηλεκτρικό';
    bool isHybrid = currentVehicle.fuelType == 'Υβριδικό' || currentVehicle.fuelType == 'Plug-in Hybrid';

    int oilInterval = 15000;
    int beltInterval = 90000;
    
    if (currentVehicle.fuelType == 'Diesel') {
      oilInterval = 20000;
      beltInterval = 120000;
    }

    int remainingOil = oilInterval - (currentKm % oilInterval);
    int remainingBelt = beltInterval - (currentKm % beltInterval);
    int remainingBrakes = 40000 - (currentKm % 40000);
    int remainingTires = 35000 - (currentKm % 35000);

    List<Widget> reminders = [];

    if (!isElectric) {
      reminders.add(_buildReminderCard(t('oil_filter'), '${t('in_km')} ${formatMileage(remainingOil.toString())} ${t('km')}', Icons.water_drop, const Color(0xFFF59E0B)));
      reminders.add(_buildReminderCard(t('timing_belt'), '${t('in_km')} ${formatMileage(remainingBelt.toString())} ${t('km')}', Icons.settings, const Color(0xFF2563EB)));
    }
    if (isElectric || isHybrid) {
      reminders.add(_buildReminderCard(isHybrid ? t('hybrid_battery') : t('ev_battery'), t('annual_check'), Icons.electric_bolt, const Color(0xFFF59E0B)));
      reminders.add(_buildReminderCard(t('brake_fluid'), '${t('in_km')} ${formatMileage(remainingBrakes.toString())} ${t('km')}', Icons.opacity, const Color(0xFF00B0F0)));
    }
    reminders.add(_buildReminderCard(t('tires'), '${t('in_km')} ${formatMileage(remainingTires.toString())} ${t('km')}', Icons.donut_large, Colors.blueGrey));
    reminders.add(_buildReminderCard(t('insurance'), calculateTimeRemaining(currentVehicle.insuranceDate), Icons.shield, const Color(0xFFEF4444), isExpired: calculateTimeRemaining(currentVehicle.insuranceDate).contains('!')));
    reminders.add(_buildReminderCard(t('mot'), calculateTimeRemaining(currentVehicle.kteoDate), Icons.car_crash, const Color(0xFF10B981), isExpired: calculateTimeRemaining(currentVehicle.kteoDate).contains('!')));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(2),
                child: Image.asset(
                  'assets/car.png', 
                  width: 28, height: 28, fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Icon(Icons.directions_car, color: isDark ? Colors.white : const Color(0xFF2563EB)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text('CARCARE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, color: isDark ? Colors.white : const Color(0xFF1E293B))),
          ],
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          physics: const BouncingScrollPhysics(),
          children: [
            VehicleCarouselCard( 
              vehicle: currentVehicle,
              onHistoryTap: () => _openHistoryScreen(currentVehicle),
              onMileageTap: () => _showMileageUpdateDialog(currentVehicle),
              onVehicleUpdated: _saveVehicles,
            ),
            const SizedBox(height: 25),
            Text(t('reminders'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            ...reminders,
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderCard(String title, String subtitle, IconData icon, Color iconColor, {bool isExpired = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Text(subtitle, style: TextStyle(color: isExpired ? Colors.red : Colors.grey, fontWeight: isExpired ? FontWeight.bold : FontWeight.normal)),
        trailing: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        ),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ServiceDetailScreen(serviceType: title, icon: icon, color: iconColor))),
      ),
    );
  }

  Widget _buildGarage() {
    bool isDark = appProvider.themeMode == ThemeMode.dark;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(2),
                child: Image.asset(
                  'assets/car.png', 
                  width: 28, height: 28, fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Icon(Icons.directions_car, color: isDark ? Colors.white : const Color(0xFF2563EB)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text('CARCARE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, color: isDark ? Colors.white : const Color(0xFF1E293B))),
          ],
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF2563EB),
        elevation: 4,
        onPressed: () => _openVehicleForm(null), 
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        itemCount: myVehicles.length,
        itemBuilder: (context, index) {
          final car = myVehicles[index];
          bool isActive = index == _activeVehicleIndex;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.only(bottom: 15),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: isActive ? const Color(0xFF2563EB) : Colors.transparent, width: 2),
              boxShadow: [BoxShadow(color: isActive ? const Color(0xFF2563EB).withOpacity(0.2) : Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(15),
              onTap: () => setState(() { _activeVehicleIndex = index; _currentIndex = 0; }),
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isActive ? const Color(0xFF2563EB) : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12)
                ),
                child: Icon(Icons.directions_car, color: isActive ? Colors.white : Colors.grey),
              ),
              title: Text(car.brand, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              subtitle: Text('${car.plate} \n${translateFuel(car.fuelType)} • ${formatMileage(car.dynamicMileage)} ${t('km')}', style: const TextStyle(height: 1.4)),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.edit_outlined, color: Color(0xFF2563EB)), onPressed: () => _openVehicleForm(car, index)),
                  IconButton(icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444)), onPressed: () {
                    setState(() {
                      myVehicles.removeAt(index);
                      if (_activeVehicleIndex >= myVehicles.length) {
                        _activeVehicleIndex = 0;
                      }
                      _saveVehicles();
                    });
                  }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openVehicleForm(Vehicle? carToEdit, [int? index]) async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => AddVehicleScreen(vehicleToEdit: carToEdit)));
    if (result != null) {
      setState(() {
        if (carToEdit == null) {
          myVehicles.add(Vehicle(
            id: DateTime.now().toString(), 
            brand: result['brand'], plate: result['plate'], mileage: result['mileage'], kteoDate: result['kteoDate'], 
            insuranceDate: result['insuranceDate'], fuelType: result['fuelType'], history: [], 
            lastMileageUpdateDate: DateTime.now().toIso8601String(),
            dailyKm: result['dailyKm']
          ));
          _activeVehicleIndex = myVehicles.length - 1;
        } else {
          carToEdit.brand = result['brand']; carToEdit.plate = result['plate']; carToEdit.mileage = result['mileage']; 
          carToEdit.kteoDate = result['kteoDate']; carToEdit.insuranceDate = result['insuranceDate']; carToEdit.fuelType = result['fuelType'];
          carToEdit.dailyKm = result['dailyKm'];
        }
        _saveVehicles();
      });
    }
  }

  Future<void> _openHistoryScreen(Vehicle car) async {
    await Navigator.push(context, MaterialPageRoute(builder: (context) => ServiceHistoryScreen(vehicle: car, onHistoryUpdated: _saveVehicles)));
  }
}

class ServiceHistoryScreen extends StatefulWidget {
  final Vehicle vehicle;
  final VoidCallback onHistoryUpdated;
  const ServiceHistoryScreen({super.key, required this.vehicle, required this.onHistoryUpdated});
  @override
  State<ServiceHistoryScreen> createState() => _ServiceHistoryScreenState();
}

class _ServiceHistoryScreenState extends State<ServiceHistoryScreen> {
  Future<void> _generatePdf() async {
    final font = await PdfGoogleFonts.robotoRegular();
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(t('pdf_title'), style: pw.TextStyle(font: font, fontSize: 24, fontWeight: pw.FontWeight.bold, color: const PdfColor(0.14, 0.38, 0.92))),
              pw.SizedBox(height: 10),
              pw.Text('${t('pdf_vehicle')} ${widget.vehicle.brand} (${translateFuel(widget.vehicle.fuelType)})', style: pw.TextStyle(font: font, fontSize: 18)),
              pw.Text('${t('pdf_plate')} ${widget.vehicle.plate}', style: pw.TextStyle(font: font, fontSize: 16)),
              pw.Text('${t('pdf_mileage')} ${widget.vehicle.dynamicMileage} ${t('km')}', style: pw.TextStyle(font: font, fontSize: 16)),
              pw.Divider(),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                context: context,
                cellStyle: pw.TextStyle(font: font),
                headerStyle: pw.TextStyle(font: font, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColor(0.0, 0.32, 0.8)), 
                data: <List<String>>[
                  <String>[t('pdf_date'), t('pdf_task'), t('pdf_cost')],
                  ...widget.vehicle.history.map((record) => [record.date, record.title, '${record.cost} €']),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text('${t('pdf_total')} ${_calculateTotalCost().toStringAsFixed(0)} €', style: pw.TextStyle(font: font, fontSize: 18, fontWeight: pw.FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save(), name: 'Service_Book_${widget.vehicle.plate}.pdf');
  }

  void _addRecord() {
    showDialog(
      context: context,
      builder: (context) {
        String title = ''; String cost = '';
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text(t('new_task'), style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(decoration: InputDecoration(labelText: t('description'), border: const OutlineInputBorder()), onChanged: (v) => title = v),
              const SizedBox(height: 10),
              TextField(
                decoration: InputDecoration(labelText: t('cost'), border: const OutlineInputBorder()), 
                keyboardType: TextInputType.number, 
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (v) => cost = v
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(t('cancel'), style: const TextStyle(color: Colors.grey))),
            ElevatedButton(
              onPressed: () {
                if (title.isNotEmpty) {
                  setState(() {
                    widget.vehicle.history.add(ServiceRecord(date: '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}', title: title, cost: cost.isEmpty ? '0' : cost));
                  });
                  widget.onHistoryUpdated();
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: Text(t('add'), style: const TextStyle(color: Colors.white)),
            )
          ],
        );
      },
    );
  }

  double _calculateTotalCost() {
    double total = 0;
    for (var record in widget.vehicle.history) {
      total += double.tryParse(record.cost) ?? 0; 
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t('history'), style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [IconButton(icon: const Icon(Icons.picture_as_pdf, color: Color(0xFFEF4444)), onPressed: _generatePdf)],
      ),
      floatingActionButton: FloatingActionButton(onPressed: _addRecord, backgroundColor: const Color(0xFF2563EB), child: const Icon(Icons.add, color: Colors.white)),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20), padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF1E293B)]),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(t('total_expenses'), style: const TextStyle(color: Colors.white, fontSize: 16)),
                Text('${_calculateTotalCost().toStringAsFixed(0)} €', style: const TextStyle(color: Color(0xFF10B981), fontSize: 26, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Expanded(
            child: widget.vehicle.history.isEmpty
                ? Center(child: Text(t('no_history'), style: const TextStyle(color: Colors.grey)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: widget.vehicle.history.length,
                    itemBuilder: (context, index) {
                      final record = widget.vehicle.history[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.grey.withOpacity(0.1)),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)],
                        ),
                        child: ListTile(
                          leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.blueGrey.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.build_rounded, color: Colors.blueGrey)),
                          title: Text(record.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(record.date),
                          trailing: Text('${record.cost} €', style: const TextStyle(fontSize: 16, color: Color(0xFF10B981), fontWeight: FontWeight.bold)),
                          onLongPress: () {
                            setState(() => widget.vehicle.history.removeAt(index));
                            widget.onHistoryUpdated();
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class StrictPlateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    String text = newValue.text.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    String formatted = '';
    for (int i = 0; i < text.length; i++) {
      if (i < 3) { 
        if (RegExp(r'[A-Z]').hasMatch(text[i])) {
          formatted += text[i]; 
        }
      } 
      else if (i == 3 && formatted.length == 3) { 
        formatted += '-'; 
        if (RegExp(r'[0-9]').hasMatch(text[i])) {
          formatted += text[i]; 
        }
      } 
      else if (i > 3 && formatted.length >= 4) { 
        if (RegExp(r'[0-9]').hasMatch(text[i]) && formatted.length < 8) {
          formatted += text[i]; 
        }
      }
    }
    return TextEditingValue(text: formatted, selection: TextSelection.collapsed(offset: formatted.length));
  }
}

class AddVehicleScreen extends StatefulWidget {
  final Vehicle? vehicleToEdit;
  const AddVehicleScreen({super.key, this.vehicleToEdit});
  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final TextEditingController _plateController = TextEditingController();
  final TextEditingController _mileageController = TextEditingController();
  final TextEditingController _kteoController = TextEditingController();
  final TextEditingController _insuranceController = TextEditingController();
  final TextEditingController _dailyKmController = TextEditingController(text: '30'); 
  
  String _selectedBrand = '';
  String _selectedFuel = 'Βενζίνη';
  List<String> _availableFuels = ['Βενζίνη', 'Diesel', 'Υβριδικό', 'Ηλεκτρικό', 'Plug-in Hybrid'];

  static const Map<String, List<String>> vehicleDatabase = {
    'Lotus Eletre': ['Ηλεκτρικό'],
    'Toyota Yaris': ['Βενζίνη', 'Υβριδικό'],
    'Toyota Yaris Cross': ['Βενζίνη', 'Υβριδικό'],
    'Toyota Corolla': ['Βενζίνη', 'Υβριδικό'],
    'Toyota C-HR': ['Υβριδικό', 'Plug-in Hybrid'],
    'Toyota RAV4': ['Υβριδικό', 'Plug-in Hybrid'],
    'Volkswagen Golf': ['Βενζίνη', 'Diesel', 'Υβριδικό'], 
    'Volkswagen Tiguan': ['Βενζίνη', 'Diesel', 'Υβριδικό'],
    'Volkswagen ID.4': ['Ηλεκτρικό'],
    'Volkswagen Polo': ['Βενζίνη', 'Diesel'],
  };

  @override
  void initState() {
    super.initState();
    if (widget.vehicleToEdit != null) {
      _selectedBrand = widget.vehicleToEdit!.brand;
      _plateController.text = widget.vehicleToEdit!.plate;
      _mileageController.text = widget.vehicleToEdit!.dynamicMileage;
      _kteoController.text = widget.vehicleToEdit!.kteoDate;
      _insuranceController.text = widget.vehicleToEdit!.insuranceDate;
      _dailyKmController.text = widget.vehicleToEdit!.dailyKm.toString();
      _updateFuelRules(_selectedBrand, initialFuel: widget.vehicleToEdit!.fuelType);
    }
  }

  void _updateFuelRules(String brandText, {String? initialFuel}) {
    String lower = brandText.trim().toLowerCase();
    List<String> newFuels = ['Βενζίνη', 'Diesel', 'Υβριδικό', 'Ηλεκτρικό', 'Plug-in Hybrid'];

    for (var entry in vehicleDatabase.entries) {
      if (entry.key.toLowerCase() == lower) {
        newFuels = List.from(entry.value);
        break;
      }
    }

    setState(() {
      _availableFuels = newFuels;
      if (initialFuel != null && _availableFuels.contains(initialFuel)) {
        _selectedFuel = initialFuel;
      } else if (!_availableFuels.contains(_selectedFuel)) {
        _selectedFuel = _availableFuels.first;
      }
    });
  }

  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (picked != null) {
      setState(() => controller.text = '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}');
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isFuelLocked = _availableFuels.length == 1;

    return Scaffold(
      appBar: AppBar(title: Text(widget.vehicleToEdit != null ? t('edit_vehicle') : t('new_vehicle'), style: const TextStyle(fontWeight: FontWeight.bold))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Autocomplete<String>(
              initialValue: TextEditingValue(text: _selectedBrand),
              optionsBuilder: (v) {
                if (v.text.isEmpty) {
                  return vehicleDatabase.keys;
                }
                return vehicleDatabase.keys.where((option) => option.toLowerCase().contains(v.text.toLowerCase()));
              },
              onSelected: (selection) {
                _selectedBrand = selection;
                _updateFuelRules(selection);
              },
              fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  onChanged: (value) {
                    _selectedBrand = value;
                    _updateFuelRules(value);
                  },
                  decoration: InputDecoration(
                    labelText: t('brand_model'), 
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.directions_car),
                  ),
                );
              },
            ),
            const SizedBox(height: 15),
            
            DropdownButtonFormField<String>(
              key: ValueKey(_selectedFuel + _availableFuels.join()),
              initialValue: _selectedFuel,
              decoration: InputDecoration(
                labelText: isFuelLocked ? t('fuel_locked') : t('fuel_type'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(
                  _selectedFuel == 'Ηλεκτρικό' ? Icons.electric_car : Icons.local_gas_station,
                  color: _selectedFuel == 'Ηλεκτρικό' ? Colors.amber : null,
                ),
              ),
              items: _availableFuels.map((String value) {
                return DropdownMenuItem<String>(value: value, child: Text(translateFuel(value)));
              }).toList(),
              onChanged: isFuelLocked ? null : (newValue) => setState(() => _selectedFuel = newValue!),
            ),
            const SizedBox(height: 15),

            TextField(controller: _plateController, inputFormatters: [StrictPlateFormatter()], decoration: InputDecoration(labelText: t('plate'), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), prefixIcon: const Icon(Icons.pin))),
            const SizedBox(height: 15),
            TextField(
              controller: _mileageController, 
              keyboardType: TextInputType.number, 
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: t('mileage'), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), prefixIcon: const Icon(Icons.speed))
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _dailyKmController, 
              keyboardType: TextInputType.number, 
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: t('daily_km'), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), prefixIcon: const Icon(Icons.route))
            ),
            const SizedBox(height: 15),
            TextField(controller: _insuranceController, readOnly: true, onTap: () => _selectDate(context, _insuranceController), decoration: InputDecoration(labelText: t('ins_expiry'), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), prefixIcon: const Icon(Icons.shield))),
            const SizedBox(height: 15),
            TextField(controller: _kteoController, readOnly: true, onTap: () => _selectDate(context, _kteoController), decoration: InputDecoration(labelText: t('mot_expiry'), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), prefixIcon: const Icon(Icons.car_crash))),
            const SizedBox(height: 30),
            
            Container(
              width: double.infinity, 
              height: 55,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                gradient: const LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF1E3A8A)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2563EB).withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5)
                  )
                ]
              ),
              child: ElevatedButton(
                onPressed: () {
                  if (_dailyKmController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Τα ημερήσια χιλιόμετρα είναι υποχρεωτικά!', style: TextStyle(color: Colors.white)), 
                        backgroundColor: Colors.red
                      )
                    );
                    return; 
                  }

                  Navigator.pop(context, {
                    'brand': _selectedBrand.isNotEmpty ? _selectedBrand : t('unknown'), 
                    'plate': _plateController.text.isNotEmpty ? _plateController.text : '---', 
                    'mileage': _mileageController.text.isNotEmpty ? _mileageController.text : '0', 
                    'kteoDate': _kteoController.text, 
                    'insuranceDate': _insuranceController.text, 
                    'fuelType': _selectedFuel,
                    'dailyKm': int.tryParse(_dailyKmController.text) ?? 30
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent, 
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))
                ),
                child: Text(t('save'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class ServiceDetailScreen extends StatelessWidget {
  final String serviceType;
  final IconData icon;
  final Color color;
  
  const ServiceDetailScreen({super.key, required this.serviceType, required this.icon, required this.color});

  String _getServiceDescription() {
    if (serviceType == t('oil_filter')) return t('info_oil_filter');
    if (serviceType == t('timing_belt')) return t('info_timing_belt');
    if (serviceType == t('hybrid_battery')) return t('info_hybrid_battery');
    if (serviceType == t('ev_battery')) return t('info_ev_battery');
    if (serviceType == t('brake_fluid')) return t('info_brake_fluid');
    if (serviceType == t('tires')) return t('info_tires');
    if (serviceType == t('insurance')) return t('info_insurance');
    if (serviceType == t('mot')) return t('info_mot');
    return 'Λεπτομέρειες για την επιλεγμένη υπηρεσία.';
  }

  String _getEstimatedTime() {
    if (serviceType == t('oil_filter')) return '~30 λεπτά';
    if (serviceType == t('timing_belt')) return '~3 ώρες';
    if (serviceType == t('hybrid_battery') || serviceType == t('ev_battery')) return '~1 ώρα';
    if (serviceType == t('brake_fluid')) return '~45 λεπτά';
    if (serviceType == t('tires')) return '~40 λεπτά';
    return '-';
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(title: Text(serviceType, style: const TextStyle(fontWeight: FontWeight.bold))),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 80, color: color),
              ),
            ),
            const SizedBox(height: 40),
            
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Πληροφορίες:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(_getServiceDescription(), style: const TextStyle(fontSize: 16, height: 1.5)),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.timer, color: Colors.amber),
                      const SizedBox(width: 10),
                      Text('${t('est_time')} ${_getEstimatedTime()}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
            
            const Spacer(),
            
            Container(
              width: double.infinity,
              height: 55,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                gradient: const LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF1E3A8A)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2563EB).withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5)
                  )
                ]
              ),
              child: ElevatedButton.icon(
                onPressed: () async {
                  final Uri phoneUri = Uri(scheme: 'tel', path: '2100000000');
                  if (await canLaunchUrl(phoneUri)) {
                    await launchUrl(phoneUri);
                  }
                },
                icon: const Icon(Icons.calendar_month, color: Colors.white),
                label: Text(t('book_appointment'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}