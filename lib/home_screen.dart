import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PartyHomeView extends StatefulWidget {
  final Map<String, dynamic> myProfile;
  final VoidCallback onCreateRoom;
  final void Function(String roomId, String roomTitle, bool isHost, int seatCount)
      onJoinRoom;
  final VoidCallback onOpenFollowing;
  final VoidCallback onOpenProfile;

  const PartyHomeView({
    super.key,
    required this.myProfile,
    required this.onCreateRoom,
    required this.onJoinRoom,
    required this.onOpenFollowing,
    required this.onOpenProfile,
  });

  @override
  State<PartyHomeView> createState() => _PartyHomeViewState();
}

class _PartyHomeViewState extends State<PartyHomeView> {
  final _supabase = Supabase.instance.client;
  final _bannerCtrl = PageController();
  final _searchCtrl = TextEditingController();

  int _topTab = 1; // 0 = Following, 1 = Party, 2 = Live
  int _bannerIndex = 0;
  String _selectedCategory = 'All';
  bool _showSearch = false;
  String _searchText = '';

  final List<String> _categories = [
    'All',
    'আড্ডা',
    'গানের আসর',
    'কবিতা',
    'গেম',
  ];

  final List<Map<String, dynamic>> _banners = [
    {
      'title': 'আদর লাইভ কার্নিভাল 🎉',
      'subtitle': 'নতুন ভয়েস রুম খুলুন ও ফ্রি কয়েন জিতুন!',
      'badge': 'Up To 90% Bonus',
      'colors': [Color(0xFF7B001C), Color(0xFFD50032), Color(0xFFFF8F00)],
    },
    {
      'title': '৮ থেকে ৩০ সিটের মেগা রুম 🎙️',
      'subtitle': 'বন্ধুদের সাথে নিয়ে একসাথে আড্ডা দিন!',
      'badge': 'NEW UPDATE',
      'colors': [Color(0xFF311B92), Color(0xFF6A1B9A), Color(0xFFE91E63)],
    },
    {
      'title': 'VIP ফ্রেম ও গিফট স্টোর 👑',
      'subtitle': 'প্রিয় মানুষকে সুন্দর গিফট পাঠিয়ে চমকে দিন!',
      'badge': 'VIP SPECIAL',
      'colors': [Color(0xFF004D40), Color(0xFF00897B), Color(0xFFFFB300)],
    },
  ];

  @override
  void dispose() {
    _bannerCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  String _firstLetter(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return 'A';
    return String.fromCharCode(trimmed.runes.first).toUpperCase();
  }

  List<Color> _cardGradient(int index) {
    const palettes = [
      [Color(0xFF28104E), Color(0xFF6237A0), Color(0xFF9754CB)],
      [Color(0xFF1A1A2E), Color(0xFF0F3460), Color(0xFFE94560)],
      [Color(0xFF2B1055), Color(0xFF7597DE)],
      [Color(0xFF3E103F), Color(0xFF9B1D64), Color(0xFFFF758C)],
      [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
      [Color(0xFF4A148C), Color(0xFF880E4F)],
    ];
    return palettes[index % palettes.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFCFF7E3),
            Color(0xFFEAFBF3),
            Color(0xFFF6F8FA),
            Colors.white,
          ],
          stops: [0.0, 0.22, 0.45, 1.0],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopHeader(),
            if (_showSearch)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                child: TextField(
                  controller: _searchCtrl,
                  style: const TextStyle(color: Colors.black87),
                  onChanged: (v) =>
                      setState(() => _searchText = v.trim().toLowerCase()),
                  decoration: InputDecoration(
                    hintText: 'রুম বা হোস্টের নাম খুঁজুন...',
                    hintStyle: const TextStyle(color: Colors.black45),
                    prefixIcon: const Icon(Icons.search, color: Colors.black54),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.close, color: Colors.black54),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() {
                          _searchText = '';
                          _showSearch = false;
                        });
                      },
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _supabase
                    .from('rooms')
                    .stream(primaryKey: ['id'])
                    .eq('is_live', true)
                    .order('created_at', ascending: false),
                builder: (context, snapshot) {
                  final allRooms = snapshot.data ?? [];

                  var filtered = allRooms;
                  if (_selectedCategory != 'All') {
                    filtered = filtered
                        .where((r) => r['category'] == _selectedCategory)
                        .toList();
                  }
                  if (_searchText.isNotEmpty) {
                    filtered = filtered.where((r) {
                      final t = (r['title'] ?? '').toString().toLowerCase();
                      final h = (r['host_name'] ?? '').toString().toLowerCase();
                      return t.contains(_searchText) || h.contains(_searchText);
                    }).toList();
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildPromoBanner(),
                        const SizedBox(height: 10),
                        _buildThreeFeatureCards(),
                        const SizedBox(height: 14),
                        _buildQuickRoomsStrip(allRooms),
                        const SizedBox(height: 10),
                        _buildCategoryTabs(),
                        const SizedBox(height: 10),
                        if (!snapshot.hasData)
                          const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF00C97B),
                              ),
                            ),
                          )
                        else if (filtered.isEmpty)
                          _buildEmptyState()
                        else
                          _buildRoomGrid(filtered),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 14, 10),
      child: Row(
        children: [
          _headerTab('Following', 0),
          const SizedBox(width: 22),
          _headerTab('Party', 1),
          const SizedBox(width: 22),
          _headerTab('Live', 2),
          const Spacer(),
          InkWell(
            onTap: () => setState(() => _showSearch = !_showSearch),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.search, color: Colors.black87, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerTab(String label, int index) {
    final active = _topTab == index;
    return GestureDetector(
      onTap: () {
        if (index == 0) {
          widget.onOpenFollowing();
          return;
        }
        setState(() => _topTab = index);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              if (active)
                Container(
                  width: 44,
                  height: 10,
                  margin: const EdgeInsets.only(bottom: 2),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF9DF871), Color(0xFF39E5B6)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              Text(
                label,
                style: TextStyle(
                  color: active ? Colors.black : Colors.black54,
                  fontSize: active ? 20 : 17,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPromoBanner() {
    return Column(
      children: [
        SizedBox(
          height: 126,
          child: PageView.builder(
            controller: _bannerCtrl,
            itemCount: _banners.length,
            onPageChanged: (i) => setState(() => _bannerIndex = i),
            itemBuilder: (_, i) {
              final b = _banners[i];
              return GestureDetector(
                onTap: widget.onCreateRoom,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: List<Color>.from(b['colors'] as List),
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                b['badge'] as String,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              b['title'] as String,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              b['subtitle'] as String,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.celebration,
                          color: Colors.amberAccent, size: 48),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_banners.length, (i) {
            final active = i == _bannerIndex;
            return Container(
              width: active ? 14 : 6,
              height: 5,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: active ? const Color(0xFF00C97B) : Colors.black26,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildThreeFeatureCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          _miniEventCard(
            title: 'Top Rank',
            icon: Icons.emoji_events,
            colors: const [Color(0xFFFFC107), Color(0xFFE65100)],
            onTap: widget.onOpenFollowing,
          ),
          const SizedBox(width: 8),
          _miniEventCard(
            title: 'Couple',
            icon: Icons.favorite,
            colors: const [Color(0xFFFF6EC4), Color(0xFFD500F9)],
            onTap: () => setState(() => _selectedCategory = 'আড্ডা'),
          ),
          const SizedBox(width: 8),
          _miniEventCard(
            title: 'Family',
            icon: Icons.shield,
            colors: const [Color(0xFF00B4DB), Color(0xFF0052D4)],
            onTap: widget.onOpenProfile,
          ),
        ],
      ),
    );
  }

  Widget _miniEventCard({
    required String title,
    required IconData icon,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 82,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: colors.last.withOpacity(0.28),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              const CircleAvatar(
                radius: 14,
                backgroundColor: Colors.white24,
                child: Icon(Icons.star, color: Colors.amberAccent, size: 16),
              ),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickRoomsStrip(List<Map<String, dynamic>> rooms) {
    return SizedBox(
      height: 98,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: rooms.length + 1,
        itemBuilder: (_, i) {
          if (i == 0) {
            return GestureDetector(
              onTap: widget.onCreateRoom,
              child: Container(
                width: 68,
                margin: const EdgeInsets.only(right: 12),
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFF9DF871), Color(0xFF1ED78D)],
                        ),
                      ),
                      child: const Icon(Icons.meeting_room_rounded,
                          color: Colors.white, size: 30),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'My Room',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final r = rooms[i - 1];
          final title = (r['title'] ?? 'Room').toString();
          final host = (r['host_name'] ?? 'H').toString();
          final isMy = r['host_id'] == widget.myProfile['id'];
          final letter = _firstLetter(host);

          return GestureDetector(
            onTap: () => widget.onJoinRoom(
              r['id'].toString(),
              title,
              isMy,
              (r['seat_count'] as int?) ?? 8,
            ),
            child: Container(
              width: 72,
              margin: const EdgeInsets.only(right: 10),
              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    padding: const EdgeInsets.all(2.5),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFFF4081)],
                      ),
                    ),
                    child: CircleAvatar(
                      backgroundColor: const Color(0xFF2C1050),
                      child: Text(
                        letter,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    i == 1 ? 'Recent' : '🔥 Hot',
                    style: const TextStyle(color: Colors.black45, fontSize: 10),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: _categories.length,
        itemBuilder: (_, i) {
          final cat = _categories[i];
          final active = _selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: Padding(
              padding: const EdgeInsets.only(right: 22),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    cat,
                    style: TextStyle(
                      color: active ? Colors.black : Colors.black54,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    width: 22,
                    height: 3,
                    decoration: BoxDecoration(
                      color: active
                          ? const Color(0xFF00C97B)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.mic_none_rounded, size: 54, color: Color(0xFF00C97B)),
          const SizedBox(height: 10),
          const Text(
            'এখন কোনো রুম লাইভে নেই!',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'My Room-এ চাপ দিয়ে প্রথম রুমটি আপনিই শুরু করুন',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 13),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00C97B),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            onPressed: widget.onCreateRoom,
            icon: const Icon(Icons.add),
            label: const Text('নতুন রুম খুলুন'),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomGrid(List<Map<String, dynamic>> rooms) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: rooms.length,
      itemBuilder: (_, i) {
        final r = rooms[i];
        final title = (r['title'] ?? 'ভয়েস রুম').toString();
        final host = (r['host_name'] ?? 'Host').toString();
        final cat = (r['category'] ?? 'আড্ডা').toString();
        final seats = (r['seat_count'] as int?) ?? 8;
        final isMy = r['host_id'] == widget.myProfile['id'];
        final grad = _cardGradient(i);

        return InkWell(
          onTap: () => widget.onJoinRoom(r['id'].toString(), title, isMy, seats),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: grad,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(0.14),
                                  border: Border.all(
                                    color: Colors.amberAccent,
                                    width: 2,
                                  ),
                                ),
                                child: Text(
                                  _firstLetter(host),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.black45,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  cat,
                                  style: const TextStyle(
                                    color: Colors.amberAccent,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$seats সিট',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🇧🇩 $title',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '👑 $host',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          SizedBox(
                            width: 46,
                            height: 20,
                            child: Stack(
                              children: const [
                                CircleAvatar(
                                  radius: 10,
                                  backgroundColor: Colors.pinkAccent,
                                  child: Icon(Icons.person,
                                      size: 12, color: Colors.white),
                                ),
                                Positioned(
                                  left: 12,
                                  child: CircleAvatar(
                                    radius: 10,
                                    backgroundColor: Colors.deepPurple,
                                    child: Icon(Icons.person,
                                        size: 12, color: Colors.white),
                                  ),
                                ),
                                Positioned(
                                  left: 24,
                                  child: CircleAvatar(
                                    radius: 10,
                                    backgroundColor: Colors.teal,
                                    child: Icon(Icons.person,
                                        size: 12, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.bar_chart_rounded,
                              color: Color(0xFF00C97B), size: 16),
                          const SizedBox(width: 2),
                          const Text(
                            'Live',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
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
        );
      },
    );
  }
}
