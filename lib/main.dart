import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';

const supabaseUrl = 'https://yoicutbnblnrjytgcehs.supabase.co';
const supabaseAnonKey =
    'sb_publishable_EWLjhL6DbfFbooH8w6IEJg_eLlR0djP';

const int zegoAppID = int.fromEnvironment('ZEGO_APP_ID');
const String zegoAppSign = String.fromEnvironment('ZEGO_APP_SIGN');

const green = Color(0xFF20D879);
const darkGreen = Color(0xFF032419);

final supabase = Supabase.instance.client;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(const AdorApp());
}

class AdorApp extends StatelessWidget {
  const AdorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ador Live',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: darkGreen,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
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

  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> submit() async {
    if (email.text.trim().isEmpty ||
        password.text.length < 6) {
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
      if (mounted) {
        setState(() => loading = false);
      }
    }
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
                const Icon(
                  Icons.favorite,
                  color: green,
                  size: 75,
                ),
                const SizedBox(height: 12),
                const Text(
                  'ADOR LIVE',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),
                const Text('Connect • Talk • Enjoy'),
                const SizedBox(height: 35),
                Text(
                  registerMode ? 'Create Account' : 'Welcome Back',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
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
                    setState(() {
                      registerMode = !registerMode;
                    });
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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final roomController = TextEditingController();

  String cleanID(String value) {
    return value.replaceAll(
      RegExp(r'[^a-zA-Z0-9_]'),
      '_',
    );
  }

  void openRoom(bool isHost) {
    if (zegoAppID == 0 || zegoAppSign.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ZEGOCLOUD AppID ও AppSign সেট করা হয়নি'),
        ),
      );
      return;
    }

    final roomID = cleanID(roomController.text.trim());

    if (roomID.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Room ID লিখুন'),
        ),
      );
      return;
    }

    final user = supabase.auth.currentUser!;
    final userID = cleanID(user.id);
    final userName = cleanID(
      user.email?.split('@').first ?? 'Ador_User',
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LiveAudioRoomPage(
          roomID: roomID,
          userID: userID,
          userName: userName.isEmpty ? 'Ador_User' : userName,
          isHost: isHost,
        ),
      ),
    );
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
  }

  @override
  void dispose() {
    roomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ADOR LIVE',
          style: TextStyle(
            color: green,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(
                Icons.favorite,
                color: green,
                size: 75,
              ),
              const SizedBox(height: 15),
              const Text(
                'Welcome to Ador Live',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(user?.email ?? ''),
              const SizedBox(height: 35),
              TextField(
                controller: roomController,
                decoration: const InputDecoration(
                  labelText: 'Room ID',
                  hintText: 'Example: ador_room_01',
                  prefixIcon: Icon(Icons.meeting_room),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: () => openRoom(true),
                  icon: const Icon(Icons.add),
                  label: const Text('CREATE LIVE ROOM'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () => openRoom(false),
                  icon: const Icon(Icons.login),
                  label: const Text('JOIN LIVE ROOM'),
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'একই Room ID ব্যবহার করে অন্য ব্যবহারকারী রুমে যোগ দিতে পারবেন।',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LiveAudioRoomPage extends StatelessWidget {
  final String roomID;
  final String userID;
  final String userName;
  final bool isHost;

  const LiveAudioRoomPage({
    super.key,
    required this.roomID,
    required this.userID,
    required this.userName,
    required this.isHost,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ZegoUIKitPrebuiltLiveAudioRoom(
        appID: zegoAppID,
        appSign: zegoAppSign,
        userID: userID,
        userName: userName,
        roomID: roomID,
        config: isHost
            ? ZegoUIKitPrebuiltLiveAudioRoomConfig.host()
            : ZegoUIKitPrebuiltLiveAudioRoomConfig.audience(),
      ),
    );
  }
}
