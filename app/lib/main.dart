// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'services/email_service.dart';
import 'package:http/http.dart' as http;
import 'dart:ui' as ui;
import 'dart:html' as html;
import 'mjpeg_view_stub.dart'
    if (dart.library.html) 'mjpeg_view_web.dart';

// Constants
class AppConstants {
  static const List<String> adminEmails = [
    'reebaikrox@gmail.com', // Replace with your actual admin email
  ];
  
  static const List<Color> gradientColors = [
    Color(0xFF0F0F23),
    Color(0xFF1A1A2E),
    Color(0xFF16213E),
    Color(0xFF0F3460),
  ];
  
  static const List<double> gradientStops = [0.0, 0.3, 0.7, 1.0];
}

// Utility Classes
class AppUtils {
  static bool isAdmin(String email) {
    // Check hardcoded admin emails first (for initial setup)
    if (AppConstants.adminEmails.contains(email)) {
      return true;
    }
    
    // TODO: In the future, you can check the database role here
    // For now, we'll use the hardcoded list for simplicity
    return false;
  }
  
  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }
  
  static void showSnackBar(BuildContext context, String message, {Color? backgroundColor}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
      ),
    );
  }
}

// Custom Widgets
class GradientContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final List<Color>? colors;
  
  const GradientContainer({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors ?? [Colors.grey.shade800, Colors.grey.shade900],
        ),
        borderRadius: borderRadius,
      ),
      child: child,
    );
  }
}

class IconContainer extends StatelessWidget {
  final IconData icon;
  final List<Color> colors;
  final double size;
  final EdgeInsetsGeometry? padding;
  
  const IconContainer({
    super.key,
    required this.icon,
    required this.colors,
    this.size = 24,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: colors.first.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: size),
    );
  }
}

class AppBarWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> iconColors;
  final List<Widget>? actions;
  
  const AppBarWidget({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColors,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.grey.shade900.withOpacity(0.8),
            Colors.grey.shade800.withOpacity(0.8),
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        children: [
          IconContainer(
            icon: icon,
            colors: iconColors,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          if (actions != null) ...[
            const SizedBox(width: 16),
            ...actions!,
          ],
        ],
      ),
    );
  }
}

class UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback? onDelete;
  final VoidCallback? onPromote;
  final VoidCallback? onDemote;
  final VoidCallback? onBlock;
  final VoidCallback? onUnblock;
  final bool isAdmin;
  final bool isPending;
  final bool isBlocked;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  
  const UserCard({
    super.key,
    required this.user,
    this.onDelete,
    this.onPromote,
    this.onDemote,
    this.onBlock,
    this.onUnblock,
    this.isAdmin = false,
    this.isPending = false,
    this.isBlocked = false,
    this.onApprove,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final userIsAdmin = user['role'] == 'admin';
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(15),
          child: GradientContainer(
            padding: const EdgeInsets.all(16),
            borderRadius: BorderRadius.circular(15),
            child: Row(
              children: [
                IconContainer(
                  icon: userIsAdmin ? Icons.admin_panel_settings : Icons.person,
                  colors: userIsAdmin 
                      ? [Colors.orange.shade400, Colors.red.shade400]
                      : [Colors.blue.shade400, Colors.purple.shade400],
                  size: 20,
                  padding: const EdgeInsets.all(10),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['name'] ?? user['email'],
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        user['email'],
                        style: GoogleFonts.inter(
                          color: Colors.grey.shade400,
                          fontSize: 14,
                        ),
                      ),
                      if (user['added'] != null)
                        Text(
                          'Added: ${AppUtils.formatDate(user['added'])}',
                          style: GoogleFonts.inter(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                // Action buttons based on user status
                if (isPending) ...[
                  // For pending users: Approve and Reject
                  if (onApprove != null)
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.check, color: Colors.green, size: 18),
                      ),
                      tooltip: 'Approve User',
                      onPressed: onApprove,
                    ),
                  if (onReject != null)
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.close, color: Colors.red, size: 18),
                      ),
                      tooltip: 'Reject User',
                      onPressed: onReject,
                    ),
                ] else if (isBlocked) ...[
                  // For blocked users: Unblock and Delete
                  if (onUnblock != null)
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.lock_open, color: Colors.blue, size: 18),
                      ),
                      tooltip: 'Unblock User',
                      onPressed: onUnblock,
                    ),
                  if (onDelete != null)
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.delete, color: Colors.red, size: 18),
                      ),
                      tooltip: 'Delete User',
                      onPressed: onDelete,
                    ),
                ] else if (isAdmin) ...[
                  // For admin users: Demote and Delete
                  if (onDemote != null)
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.arrow_downward, color: Colors.orange, size: 18),
                      ),
                      tooltip: 'Demote to User',
                      onPressed: onDemote,
                    ),
                  if (onDelete != null)
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.delete, color: Colors.red, size: 18),
                      ),
                      tooltip: 'Delete User',
                      onPressed: onDelete,
                    ),
                ] else ...[
                  // For approved regular users: Promote, Block, and Delete
                  if (onPromote != null)
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.arrow_upward, color: Colors.green, size: 18),
                      ),
                      tooltip: 'Promote to Admin',
                      onPressed: onPromote,
                    ),
                  if (onBlock != null)
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.block, color: Colors.orange, size: 18),
                      ),
                      tooltip: 'Block User',
                      onPressed: onBlock,
                    ),
                  if (onDelete != null)
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.delete, color: Colors.red, size: 18),
                      ),
                      tooltip: 'Delete User',
                      onPressed: onDelete,
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EmptyStateWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  
  const EmptyStateWidget({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.grey.shade600, Colors.grey.shade700],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 48),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 18,
              color: Colors.white70,
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Form Components
class StyledTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData prefixIcon;
  final bool obscureText;
  final String? Function(String?)? validator;
  
  const StyledTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.prefixIcon,
    this.obscureText = false,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.grey.shade800.withOpacity(0.6),
            Colors.grey.shade700.withOpacity(0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        style: GoogleFonts.inter(
          color: Colors.white,
          fontSize: 16,
        ),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.blue.shade400.withOpacity(0.3),
                  Colors.purple.shade400.withOpacity(0.3),
                ],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(prefixIcon, color: Colors.white70),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }
}

class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final List<Color>? colors;
  final double? width;
  final double height;
  
  const GradientButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.colors,
    this.width,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width, // Only use width if provided
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors ?? [Colors.blue.shade600, Colors.purple.shade600],
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: (colors?.first ?? Colors.blue.shade600).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(15),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    text,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class ErrorMessageWidget extends StatelessWidget {
  final String message;
  
  const ErrorMessageWidget({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.inter(color: Colors.red, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class LogoSection extends StatelessWidget {
  final String title;
  final String subtitle;
  
  const LogoSection({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.blue.shade400,
                Colors.purple.shade400,
              ],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.blue.shade400.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: const Icon(
            Icons.security,
            size: 48,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: GoogleFonts.inter(
            fontSize: 16,
            color: Colors.white70,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class FormContainer extends StatelessWidget {
  final Widget child;
  
  const FormContainer({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.grey.shade800.withOpacity(0.8),
            Colors.grey.shade900.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(32),
      child: child,
    );
  }
}

class DashboardCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> iconColors;
  final VoidCallback? onTap;
  final Widget? trailing;
  
  const DashboardCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColors,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.grey.shade800.withOpacity(0.8),
                  Colors.grey.shade900.withOpacity(0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                IconContainer(
                  icon: icon,
                  colors: iconColors,
                  size: 28,
                  padding: const EdgeInsets.all(12),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
                if (onTap != null)
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white54,
                    size: 16,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyComR4sQmvyoYf86-6YvFWetDUhmiw4t9s",
        authDomain: "iot-security-system-a91e5.firebaseapp.com",
        databaseURL: "https://iot-security-system-a91e5-default-rtdb.asia-southeast1.firebasedatabase.app",
        projectId: "iot-security-system-a91e5",
        storageBucket: "iot-security-system-a91e5.appspot.com",
        messagingSenderId: "239959089944",
        appId: "1:239959089944:web:a7717ba841f69314eab46d",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Access Control System',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme.apply(
            bodyColor: Colors.white,
            displayColor: Colors.white,
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          titleTextStyle: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.grey.shade800.withOpacity(0.8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 8,
          shadowColor: Colors.black.withOpacity(0.3),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey.shade800.withOpacity(0.6),
          labelStyle: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w500),
          hintStyle: const TextStyle(color: Colors.white54),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.grey.shade600.withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
          ),
          prefixIconColor: Colors.white70,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
            elevation: 0,
            shadowColor: Colors.transparent,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Colors.blue.shade300,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: Colors.blue.shade600,
          foregroundColor: Colors.white,
          elevation: 8,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Future<DatabaseEvent> _getUserData(String email) async {
    // First try to find user by UID (for new registrations)
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final uidSnapshot = await FirebaseDatabase.instance.ref('users/${user.uid}').once();
      if (uidSnapshot.snapshot.value != null) {
        return uidSnapshot;
      }
    }
    
    // If not found by UID, search by email (for manually added users)
    final snapshot = await FirebaseDatabase.instance.ref('users').once();
    if (snapshot.snapshot.value != null) {
      final Map<dynamic, dynamic> usersData = snapshot.snapshot.value as Map<dynamic, dynamic>;
      String? userKey;
      usersData.forEach((key, value) {
        final userData = value as Map<dynamic, dynamic>;
        if (userData['email'] == email) {
          userKey = key.toString();
        }
      });
      
      if (userKey != null) {
        return await FirebaseDatabase.instance.ref('users/$userKey').once();
      }
    }
    
    // Return empty result if not found
    return await FirebaseDatabase.instance.ref('users/notfound').once();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Colors.blue,
                strokeWidth: 3,
              ),
            ),
          );
        }
        if (snapshot.hasData) {
          final user = snapshot.data!;
          return FutureBuilder<DatabaseEvent>(
            future: _getUserData(user.email!),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(
                      color: Colors.blue,
                      strokeWidth: 3,
                    ),
                  ),
                );
              }
              if (!userSnapshot.hasData || userSnapshot.data!.snapshot.value == null) {
                return const Scaffold(
                  body: Center(
                    child: Text('User data not found. Please contact support.', style: TextStyle(color: Colors.white)),
                  ),
                );
              }
              final userData = userSnapshot.data!.snapshot.value as Map<dynamic, dynamic>;
              final status = userData['status'] ?? 'approved';
              if (status == 'pending') {
                return Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.hourglass_empty, color: Colors.orange, size: 48),
                        const SizedBox(height: 24),
                        Text(
                          'Your account is pending approval.',
                          style: GoogleFonts.inter(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Please wait for the admin to approve your registration.',
                          style: GoogleFonts.inter(fontSize: 16, color: Colors.white70),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        ElevatedButton(
                          onPressed: () async {
                            await FirebaseAuth.instance.signOut();
                          },
                          child: const Text('Sign Out'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              
              if (status == 'blocked') {
                return Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.block, color: Colors.red, size: 48),
                        const SizedBox(height: 24),
                        Text(
                          'Your account has been blocked.',
                          style: GoogleFonts.inter(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Please contact the administrator for assistance.',
                          style: GoogleFonts.inter(fontSize: 16, color: Colors.white70),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        ElevatedButton(
                          onPressed: () async {
                            await FirebaseAuth.instance.signOut();
                          },
                          child: const Text('Sign Out'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              
              // Check if user is admin based on database role
              final userRole = userData['role'] ?? 'user';
              // All users go to DashboardScreen, admin privileges are checked within the screen
              return const DashboardScreen();
            },
          );
        }
        return const LoginScreen();
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _emailError;
  String? _passwordError;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
      _emailError = null;
      _passwordError = null;
    });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        setState(() {
          _emailError = null;
          _passwordError = 'Invalid email or password.';
        });
      } else if (e.code == 'wrong-password') {
        setState(() {
          _emailError = null;
          _passwordError = 'Invalid password.';
        });
      } else if (e.code == 'invalid-email') {
        setState(() {
          _emailError = 'Please enter a valid email address.';
          _passwordError = null;
        });
      } else if (e.code == 'user-disabled') {
        setState(() {
          _emailError = 'This account has been disabled.';
          _passwordError = null;
        });
      } else if (e.code == 'too-many-requests') {
        setState(() {
          _emailError = 'Too many failed attempts. Please try again later.';
          _passwordError = null;
        });
      } else {
        setState(() {
          _emailError = null;
          _passwordError = 'Invalid email or password.';
        });
      }
    } catch (e) {
      setState(() {
        _emailError = null;
        _passwordError = 'Invalid email or password.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppConstants.gradientColors,
            stops: AppConstants.gradientStops,
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500, minWidth: 320),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Logo and Title
                      LogoSection(
                        title: 'Welcome Back',
                        subtitle: 'Sign in to your account',
                      ),
                      const SizedBox(height: 40),
                      
                      // Login Form
                      FormContainer(
                        child: Column(
                          children: [
                            // Email Field
                            StyledTextField(
                              controller: _emailController,
                              label: 'Email',
                              prefixIcon: Icons.email,
                            ),
                            if (_emailError != null) ...[
                              const SizedBox(height: 8),
                              ErrorMessageWidget(message: _emailError!),
                            ],
                            const SizedBox(height: 20),
                            
                            // Password Field
                            StyledTextField(
                              controller: _passwordController,
                              label: 'Password',
                              prefixIcon: Icons.lock,
                              obscureText: true,
                            ),
                            if (_passwordError != null) ...[
                              const SizedBox(height: 8),
                              ErrorMessageWidget(message: _passwordError!),
                            ],
                            
                            const SizedBox(height: 24),
                            
                            // Login Button
                            GradientButton(
                              text: 'Sign In',
                              onPressed: _isLoading ? null : _login,
                              isLoading: _isLoading,
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // Register Link
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Don't have an account? ",
                                  style: GoogleFonts.inter(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                HoverLink(
                                  text: 'Register',
                                  color: Colors.blue.shade300,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      PageRouteBuilder(
                                        pageBuilder: (context, animation, secondaryAnimation) => const RegisterScreen(),
                                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                          return FadeTransition(opacity: animation, child: child);
                                        },
                                        transitionDuration: const Duration(milliseconds: 300),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with TickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    if (_passwordController.text.trim() != _confirmPasswordController.text.trim()) {
      setState(() {
        _errorMessage = 'Passwords do not match.';
      });
      return;
    }

    try {
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      // Add user to Realtime Database with pending status
      await FirebaseDatabase.instance.ref('users/${userCredential.user!.uid}').set({
        'email': _emailController.text.trim(),
        'role': 'user',
        'status': 'pending',
        'created_at': ServerValue.timestamp,
      });
      // Send email to user saying to wait for admin approval
      await EmailService.sendRegistrationPendingEmail(_emailController.text.trim());
      // Send notification to admin about new user registration
      await EmailService.sendNewUserNotificationToAdmin(
        userEmail: _emailController.text.trim(),
        userName: _emailController.text.trim().split('@')[0], // Use email prefix as name
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Registration failed.';
      if (e.code == 'email-already-in-use') {
        errorMessage = 'Email already registered.';
      } else if (e.code == 'weak-password') {
        errorMessage = 'Password is too weak.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'Invalid email address.';
      }
      setState(() {
        _errorMessage = errorMessage;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Registration failed. Please try again.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppConstants.gradientColors,
            stops: AppConstants.gradientStops,
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500, minWidth: 320),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Logo and Title
                      LogoSection(
                        title: 'Create Account',
                        subtitle: 'Join our secure platform',
                      ),
                      const SizedBox(height: 40),
                      
                      // Register Form
                      FormContainer(
                        child: Column(
                          children: [
                            // Email Field
                            StyledTextField(
                              controller: _emailController,
                              label: 'Email',
                              prefixIcon: Icons.email,
                            ),
                            const SizedBox(height: 20),
                            
                            // Password Field
                            StyledTextField(
                              controller: _passwordController,
                              label: 'Password',
                              prefixIcon: Icons.lock,
                              obscureText: true,
                            ),
                            
                            // Error Message
                            if (_errorMessage != null) ...[
                              const SizedBox(height: 16),
                              ErrorMessageWidget(message: _errorMessage!),
                            ],
                            
                            const SizedBox(height: 24),
                            
                            // Register Button
                            GradientButton(
                              text: 'Create Account',
                              onPressed: _isLoading ? null : _register,
                              isLoading: _isLoading,
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // Login Link
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Already have an account? ",
                                  style: GoogleFonts.inter(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                HoverLink(
                                  text: 'Sign In',
                                  color: Colors.blue.shade300,
                                  onTap: () => Navigator.of(context).pop(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Check if current user is admin
  bool _isAdmin() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    return AppConstants.adminEmails.contains(user.email);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isAdmin = _isAdmin();
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppConstants.gradientColors,
            stops: AppConstants.gradientStops,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.grey.shade900.withOpacity(0.8),
                      Colors.grey.shade800.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Row(
                  children: [
                    IconContainer(
                      icon: Icons.dashboard,
                      colors: [Colors.blue.shade400, Colors.purple.shade400],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dashboard',
                            style: GoogleFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Welcome${isAdmin ? ' Admin' : ''}!',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isAdmin)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.orange.shade400,
                              Colors.red.shade400,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.admin_panel_settings, color: Colors.white, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'Admin',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(width: 12),
                    IconButton(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                      },
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.logout, color: Colors.red, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // User Info
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.grey.shade800.withOpacity(0.8),
                                Colors.grey.shade900.withOpacity(0.8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.1),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.blue.shade400,
                                      Colors.purple.shade400,
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.person, color: Colors.white, size: 24),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user?.email ?? 'Unknown',
                                      style: GoogleFonts.inter(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      isAdmin ? 'Administrator' : 'User',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Feature Cards
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const SizedBox(height: 32),
                              // Dashboard header
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.dashboard, color: Colors.blue.shade300, size: 36),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Welcome${isAdmin ? ' Admin' : ''}!',
                                    style: GoogleFonts.inter(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 32),
                              // Dashboard actions
                              Wrap(
                                spacing: 24,
                                runSpacing: 24,
                                alignment: WrapAlignment.center,
                                children: [
                                  _DashboardActionCard(
                                    title: 'Security System',
                                    subtitle: 'Live camera & controls',
                                    icon: Icons.security,
                                    iconColors: [Colors.red.shade400, Colors.orange.shade400],
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const SecuritySystemScreen()),
                                    ),
                                  ),
                                  _DashboardActionCard(
                                    title: 'Add Face/User',
                                    subtitle: 'Add new faces with names',
                                    icon: Icons.face,
                                    iconColors: [Colors.blue.shade400, Colors.blue.shade600],
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const ManageFacesScreen()),
                                    ),
                                  ),
                                  if (isAdmin)
                                    _DashboardActionCard(
                                      title: 'User Management',
                                      subtitle: 'Manage users',
                                      icon: Icons.people,
                                      iconColors: [Colors.green.shade400, Colors.green.shade600],
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute(builder: (_) => const UserManagementScreen()),
                                      ),
                                    ),

                                  if (!isAdmin)
                                    _DashboardActionCard(
                                      title: 'My Added Faces',
                                      subtitle: 'Faces you have added',
                                      icon: Icons.person_add,
                                      iconColors: [Colors.teal.shade400, Colors.teal.shade600],
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute(builder: (_) => const MyUsersScreen()),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Admin Panel Screen
class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F0F23),
              Color(0xFF1A1A2E),
              Color(0xFF16213E),
              Color(0xFF0F3460),
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.grey.shade900.withOpacity(0.8),
                      Colors.grey.shade800.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.orange.shade400,
                            Colors.red.shade400,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orange.shade400.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Admin Panel',
                            style: GoogleFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'System Administration',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                      },
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.logout, color: Colors.red, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Admin Controls',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Expanded(
                          child: ListView(
                            children: [
                              DashboardCard(
                                title: 'User Management',
                                subtitle: 'View and manage all registered users',
                                icon: Icons.people,
                                iconColors: [Colors.blue.shade400, Colors.blue.shade600],
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const UserManagementScreen()),
                                ),
                              ),
                              const SizedBox(height: 16),

                              DashboardCard(
                                title: 'Analytics',
                                subtitle: 'View system usage statistics',
                                icon: Icons.analytics,
                                iconColors: [Colors.orange.shade400, Colors.orange.shade600],
                                onTap: () {
                                  // TODO: Implement analytics screen
                                  AppUtils.showSnackBar(context, 'Analytics coming soon!');
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// User Management Screen for Admins
class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> with TickerProviderStateMixin {
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    _loadUsers();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    try {
      setState(() => _isLoading = true);
      final snapshot = await FirebaseDatabase.instance.ref('users').once();
      final List<Map<String, dynamic>> users = [];
      
      if (snapshot.snapshot.value != null) {
        final Map<dynamic, dynamic> usersData = snapshot.snapshot.value as Map<dynamic, dynamic>;
        usersData.forEach((key, value) {
          final userData = value as Map<dynamic, dynamic>;
          users.add({
            'uid': key.toString(),
            'email': userData['email'] ?? 'No email',
            'role': userData['role'] ?? 'user',
            'status': userData['status'] ?? 'approved',
          });
        });
      }
      
      // Sort users by email
      users.sort((a, b) => (a['email'] as String).compareTo(b['email'] as String));
      
      setState(() {
        _users = users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      AppUtils.showSnackBar(context, 'Error loading users: $e');
    }
  }

  Future<void> _approveUser(String uid, String email) async {
    try {
      await FirebaseDatabase.instance.ref('users/$uid').update({'status': 'approved'});
      // Send approval email to user
      await EmailService.sendAccountApprovedEmail(email);
      AppUtils.showSnackBar(context, 'Approved $email');
      _loadUsers();
    } catch (e) {
      AppUtils.showSnackBar(context, 'Error approving user: $e');
    }
  }

  Future<void> _rejectUser(String uid, String email) async {
    try {
      // Delete from Realtime Database
      await FirebaseDatabase.instance.ref('users/$uid').remove();
      
      // Note: Deleting from Firebase Authentication requires admin SDK
      // The user will be unable to log in since their data is removed
      
      // Send rejection email to user
      await EmailService.sendAccountRejectedEmail(email);
      AppUtils.showSnackBar(context, 'Rejected $email');
      _loadUsers();
    } catch (e) {
      AppUtils.showSnackBar(context, 'Error rejecting user: $e');
    }
  }

  Future<void> _promoteUser(String email) async {
    try {
      // Find user by email and promote to admin
      final snapshot = await FirebaseDatabase.instance.ref('users').once();
      if (snapshot.snapshot.value != null) {
        final Map<dynamic, dynamic> usersData = snapshot.snapshot.value as Map<dynamic, dynamic>;
        String? userKey;
        usersData.forEach((key, value) {
          final userData = value as Map<dynamic, dynamic>;
          if (userData['email'] == email) {
            userKey = key.toString();
          }
        });
        
        if (userKey != null) {
          await FirebaseDatabase.instance.ref('users/$userKey').update({'role': 'admin'});
          // Send promotion notification email to user
          await EmailService.sendAccountPromotedEmail(email);
          AppUtils.showSnackBar(context, 'Promoted $email to admin');
        }
      }
      _loadUsers();
    } catch (e) {
      AppUtils.showSnackBar(context, 'Error promoting user: $e');
    }
  }

  Future<void> _demoteUser(String email) async {
    try {
      // Check if admin is trying to demote themselves
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null && currentUser.email == email) {
        AppUtils.showSnackBar(context, 'You cannot demote yourself!', backgroundColor: Colors.red);
        return;
      }
      
      // Find user by email and demote to user
      final snapshot = await FirebaseDatabase.instance.ref('users').once();
      if (snapshot.snapshot.value != null) {
        final Map<dynamic, dynamic> usersData = snapshot.snapshot.value as Map<dynamic, dynamic>;
        String? userKey;
        usersData.forEach((key, value) {
          final userData = value as Map<dynamic, dynamic>;
          if (userData['email'] == email) {
            userKey = key.toString();
          }
        });
        
        if (userKey != null) {
          await FirebaseDatabase.instance.ref('users/$userKey').update({'role': 'user'});
          // Send demotion notification email to user
          await EmailService.sendAccountDemotedEmail(email);
          AppUtils.showSnackBar(context, 'Demoted $email to user');
        }
      }
      _loadUsers();
    } catch (e) {
      AppUtils.showSnackBar(context, 'Error demoting user: $e');
    }
  }

  Future<void> _blockUser(String email) async {
    try {
      // Find user by email and block
      final snapshot = await FirebaseDatabase.instance.ref('users').once();
      if (snapshot.snapshot.value != null) {
        final Map<dynamic, dynamic> usersData = snapshot.snapshot.value as Map<dynamic, dynamic>;
        String? userKey;
        usersData.forEach((key, value) {
          final userData = value as Map<dynamic, dynamic>;
          if (userData['email'] == email) {
            userKey = key.toString();
          }
        });
        
        if (userKey != null) {
          await FirebaseDatabase.instance.ref('users/$userKey').update({'status': 'blocked'});
          // Send block notification email to user
          await EmailService.sendAccountBlockedEmail(email);
          AppUtils.showSnackBar(context, 'Blocked $email');
        }
      }
      _loadUsers();
    } catch (e) {
      AppUtils.showSnackBar(context, 'Error blocking user: $e');
    }
  }

  Future<void> _unblockUser(String email) async {
    try {
      // Find user by email and unblock
      final snapshot = await FirebaseDatabase.instance.ref('users').once();
      if (snapshot.snapshot.value != null) {
        final Map<dynamic, dynamic> usersData = snapshot.snapshot.value as Map<dynamic, dynamic>;
        String? userKey;
        usersData.forEach((key, value) {
          final userData = value as Map<dynamic, dynamic>;
          if (userData['email'] == email) {
            userKey = key.toString();
          }
        });
        
        if (userKey != null) {
          await FirebaseDatabase.instance.ref('users/$userKey').update({'status': 'approved'});
          // Send unblock notification email to user
          await EmailService.sendAccountUnblockedEmail(email);
          AppUtils.showSnackBar(context, 'Unblocked $email');
        }
      }
      _loadUsers();
    } catch (e) {
      AppUtils.showSnackBar(context, 'Error unblocking user: $e');
    }
  }

  Future<void> _deleteUser(String email) async {
    try {
      // Check if admin is trying to delete themselves
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null && currentUser.email == email) {
        AppUtils.showSnackBar(context, 'You cannot delete yourself!', backgroundColor: Colors.red);
        return;
      }
      
      // Find user by email and delete
      final snapshot = await FirebaseDatabase.instance.ref('users').once();
      if (snapshot.snapshot.value != null) {
        final Map<dynamic, dynamic> usersData = snapshot.snapshot.value as Map<dynamic, dynamic>;
        String? userKey;
        String? userUid;
        usersData.forEach((key, value) {
          final userData = value as Map<dynamic, dynamic>;
          if (userData['email'] == email) {
            userKey = key.toString();
            userUid = userData['uid']; // Get the UID if available
          }
        });
        
        if (userKey != null) {
          // Delete from Realtime Database
          await FirebaseDatabase.instance.ref('users/$userKey').remove();
          
          // Delete from Firebase Authentication if UID is available
          if (userUid != null) {
            try {
              // Note: This requires admin SDK on server side
              // For now, we'll just delete from database
              // The user will be unable to log in since their data is removed
            } catch (authError) {
              print('Could not delete from Firebase Auth: $authError');
            }
          }
          
          // Send deletion email to user
          await EmailService.sendAccountDeletedEmail(email);
          AppUtils.showSnackBar(context, 'Deleted user: $email');
        }
      }
      _loadUsers();
    } catch (e) {
      AppUtils.showSnackBar(context, 'Error deleting user: $e');
    }
  }

  Widget _buildAppBar() {
    return AppBarWidget(
      title: 'User Management',
      subtitle: 'Manage user roles and permissions',
      icon: Icons.admin_panel_settings,
      iconColors: [Colors.orange.shade400, Colors.red.shade400],
      actions: [
        IconButton(
          onPressed: () async {
            final result = await EmailService.testEmailConfiguration();
            if (result) {
              AppUtils.showSnackBar(context, 'Test email sent successfully!', backgroundColor: Colors.green);
            } else {
              AppUtils.showSnackBar(context, 'Failed to send test email. Check console for details.', backgroundColor: Colors.red);
            }
          },
          icon: const Icon(Icons.email),
          tooltip: 'Test Email Configuration',
        ),
        IconButton(
          onPressed: () async {
            final result = await EmailService.simpleTestEmail();
            if (result) {
              AppUtils.showSnackBar(context, 'Simple test email sent successfully!', backgroundColor: Colors.green);
            } else {
              AppUtils.showSnackBar(context, 'Simple test email failed. Check console for details.', backgroundColor: Colors.red);
            }
          },
          icon: const Icon(Icons.send),
          tooltip: 'Simple Test Email',
        ),
        IconButton(
          onPressed: () async {
            final validation = await EmailService.validateEmailService();
            if (validation['success']) {
              AppUtils.showSnackBar(context, 'Email service is available!', backgroundColor: Colors.green);
            } else {
              AppUtils.showSnackBar(context, 'Email service failed: ${validation['error']}', backgroundColor: Colors.red);
            }
          },
          icon: const Icon(Icons.security),
          tooltip: 'Validate Email Service',
        ),
      ],
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    final isAdmin = user['role'] == 'admin';
    final isPending = user['status'] == 'pending';
    final isBlocked = user['status'] == 'blocked';
    final isApproved = user['status'] == 'approved';
    
    // Check if current user is trying to demote themselves
    final currentUser = FirebaseAuth.instance.currentUser;
    final isCurrentUser = currentUser != null && currentUser.email == user['email'];
    
    return UserCard(
      user: user,
      onDelete: !isCurrentUser ? () => _showDeleteDialog(user['email']) : null,
      onPromote: (isApproved && !isAdmin) ? () => _promoteUser(user['email']) : null,
      onDemote: (isAdmin && !isCurrentUser) ? () => _demoteUser(user['email']) : null,
      onBlock: (isApproved && !isAdmin) ? () => _blockUser(user['email']) : null,
      onUnblock: isBlocked ? () => _unblockUser(user['email']) : null,
      isAdmin: isAdmin,
      isPending: isPending,
      isBlocked: isBlocked,
      onApprove: isPending ? () => _approveUser(user['uid'], user['email']) : null,
      onReject: isPending ? () => _rejectUser(user['uid'], user['email']) : null,
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_users.isEmpty) {
      return EmptyStateWidget(
        title: 'No users found',
        subtitle: 'Users you add will appear here',
        icon: Icons.people_outline,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _users.length,
      itemBuilder: (context, index) => _buildUserCard(_users[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F0F23),
              Color(0xFF1A1A2E),
              Color(0xFF16213E),
              Color(0xFF0F3460),
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: _buildContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(String email) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade800,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.warning, color: Colors.red, size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              'Delete User',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete $email? This action cannot be undone.',
          style: GoogleFonts.inter(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(color: Colors.grey.shade400),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.red.shade600, Colors.red.shade700]),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteUser(email);
              },
              child: Text(
                'Delete',
                style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// My Users Screen for Regular Users
class MyUsersScreen extends StatefulWidget {
  const MyUsersScreen({super.key});

  @override
  State<MyUsersScreen> createState() => _MyUsersScreenState();
}

class _MyUsersScreenState extends State<MyUsersScreen> with TickerProviderStateMixin {
  List<Map<String, dynamic>> _myUsers = [];
  bool _isLoading = true;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    _loadMyUsers();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadMyUsers() async {
    try {
      setState(() => _isLoading = true);
      
      // Get faces added by the current user
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        setState(() {
          _myUsers = [];
          _isLoading = false;
        });
        return;
      }
      
      final snapshot = await FirebaseDatabase.instance.ref('faces').once();
      final List<Map<String, dynamic>> myUsers = [];
      
      if (snapshot.snapshot.value != null) {
        final Map<dynamic, dynamic> facesData = snapshot.snapshot.value as Map<dynamic, dynamic>;
        facesData.forEach((key, value) {
          final faceData = value as Map<dynamic, dynamic>;
          if (faceData['added_by'] == currentUser.uid) {
            myUsers.add({
              'id': key.toString(),
              'name': faceData['name'] ?? 'Unknown',
              'email': faceData['email'] ?? 'No email',
              'added': faceData['created_at'] != null ? DateTime.fromMillisecondsSinceEpoch(faceData['created_at']) : DateTime.now(),
            });
          }
        });
      }
      
      // Sort by creation date (newest first)
      myUsers.sort((a, b) => (b['added'] as DateTime).compareTo(a['added'] as DateTime));
      
      setState(() {
        _myUsers = myUsers;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      AppUtils.showSnackBar(context, 'Error loading users: $e');
    }
  }

  Future<void> _deleteMyUser(String email) async {
    try {
      // TODO: Implement deletion of user added by current user
      AppUtils.showSnackBar(context, 'Deleted user: $email');
      _loadMyUsers();
    } catch (e) {
      AppUtils.showSnackBar(context, 'Error deleting user: $e');
    }
  }

  Widget _buildAppBar() {
    return AppBarWidget(
      title: 'My Users',
      subtitle: 'Users you have added',
      icon: Icons.people,
      iconColors: [Colors.blue.shade400, Colors.purple.shade400],
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    return UserCard(
      user: user,
      onDelete: () => _showDeleteDialog(user['email']),
      isAdmin: false,
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_myUsers.isEmpty) {
      return EmptyStateWidget(
        title: 'No users found',
        subtitle: 'Users you add will appear here',
        icon: Icons.people_outline,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _myUsers.length,
      itemBuilder: (context, index) => _buildUserCard(_myUsers[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F0F23),
              Color(0xFF1A1A2E),
              Color(0xFF16213E),
              Color(0xFF0F3460),
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: _buildContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(String email) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete $email? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteMyUser(email);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}



class ManageFacesScreen extends StatefulWidget {
  const ManageFacesScreen({super.key});

  @override
  State<ManageFacesScreen> createState() => _ManageFacesScreenState();
}

class _ManageFacesScreenState extends State<ManageFacesScreen> with TickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  File? _selectedImage;
  Uint8List? _selectedImageBytes; // For web image handling
  bool _isLoading = false;
  String? _errorMessage;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        if (kIsWeb) {
          // For web, convert XFile to Uint8List for display
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _selectedImage = null; // We'll handle web images differently
            _selectedImageBytes = bytes; // Store bytes for web
          });
        } else {
          // For mobile platforms
          setState(() {
            _selectedImage = File(pickedFile.path);
            _selectedImageBytes = null;
          });
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Check if current user is admin
  bool _isCurrentUserAdmin() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    return AppUtils.isAdmin(user.email!);
  }

  Future<void> _deleteFace(String faceKey, String faceName, String addedByEmail) async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        AppUtils.showSnackBar(context, 'You must be logged in to delete faces.');
        return;
      }

      final isAdmin = _isCurrentUserAdmin();
      final isOwner = currentUser.email == addedByEmail;

      // Check permissions: admin can delete any face, user can only delete their own
      if (!isAdmin && !isOwner) {
        AppUtils.showSnackBar(context, 'You can only delete faces you have added.');
        return;
      }

      await FirebaseDatabase.instance.ref('faces/$faceKey').remove();
      AppUtils.showSnackBar(context, 'Face deleted successfully!');
    } catch (e) {
      AppUtils.showSnackBar(context, 'Error deleting face: $e');
    }
  }

  void _showDeleteDialog(String faceKey, String faceName, String addedByEmail) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade800,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.warning, color: Colors.red, size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              'Delete Face',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to delete "$faceName"? This action cannot be undone.',
              style: GoogleFonts.inter(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            if (!_isCurrentUserAdmin())
              Text(
                'Added by: $addedByEmail',
                style: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 12),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(color: Colors.grey.shade400),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.red.shade600, Colors.red.shade700]),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteFace(faceKey, faceName, addedByEmail);
              },
              child: Text(
                'Delete',
                style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addUserDialog() async {
    _nameController.clear();
    _selectedImage = null;
    _selectedImageBytes = null;
    _errorMessage = null;
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              backgroundColor: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.grey.shade800.withOpacity(0.95),
                      Colors.grey.shade900.withOpacity(0.95),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.blue.shade400,
                                Colors.purple.shade400,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(Icons.face, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          'Add New Face',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    // Image Picker
                    Center(
                      child: GestureDetector(
                        onTap: () async {
                          try {
                            final picker = ImagePicker();
                            final pickedFile = await picker.pickImage(
                              source: ImageSource.gallery,
                              maxWidth: 800,
                              maxHeight: 800,
                              imageQuality: 85,
                            );
                            
                            if (pickedFile != null) {
                              if (kIsWeb) {
                                // For web, convert XFile to Uint8List for display
                                final bytes = await pickedFile.readAsBytes();
                                setStateDialog(() {
                                  _selectedImage = null;
                                  _selectedImageBytes = bytes;
                                });
                              } else {
                                // For mobile platforms
                                setStateDialog(() {
                                  _selectedImage = File(pickedFile.path);
                                  _selectedImageBytes = null;
                                });
                              }
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error picking image: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.grey.shade800.withOpacity(0.6),
                                Colors.grey.shade700.withOpacity(0.6),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(60),
                            border: Border.all(
                              color: Colors.blue.shade400,
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.shade400.withOpacity(0.3),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: _selectedImage != null || _selectedImageBytes != null
                              ? ClipOval(
                                  child: _selectedImage != null
                                      ? Image.file(_selectedImage!, width: 120, height: 120, fit: BoxFit.cover)
                                      : Image.memory(_selectedImageBytes!, width: 120, height: 120, fit: BoxFit.cover),
                                )
                              : const Center(
                                  child: Icon(Icons.add_a_photo, size: 48, color: Colors.white70),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Name Input
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.grey.shade800.withOpacity(0.6),
                            Colors.grey.shade700.withOpacity(0.6),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                      child: TextField(
                        controller: _nameController,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Name',
                          labelStyle: GoogleFonts.inter(color: Colors.white70, fontWeight: FontWeight.w500),
                          prefixIcon: Container(
                            margin: const EdgeInsets.all(8),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.blue.shade400.withOpacity(0.3),
                                  Colors.purple.shade400.withOpacity(0.3),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.person, color: Colors.white70),
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        ),
                      ),
                    ),
                    
                    // Error Message
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.red.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: GoogleFonts.inter(color: Colors.red, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    
                    const SizedBox(height: 24),
                    
                    // Action Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.grey.shade600,
                                Colors.grey.shade700,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.blue.shade600,
                                Colors.purple.shade600,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.shade600.withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextButton(
                            onPressed: _isLoading
                                ? null
                                : () async {
                                    if ((_selectedImage == null && _selectedImageBytes == null) || _nameController.text.trim().isEmpty) {
                                      setStateDialog(() {
                                        _errorMessage = 'Please select an image and enter a name.';
                                      });
                                      return;
                                    }
                                    setStateDialog(() {
                                      _isLoading = true;
                                      _errorMessage = null;
                                    });
                                    try {
                                      // Convert image to base64 string
                                      String base64Image = '';
                                      
                                      if (kIsWeb && _selectedImageBytes != null) {
                                        // Convert web image bytes to base64
                                        base64Image = base64Encode(_selectedImageBytes!);
                                      } else if (_selectedImage != null) {
                                        // Convert mobile image file to base64
                                        final bytes = await _selectedImage!.readAsBytes();
                                        base64Image = base64Encode(bytes);
                                      } else {
                                        throw Exception('No image selected');
                                      }
                                      
                                      // Store in Realtime Database
                                      await FirebaseDatabase.instance.ref('faces').push().set({
                                        'name': _nameController.text.trim(),
                                        'imageData': base64Image,
                                        'created_at': ServerValue.timestamp,
                                        'added_by': FirebaseAuth.instance.currentUser!.uid,
                                        'added_by_email': FirebaseAuth.instance.currentUser!.email,
                                      });
                                      Navigator.of(context).pop();
                                      AppUtils.showSnackBar(context, 'Face added successfully!');
                                    } catch (e) {
                                      setStateDialog(() {
                                        _errorMessage = 'Failed to upload: $e';
                                      });
                                    } finally {
                                      setStateDialog(() {
                                        _isLoading = false;
                                      });
                                    }
                                  },
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.add, color: Colors.white, size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Add',
                                        style: GoogleFonts.inter(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F0F23),
              Color(0xFF1A1A2E),
              Color(0xFF16213E),
              Color(0xFF0F3460),
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.grey.shade900.withOpacity(0.8),
                      Colors.grey.shade800.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.blue.shade400,
                            Colors.purple.shade400,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.shade400.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.face, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Manage Faces',
                            style: GoogleFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Add and manage facial recognition data',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: StreamBuilder<DatabaseEvent>(
                    stream: FirebaseDatabase.instance.ref('faces').onValue,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Colors.blue,
                            strokeWidth: 3,
                          ),
                        );
                      }
                      if (snapshot.hasError) {
                        return Center(
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.grey.shade800.withOpacity(0.8),
                                  Colors.grey.shade900.withOpacity(0.8),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.red.withOpacity(0.3),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.error_outline, color: Colors.red, size: 32),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Error loading faces',
                                  style: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Error: ${snapshot.error}',
                                  style: GoogleFonts.inter(color: Colors.white70),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      final facesData = snapshot.data?.snapshot.value;
                      if (facesData == null) {
                        return Center(
                          child: Container(
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.grey.shade800.withOpacity(0.8),
                                  Colors.grey.shade900.withOpacity(0.8),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.1),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.blue.shade600,
                                        Colors.purple.shade600,
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.face, size: 48, color: Colors.white),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No faces added yet',
                                  style: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Add faces to get started with facial recognition',
                                  style: GoogleFonts.inter(
                                    color: Colors.white70,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      final Map<dynamic, dynamic> facesMap = facesData as Map<dynamic, dynamic>;
                      final List<MapEntry<dynamic, dynamic>> facesList = facesMap.entries.toList();
                      
                      // Sort by creation date (newest first)
                      facesList.sort((a, b) {
                        final aData = a.value as Map<dynamic, dynamic>;
                        final bData = b.value as Map<dynamic, dynamic>;
                        final aTime = aData['created_at'] ?? 0;
                        final bTime = bData['created_at'] ?? 0;
                        return bTime.compareTo(aTime);
                      });
                      
                      return ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: facesList.length,
                        itemBuilder: (context, index) {
                          final entry = facesList[index];
                          final data = entry.value as Map<dynamic, dynamic>;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {},
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.grey.shade800.withOpacity(0.8),
                                        Colors.grey.shade900.withOpacity(0.8),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.1),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 15,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 64,
                                        height: 64,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(32),
                                          border: Border.all(
                                            color: Colors.blue.shade400,
                                            width: 2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.blue.shade400.withOpacity(0.3),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(32),
                                          child: data['imageData'] != null
                                              ? Image.memory(
                                                  base64Decode(data['imageData']),
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) {
                                                    return Container(
                                                      decoration: BoxDecoration(
                                                        gradient: LinearGradient(
                                                          colors: [
                                                            Colors.grey.shade600,
                                                            Colors.grey.shade700,
                                                          ],
                                                        ),
                                                      ),
                                                      child: const Icon(Icons.person, color: Colors.white, size: 32),
                                                    );
                                                  },
                                                )
                                              : Container(
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      colors: [
                                                        Colors.grey.shade600,
                                                        Colors.grey.shade700,
                                                      ],
                                                    ),
                                                  ),
                                                  child: const Icon(Icons.person, color: Colors.white, size: 32),
                                                ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              data['name'] ?? '',
                                              style: GoogleFonts.inter(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                                fontSize: 18,
                                              ),
                                            ),
                                            if (data['created_at'] != null)
                                              Text(
                                                'Added: ${DateTime.fromMillisecondsSinceEpoch(data['created_at']).toString().split(' ')[0]}',
                                                style: GoogleFonts.inter(
                                                  color: Colors.white70,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            // Show ownership indicator
                                            if (data['added_by_email'] != null)
                                              Row(
                                                children: [
                                                  Icon(
                                                    data['added_by_email'] == FirebaseAuth.instance.currentUser?.email
                                                        ? Icons.person
                                                        : Icons.admin_panel_settings,
                                                    color: data['added_by_email'] == FirebaseAuth.instance.currentUser?.email
                                                        ? Colors.blue.shade300
                                                        : Colors.orange.shade300,
                                                    size: 12,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    data['added_by_email'] == FirebaseAuth.instance.currentUser?.email
                                                        ? 'You added this'
                                                        : 'Added by ${data['added_by_email']}',
                                                    style: GoogleFonts.inter(
                                                      color: data['added_by_email'] == FirebaseAuth.instance.currentUser?.email
                                                          ? Colors.blue.shade300
                                                          : Colors.orange.shade300,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                          ],
                                        ),
                                      ),
                                      // Delete Button
                                      IconButton(
                                        onPressed: () => _showDeleteDialog(entry.key.toString(), data['name'] ?? '', data['added_by_email'] ?? ''),
                                        icon: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: Colors.red.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: const Icon(Icons.delete, color: Colors.red, size: 20),
                                        ),
                                        tooltip: 'Delete Face',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.blue.shade600,
              Colors.purple.shade600,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.shade600.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: _addUserDialog,
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}

class HoverLink extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  final Color color;
  final double fontSize;
  final FontWeight fontWeight;

  const HoverLink({
    super.key,
    required this.text,
    required this.onTap,
    this.color = Colors.blue,
    this.fontSize = 14,
    this.fontWeight = FontWeight.w600,
  });

  @override
  State<HoverLink> createState() => _HoverLinkState();
}

class _HoverLinkState extends State<HoverLink> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          decoration: BoxDecoration(
            color: _hovering ? widget.color.withOpacity(0.08) : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            widget.text,
            style: GoogleFonts.inter(
              color: widget.color,
              fontSize: widget.fontSize,
              fontWeight: widget.fontWeight,
              decoration: _hovering ? TextDecoration.underline : TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardActionCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> iconColors;
  final VoidCallback? onTap;

  const _DashboardActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColors,
    this.onTap,
  });

  @override
  State<_DashboardActionCard> createState() => _DashboardActionCardState();
}

class _DashboardActionCardState extends State<_DashboardActionCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 200,
          height: 160, // Set fixed height for all dashboard action cards
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _hovering
                  ? widget.iconColors.map((c) => c.withOpacity(0.9)).toList()
                  : [Colors.grey.shade800, Colors.grey.shade900],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _hovering
                    ? widget.iconColors.first.withOpacity(0.25)
                    : Colors.black.withOpacity(0.15),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(
              color: _hovering
                  ? widget.iconColors.first.withOpacity(0.3)
                  : Colors.white.withOpacity(0.08),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(widget.icon, color: Colors.white, size: 36),
              const SizedBox(height: 12),
              Text(
                widget.title,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                widget.subtitle,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: Colors.white70,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SecuritySystemScreen extends StatefulWidget {
  const SecuritySystemScreen({super.key});

  @override
  State<SecuritySystemScreen> createState() => _SecuritySystemScreenState();
}

class _SecuritySystemScreenState extends State<SecuritySystemScreen> with TickerProviderStateMixin {
  bool _isSecurityOn = true;
  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    _loadSecurityStatus();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadSecurityStatus() async {
    try {
      final response = await http.get(Uri.parse('http://localhost:5000/security/status'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _isSecurityOn = data['status'] == 'on';
        });
      }
    } catch (e) {
      // If backend is not running, keep default state
      print('Could not connect to security backend: $e');
    }
  }

  Future<void> _toggleSecurity() async {
    setState(() => _isLoading = true);
    try {
      final endpoint = _isSecurityOn ? '/security/off' : '/security/on';
      final response = await http.post(Uri.parse('http://localhost:5000$endpoint'));
      
      if (response.statusCode == 200) {
        setState(() {
          _isSecurityOn = !_isSecurityOn;
        });
        AppUtils.showSnackBar(
          context, 
          'Security system ${_isSecurityOn ? 'activated' : 'deactivated'}!',
          backgroundColor: _isSecurityOn ? Colors.green : Colors.orange,
        );
      } else {
        AppUtils.showSnackBar(context, 'Failed to toggle security system', backgroundColor: Colors.red);
      }
    } catch (e) {
      AppUtils.showSnackBar(
        context, 
        'Cannot connect to security backend. Make sure the Flask server is running.',
        backgroundColor: Colors.red,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F0F23),
              Color(0xFF1A1A2E),
              Color(0xFF16213E),
              Color(0xFF0F3460),
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.grey.shade900.withOpacity(0.8),
                      Colors.grey.shade800.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.red.shade400,
                            Colors.orange.shade400,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.shade400.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.security, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Security System',
                            style: GoogleFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Live camera monitoring & controls',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Security Toggle Button
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: _isSecurityOn
                              ? [Colors.green.shade600, Colors.green.shade700]
                              : [Colors.red.shade600, Colors.red.shade700],
                        ),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: (_isSecurityOn ? Colors.green : Colors.red).withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _isLoading ? null : _toggleSecurity,
                          borderRadius: BorderRadius.circular(25),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_isLoading)
                                  const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                else
                                  Icon(
                                    _isSecurityOn ? Icons.security : Icons.block,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                const SizedBox(width: 8),
                                Text(
                                  _isSecurityOn ? 'ON' : 'OFF',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Status Card
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _isSecurityOn
                                  ? [Colors.green.shade600.withOpacity(0.2), Colors.green.shade700.withOpacity(0.2)]
                                  : [Colors.red.shade600.withOpacity(0.2), Colors.red.shade700.withOpacity(0.2)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _isSecurityOn ? Colors.green.shade400 : Colors.red.shade400,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: _isSecurityOn
                                        ? [Colors.green.shade400, Colors.green.shade600]
                                        : [Colors.red.shade400, Colors.red.shade600],
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                                                 child: Icon(
                                   _isSecurityOn ? Icons.security : Icons.block,
                                   color: Colors.white,
                                   size: 24,
                                 ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _isSecurityOn ? 'Security System Active' : 'Security System Inactive',
                                      style: GoogleFonts.inter(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      _isSecurityOn 
                                          ? 'Face recognition monitoring is active'
                                          : 'System is currently disabled',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Live Camera View
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.grey.shade800.withOpacity(0.8),
                                  Colors.grey.shade900.withOpacity(0.8),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.1),
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                                                             child: _isSecurityOn
                                   ? Container(
                                       decoration: BoxDecoration(
                                         color: Colors.black,
                                         borderRadius: BorderRadius.circular(20),
                                       ),
                                       child: ClipRRect(
                                         borderRadius: BorderRadius.circular(20),
                                         child: MjpegView(url: 'http://localhost:5000/video_feed'),
                                       ),
                                     )
                                  : Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.grey.shade800,
                                            Colors.grey.shade900,
                                          ],
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(20),
                                            decoration: BoxDecoration(
                                              color: Colors.orange.withOpacity(0.2),
                                              shape: BoxShape.circle,
                                            ),
                                                                                         child: const Icon(
                                               Icons.block,
                                               color: Colors.orange,
                                               size: 48,
                                             ),
                                          ),
                                          const SizedBox(height: 16),
                                          Text(
                                            'Security System Disabled',
                                            style: GoogleFonts.inter(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Enable security system to view live camera feed',
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              color: Colors.white70,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Instructions
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.blue.shade600.withOpacity(0.2),
                                Colors.purple.shade600.withOpacity(0.2),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: Colors.blue.shade400.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.blue.shade300,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Face Recognition Status',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      'Green boxes: Known faces | Red boxes: Unknown faces',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
