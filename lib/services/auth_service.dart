import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final supabase = Supabase.instance.client;

  Future<void> register({
    required String email,
    required String password,
    required String role,
    String? fullName,
    String? phone,
  }) async {
    await supabase.auth.signUp(
      email: email,
      password: password,
      data: <String, dynamic>{
        'role': role,
        if (fullName != null) 'full_name': fullName,
        if (phone != null) 'phone': phone,
      },
    );
  }

  Future<String> login({
    required String email,
    required String password,
  }) async {
    await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final user = supabase.auth.currentUser;
    final role = user?.userMetadata?['role']?.toString();
    return role == 'admin' ? 'admin' : 'customer';
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
  }
}