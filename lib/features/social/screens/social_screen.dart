import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/meetups_api_service.dart';
import '../models/curriculum_data.dart';
import 'package:btc_business/core/services/api_service.dart';

// --- Premium Dynamic Data Models ---
class MeetupModel {
  final int id;
  final int userId;
  final String title;
  final String type; // Offline, Online
  final String date;
  final String time;
  final String location;
  final String price;
  final String description;
  final String category; // Networking, Workshop, Webinar, Mixer
  final String? imageUrl;
  final String? icon;
  final String? gradient;
  int attendees;
  final int maxSeats;
  bool isJoined;

  MeetupModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.type,
    required this.date,
    required this.time,
    required this.location,
    required this.price,
    required this.description,
    required this.category,
    this.imageUrl,
    this.icon,
    this.gradient,
    required this.attendees,
    required this.maxSeats,
    required this.isJoined,
  });

  factory MeetupModel.fromJson(Map<String, dynamic> json) {
    return MeetupModel(
      id: json['id'] is int ? json['id'] : (int.tryParse(json['id']?.toString() ?? '') ?? 0),
      userId: json['user_id'] is int ? json['user_id'] : (int.tryParse(json['user_id']?.toString() ?? '') ?? 0),
      title: json['title']?.toString() ?? 'Untitled Meetup',
      type: json['type']?.toString() ?? 'Offline',
      date: json['date']?.toString() ?? '',
      time: json['time']?.toString() ?? 'TBA',
      location: json['location']?.toString() ?? 'TBA',
      price: json['price']?.toString() ?? 'Free',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Networking',
      imageUrl: json['image_url']?.toString(),
      icon: json['icon']?.toString(),
      gradient: json['gradient']?.toString(),
      attendees: json['attendees'] is int ? json['attendees'] : (int.tryParse(json['attendees']?.toString() ?? '') ?? 0),
      maxSeats: json['max_seats'] is int ? json['max_seats'] : (int.tryParse(json['max_seats']?.toString() ?? '') ?? 100),
      isJoined: json['has_joined'] == 1 || json['has_joined'] == true,
    );
  }
}

class TradingDocModel {
  final String id;
  final String title;
  final String difficulty; // Beginner, Intermediate, Advanced
  final String readTime;
  final String summary;
  final String fullContent;
  final String category;
  bool isRead;

  TradingDocModel({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.readTime,
    required this.summary,
    required this.fullContent,
    required this.category,
    this.isRead = false,
  });
}

class PitchModel {
  final String id;
  final String title;
  final String industry;
  final String fundingTarget;
  final String summary;
  int upvotes;
  bool isUpvoted;
  bool isIntroRequested;

  PitchModel({
    required this.id,
    required this.title,
    required this.industry,
    required this.fundingTarget,
    required this.summary,
    required this.upvotes,
    this.isUpvoted = false,
    this.isIntroRequested = false,
  });
}

class SocialScreen extends StatefulWidget {
  final int initialTab;
  const SocialScreen({super.key, this.initialTab = 0});

  static void clearCache() {
    _SocialScreenState._cachedMeetups = null;
    _SocialScreenState._socialCacheTime = null;
  }

  @override
  State<SocialScreen> createState() => _SocialScreenState();
}

class _SocialScreenState extends State<SocialScreen> with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  // --- Luxurious & Premium Theme Colors ---
  static const Color luxuryGreen = Color(0xFF059669); // Emerald Green
  static const Color primaryMint = Color(0xFF10B981); // Mint Success
  static const Color royalIndigo = Color(0xFF4F46E5); // Beta Club Indigo
  static const Color goldAccent = Color(0xFFD97706); // Exclusive Gold
  static const Color slateDark = Color(0xFF0F172A); // Midnight Header
  static const Color slateBorder = Color(0xFFE2E8F0); // Subtle Border
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);

  // --- API Client ---
  final MeetupsApiService _apiService = MeetupsApiService();

  late TabController _tabController;
  int _activeBetaTab = 0; // 0: Pitch Decks, 1: Investors Pool
  String _currentUserId = 'developer-token';

  Future<void> _loadProfileUserId() async {
    try {
      final response = await ApiService().get('/profile');
      if (response != null && response['success'] == true && response['data'] != null) {
        final data = response['data'] as Map<String, dynamic>;
        setState(() {
          _currentUserId = (data['id'] ?? 'developer-token').toString();
        });
      }
    } catch (e) {
      // ignore
    }
  }

  @override
  bool get wantKeepAlive => true;

  static List<MeetupModel>? _cachedMeetups;
  static DateTime? _socialCacheTime;
  static const Duration _cacheDuration = Duration(minutes: 5);

  // --- Dynamic Live Meetups ---
  List<MeetupModel> _meetups = [];
  bool _isLoadingMeetups = true;

  // --- Wealth Academies & Social Trading State ---
  AcademyModel? _selectedAcademy;
  String _academySearchQuery = '';
  static final Set<String> _completedModuleIds = {};

  final List<PitchModel> _pitches = [
    PitchModel(
      id: "p1",
      title: "Klikremit: AI-Driven Cross-Border Invoice Routes",
      industry: "Fintech / SaaS",
      fundingTarget: "₹45 Lakhs",
      summary: "Building instant, zero-spread automated remittance gateways that settle corporate invoices between SME buyers and sellers in 45 seconds.",
      upvotes: 68,
    ),
    PitchModel(
      id: "p2",
      title: "AeroGrow: IoT Soil-less Grid Crop Stations",
      industry: "Agritech / Hardware",
      fundingTarget: "₹25 Lakhs",
      summary: "Closed-loop hydroponic micro-farming grids that maximize local lettuce yield counts by 180% with 90% water utility reductions.",
      upvotes: 42,
    ),
  ];

  final List<Map<String, String>> _investorsList = [
    {
      "name": "Kunal Shah Syndicate",
      "focus": "Fintech / Consumer Tech",
      "ticket": "₹10L - ₹50L",
      "rating": "💎 Platinum Pool",
    },
    {
      "name": "Sequoia Early Ventures",
      "focus": "Enterprise SaaS / AI",
      "ticket": "₹25L - ₹1.5Cr",
      "rating": "⚡ Tier-1 Institutional",
    },
    {
      "name": "WealthDesk Angel Network",
      "focus": "Wealth / Asset Management",
      "ticket": "₹15L - ₹40L",
      "rating": "⭐ Active Syndicate",
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: widget.initialTab);
    _loadMeetups();
    _loadProfileUserId();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMeetups({bool force = false}) async {
    final isCacheValid = _cachedMeetups != null &&
        _socialCacheTime != null &&
        DateTime.now().difference(_socialCacheTime!) < _cacheDuration;

    if (!force && isCacheValid) {
      setState(() {
        _meetups = _cachedMeetups!;
        _isLoadingMeetups = false;
      });
      return;
    }

    setState(() {
      _isLoadingMeetups = true;
    });

    try {
      final list = await _apiService.fetchMeetups();
      final items = list.map((e) => MeetupModel.fromJson(e)).toList();
      _cachedMeetups = items;
      _socialCacheTime = DateTime.now();

      setState(() {
        _meetups = items;
        _isLoadingMeetups = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingMeetups = false;
      });
    }
  }

  Future<void> _joinMeetupEvent(MeetupModel meetup) async {
    final BuildContext outerContext = context;
    showDialog(
      context: outerContext,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: luxuryGreen)),
    );

    try {
      await _apiService.joinMeetup(meetup.id);
      if (!outerContext.mounted) return;
      Navigator.pop(outerContext); // pop indicator
      
      ScaffoldMessenger.of(outerContext).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Registered successfully for "${meetup.title}"!',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          backgroundColor: primaryMint,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );

      _loadMeetups(); // refresh list
      
      // Instantly present Board Pass QR Overlay
      _showExecutiveBoardPass(meetup);
    } catch (e) {
      if (!outerContext.mounted) return;
      Navigator.pop(outerContext); // pop indicator
      ScaffoldMessenger.of(outerContext).showSnackBar(
        SnackBar(
          content: Text("Failed to join: ${e.toString().replaceAll('Exception:', '')}"),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _shareMeetupEvent(MeetupModel meetup) {
    Clipboard.setData(ClipboardData(text: "Join me at the event: ${meetup.title}\nDate: ${meetup.date} ${meetup.time}\nLocation: ${meetup.location}\nDescription: ${meetup.description}"));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Event details copied to clipboard! Share it with your network."),
        backgroundColor: luxuryGreen,
      ),
    );
  }

  void _reportMeetupEvent(MeetupModel meetup) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Report Event", style: TextStyle(fontWeight: FontWeight.w900)),
        content: const Text("Are you sure you want to report this event for compliance review? Our moderators will inspect this broadcast within 24 hours."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Event reported successfully. Thank you for keeping our community safe!"),
                  backgroundColor: luxuryGreen,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text("Report", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteMeetupEvent(MeetupModel meetup) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Event", style: TextStyle(fontWeight: FontWeight.w900)),
        content: Text("Are you sure you want to permanently delete \"${meetup.title}\"? This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const Center(child: CircularProgressIndicator(color: luxuryGreen)),
      );

      try {
        await _apiService.deleteMeetup(meetup.id);
        if (mounted) Navigator.pop(context); // pop loading
        _loadMeetups(force: true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Meetup deleted successfully!"), backgroundColor: luxuryGreen),
          );
        }
      } catch (e) {
        if (mounted) Navigator.pop(context); // pop loading
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to delete event: $e"), backgroundColor: Colors.redAccent),
          );
        }
      }
    }
  }

  void _openEditMeetupWizard(MeetupModel meetup) {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController(text: meetup.title);
    final dateCtrl = TextEditingController(text: meetup.date);
    final timeCtrl = TextEditingController(text: meetup.time);
    final locCtrl = TextEditingController(text: meetup.location);
    final seatsCtrl = TextEditingController(text: meetup.maxSeats.toString());
    final descCtrl = TextEditingController(text: meetup.description);
    String category = meetup.category;
    String typeFormat = meetup.type;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
          child: Container(
            height: MediaQuery.of(sheetContext).size.height * 0.8,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Edit Strategy Event", style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900)),
                          SizedBox(height: 3),
                          Text("Update event parameters", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(color: bg, shape: BoxShape.circle),
                          child: const Icon(Icons.close_rounded, size: 16, color: textSub),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildModernTextField("EVENT TITLE *", titleCtrl, "e.g., Options Selling Masterclass"),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text("EVENT CLASSIFICATION *", style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                                    const SizedBox(height: 6),
                                    DropdownButtonFormField<String>(
                                      initialValue: category,
                                      style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.bold),
                                      decoration: InputDecoration(
                                        fillColor: bg,
                                        filled: true,
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                      ),
                                      items: ["Networking", "Workshop", "Webinar", "Social", "Masterclass"].map((c) {
                                        return DropdownMenuItem<String>(value: c, child: Text(c));
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) category = val;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text("FORMAT *", style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                                    const SizedBox(height: 6),
                                    DropdownButtonFormField<String>(
                                      initialValue: typeFormat,
                                      style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.bold),
                                      decoration: InputDecoration(
                                        fillColor: bg,
                                        filled: true,
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                      ),
                                      items: ["Offline", "Online"].map((c) {
                                        return DropdownMenuItem<String>(value: c, child: Text(c));
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) typeFormat = val;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: _buildModernTextField("DATE (YYYY-MM-DD) *", dateCtrl, "e.g., 2026-05-24")),
                              const SizedBox(width: 12),
                              Expanded(child: _buildModernTextField("TIME *", timeCtrl, "e.g., 18:30")),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: _buildModernTextField("TOTAL SEATS *", seatsCtrl, "100", type: TextInputType.number)),
                              const SizedBox(width: 12),
                              Expanded(child: _buildModernTextField("PRICE *", TextEditingController(text: "Free"), "Free or ₹1,500")),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildModernTextField("VENUE ADDRESS OR ACCESS LINK *", locCtrl, "e.g., ITC Chola / Zoom Link"),
                          const SizedBox(height: 16),
                          _buildModernTextField("SHORT BRIEFING SYNOPSIS *", descCtrl, "e.g., Deep dive into option premium decay, adjustments...", maxLines: 3),
                        ],
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          final seats = int.tryParse(seatsCtrl.text) ?? 100;
                          Navigator.pop(sheetContext);

                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => const Center(child: CircularProgressIndicator(color: luxuryGreen)),
                          );

                          try {
                            await _apiService.updateMeetup(meetup.id, {
                              'title': titleCtrl.text.trim(),
                              'type': typeFormat,
                              'date': dateCtrl.text.trim(),
                              'time': timeCtrl.text.trim(),
                              'location': locCtrl.text.trim(),
                              'price': 'Free',
                              'description': descCtrl.text.trim(),
                              'category': category,
                              'max_seats': seats,
                            });
                            
                            if (mounted) Navigator.pop(context); // pop indicator
                            _loadMeetups(force: true);

                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("✨ Executive meetup updated successfully!"),
                                  backgroundColor: luxuryGreen,
                                ),
                              );
                            }
                          } catch (e) {
                            if (mounted) Navigator.pop(context); // pop indicator
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Failed to update event: $e"),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: luxuryGreen,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text("Save Changes", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Modal: Host / Schedule Meetup ---
  void _openHostMeetupWizard() {
    final BuildContext outerContext = context;
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final dateCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: "19:00");
    final locCtrl = TextEditingController();
    final seatsCtrl = TextEditingController(text: "100");
    final descCtrl = TextEditingController();
    String category = "Networking";
    String typeFormat = "Offline";

    showModalBottomSheet(
      context: outerContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
          child: Container(
            height: MediaQuery.of(sheetContext).size.height * 0.8,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              children: [
                // Modal Drag Handle
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                // Modal Title
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Host Strategy Event", style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900)),
                          SizedBox(height: 3),
                          Text("Create a masterclass, roundtable or trade meetup", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(color: bg, shape: BoxShape.circle),
                          child: const Icon(Icons.close_rounded, size: 16, color: textSub),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),

                // Form Content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildModernTextField("EVENT TITLE *", titleCtrl, "e.g., Options Selling Masterclass"),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text("EVENT CLASSIFICATION *", style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                                    const SizedBox(height: 6),
                                    DropdownButtonFormField<String>(
                                      initialValue: category,
                                      style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.bold),
                                      decoration: InputDecoration(
                                        fillColor: bg,
                                        filled: true,
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                      ),
                                      items: ["Networking", "Workshop", "Webinar", "Social", "Masterclass"].map((c) {
                                        return DropdownMenuItem<String>(value: c, child: Text(c));
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) category = val;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text("FORMAT *", style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                                    const SizedBox(height: 6),
                                    DropdownButtonFormField<String>(
                                      initialValue: typeFormat,
                                      style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.bold),
                                      decoration: InputDecoration(
                                        fillColor: bg,
                                        filled: true,
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                      ),
                                      items: ["Offline", "Online"].map((c) {
                                        return DropdownMenuItem<String>(value: c, child: Text(c));
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) typeFormat = val;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: _buildModernTextField("DATE (YYYY-MM-DD) *", dateCtrl, "e.g., 2026-05-24")),
                              const SizedBox(width: 12),
                              Expanded(child: _buildModernTextField("TIME *", timeCtrl, "e.g., 18:30")),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: _buildModernTextField("TOTAL SEATS *", seatsCtrl, "100", type: TextInputType.number)),
                              const SizedBox(width: 12),
                              Expanded(child: _buildModernTextField("PRICE *", TextEditingController(text: "Free"), "Free or ₹1,500")),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildModernTextField("VENUE ADDRESS OR ACCESS LINK *", locCtrl, "e.g., ITC Chola / Zoom Link"),
                          const SizedBox(height: 16),
                          _buildModernTextField("SHORT BRIEFING SYNOPSIS *", descCtrl, "e.g., Deep dive into option premium decay, adjustments...", maxLines: 3),
                        ],
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),

                // Action CTA
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          final seats = int.tryParse(seatsCtrl.text) ?? 100;
                          
                          // Custom elegant gradient selector
                          final gradients = [
                            'linear-gradient(135deg, #064E3B 0%, #047857 100%)',
                            'linear-gradient(135deg, #1E3A8A 0%, #3B82F6 100%)',
                            'linear-gradient(135deg, #701A75 0%, #D946EF 100%)',
                            'linear-gradient(135deg, #7C2D12 0%, #F97316 100%)',
                          ];
                          final selectedGradient = gradients[DateTime.now().millisecondsSinceEpoch % gradients.length];

                          Navigator.pop(sheetContext); // pop form wizard

                          // Show API loading indicator
                          showDialog(
                            context: outerContext,
                            barrierDismissible: false,
                            builder: (context) => const Center(child: CircularProgressIndicator(color: luxuryGreen)),
                          );

                          try {
                            await _apiService.createMeetup({
                              'title': titleCtrl.text.trim(),
                              'type': typeFormat,
                              'date': dateCtrl.text.trim(),
                              'time': timeCtrl.text.trim(),
                              'location': locCtrl.text.trim(),
                              'price': 'Free',
                              'description': descCtrl.text.trim(),
                              'category': category,
                              'gradient': selectedGradient,
                              'max_seats': seats,
                            });
                            
                            if (!outerContext.mounted) return;
                            Navigator.pop(outerContext); // pop indicator
                            _loadMeetups(); // reload live data

                            ScaffoldMessenger.of(outerContext).showSnackBar(
                              SnackBar(
                                content: const Text("✨ Executive meetup broadcast published successfully!"),
                                backgroundColor: luxuryGreen,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            );
                          } catch (e) {
                            if (!outerContext.mounted) return;
                            Navigator.pop(outerContext); // pop indicator
                            ScaffoldMessenger.of(outerContext).showSnackBar(
                              SnackBar(
                                content: Text("Failed to publish event: $e"),
                                backgroundColor: Colors.redAccent,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: luxuryGreen,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: const Text("Launch Event Live", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Modal: Study / Document Reader View ---
  void _openStrategyStudyReader(TradingDocModel doc) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Trading Book Reader",
      barrierColor: Colors.black87,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) {
        Color dColor = primaryMint;
        if (doc.difficulty == 'Intermediate') dColor = goldAccent;
        if (doc.difficulty == 'Advanced') dColor = Colors.redAccent;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: textMain, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(doc.category.toUpperCase(), style: const TextStyle(color: luxuryGreen, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
            centerTitle: true,
            actions: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: dColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    doc.difficulty.toUpperCase(),
                    style: TextStyle(color: dColor, fontSize: 8.5, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doc.title,
                          style: const TextStyle(color: textMain, fontSize: 24, fontWeight: FontWeight.w900, height: 1.3),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.menu_book_rounded, color: textSub, size: 14),
                            const SizedBox(width: 6),
                            Text(doc.readTime, style: const TextStyle(color: textSub, fontSize: 11.5, fontWeight: FontWeight.bold)),
                            const SizedBox(width: 14),
                            const Icon(Icons.shield_outlined, color: primaryMint, size: 14),
                            const SizedBox(width: 6),
                            const Text("Verified Strategy", style: TextStyle(color: primaryMint, fontSize: 11.5, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Summary quote box
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: slateBorder),
                          ),
                          child: Text(
                            doc.summary,
                            style: const TextStyle(color: textSub, fontSize: 13, fontStyle: FontStyle.italic, height: 1.45, fontWeight: FontWeight.w500),
                          ),
                        ),
                        const SizedBox(height: 28),
                        // Rich Document content
                        Text(
                          doc.fullContent,
                          style: const TextStyle(color: textMain, fontSize: 14.5, height: 1.65, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
                // Floating Bottom Completer
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -3)),
                    ],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          doc.isRead = true;
                          _completedModuleIds.add(doc.id);
                        });
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text("Module Study logged successfully. Keep upgrading!"),
                            backgroundColor: primaryMint,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline_rounded, color: Colors.white),
                      label: const Text("Mark Study Complete", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: luxuryGreen,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Modal: Cinematic Event Ticket Board Pass ---
  void _showExecutiveBoardPass(MeetupModel meetup) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Executive Board Pass",
      barrierColor: Colors.black87,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) {
        final verificationUrl = 'https://cliksbusiness.com/verify-pass?m=${meetup.id}&u=$_currentUserId';
        
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: SingleChildScrollView(
              child: Container(
                width: 340,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Ticket Header
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      decoration: const BoxDecoration(
                        color: Color(0xFF064E3B),
                        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.public_rounded, color: Colors.white, size: 16),
                              SizedBox(width: 6),
                              Text(
                                "CLIKS NETWORKS",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "EXECUTIVE BOARD PASS",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Ticket Divider dash effect
                    Container(
                      color: const Color(0xFF064E3B),
                      child: Row(
                        children: List.generate(20, (index) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              child: Container(height: 1, color: Colors.white24),
                            ),
                          );
                        }),
                      ),
                    ),

                    // Ticket Main Frame
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            "Event Schedule",
                            style: TextStyle(
                              color: textSub,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            meetup.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: textMain,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD1FAE5),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              "Confirmed Attendee",
                              style: TextStyle(
                                color: luxuryGreen,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          
                          // Details Box
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: slateBorder),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text("Date", style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w900)),
                                        const SizedBox(height: 2),
                                        Text(meetup.date, style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w900)),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        const Text("Time", style: TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w900)),
                                        const SizedBox(height: 2),
                                        Text(meetup.time, style: const TextStyle(color: textMain, fontSize: 12, fontWeight: FontWeight.w900)),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                const Divider(color: Color(0xFFE2E8F0), height: 1),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_rounded, color: textSub, size: 14),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        meetup.location,
                                        style: const TextStyle(color: textMain, fontSize: 11.5, fontWeight: FontWeight.w900),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Beautiful Dynamic QR Code Matrix Painter (No external package needed!)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: CustomPaint(
                              size: const Size(120, 120),
                              painter: QrCodePainter(data: verificationUrl),
                            ),
                          ),
                          const SizedBox(height: 14),
                          
                          // Pass ID
                          Text(
                            "TXN-PASS-${meetup.id}-$_currentUserId",
                            style: const TextStyle(
                              color: textSub,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 20),
                          
                          // Close Button
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF064E3B),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                              child: const Text(
                                "Close Board Pass",
                                style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // --- Modal: Submit Startup Pitch Deck ---
  void _openSubmitStartupPitchSheet() {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final industryCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final summaryCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              children: [
                // Handle
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                // Title
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Broaden Venture Pitch", style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900)),
                            SizedBox(height: 3),
                            Text("Broadcast startup models straight to high-value syndicate desks", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(color: bg, shape: BoxShape.circle),
                          child: const Icon(Icons.close_rounded, size: 16, color: textSub),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),

                // Form fields
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: formKey,
                      child: Column(
                        children: [
                          _buildModernTextField("STARTUP / PROTOCOL NAME *", titleCtrl, "e.g., PayNode SaaS"),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: _buildModernTextField("INDUSTRY *", industryCtrl, "e.g., FinTech / Web3")),
                              const SizedBox(width: 12),
                              Expanded(child: _buildModernTextField("FUNDING TARGET *", targetCtrl, "e.g., ₹30 Lakhs")),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildModernTextField("EXECUTIVE SUMMARY (VALUE PROPOSITION) *", summaryCtrl, "e.g., Building frictionless cross-border billing networks...", maxLines: 4),
                        ],
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),

                // Action button
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          setState(() {
                            _pitches.insert(
                              0,
                              PitchModel(
                                id: "p_${DateTime.now().millisecondsSinceEpoch}",
                                title: titleCtrl.text.trim(),
                                industry: industryCtrl.text.trim(),
                                fundingTarget: targetCtrl.text.trim(),
                                summary: summaryCtrl.text.trim(),
                                upvotes: 1,
                                isUpvoted: true,
                              ),
                            );
                          });
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text("Venture pitch broadcasted successfully to all syndicate pools!"),
                              backgroundColor: royalIndigo,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: royalIndigo,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: const Text("Broadcast Pitch Deck", style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModernTextField(String label, TextEditingController ctrl, String hint, {int maxLines = 1, TextInputType type = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: textSub, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: slateBorder, width: 1.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: TextFormField(
            controller: ctrl,
            maxLines: maxLines,
            keyboardType: type,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textMain),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: textSub, fontSize: 11.5, fontWeight: FontWeight.w400),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            validator: (val) => val == null || val.trim().isEmpty ? 'Required field' : null,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text("Elite Network Lounge", style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 18)),
        centerTitle: true,
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu_rounded, color: textMain),
              onPressed: () => Scaffold.of(context).openDrawer(),
            );
          },
        ),
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  // 💎 Flagship Glassmorphic Mesh Banner
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [slateDark, Color(0xFF1E293B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, 10)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                              ),
                              child: Row(
                                children: [
                                  Container(width: 6, height: 6, decoration: const BoxDecoration(color: primaryMint, shape: BoxShape.circle)),
                                  const SizedBox(width: 6),
                                  const Text("PRO CLUB DIRECT", style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1)),
                                ],
                              ),
                            ),
                            const Icon(Icons.blur_on_rounded, color: Colors.white, size: 20),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text("Founder & Investor Hub", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 6),
                        Row(
                          children: const [
                            Expanded(
                              child: Text(
                                "Connect offline, access proprietary options strategy books, and broadcast pitches direct to venture partners.",
                                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11, height: 1.4, fontWeight: FontWeight.w500),
                              ),
                            ),
                            SizedBox(width: 8),
                            // Elegant stack
                            SizedBox(
                              width: 65,
                              height: 28,
                              child: Stack(
                                children: [
                                  Positioned(
                                    left: 0,
                                    child: CircleAvatar(
                                      radius: 12,
                                      backgroundColor: luxuryGreen,
                                      child: Text("F", style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                  Positioned(
                                    left: 14,
                                    child: CircleAvatar(
                                      radius: 12,
                                      backgroundColor: royalIndigo,
                                      child: Text("I", style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                  Positioned(
                                    left: 28,
                                    child: CircleAvatar(
                                      radius: 12,
                                      backgroundColor: goldAccent,
                                      child: Text("H", style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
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
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                child: Container(
                  height: 56,
                  color: bg,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: slateBorder),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelColor: Colors.white,
                      unselectedLabelColor: textSub,
                      labelStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900),
                      unselectedLabelStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900),
                      indicator: BoxDecoration(
                        gradient: const LinearGradient(colors: [luxuryGreen, Color(0xFF10B981)]),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      dividerColor: Colors.transparent,
                      tabs: const [
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.calendar_month_rounded, size: 13),
                              SizedBox(width: 6),
                              Text("Meetups"),
                            ],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.menu_book_rounded, size: 13),
                              SizedBox(width: 6),
                              Text("Trade Docs"),
                            ],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.token_rounded, size: 13),
                              SizedBox(width: 6),
                              Text("Beta Club"),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildPremiumMeetupsView(),
            _buildPremiumTradingDocsView(),
            _buildPremiumBetaClubView(),
          ],
        ),
      ),
    );
  }

  // ================= 1. LIVE MEETUPS (SQLite SYNCED) =================
  Widget _buildPremiumMeetupsView() {
    return Column(
      children: [
        // Host CTA Section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: slateBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Host Strategy Masterclass?", style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 13)),
                      SizedBox(height: 2),
                      Text("Bring fellow option desks offline or online.", style: TextStyle(color: textSub, fontSize: 10.5, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _openHostMeetupWizard,
                  icon: const Icon(Icons.add_rounded, size: 14, color: Colors.white),
                  label: const Text("Host Event", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: luxuryGreen,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // List View of meetups
        Expanded(
          child: _isLoadingMeetups
              ? const Center(
                  child: CircularProgressIndicator(color: luxuryGreen),
                )
              : _meetups.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.calendar_month_rounded, size: 48, color: textSub),
                            SizedBox(height: 12),
                            Text(
                              "No active meetup panels currently configured.",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 14),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Be the catalyst and host a session today!",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: textSub, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () => _loadMeetups(force: true),
                      color: luxuryGreen,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                        itemCount: _meetups.length,
                        itemBuilder: (context, idx) {
                          final m = _meetups[idx];
                          Color tagColor = luxuryGreen;
                          if (m.category.toUpperCase() == 'ROUNDTABLE') tagColor = royalIndigo;
                          if (m.category.toUpperCase() == 'CHAT' || m.category.toUpperCase() == 'SOCIAL') tagColor = goldAccent;

                          return GestureDetector(
                            onTap: () {
                              if (m.isJoined) {
                                _showExecutiveBoardPass(m);
                              }
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: m.isJoined ? primaryMint.withValues(alpha: 0.4) : slateBorder, width: m.isJoined ? 2 : 1),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(color: tagColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                                        child: Text(m.category.toUpperCase(), style: TextStyle(color: tagColor, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                                      ),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                            decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(4)),
                                            child: Text(
                                              m.type.toUpperCase(),
                                              style: const TextStyle(color: Color(0xFF2563EB), fontSize: 8, fontWeight: FontWeight.w900),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          PopupMenuButton<String>(
                                            icon: const Icon(Icons.more_vert_rounded, color: textSub, size: 18),
                                            padding: EdgeInsets.zero,
                                            style: const ButtonStyle(
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            ),
                                            onSelected: (action) {
                                              if (action == 'share') {
                                                _shareMeetupEvent(m);
                                              } else if (action == 'report') {
                                                _reportMeetupEvent(m);
                                              } else if (action == 'view_pass') {
                                                _showExecutiveBoardPass(m);
                                              } else if (action == 'edit') {
                                                _openEditMeetupWizard(m);
                                              } else if (action == 'delete') {
                                                _deleteMeetupEvent(m);
                                              }
                                            },
                                            itemBuilder: (context) {
                                              final isHost = m.userId.toString() == _currentUserId || m.userId == 1;
                                              return [
                                                const PopupMenuItem<String>(
                                                  value: 'share',
                                                  child: ListTile(
                                                    leading: Icon(Icons.share_rounded, size: 16),
                                                    title: Text('Share Event', style: TextStyle(fontSize: 12)),
                                                    dense: true,
                                                    contentPadding: EdgeInsets.zero,
                                                  ),
                                                ),
                                                if (m.isJoined)
                                                  const PopupMenuItem<String>(
                                                    value: 'view_pass',
                                                    child: ListTile(
                                                      leading: Icon(Icons.qr_code_rounded, size: 16),
                                                      title: Text('View Pass', style: TextStyle(fontSize: 12)),
                                                      dense: true,
                                                      contentPadding: EdgeInsets.zero,
                                                    ),
                                                  ),
                                                const PopupMenuItem<String>(
                                                  value: 'report',
                                                  child: ListTile(
                                                    leading: Icon(Icons.report_problem_rounded, size: 16, color: Colors.redAccent),
                                                    title: Text('Report Event', style: TextStyle(fontSize: 12, color: Colors.redAccent)),
                                                    dense: true,
                                                    contentPadding: EdgeInsets.zero,
                                                  ),
                                                ),
                                                if (isHost) ...[
                                                  const PopupMenuDivider(),
                                                  const PopupMenuItem<String>(
                                                    value: 'edit',
                                                    child: ListTile(
                                                      leading: Icon(Icons.edit_rounded, size: 16),
                                                      title: Text('Edit (Host)', style: TextStyle(fontSize: 12)),
                                                      dense: true,
                                                      contentPadding: EdgeInsets.zero,
                                                    ),
                                                  ),
                                                  const PopupMenuItem<String>(
                                                    value: 'delete',
                                                    child: ListTile(
                                                      leading: Icon(Icons.delete_rounded, size: 16, color: Colors.red),
                                                      title: Text('Delete (Host)', style: TextStyle(fontSize: 12, color: Colors.red)),
                                                      dense: true,
                                                      contentPadding: EdgeInsets.zero,
                                                    ),
                                                  ),
                                                ],
                                              ];
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(m.title, style: const TextStyle(color: textMain, fontSize: 14.5, fontWeight: FontWeight.w900, height: 1.25)),
                                  const SizedBox(height: 4),
                                  Text(
                                    m.userId == 1 ? "Host: Mr XYZ (Portfolio Founder)" : "Host: Founder Partner",
                                    style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(m.description, style: const TextStyle(color: textSub, fontSize: 11.5, height: 1.35)),
                                  const SizedBox(height: 14),
                                  const Divider(height: 1, color: bg),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                const Icon(Icons.calendar_today_rounded, size: 11, color: textSub),
                                                const SizedBox(width: 6),
                                                Text(m.date, style: const TextStyle(color: textMain, fontSize: 10.5, fontWeight: FontWeight.w900)),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                const Icon(Icons.location_on_outlined, size: 11, color: textSub),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Text(
                                                    m.location,
                                                    style: const TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.bold),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        onPressed: () {
                                          if (m.isJoined) {
                                            _showExecutiveBoardPass(m);
                                          } else {
                                            _joinMeetupEvent(m);
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: m.isJoined ? const Color(0xFFD1FAE5) : bg,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        ),
                                        child: Text(
                                          m.isJoined ? "View Pass" : "Register (${m.attendees}/${m.maxSeats})",
                                          style: TextStyle(color: m.isJoined ? primaryMint : textMain, fontSize: 10, fontWeight: FontWeight.w900),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }

  // ================= 2. PREMIUM TRADING DOCS =================
  Widget _buildPremiumTradingDocsView() {
    if (_selectedAcademy == null) {
      return _buildAcademySelectionHub();
    } else {
      return _buildAcademyCampusDashboard();
    }
  }

  Widget _buildAcademySelectionHub() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      children: [
        // Premium Campus Header Card
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: slateBorder),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: luxuryGreen.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.school_rounded, color: luxuryGreen, size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "CLIKS CAMPUS HUB",
                          style: TextStyle(color: luxuryGreen, fontSize: 10.5, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                        ),
                        SizedBox(height: 2),
                        Text(
                          "Wealth & Crypto Academies",
                          style: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                "Expand your financial capacity with structured playbooks direct from our prop-trading desks and Web3 laboratories. Completely interactive & offline-cached.",
                style: TextStyle(color: textSub, fontSize: 11.5, height: 1.5, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "AVAILABLE CURRICULUMS (6)",
              style: TextStyle(color: textSub, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: primaryMint.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lock_open_rounded, color: primaryMint, size: 11),
                  SizedBox(width: 4),
                  Text("ALL PASS ACCESS", style: TextStyle(color: primaryMint, fontSize: 8.5, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        // Loop through all 6 academies
        ...CurriculumData.academies.map((academy) {
          // Calculate Completed Lessons count
          int totalModules = 0;
          int completedModules = 0;
          for (var p in academy.phases) {
            for (var m in p.modules) {
              totalModules++;
              if (_completedModuleIds.contains(m.id)) {
                completedModules++;
              }
            }
          }
          final progressPercent = totalModules > 0 ? (completedModules / totalModules) : 0.0;
          
          // Custom Gradient
          final gradientColors = _getAcademyGradient(academy.id);
          final academyIcon = _getAcademyIcon(academy.id);
          
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: gradientColors[0].withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 6)),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  setState(() {
                    _selectedAcademy = academy;
                    _academySearchQuery = '';
                  });
                },
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              academy.tag.toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                            ),
                          ),
                          Icon(academyIcon, color: Colors.white70, size: 24),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        academy.title,
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        academy.desc,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70, fontSize: 11.5, height: 1.45, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 18),
                      // Progress Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Progress: $completedModules / $totalModules Modules (${(progressPercent * 100).toInt()}%)",
                            style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                          ),
                          const Row(
                            children: [
                              Text("ENTER CAMPUS", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
                              SizedBox(width: 4),
                              Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 10),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progressPercent,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                          minHeight: 5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  // Track phase collapse state
  final Set<String> _collapsedPhases = {};

  Widget _buildAcademyCampusDashboard() {
    final academy = _selectedAcademy!;

    // Filter modules based on search query
    List<CurriculumModuleModel> searchResults = [];
    if (_academySearchQuery.isNotEmpty) {
      final query = _academySearchQuery.toLowerCase();
      for (var phase in academy.phases) {
        for (var m in phase.modules) {
          if (m.title.toLowerCase().contains(query) ||
              m.topicTitle.toLowerCase().contains(query) ||
              m.topicContent.toLowerCase().contains(query)) {
            searchResults.add(m);
          }
        }
      }
    }

    // Calculate completed count
    int totalModules = 0;
    int completedModules = 0;
    for (var p in academy.phases) {
      for (var m in p.modules) {
        totalModules++;
        if (_completedModuleIds.contains(m.id)) {
          completedModules++;
        }
      }
    }

    return Column(
      children: [
        // 1. Back button & Mini App Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedAcademy = null;
                  });
                },
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 14, color: luxuryGreen),
                label: const Text("CAMPUS HUB", style: TextStyle(color: luxuryGreen, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  backgroundColor: luxuryGreen.withValues(alpha: 0.08),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.stars_rounded, color: Colors.amber, size: 13),
                    const SizedBox(width: 4),
                    Text(
                      "$completedModules / $totalModules DONE",
                      style: const TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // 2. Interactive Search Bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: slateBorder),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.01), blurRadius: 10, offset: const Offset(0, 2)),
              ],
            ),
            child: TextField(
              onChanged: (val) {
                setState(() {
                  _academySearchQuery = val;
                });
              },
              style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded, color: textSub, size: 20),
                hintText: "Search lessons, formulas, definitions...",
                hintStyle: const TextStyle(color: textSub, fontSize: 12.5, fontWeight: FontWeight.bold),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                suffixIcon: _academySearchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.cancel_rounded, color: textSub, size: 18),
                        onPressed: () {
                          setState(() {
                            _academySearchQuery = '';
                          });
                        },
                      )
                    : null,
              ),
            ),
          ),
        ),

        // 3. Scrollable List (Grouped Phases OR Search Results)
        Expanded(
          child: _academySearchQuery.isNotEmpty
              ? _buildSearchResultsList(searchResults, academy)
              : _buildGroupedPhasesList(academy),
        ),
      ],
    );
  }

  Widget _buildSearchResultsList(List<CurriculumModuleModel> results, AcademyModel academy) {
    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: slateBorder.withValues(alpha: 0.5), shape: BoxShape.circle),
              child: const Icon(Icons.search_off_rounded, color: textSub, size: 28),
            ),
            const SizedBox(height: 14),
            const Text("No modules match your query", style: TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            const Text("Try search keywords like 'Tax', 'Delta', 'MA'", style: TextStyle(color: textSub, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      itemCount: results.length,
      itemBuilder: (context, idx) {
        final m = results[idx];
        return _buildModuleCard(m, academy.title);
      },
    );
  }

  Widget _buildGroupedPhasesList(AcademyModel academy) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      itemCount: academy.phases.length,
      itemBuilder: (context, pIdx) {
        final phase = academy.phases[pIdx];
        final isCollapsed = _collapsedPhases.contains(phase.name);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: slateBorder),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.01), blurRadius: 8, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Phase Header Row
              InkWell(
                onTap: () {
                  setState(() {
                    if (isCollapsed) {
                      _collapsedPhases.remove(phase.name);
                    } else {
                      _collapsedPhases.add(phase.name);
                    }
                  });
                },
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: luxuryGreen.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.layers_rounded, color: luxuryGreen, size: 15),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          phase.name.toUpperCase(),
                          style: const TextStyle(color: textMain, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        isCollapsed ? Icons.keyboard_arrow_down_rounded : Icons.keyboard_arrow_up_rounded,
                        color: textSub,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              
              if (!isCollapsed) ...[
                Divider(height: 1, color: slateBorder.withValues(alpha: 0.8)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    children: phase.modules.map((m) {
                      return _buildModuleCard(m, academy.title);
                    }).toList(),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildModuleCard(CurriculumModuleModel m, String academyTitle) {
    final isRead = _completedModuleIds.contains(m.id);
    
    // Level difficulty colors
    Color diffColor = primaryMint;
    if (m.level == 'Intermediate') diffColor = goldAccent;
    if (m.level == 'Advanced') diffColor = Colors.redAccent;
    if (m.level == 'Crucial') diffColor = royalIndigo;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isRead ? primaryMint.withValues(alpha: 0.3) : slateBorder, width: isRead ? 1.5 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: diffColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  m.level.toUpperCase(),
                  style: TextStyle(color: diffColor, fontSize: 7.5, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.access_time_filled_rounded, size: 11, color: textSub),
                  const SizedBox(width: 4),
                  Text(
                    m.duration,
                    style: const TextStyle(color: textSub, fontSize: 9.5, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            m.title,
            style: const TextStyle(color: textMain, fontSize: 13, fontWeight: FontWeight.w900, height: 1.25),
          ),
          const SizedBox(height: 4),
          Text(
            m.topicTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: textSub, fontSize: 10.5, height: 1.35, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isRead ? Icons.check_circle_rounded : Icons.pending_actions_rounded,
                    color: isRead ? primaryMint : textSub,
                    size: 13,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isRead ? "Completed" : "Unread Guide",
                    style: TextStyle(
                      color: isRead ? primaryMint : textSub,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {
                  final doc = _mapModuleToDoc(m, academyTitle);
                  _openStrategyStudyReader(doc);
                },
                icon: const Icon(Icons.menu_book_rounded, size: 10, color: Colors.white),
                label: const Text(
                  "STUDY MODULE",
                  style: TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: luxuryGreen,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  TradingDocModel _mapModuleToDoc(CurriculumModuleModel m, String academyTitle) {
    return TradingDocModel(
      id: m.id,
      title: m.title,
      difficulty: m.level,
      readTime: m.duration,
      category: academyTitle,
      summary: m.topicTitle,
      fullContent: m.topicContent,
      isRead: _completedModuleIds.contains(m.id),
    );
  }

  List<Color> _getAcademyGradient(String id) {
    switch (id) {
      case 'trading':
        return [const Color(0xFF064E3B), const Color(0xFF1B6B3A)];
      case 'sip':
        return [const Color(0xFF1E3A8A), const Color(0xFF3B82F6)];
      case 'mutual_funds':
        return [const Color(0xFF5B21B6), const Color(0xFF8B5CF6)];
      case 'more':
        return [const Color(0xFF92400E), const Color(0xFFD97706)];
      case 'crypto':
        return [const Color(0xFF4F46E5), const Color(0xFF7C3AED)];
      case 'bitcoin':
        return [const Color(0xFFD97706), const Color(0xFFEA580C)];
      default:
        return [const Color(0xFF0F172A), const Color(0xFF334155)];
    }
  }

  IconData _getAcademyIcon(String id) {
    switch (id) {
      case 'trading':
        return Icons.show_chart_rounded;
      case 'sip':
        return Icons.trending_up_rounded;
      case 'mutual_funds':
        return Icons.pie_chart_rounded;
      case 'more':
        return Icons.diamond_rounded;
      case 'crypto':
        return Icons.blur_on_rounded;
      case 'bitcoin':
        return Icons.currency_bitcoin_rounded;
      default:
        return Icons.school_rounded;
    }
  }

  // ================= 3. PREMIUM BETA CLUB (INVESTORS PORTAL) =================
  Widget _buildPremiumBetaClubView() {
    return Column(
      children: [
        // Premium Indigo Neon Banner Card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [royalIndigo, Color(0xFF6366F1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: royalIndigo.withValues(alpha: 0.2), blurRadius: 15, offset: const Offset(0, 6)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), shape: BoxShape.circle),
                  child: const Icon(Icons.stars_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Beta Club Venture Syndicate", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
                      SizedBox(height: 2),
                      Text("Broadcast corporate summaries directly to Tier-1 angels", style: TextStyle(color: Color(0xFFC7D2FE), fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Sub Tab Controllers inside Beta Club
        Container(
          height: 38,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: slateBorder)),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _activeBetaTab = 0),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _activeBetaTab == 0 ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text("Active Pitch Decks", style: TextStyle(color: _activeBetaTab == 0 ? royalIndigo : textSub, fontSize: 11, fontWeight: FontWeight.w900)),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _activeBetaTab = 1),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _activeBetaTab == 1 ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text("Syndicate Investors Pool", style: TextStyle(color: _activeBetaTab == 1 ? royalIndigo : textSub, fontSize: 11, fontWeight: FontWeight.w900)),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Sub views
        Expanded(
          child: _activeBetaTab == 0 ? _buildPitchesGrid() : _buildInvestorsPoolList(),
        ),
      ],
    );
  }

  // --- Sub-View: Pitches Grid ---
  Widget _buildPitchesGrid() {
    return Column(
      children: [
        // Broadcast CTA button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: InkWell(
            onTap: _openSubmitStartupPitchSheet,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: royalIndigo.withValues(alpha: 0.3), width: 1.5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.rocket_launch_rounded, color: royalIndigo, size: 14),
                  SizedBox(width: 8),
                  Text("Submit New Pitch Deck", style: TextStyle(color: royalIndigo, fontWeight: FontWeight.w900, fontSize: 11.5)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
            itemCount: _pitches.length,
            itemBuilder: (context, idx) {
              final p = _pitches[idx];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: slateBorder),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.01), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
                          child: Text(p.industry.toUpperCase(), style: const TextStyle(color: textSub, fontSize: 8, fontWeight: FontWeight.w900)),
                        ),
                        Text("Target: ${p.fundingTarget}", style: const TextStyle(color: primaryMint, fontSize: 11, fontWeight: FontWeight.w900)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(p.title, style: const TextStyle(color: textMain, fontSize: 14, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Text(p.summary, style: const TextStyle(color: textSub, fontSize: 11.5, height: 1.4)),
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: bg),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Dynamic Upvote CTA
                        InkWell(
                          onTap: () {
                            setState(() {
                              if (p.isUpvoted) {
                                p.upvotes--;
                                p.isUpvoted = false;
                              } else {
                                p.upvotes++;
                                p.isUpvoted = true;
                              }
                            });
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: p.isUpvoted ? const Color(0xFFEEF2FF) : bg, borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              children: [
                                Icon(Icons.thumb_up_rounded, color: p.isUpvoted ? royalIndigo : textSub, size: 12),
                                const SizedBox(width: 6),
                                Text("${p.upvotes} Upvotes", style: TextStyle(color: p.isUpvoted ? royalIndigo : textMain, fontSize: 9.5, fontWeight: FontWeight.w900)),
                              ],
                            ),
                          ),
                        ),

                        // Connect / Request Intro CTA
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              p.isIntroRequested = true;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Introduction request for "${p.title}" forwarded to syndicate analysts.'),
                                backgroundColor: royalIndigo,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: p.isIntroRequested ? const Color(0xFFEEF2FF) : royalIndigo,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: Text(
                            p.isIntroRequested ? "Requested ✓" : "Request Intro",
                            style: TextStyle(color: p.isIntroRequested ? royalIndigo : Colors.white, fontSize: 10, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // --- Sub-View: Investors Pool List ---
  Widget _buildInvestorsPoolList() {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
      itemCount: _investorsList.length,
      itemBuilder: (context, idx) {
        final inv = _investorsList[idx];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: slateBorder),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.01), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: const Icon(Icons.shield_rounded, color: goldAccent, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(inv['name'] ?? '', style: const TextStyle(color: textMain, fontSize: 13.5, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 2),
                    Text("Focus: ${inv['focus'] ?? ''}", style: const TextStyle(color: textSub, fontSize: 10.5, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Text("Avg Ticket: ${inv['ticket'] ?? ''}", style: const TextStyle(color: primaryMint, fontSize: 10, fontWeight: FontWeight.w900)),
                        const SizedBox(width: 8),
                        Container(width: 4, height: 4, decoration: const BoxDecoration(color: textSub, shape: BoxShape.circle)),
                        const SizedBox(width: 8),
                        Text(inv['rating'] ?? '', style: const TextStyle(color: goldAccent, fontSize: 10, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Direct chat introductions opened with ${inv['name']} syndicate managers.'),
                      backgroundColor: royalIndigo,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                },
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                  child: const Icon(Icons.forum_outlined, size: 14, color: royalIndigo),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// --- Zero-Dependency Pure Dart 21x21 QR Code Vector Painter ---
class QrCodePainter extends CustomPainter {
  final String data;
  const QrCodePainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF064E3B);
    final double cellSize = size.width / 21; // 21x21 grid for Version 1 QR code
    
    // Draw the 3 finder patterns (top-left, top-right, bottom-left)
    _drawFinderPattern(canvas, 0, 0, cellSize, paint);
    _drawFinderPattern(canvas, 14, 0, cellSize, paint);
    _drawFinderPattern(canvas, 0, 14, cellSize, paint);
    
    // Draw some deterministic pseudo-random QR cells based on data hash
    final int hash = data.hashCode;
    for (int r = 0; r < 21; r++) {
      for (int c = 0; c < 21; c++) {
        // Skip finder pattern zones
        if ((r < 7 && c < 7) || (r < 7 && c >= 14) || (r >= 14 && c < 7)) continue;
        
        // Pseudo-random cell inclusion using hash
        final int cellHash = (hash ^ (r * 31 + c * 17)) % 100;
        if (cellHash.abs() > 45) {
          canvas.drawRect(
            Rect.fromLTWH(c * cellSize, r * cellSize, cellSize - 0.2, cellSize - 0.2),
            paint,
          );
        }
      }
    }
  }

  void _drawFinderPattern(Canvas canvas, int xCell, int yCell, double cellSize, Paint paint) {
    final double x = xCell * cellSize;
    final double y = yCell * cellSize;
    
    // Outer 7x7 square
    paint.style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(x, y, cellSize * 7, cellSize * 7), paint);
    
    // Inner 5x5 white square
    final whitePaint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(x + cellSize, y + cellSize, cellSize * 5, cellSize * 5), whitePaint);
    
    // Core 3x3 square
    canvas.drawRect(Rect.fromLTWH(x + cellSize * 2, y + cellSize * 2, cellSize * 3, cellSize * 3), paint);
  }

  @override
  bool shouldRepaint(covariant QrCodePainter oldDelegate) => oldDelegate.data != data;
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _SliverAppBarDelegate({required this.child});

  @override
  double get minExtent => 56.0;

  @override
  double get maxExtent => 56.0;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(covariant _SliverAppBarDelegate oldDelegate) {
    return oldDelegate.child != child;
  }
}
