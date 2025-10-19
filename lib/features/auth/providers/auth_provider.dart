import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import '../models/user_profile_model.dart';

/// Auth service provider
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// Current user provider
final currentUserProvider = StateProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.currentUser;
});

/// User profile provider
final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final authService = ref.watch(authServiceProvider);
  return await authService.getUserProfile();
});

/// Auth state provider
final authStateProvider = StreamProvider<AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

/// Sign up provider
final signUpProvider = Provider.autoDispose.family<
    Future<AuthResponse> Function({
      required String email,
      required String password,
      required String name,
      String? phone,
    }),
    void>((ref, _) {
  final authService = ref.watch(authServiceProvider);
  return authService.signUp;
});

/// Sign in provider
final signInProvider = Provider.autoDispose.family<
    Future<AuthResponse> Function({
      required String email,
      required String password,
    }),
    void>((ref, _) {
  final authService = ref.watch(authServiceProvider);
  return authService.signIn;
});

/// Sign out provider
final signOutProvider = Provider<Future<void> Function()>((ref) {
  final authService = ref.watch(authServiceProvider);
  return () async {
    await authService.signOut();
    ref.invalidate(currentUserProvider);
    ref.invalidate(userProfileProvider);
  };
});

/// Send password reset OTP provider
final sendPasswordResetOTPProvider = Provider.autoDispose.family<
    Future<void> Function(String email),
    void>((ref, _) {
  final authService = ref.watch(authServiceProvider);
  return authService.sendPasswordResetOTP;
});

/// Verify OTP provider
final verifyOTPProvider = Provider.autoDispose.family<
    Future<bool> Function({
      required String email,
      required String otp,
    }),
    void>((ref, _) {
  final authService = ref.watch(authServiceProvider);
  return authService.verifyPasswordResetOTP;
});

/// Reset password provider
final resetPasswordProvider = Provider.autoDispose.family<
    Future<void> Function({
      required String email,
      required String otp,
      required String newPassword,
    }),
    void>((ref, _) {
  final authService = ref.watch(authServiceProvider);
  return authService.resetPassword;
});

/// Update profile provider
final updateProfileProvider = Provider.autoDispose.family<
    Future<void> Function(UserProfile profile),
    void>((ref, _) {
  final authService = ref.watch(authServiceProvider);
  return (profile) async {
    await authService.updateProfile(profile);
    ref.invalidate(userProfileProvider);
  };
});