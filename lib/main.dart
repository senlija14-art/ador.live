
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';

const String supabaseUrl =
    'https://yoicutbnblnrjytgcehs.supabase.co';

const String supabaseAnonKey =
    'sb_publishable_EWLjhL6DbfFbooH8w6IEJg_eLlR0djP';

const int zegoAppID =
    int.fromEnvironment('ZEGO_APP_ID', defaultValue: 0);

const String zegoAppSign =
    String.fromEnvironment('ZEGO_APP_SIGN', defaultValue: '');

const Color mainGreen = Color(0xFF20D879);
const Color darkGreen = Color(0xFF032419);

final supabase = Supabase.instance.client;

Future<void> main() async {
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
          seedColor: mainGreen,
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
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('Connection error. Please restart the app.'),
            ),
          );
        }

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
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool registerMode = false;
  bool loading = false;

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || !email.contains('@')) {
      showMessage('সঠিক Email লিখুন।');
      return;
    }

    if (password.length < 6) {
      showMessage('Password কমপক্ষে ৬ অক্ষরের হতে হবে।');
      return;
    }

    setState(() => loading = true);

    try {
      if (registerMode) {
        final response = await supabase.auth.signUp(
          email: email,
          password: password,
        );

        if (response.session == null) {
          showMessage(
            'অ্যাকাউন্ট তৈরি হয়েছে। Email যাচাই করে Login করুন।',
          );
        } else {
          showMessage('অ্যাকাউন্ট তৈরি সফল হয়েছে।');
        }
      } else {
        await supabase.auth.signInWithPassword(
          email: email,
          password: password,
        );

        showMessage('Login সফল হয়েছে।');
      }
    } on AuthException catch (e) {
      showMessage(e.message);
    } catch (e) {
      showMessage('সমস্যা হয়েছে: $e');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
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
                  color: mainGreen,
                  size: 75,
                ),
                const SizedBox(height: 12),
                const Text(
                  'ADOR LIVE',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: mainGreen,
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
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: passwordController,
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
                  onPressed: loading
                      ? null
                      : () {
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

  bool openingRoom = false;

  String cleanID(String value) {
    return value.replaceAll(
      RegExp(r'[^a-zA-Z0-9_]'),
      '_',
    );
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> openRoom(bool isHost) async {
    if (openingRoom) return;

    if (zegoAppID == 0 || zegoAppSign.isEmpty) {
      showMessage('ZEGOCLOUD AppID অথবা AppSign পাওয়া যায়নি।');
      return;
    }

    final roomID = cleanID(roomController.text.trim());

    if (roomID.isEmpty) {
      showMessage('Room ID লিখুন।');
      return;
    }

    final user = supabase.auth.currentUser;

    if (user == null) {
      showMessage('প্রথমে Login করুন।');
      return;
    }

    final userID = cleanID(user.id);
    final rawName = user.email?.split('@').first ?? 'Ador_User';
    final userName = cleanID(rawName);

    setState(() => openingRoom = true);

    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => LiveAudioRoomPage(
            roomID: roomID,
            userID: userID,
            userName: userName.isEmpty ? 'Ador_User' : userName,
            isHost: isHost,
          ),
        ),
      );
    } catch (e) {
      showMessage('রুম খুলতে সমস্যা হয়েছে: $e');
    } finally {
      if (mounted) {
        setState(() => openingRoom = false);
      }
    }
  }

  Future<void> logout() async {
    try {
      await supabase.auth.signOut();
    } catch (e) {
      showMessage('Logout সমস্যা: $e');
    }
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
            color: mainGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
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
                color: mainGreen,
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
                  onPressed: openingRoom
                      ? null
                      : () => openRoom(true),
                  icon: const Icon(Icons.add),
                  label: const Text('CREATE LIVE ROOM'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: openingRoom
                      ? null
                      : () => openRoom(false),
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
    return Scaffold(
      body: SafeArea(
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
      ),
    );
  }
}
