import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:get_it/get_it.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import 'package:chatify/providers/authentication_provider.dart';
import './services/navigation_service.dart';
import './services/database_service.dart';
import './services/media_service.dart';
import './services/cloud_storage_service.dart';

import './pages/splash_page.dart';
import './pages/login_page.dart';
import './pages/register_page.dart';
import './pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Activate Firebase App Check
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.playIntegrity,
  );

  _registerServices(); // ✅ REQUIRED

  runApp(
    SplashPage(
      key: UniqueKey(),
      onInitializationComplete: () {
        runApp(
          MainApp(),
        );
      },
    ),
  );
}

/// ✅ ONLY REQUIRED GetIt REGISTRATION
void _registerServices() {
  final getIt = GetIt.instance;

  if (!getIt.isRegistered<NavigationService>()) {
    getIt.registerLazySingleton<NavigationService>(
            () => NavigationService());
  }

  if (!getIt.isRegistered<DatabaseService>()) {
    getIt.registerLazySingleton<DatabaseService>(
            () => DatabaseService());
  }

  if (!getIt.isRegistered<MediaService>()) {
    getIt.registerLazySingleton<MediaService>(
            () => MediaService());
  }

  if (!getIt.isRegistered<CloudStorageService>()) {
    getIt.registerLazySingleton<CloudStorageService>(
            () => CloudStorageService());
  }
}

class MainApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthenticationProvider>(
          create: (BuildContext context) {
            return AuthenticationProvider();
          },
        ),
      ],
      child: MaterialApp(
        title: 'Chatify',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          // Primary color scheme
          primaryColor: Color.fromRGBO(88, 86, 214, 1.0),
          colorScheme: ColorScheme.dark(
            primary: Color.fromRGBO(88, 86, 214, 1.0),
            secondary: Color.fromRGBO(131, 58, 180, 1.0),
            surface: Color.fromRGBO(30, 29, 37, 1.0),
            background: Color.fromRGBO(36, 35, 49, 1.0),
          ),

          // Background colors
          dialogBackgroundColor: Color.fromRGBO(30, 29, 37, 1.0),
          scaffoldBackgroundColor: Color.fromRGBO(36, 35, 49, 1.0),

          // Card theme
          // cardTheme: CardTheme(
          //   color: Color.fromRGBO(30, 29, 37, 1.0),
          //   elevation: 8,
          //   shadowColor: Colors.black.withOpacity(0.3),
          //   shape: RoundedRectangleBorder(
          //     borderRadius: BorderRadius.circular(16),
          //   ),
          // ),

          // AppBar theme
          appBarTheme: AppBarTheme(
            backgroundColor: Color.fromRGBO(30, 29, 37, 1.0),
            elevation: 0,
            centerTitle: true,
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
            iconTheme: IconThemeData(
              color: Colors.white,
            ),
          ),

          // Bottom navigation bar theme
          bottomNavigationBarTheme: BottomNavigationBarThemeData(
            backgroundColor: Color.fromRGBO(30, 29, 37, 1.0),
            selectedItemColor: Color.fromRGBO(88, 86, 214, 1.0),
            unselectedItemColor: Colors.grey[400],
            selectedIconTheme: IconThemeData(size: 28),
            unselectedIconTheme: IconThemeData(size: 24),
            type: BottomNavigationBarType.fixed,
            elevation: 16,
          ),

          // Input decoration theme
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Color.fromRGBO(30, 29, 37, 1.0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.grey.withOpacity(0.2),
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Color.fromRGBO(88, 86, 214, 1.0),
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.red,
                width: 1,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.red,
                width: 2,
              ),
            ),
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: 14,
            ),
            labelStyle: TextStyle(
              color: Colors.grey[300],
              fontSize: 14,
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
          ),

          // Elevated button theme
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color.fromRGBO(88, 86, 214, 1.0),
              foregroundColor: Colors.white,
              elevation: 4,
              shadowColor: Color.fromRGBO(88, 86, 214, 0.5),
              padding: EdgeInsets.symmetric(
                horizontal: 32,
                vertical: 16,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),

          // Text button theme
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: Color.fromRGBO(88, 86, 214, 1.0),
              textStyle: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          // Icon theme
          iconTheme: IconThemeData(
            color: Colors.white,
            size: 24,
          ),

          // Text theme
          textTheme: TextTheme(
            displayLarge: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
            displayMedium: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            displaySmall: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
            headlineMedium: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
            bodyLarge: TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
            bodyMedium: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
            bodySmall: TextStyle(
              color: Colors.grey[400],
              fontSize: 12,
            ),
          ),

          // Divider theme
          dividerTheme: DividerThemeData(
            color: Colors.grey.withOpacity(0.2),
            thickness: 1,
            space: 1,
          ),

          // Floating action button theme
          floatingActionButtonTheme: FloatingActionButtonThemeData(
            backgroundColor: Color.fromRGBO(88, 86, 214, 1.0),
            foregroundColor: Colors.white,
            elevation: 6,
          ),

          // Chip theme
          chipTheme: ChipThemeData(
            backgroundColor: Color.fromRGBO(30, 29, 37, 1.0),
            deleteIconColor: Colors.white,
            labelStyle: TextStyle(color: Colors.white),
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        navigatorKey: NavigationService.navigatorKey,
        initialRoute: '/login',
        routes: {
          '/login': (BuildContext _context) => LoginPage(),
          '/register': (BuildContext _context) => RegisterPage(),
          '/home': (BuildContext _context) => HomePage(),
        },
      ),
    );
  }
}