
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://yoicutbnblnrjytgcehs.supabase.co';
const supabaseAnonKey = 'sb_publishable_EWLjhL6DbfFbooH8w6IEJg_eLlR0djP';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(const AdorApp());
}

final supabase = Supabase.instance.client;

class AdorApp extends StatelessWidget {
  const AdorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ador Live',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF032419),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF20D879),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (supabase.auth.currentSession != null) {
          return const HomeScreen();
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

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool registerMode = false;
  bool loading = false;

  Future<void> submit() async {
    if (email.text.trim().isEmpty || password.text.length < 6) {
      message('সঠিক Email এবং কমপক্ষে ৬ অক্ষরের Password দিন');
      return;
    }

    setState(() => loading = true);

    try {
      if (registerMode) {
        final result = await supabase.auth.signUp(
          email: email.text.trim(),
          password: password.text.trim(),
        );

        if (!mounted) return;

        if (result.session == null) {
          message('অ্যাকাউন্ট তৈরি হয়েছে। Email যাচাই করে Login করুন।');
        } else {
          message('অ্যাকাউন্ট তৈরি সফল হয়েছে');
        }
      } else {
        await supabase.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text.trim(),
        );
      }
    } on AuthException catch (e) {
      message(e.message);
    } catch (e) {
      message('সমস্যা হয়েছে: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              children: [
                const Icon(Icons.favorite,
                    color: Color(0xFF20D879), size: 75),
                const SizedBox(height: 12),
                const Text(
                  'ADOR LIVE',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF20D879),
                  ),
                ),
                const Text('Connect • Talk • Enjoy'),
                const SizedBox(height: 35),
                Text(
                  registerMode ? 'Create Account' : 'Welcome Back',
                  style: const TextStyle(
                      fontSize: 23, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password (minimum 6 characters)',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: loading ? null : submit,
                    child: loading
                        ? const CircularProgressIndicator()
                        : Text(registerMode ? 'REGISTER' : 'LOGIN'),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => registerMode = !registerMode);
                  },
                  child: Text(
                    registerMode
                        ? 'Already have an account? Login'
                        : 'Create New Account',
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

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> logout(BuildContext context) async {
    await supabase.auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ADOR LIVE'),
        actions: [
          IconButton(
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite,
                color: Color(0xFF20D879), size: 75),
            const SizedBox(height: 15),
            const Text(
              'Welcome to Ador Live',
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(user?.email ?? ''),
            const SizedBox(height: 20),
            const Text('তোমার অ্যাকাউন্ট সফলভাবে সংযুক্ত হয়েছে।'),
            const SizedBox(height: 25),
            FilledButton.icon(
              onPressed: () => logout(context),
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}
