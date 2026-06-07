import 'package:flutter/material.dart';
import 'package:btc_business/core/services/api_service.dart';
import 'package:btc_business/features/public/repositories/auth_repository.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;

  // Real Profile fields mapped from backend
  String _userId = '';
  String _userName = '';
  String _email = '';
  String _role = 'BUSINESS';
  String _createdAt = '';

  // Local preferences
  bool twoFactorEnabled = true;
  bool biometricEnabled = false;
  bool notifSms = true;
  bool notifEmail = true;
  bool notifPush = true;
  bool isDarkTheme = false;

  final Color primaryColor = const Color(0xFF1B6B3A); // Brand Forest Green
  final Color darkEmerald = const Color(0xFF064E3B);
  final Color lightBg = const Color(0xFFF8FAFC); // Executive Slate Light

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      setState(() {
        _isLoading = true;
      });
      final response = await ApiService().get('/profile');
      if (response != null && response['success'] == true && response['data'] != null) {
        final data = response['data'] as Map<String, dynamic>;
        setState(() {
          _userId = data['id']?.toString() ?? '';
          _userName = data['name'] ?? data['username'] ?? '';
          _email = data['email'] ?? '';
          _role = (data['role'] ?? 'business').toString().toUpperCase();
          _createdAt = data['created_at'] != null
              ? DateTime.parse(data['created_at']).toLocal().toString().substring(0, 10)
              : '';
          _isLoading = false;
        });
      } else {
        throw Exception('Invalid server response structure');
      }
    } catch (e) {
      // Offline fallback to local secure storage session
      final user = AuthRepository().currentUser;
      setState(() {
        _userName = user?.username ?? 'CLIKS User';
        _email = (user?.mailboxes != null && user!.mailboxes.isNotEmpty)
            ? (user.mailboxes.first.email ?? '')
            : '';
        _role = (user?.accountType ?? 'business').toString().toUpperCase();
        _isLoading = false;
      });
    }
  }

  Future<void> _updateProfileField(String key, String value) async {
    try {
      setState(() => _isLoading = true);
      final body = {key: value};
      final response = await ApiService().patch('/profile', body: body);
      if (response != null && response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Color(0xFF1B6B3A),
          ),
        );
        _fetchProfile();
      } else {
        throw Exception(response['message'] ?? 'Failed to update profile');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating profile: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _changePassword(String currentPassword, String newPassword) async {
    try {
      setState(() => _isLoading = true);
      final body = {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      };
      final response = await ApiService().patch('/profile/change-password', body: body);
      if (response != null && response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password updated successfully!'),
            backgroundColor: Color(0xFF1B6B3A),
          ),
        );
      } else {
        throw Exception(response['message'] ?? 'Failed to update password');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error changing password: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'C';
    final parts = name.trim().split(' ');
    if (parts.length > 1) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBg,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF1B6B3A)),
            )
          : CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  expandedHeight: 220,
                  pinned: true,
                  backgroundColor: primaryColor,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primaryColor, darkEmerald],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 50),
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.white30,
                              shape: BoxShape.circle,
                            ),
                            child: CircleAvatar(
                              radius: 40,
                              backgroundColor: Colors.white,
                              child: Text(
                                _getInitials(_userName),
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 28,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _userName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                          ),
                          Text(
                            _email,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildListDelegate([
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle("CORPORATE PROFILE"),
                          _buildEditableField(
                            "Business ID",
                            _userId,
                            icon: Icons.badge_rounded,
                            isEditable: false,
                            onEdit: () {},
                          ),
                          _buildEditableField(
                            "Account Name",
                            _userName,
                            icon: Icons.person_rounded,
                            isEditable: true,
                            onEdit: () => _showEditDialog("Account Name", _userName, (val) {
                              _updateProfileField('username', val);
                            }),
                          ),
                          _buildEditableField(
                            "Corporate Email",
                            _email,
                            icon: Icons.alternate_email_rounded,
                            isEditable: true,
                            onEdit: () => _showEditDialog("Email", _email, (val) {
                              _updateProfileField('email', val);
                            }),
                          ),
                          _buildEditableField(
                            "Access Authorization",
                            _role,
                            icon: Icons.shield_rounded,
                            isEditable: false,
                            onEdit: () {},
                          ),
                          if (_createdAt.isNotEmpty)
                            _buildEditableField(
                              "Created On",
                              _createdAt,
                              icon: Icons.calendar_month_rounded,
                              isEditable: false,
                              onEdit: () {},
                            ),

                          const SizedBox(height: 24),
                          _buildSectionTitle("SECURITY PROTOCOLS"),
                          _buildSwitchCard(
                            "Two-Factor Authentication",
                            "Enforce double-layer dynamic authentication",
                            twoFactorEnabled,
                            Icons.security_rounded,
                            (v) => setState(() => twoFactorEnabled = v),
                          ),
                          _buildSwitchCard(
                            "Biometric Hardware Login",
                            "Unlock with FaceID / TouchID",
                            biometricEnabled,
                            Icons.fingerprint_rounded,
                            (v) => setState(() => biometricEnabled = v),
                          ),
                          _buildPreferenceCard(
                            "Update Corporate Password",
                            "Securely rotate access credentials",
                            Icons.lock_rounded,
                            onTap: _showPasswordDialog,
                          ),

                          const SizedBox(height: 24),
                          _buildSectionTitle("NOTIFICATIONS & PREFERENCES"),
                          _buildSwitchCard(
                            "SMS Real-time Gateway",
                            "Receive accounting confirmations via SMS",
                            notifSms,
                            Icons.sms_rounded,
                            (v) => setState(() => notifSms = v),
                          ),
                          _buildSwitchCard(
                            "Email Reports Sync",
                            "Receive monthly reconciliations dynamically",
                            notifEmail,
                            Icons.email_rounded,
                            (v) => setState(() => notifEmail = v),
                          ),
                          _buildSwitchCard(
                            "Direct Push Notifications",
                            "Instant alerts for invoice settlements",
                            notifPush,
                            Icons.notifications_active_rounded,
                            (v) => setState(() => notifPush = v),
                          ),

                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text("Sign Out", style: TextStyle(fontWeight: FontWeight.w900)),
                                    content: const Text("Are you sure you want to end your current session?"),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, false),
                                        child: const Text("Cancel"),
                                      ),
                                      ElevatedButton(
                                        onPressed: () => Navigator.pop(context, true),
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                                        child: const Text("Sign Out", style: TextStyle(color: Colors.white)),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  await AuthRepository().logout();
                                  if (context.mounted) {
                                    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                                  }
                                }
                              },
                              icon: const Icon(Icons.logout_rounded, color: Colors.white),
                              label: const Text("Terminate Secure Session", style: TextStyle(color: Colors.white)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 36),
                          Center(
                            child: Text(
                              "CLIKS Business v2.4.0 • Enterprise Core",
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 60),
                        ],
                      ),
                    ),
                  ]),
                ),
              ],
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12, top: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: Colors.grey.shade600,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildEditableField(
    String label,
    String value, {
    required IconData icon,
    required bool isEditable,
    required VoidCallback onEdit,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: primaryColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            if (isEditable)
              IconButton(
                icon: Icon(Icons.edit_note_rounded, color: primaryColor, size: 24),
                onPressed: onEdit,
                tooltip: "Edit $label",
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchCard(
    String title,
    String description,
    bool value,
    IconData icon,
    ValueChanged<bool> onChanged,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: SwitchListTile.adaptive(
        secondary: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: primaryColor, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
        ),
        subtitle: Text(
          description,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade500),
        ),
        value: value,
        activeTrackColor: primaryColor.withValues(alpha: 0.4),
        activeThumbColor: primaryColor,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildPreferenceCard(
    String title,
    String description,
    IconData icon, {
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: primaryColor, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
        ),
        subtitle: Text(
          description,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade500),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
        onTap: onTap,
      ),
    );
  }

  void _showEditDialog(
    String title,
    String currentValue,
    ValueChanged<String> onSave,
  ) {
    final controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Edit $title", style: const TextStyle(fontWeight: FontWeight.w900)),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: "Enter $title",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              onSave(controller.text.trim());
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showPasswordDialog() {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Rotate Access Credentials", style: TextStyle(fontWeight: FontWeight.w900)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Current Corporate Password",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "New Corporate Password",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              final curr = currentController.text.trim();
              final next = newController.text.trim();
              if (curr.isNotEmpty && next.isNotEmpty) {
                _changePassword(curr, next);
              }
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text("Update Password", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
