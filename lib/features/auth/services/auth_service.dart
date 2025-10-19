import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile_model.dart';

/// Authentication service handling all auth operations
class AuthService {
  final _supabase = Supabase.instance.client;

  /// Get current user
  User? get currentUser => _supabase.auth.currentUser;

  /// Check if user is authenticated
  bool get isAuthenticated => currentUser != null;

  /// Sign up with email and password (with magic link verification)
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'name': name, 'phone': phone},
    );

    if (response.user != null) {
      // Create profile
      await _supabase.from('profiles').insert({
        'id': response.user!.id,
        'name': name,
        'phone': phone,
        'email': email,
      });
    }

    return response;
  }

  /// Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Send magic link for email verification
  Future<void> sendMagicLink(String email) async {
    await _supabase.auth.signInWithOtp(email: email);
  }

  /// Generate and send OTP for password reset
  Future<void> sendPasswordResetOTP(String email) async {
    // Generate 6-digit OTP
    final otp = _generateOTP();
    final expiresAt = DateTime.now().add(const Duration(minutes: 10));

    // Store OTP in database
    await _supabase.from('password_reset_otp').insert({
      'email': email,
      'otp': otp,
      'expires_at': expiresAt.toIso8601String(),
      'used': false,
    });

    // Send email with OTP (using Supabase Auth email)
    // Note: In production, use a proper email service
    // For now, we'll use Supabase's reset password email as a workaround
    // The OTP will be stored in the database for verification
    await _supabase.auth.resetPasswordForEmail(email);
  }

  /// Verify OTP for password reset
  Future<bool> verifyPasswordResetOTP({
    required String email,
    required String otp,
  }) async {
    final response = await _supabase
        .from('password_reset_otp')
        .select()
        .eq('email', email)
        .eq('otp', otp)
        .eq('used', false)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (response == null) return false;

    final expiresAt = DateTime.parse(response['expires_at'] as String);
    if (DateTime.now().isAfter(expiresAt)) return false;

    // Mark OTP as used
    await _supabase
        .from('password_reset_otp')
        .update({'used': true})
        .eq('id', response['id']);

    return true;
  }

  /// Reset password with OTP
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final isValid = await verifyPasswordResetOTP(email: email, otp: otp);
    if (!isValid) {
      throw Exception('Invalid or expired OTP');
    }

    // Update password
    await _supabase.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }

  /// Get user profile
  Future<UserProfile?> getUserProfile() async {
    if (!isAuthenticated) return null;

    final response = await _supabase
        .from('profiles')
        .select()
        .eq('id', currentUser!.id)
        .maybeSingle();

    if (response == null) return null;
    return UserProfile.fromJson(response);
  }

  /// Update user profile
  Future<void> updateProfile(UserProfile profile) async {
    await _supabase.from('profiles').update({
      'name': profile.name,
      'phone': profile.phone,
      'address': profile.address,
    }).eq('id', profile.id);
  }

  /// Sign out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  /// Generate random 6-digit OTP
  String _generateOTP() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  /// Listen to auth state changes
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;
}