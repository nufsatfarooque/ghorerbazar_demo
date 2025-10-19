import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/supabase_config.dart';
import 'core/app_router.dart';
import 'core/app_theme.dart';
import 'core/local_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    print('Initializing Supabase...');
    print('URL: ${SupabaseConfig.supabaseUrl}');
    
    // Check if config is set
    if (!SupabaseConfig.isConfigured) {
      throw Exception(
        'Supabase not configured! Please update lib/core/config/supabase_config.dart with your credentials'
      );
    }
    
    // Initialize Supabase
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      anonKey: SupabaseConfig.supabaseAnonKey,
    );
    print('✅ Supabase initialized successfully');
    
    // Test connection
    final supabase = Supabase.instance.client;
    final response = await Supabase.instance.client.from('products').select();
    //print('Raw Supabase response: $response');

    final testResponse = await supabase.from('products').select().limit(1);
    //print('✅ Database connection successful');
    print('Products in database: ${(testResponse as List).isNotEmpty ? "Found" : "Empty"}');
    
    // Initialize local storage
    //print('Initializing local storage...');
    await LocalStorageService.instance.init();
    //print('✅ Local storage initialized');
    
    runApp(const ProviderScope(child: MyApp()));
  } catch (e, stackTrace) {
    print('❌ Initialization error: $e');
    print('Stack trace: $stackTrace');
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 24),
                  const Text(
                    'Initialization Error',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '$e',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Please check:\n'
                    '1. Supabase credentials in supabase_config.dart\n'
                    '2. Database tables are created\n'
                    '3. RLS policies are set up\n'
                    '4. Internet connection is active',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'E-Commerce App',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}