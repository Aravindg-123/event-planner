import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/sync_service.dart';
import '../widgets/neon_voice_orb.dart';
import '../widgets/itinerary_card.dart';
import '../widgets/timeline_route_widget.dart';
import '../widgets/local_sync_indicator.dart';
import '../widgets/glass_input_bar.dart';

// ---------------------------------------------------------------------------
// Chat message model
// ---------------------------------------------------------------------------
enum MessageRole { user, ai }

class ChatMessage {
  final String text;
  final MessageRole role;
  final DateTime time;
  ChatMessage({required this.text, required this.role, DateTime? time})
      : time = time ?? DateTime.now();
}

// ---------------------------------------------------------------------------
// Sample itinerary data (with categories for filtering)
// ---------------------------------------------------------------------------
const _sampleItems = [
  ItineraryItem(
    emoji: '🍔',
    title: 'Dinner at The Neon Diner',
    time: '7:00 PM',
    location: 'Downtown Arts District',
    isVerified: false,
    isSynced: true,
    category: 'food',
  ),
  ItineraryItem(
    emoji: '🎟️',
    title: 'Indie Night Live — The Groove Collective',
    time: '9:00 PM',
    location: 'Pulse Arena · Floor B',
    isVerified: true,
    isSynced: true,
    category: 'music',
  ),
  ItineraryItem(
    emoji: '🍸',
    title: 'After-hours at Sky Lounge',
    time: '11:30 PM',
    location: 'Rooftop, 24th Floor',
    isVerified: true,
    isSynced: false,
    category: 'nightlife',
  ),
  ItineraryItem(
    emoji: '🏞️',
    title: 'Morning Hike at Sunset Ridge',
    time: '8:00 AM',
    location: 'Sunset Ridge Trail',
    isVerified: false,
    isSynced: true,
    category: 'outdoor',
  ),
];

// ---------------------------------------------------------------------------
// Filter options
// ---------------------------------------------------------------------------
const _filterOptions = ['All', 'Food 🍔', 'Music 🎵', 'Nightlife 🍸', 'Outdoor 🏞️'];
const _filterKeys = ['all', 'food', 'music', 'nightlife', 'outdoor'];

// ---------------------------------------------------------------------------
// HomeScreen
// ---------------------------------------------------------------------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isListening = false;
  String _activeFilter = 'all';
  bool _isDragOver = false;

  // Daily plan — starts with the sample items; dragged events get added here
  final List<ItineraryItem> _dailyPlanItems = [
    const ItineraryItem(
      emoji: '🍔',
      title: 'Dinner at The Neon Diner',
      time: '7:00 PM',
      location: 'Downtown Arts District',
      isVerified: false,
      isSynced: true,
      category: 'food',
    ),
    const ItineraryItem(
      emoji: '🎟️',
      title: 'Indie Night Live — The Groove Collective',
      time: '9:00 PM',
      location: 'Pulse Arena · Floor B',
      isVerified: true,
      isSynced: true,
      category: 'music',
    ),
    const ItineraryItem(
      emoji: '🍸',
      title: 'After-hours at Sky Lounge',
      time: '11:30 PM',
      location: 'Rooftop, 24th Floor',
      isVerified: true,
      isSynced: false,
      category: 'nightlife',
    ),
  ];

  // Chat state — pre-seeded with Aria's opening message
  final List<ChatMessage> _messages = [
    ChatMessage(
      text: "Hi! I'm Aria 👋 How may I assist you today?",
      role: MessageRole.ai,
    ),
  ];

  List<ItineraryItem> get _filteredItems {
    if (_activeFilter == 'all') return _sampleItems;
    return _sampleItems.where((e) => e.category == _activeFilter).toList();
  }

  @override
  void initState() {
    super.initState();
    SyncService.instance.init();
  }

  void _toggleListening() {
    setState(() => _isListening = !_isListening);
    HapticFeedback.mediumImpact();
  }

  void _onMessageSubmitted(String text) {
    setState(() {
      _messages.add(ChatMessage(text: text, role: MessageRole.user));
    });
    // NO auto-scroll — input bar stays fixed at bottom

    // Simulate Aria responding after a short delay
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      setState(() {
        _messages.add(ChatMessage(
          text: _getAiResponse(text),
          role: MessageRole.ai,
        ));
      });
      // NO auto-scroll here either
    });
  }

  String _getAiResponse(String input) {
    final lower = input.toLowerCase();
    if (lower.contains('dinner') ||
        lower.contains('food') ||
        lower.contains('eat')) {
      return "Great choice! 🍔 The Neon Diner is trending this weekend. I've saved a spot for 7 PM — want me to add it to your confirmed plan?";
    } else if (lower.contains('ticket') ||
        lower.contains('event') ||
        lower.contains('concert')) {
      return "🎟️ I found verified tickets for Indie Night Live at Pulse Arena. They're cryptographically verified on-chain — 100% authentic!";
    } else if (lower.contains('bar') ||
        lower.contains('drink') ||
        lower.contains('lounge')) {
      return "🍸 Sky Lounge is the perfect after-spot! Rooftop views, live DJ, and I can get a table reserved. Shall I lock it in?";
    } else {
      return "I'm on it! ✨ Let me scan the best options for your weekend. Meanwhile, check out your Events Hub below for curated picks!";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background blobs
          const _BackgroundBlobs(),

          // Main content + fixed input
          SafeArea(
            child: Column(
              children: [
                // ── Header ──
                _buildHeader(),

                // ── Scrollable body ──
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── Orb hero — centred ──
                        _buildOrbSection(),

                        const SizedBox(height: 24),

                        // ── Chat history ──
                        _buildChatHistory(),

                        const SizedBox(height: 32),

                        // ── Events Hub ──
                        _buildEventsHub(),

                        // Space so content isn't hidden behind input bar
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),

                // ── Fixed chat input ──
                _buildInputBar(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RichText(
            text: TextSpan(
              style: GoogleFonts.outfit(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
              children: const [
                TextSpan(
                    text: 'Mo', style: TextStyle(color: AppColors.neonBlue)),
                TextSpan(
                    text: 'saic', style: TextStyle(color: AppColors.neonPink)),
              ],
            ),
          ),
          const LocalSyncIndicator(),
        ],
      ),
    );
  }

  // ── Orb — fully centred ───────────────────────────────────────────────────
  Widget _buildOrbSection() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 8),
          Text(
            "Hello! I'm Aria.",
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              "I've mapped out some weekend ideas based on your taste. Where should we start?",
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.55,
              ),
            ),
          ),
          const SizedBox(height: 28),
          NeonVoiceOrb(isListening: _isListening, onTap: _toggleListening),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _isListening
                ? Text(
                    'Listening…',
                    key: const ValueKey('listening'),
                    style: GoogleFonts.outfit(
                      color: AppColors.neonCyan,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                    ),
                  )
                : Text(
                    'Tap orb to speak',
                    key: const ValueKey('idle'),
                    style:
                        GoogleFonts.outfit(color: AppColors.textMuted, fontSize: 13),
                  ),
          ),
        ],
      ),
    );
  }

  // ── Chat History ──────────────────────────────────────────────────────────
  Widget _buildChatHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section label
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
          child: Row(
            children: [
              Container(
                  width: 3,
                  height: 16,
                  decoration: BoxDecoration(
                      color: AppColors.neonPink,
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 8),
              Text(
                'Chat with Aria',
                style: GoogleFonts.outfit(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
        ),

        // Message bubbles
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: _messages.map((msg) => _ChatBubble(message: msg)).toList(),
          ),
        ),
      ],
    );
  }

  // ── Events Hub ────────────────────────────────────────────────────────────
  Widget _buildEventsHub() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                      width: 3,
                      height: 18,
                      decoration: BoxDecoration(
                          color: AppColors.neonBlue,
                          borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 8),
                  Text(
                    'Events Hub',
                    style: GoogleFonts.outfit(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [AppColors.neonBlue, AppColors.neonPurple]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'This Weekend',
                  style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),

        // ── Filter chips ──────────────────────────────────────────────────
        SizedBox(
          height: 38,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 20, right: 8),
            itemCount: _filterOptions.length,
            itemBuilder: (ctx, i) {
              final key = _filterKeys[i];
              final label = _filterOptions[i];
              final isActive = _activeFilter == key;
              return GestureDetector(
                onTap: () => setState(() => _activeFilter = key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: isActive
                        ? const LinearGradient(
                            colors: [AppColors.neonBlue, AppColors.neonPurple])
                        : null,
                    color: isActive ? null : Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isActive
                          ? Colors.transparent
                          : AppColors.neonBlue.withOpacity(0.25),
                      width: 1,
                    ),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: AppColors.neonBlue.withOpacity(0.35),
                              blurRadius: 8,
                            )
                          ]
                        : [],
                  ),
                  child: Text(
                    label,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isActive
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 14),

        // ── Horizontal event cards (filtered) ─────────────────────────────
        SizedBox(
          height: 220,
          child: _filteredItems.isEmpty
              ? Center(
                  child: Text(
                    'No events in this category',
                    style: GoogleFonts.outfit(
                        color: AppColors.textMuted, fontSize: 13),
                  ),
                )
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(left: 20, right: 8),
                  itemCount: _filteredItems.length,
                  itemBuilder: (ctx, i) =>
                      ItineraryCard(item: _filteredItems[i]),
                ),
        ),

        const SizedBox(height: 28),

        // Divider
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppColors.neonBlue.withOpacity(0.4),
                  Colors.transparent
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        // ── Daily Plan header ─────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 6),
          child: Row(
            children: [
              Container(
                  width: 3,
                  height: 18,
                  decoration: BoxDecoration(
                      color: AppColors.neonCyan,
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 8),
              Text(
                'Daily Plan',
                style: GoogleFonts.outfit(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '— drag events here',
                style: GoogleFonts.outfit(
                  color: AppColors.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),

        // ── DragTarget wrapping the timeline ──────────────────────────────
        DragTarget<ItineraryItem>(
          onWillAcceptWithDetails: (details) {
            setState(() => _isDragOver = true);
            return true;
          },
          onLeave: (_) => setState(() => _isDragOver = false),
          onAcceptWithDetails: (details) {
            setState(() {
              _isDragOver = false;
              final already = _dailyPlanItems
                  .any((e) => e.title == details.data.title);
              if (!already) {
                _dailyPlanItems.add(details.data);
              }
            });
            HapticFeedback.lightImpact();
          },
          builder: (ctx, candidateData, rejectedData) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: EdgeInsets.all(_isDragOver ? 12 : 0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: _isDragOver
                    ? Border.all(
                        color: AppColors.neonCyan.withOpacity(0.6),
                        width: 1.5,
                      )
                    : null,
                color: _isDragOver
                    ? AppColors.neonCyan.withOpacity(0.05)
                    : Colors.transparent,
              ),
              child: Column(
                children: [
                  if (_isDragOver)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_circle_outline,
                              color: AppColors.neonCyan, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'Drop to add to Daily Plan',
                            style: GoogleFonts.outfit(
                              color: AppColors.neonCyan,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  TimelineRouteWidget(items: _dailyPlanItems),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // ── Input Bar ─────────────────────────────────────────────────────────────
  Widget _buildInputBar() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0xFF000000)],
        ),
      ),
      child: GlassInputBar(onSubmitted: _onMessageSubmitted),
    );
  }
}

// ---------------------------------------------------------------------------
// Chat bubble widget
// ---------------------------------------------------------------------------
class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  const _ChatBubble({required this.message});

  bool get isAI => message.role == MessageRole.ai;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isAI ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (isAI) ...[
            // Avatar — "A" for Aria
            Container(
              width: 32,
              height: 32,
              margin: const EdgeInsets.only(right: 8, bottom: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.neonBlue, AppColors.neonPurple],
                ),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.neonBlue.withOpacity(0.4),
                      blurRadius: 8),
                ],
              ),
              child: const Center(
                child: Text('A',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
              ),
            ),
          ],
          Flexible(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: isAI
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.neonBlue.withOpacity(0.15),
                          AppColors.neonPurple.withOpacity(0.08),
                        ],
                      )
                    : LinearGradient(
                        colors: [
                          AppColors.neonPink.withOpacity(0.20),
                          AppColors.neonPurple.withOpacity(0.12),
                        ],
                      ),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isAI ? 4 : 18),
                  bottomRight: Radius.circular(isAI ? 18 : 4),
                ),
                border: Border.all(
                  color: isAI
                      ? AppColors.neonBlue.withOpacity(0.25)
                      : AppColors.neonPink.withOpacity(0.25),
                  width: 1,
                ),
              ),
              child: Text(
                message.text,
                style: GoogleFonts.outfit(
                  color: AppColors.textPrimary,
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (!isAI) ...[
            Container(
              width: 32,
              height: 32,
              margin: const EdgeInsets.only(left: 8, bottom: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.neonPink.withOpacity(0.2),
                border:
                    Border.all(color: AppColors.neonPink.withOpacity(0.4)),
              ),
              child: const Icon(Icons.person_rounded,
                  color: AppColors.neonPink, size: 18),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Background blobs
// ---------------------------------------------------------------------------
class _BackgroundBlobs extends StatelessWidget {
  const _BackgroundBlobs();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -80,
          right: -60,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.neonBlue.withOpacity(0.06)),
          ),
        ),
        Positioned(
          top: 350,
          left: -80,
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.neonPink.withOpacity(0.05)),
          ),
        ),
      ],
    );
  }
}
