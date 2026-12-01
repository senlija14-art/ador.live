
import 'package:flutter/material.dart';

void main() {
  runApp(const AdorApp());
}

const darkGreen = Color(0xFF032419);
const mainGreen = Color(0xFF087A46);
const brightGreen = Color(0xFF20D879);
const cardGreen = Color(0xFF104B35);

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
          seedColor: brightGreen,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

// LOGIN SCREEN

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final pinController = TextEditingController();

  @override
  void dispose() {
    usernameController.dispose();
    pinController.dispose();
    super.dispose();
  }

  void login() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF02170F), mainGreen],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 58,
                    backgroundColor: brightGreen,
                    child: Icon(Icons.favorite, size: 58),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'ADOR LIVE',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                  ),
                  const Text('Voice Party • Make New Friends'),
                  const SizedBox(height: 40),
                  TextField(
                    controller: usernameController,
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: cardGreen,
                      hintText: 'Enter username',
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(
                          Radius.circular(15),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: pinController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: cardGreen,
                      hintText: 'Enter PIN',
                      prefixIcon: Icon(Icons.lock),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(
                          Radius.circular(15),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brightGreen,
                        foregroundColor: Colors.black,
                      ),
                      child: const Text(
                        'LOGIN',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text('User Agreement  •  Privacy Policy'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// MAIN NAVIGATION

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeScreen(),
      const PartyScreen(),
      const DiscoverScreen(),
      const ChatScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF02170F),
        indicatorColor: mainGreen,
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            label: 'Party',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// HOME SCREEN

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: brightGreen,
                child: Icon(Icons.favorite),
              ),
              const SizedBox(width: 10),
              const Text(
                'ADOR LIVE',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.emoji_events_outlined),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text('Following'),
              Text(
                'Party',
                style: TextStyle(
                  color: brightGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text('Live'),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            height: 135,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [mainGreen, Color(0xFF19B96C)],
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WELCOME TO ADOR',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text('Meet friends and enjoy voice parties!'),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Popular Rooms',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: List.generate(4, (index) {
              return RoomCard(
                title: [
                  'Fun Voice Room',
                  'Friendship Zone',
                  'Music Party',
                  'Love Club',
                ][index],
                people: [245, 120, 89, 310][index],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class RoomCard extends StatelessWidget {
  final String title;
  final int people;

  const RoomCard({
    super.key,
    required this.title,
    required this.people,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VoiceRoomPage(roomName: title),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardGreen,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: brightGreen.withOpacity(0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.graphic_eq,
              color: brightGreen,
              size: 35,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(Icons.visibility, size: 15),
                const SizedBox(width: 5),
                Text('$people online'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// VOICE ROOM

class VoiceRoomPage extends StatefulWidget {
  final String roomName;

  const VoiceRoomPage({
    super.key,
    required this.roomName,
  });

  @override
  State<VoiceRoomPage> createState() => _VoiceRoomPageState();
}

class _VoiceRoomPageState extends State<VoiceRoomPage> {
  bool muted = false;
  bool following = false;

  final List<String> names = [
    'Rahim',
    'Mim',
    'Sajid',
    'Nila',
    'Hasan',
    'Ayesha',
    'Join Seat',
    'Join Seat',
  ];

  final List<int> levels = [25, 18, 32, 14, 21, 16, 0, 0];

  void joinSeat(int index) {
    if (names[index] == 'Join Seat') {
      setState(() {
        names[index] = 'You';
        levels[index] = 1;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You joined the seat')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF001B0D),
              Color(0xFF005020),
              Color(0xFF002414),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ROOM HEADER
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const Expanded(
                      child: Text(
                        'Ador Live 💚',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: brightGreen),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.circle, color: Colors.red, size: 11),
                          SizedBox(width: 6),
                          Text('Live'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    const Icon(
                      Icons.mic,
                      color: brightGreen,
                      size: 25,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.roomName,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(Icons.visibility, size: 18),
                    const SizedBox(width: 5),
                    const Text('245'),
                    const SizedBox(width: 12),
                    const Icon(Icons.people, size: 18),
                    const SizedBox(width: 5),
                    const Text('12'),
                  ],
                ),
              ),
              const SizedBox(height: 15),

              // HOST
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: brightGreen,
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: brightGreen.withOpacity(0.5),
                          blurRadius: 25,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const CircleAvatar(
                      radius: 57,
                      backgroundColor: cardGreen,
                      child: Icon(
                        Icons.person,
                        size: 65,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: mainGreen,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: brightGreen),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.mic, size: 19),
                        SizedBox(width: 7),
                        Text(
                          'Host',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // EIGHT SEATS IN FOUR COLUMNS
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  itemCount: 8,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 7,
                    childAspectRatio: 0.70,
                  ),
                  itemBuilder: (context, index) {
                    final empty = names[index] == 'Join Seat';

                    return InkWell(
                      onTap: () => joinSeat(index),
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 69,
                                height: 69,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: brightGreen,
                                    width: 2,
                                  ),
                                  color: cardGreen,
                                ),
                                child: empty
                                    ? const Icon(
                                        Icons.add,
                                        size: 40,
                                        color: brightGreen,
                                      )
                                    : const Icon(
                                        Icons.person,
                                        size: 42,
                                        color: Colors.white,
                                      ),
                              ),
                              if (!empty)
                                Positioned(
                                  right: -3,
                                  bottom: -2,
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: const BoxDecoration(
                                      color: brightGreen,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      muted ? Icons.mic_off : Icons.mic,
                                      color: Colors.white,
                                      size: 17,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Text(
                            names[index],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          if (!empty)
                            Text(
                              'Lv. ${levels[index]}',
                              style: const TextStyle(
                                color: brightGreen,
                                fontSize: 11,
                              ),
                            )
                          else
                            const Text(
                              'Tap to join',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white70,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // ROOM ANNOUNCEMENT
              Container(
                margin: const EdgeInsets.fromLTRB(12, 5, 12, 10),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFF052D18),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: brightGreen.withOpacity(0.6),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.campaign,
                      color: brightGreen,
                      size: 30,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Welcome to Ador Live!\nEnjoy the voice room ❤️',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),

              // BOTTOM CONTROLS
              Container(
                margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: const Color(0xFF052D18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: brightGreen.withOpacity(0.6),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    RoomButton(
                      icon: Icons.card_giftcard,
                      label: 'Gift',
                      color: Colors.amber,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Gift feature will be connected'),
                          ),
                        );
                      },
                    ),
                    RoomButton(
                      icon: following
                          ? Icons.star
                          : Icons.star_border,
                      label: following ? 'Following' : 'Follow',
                      color: Colors.amber,
                      onTap: () {
                        setState(() => following = !following);
                      },
                    ),
                    RoomButton(
                      icon: muted ? Icons.mic_off : Icons.mic,
                      label: muted ? 'Unmute' : 'Mute',
                      color: Colors.white,
                      onTap: () {
                        setState(() => muted = !muted);
                      },
                    ),
                    RoomButton(
                      icon: Icons.share,
                      label: 'Share',
                      color: Colors.white,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Share feature will be connected'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RoomButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const RoomButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: Colors.white.withOpacity(0.09),
            child: Icon(icon, color: color, size: 27),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// PARTY SCREEN

class PartyScreen extends StatelessWidget {
  const PartyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Party Rooms',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          RoomCard(title: 'Fun Voice Room', people: 245),
          const SizedBox(height: 12),
          RoomCard(title: 'Friendship Zone', people: 120),
          const SizedBox(height: 12),
          RoomCard(title: 'Music Party', people: 89),
        ],
      ),
    );
  }
}

// DISCOVER SCREEN

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(
      icon: Icons.explore,
      title: 'Discover',
      subtitle: 'Discover new friends and voice rooms',
    );
  }
}

// CHAT SCREEN

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(
      icon: Icons.chat,
      title: 'Messages',
      subtitle: 'Your conversations will appear here',
    );
  }
}

// PROFILE SCREEN

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),
          const Center(
            child: CircleAvatar(
              radius: 52,
              backgroundColor: brightGreen,
              child: Icon(Icons.person, size: 60),
            ),
          ),
          const SizedBox(height: 15),
          const Center(
            child: Text(
              'Ador User',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Center(
            child: Text(
              'ID: 100001',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          const SizedBox(height: 25),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ProfileStat(value: '0', label: 'Following'),
              ProfileStat(value: '0', label: 'Followers'),
              ProfileStat(value: '1', label: 'Level'),
            ],
          ),
          const SizedBox(height: 30),
          const ProfileOption(
            icon: Icons.account_balance_wallet,
            title: 'My Wallet',
          ),
          const ProfileOption(
            icon: Icons.card_giftcard,
            title: 'My Gifts',
          ),
          const ProfileOption(
            icon: Icons.emoji_events,
            title: 'Ranking',
          ),
          const ProfileOption(
            icon: Icons.settings,
            title: 'Settings',
          ),
        ],
      ),
    );
  }
}

class ProfileStat extends StatelessWidget {
  final String value;
  final String label;

  const ProfileStat({
    super.key,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: brightGreen,
          ),
        ),
        Text(label),
      ],
    );
  }
}

class ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;

  const ProfileOption({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: cardGreen,
      child: ListTile(
        leading: Icon(icon, color: brightGreen),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {},
      ),
    );
  }
}

// COMMON PAGE

class SimplePage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const SimplePage({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 65, color: brightGreen),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(subtitle),
        ],
      ),
    );
  }
}
