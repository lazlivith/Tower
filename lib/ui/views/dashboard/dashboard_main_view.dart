import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/models/app_user_model.dart';
import '../../widgets/dashboard/admin_stats_card.dart';
import 'student/student_submissions_view.dart';
import '../../widgets/video_player_view.dart';
import 'admin/admin_review_submissions_view.dart';
import 'admin/admin_video_upload_view.dart';
import 'admin/admin_stats_view.dart';
import 'admin/admin_projects_manager_view.dart';
import 'admin/admin_publications_manager_view.dart';
import 'admin/admin_quotes_manager_view.dart';
import 'admin/admin_chat_list_view.dart';
import 'admin/admin_meeting_manager_view.dart';
import 'student/student_meetings_view.dart';
import 'student/student_stats_view.dart';
import 'admin/admin_notification_view.dart';
import '../../widgets/chat_view.dart';
import 'user_profile_view.dart';
import 'dashboard_search_delegate.dart';
import 'admin/instructor_management_view.dart';
import 'admin/admin_module_form_view.dart';
import 'admin/promote_admin_view.dart';
import 'admin/admin_users_manager_view.dart';

class DashboardMainView extends StatefulWidget {
  final UserRole userRole;
  const DashboardMainView({super.key, this.userRole = UserRole.student});

  @override
  State<DashboardMainView> createState() => _DashboardMainViewState();
}

class _DashboardMainViewState extends State<DashboardMainView> {
  int _selectedIndex = 0;
  String _currentVideoId = 'W_7_E81B6-c';
  int _pendingQuotesCount = 0;
  int _totalUsers = 0;
  int _totalCourses = 0;
  int _totalSubmissions = 0;
  StreamSubscription? _quotesSubscription;
  StreamSubscription? _usersSubscription;
  StreamSubscription? _coursesSubscription;
  StreamSubscription? _submissionsSubscription;

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
    if (widget.userRole == UserRole.admin) {
      _initAdminStats();
    }
  }

  void _initAdminStats() {
    _quotesSubscription = FirebaseFirestore.instance
        .collection('quotes')
        .where('status', isNotEqualTo: 'Traité')
        .snapshots()
        .listen((snapshot) {
      if (mounted) setState(() => _pendingQuotesCount = snapshot.docs.length);
    });

    _usersSubscription = FirebaseFirestore.instance
        .collection('users')
        .snapshots()
        .listen((snapshot) {
      if (mounted) setState(() => _totalUsers = snapshot.docs.length);
    });

    _coursesSubscription = FirebaseFirestore.instance
        .collection('modules')
        .snapshots()
        .listen((snapshot) {
      if (mounted) setState(() => _totalCourses = snapshot.docs.length);
    });

    _submissionsSubscription = FirebaseFirestore.instance
        .collection('submissions')
        .snapshots()
        .listen((snapshot) {
      if (mounted) setState(() => _totalSubmissions = snapshot.docs.length);
    });
  }

  @override
  void dispose() {
    _quotesSubscription?.cancel();
    _usersSubscription?.cancel();
    _coursesSubscription?.cancel();
    _submissionsSubscription?.cancel();
    super.dispose();
  }

  Future<void> _fetchInitialData() async {
    try {
      final modulesSnapshot = await FirebaseFirestore.instance
          .collection('modules')
          .orderBy('createdAt')
          .limit(1)
          .get();
      if (mounted && modulesSnapshot.docs.isNotEmpty) {
        final firstModuleData = modulesSnapshot.docs.first.data();
        final videoId = firstModuleData['videoId'];
        if (videoId != null) {
          setState(() => _currentVideoId = videoId);
        }
      }
    } catch (e) {
      debugPrint("Erreur lors de la récupération de la vidéo initiale: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<({Widget page, NavigationRailDestination destination, List<UserRole> roles, IconData icon})> allNavItems = [
      (
        page: _buildVideoSection(),
        destination: const NavigationRailDestination(icon: Icon(Icons.play_circle_outline), label: Text("Vidéos")),
        roles: [UserRole.student, UserRole.admin, UserRole.instructor],
        icon: Icons.play_circle_outline,
      ),
      (
        page: const StudentSubmissionsView(),
        destination: const NavigationRailDestination(icon: Icon(Icons.cloud_upload_outlined), label: Text("Dépôts")),
        roles: [UserRole.student, UserRole.admin, UserRole.instructor],
        icon: Icons.cloud_upload_outlined,
      ),
      (
        page: const StudentMeetingsView(),
        destination: const NavigationRailDestination(icon: Icon(Icons.video_camera_front_outlined), label: Text("Séances")),
        roles: [UserRole.student, UserRole.admin, UserRole.instructor],
        icon: Icons.video_camera_front_outlined,
      ),
      (
        page: ChatView(
          chatId: Provider.of<AuthService>(context, listen: false).appUser?.uid ?? '',
          otherUserName: "Administration",
        ),
        destination: const NavigationRailDestination(icon: Icon(Icons.chat_outlined), label: Text("Messagerie")),
        roles: [UserRole.student],
        icon: Icons.chat_outlined,
      ),
      (
        page: const StudentStatsView(),
        destination: const NavigationRailDestination(icon: Icon(Icons.bar_chart_outlined), label: Text("Progression")),
        roles: [UserRole.student, UserRole.admin],
        icon: Icons.bar_chart_outlined,
      ),
      (
        page: const AdminReviewSubmissionsView(),
        destination: const NavigationRailDestination(icon: Icon(Icons.admin_panel_settings_outlined), label: Text("Admin")),
        roles: [UserRole.admin],
        icon: Icons.admin_panel_settings_outlined,
      ),
      (
        page: const InstructorManagementView(),
        destination: const NavigationRailDestination(icon: Icon(Icons.supervisor_account_outlined), label: Text("Encadreurs")),
        roles: [UserRole.admin],
        icon: Icons.supervisor_account_outlined,
      ),
      (
        page: const PromoteAdminView(),
        destination: const NavigationRailDestination(icon: Icon(Icons.security_outlined), label: Text("Promouvoir")),
        roles: [UserRole.admin],
        icon: Icons.security_outlined,
      ),
      (
        page: const AdminUsersManagerView(),
        destination: const NavigationRailDestination(icon: Icon(Icons.people_outline), label: Text("Utilisateurs")),
        roles: [UserRole.admin],
        icon: Icons.people_outline,
      ),
      (
        page: const AdminVideoUploadView(),
        destination: const NavigationRailDestination(icon: Icon(Icons.video_call_outlined), label: Text("Upload")),
        roles: [UserRole.admin],
        icon: Icons.video_call_outlined,
      ),
      (
        page: const AdminStatsView(),
        destination: const NavigationRailDestination(icon: Icon(Icons.analytics_outlined), label: Text("Stats")),
        roles: [UserRole.admin],
        icon: Icons.analytics_outlined,
      ),
      (
        page: const AdminProjectsManagerView(),
        destination: const NavigationRailDestination(icon: Icon(Icons.web_outlined), label: Text("Site")),
        roles: [UserRole.admin],
        icon: Icons.web_outlined,
      ),
      (
        page: const AdminPublicationsManagerView(),
        destination: const NavigationRailDestination(icon: Icon(Icons.article_outlined), label: Text("Blog")),
        roles: [UserRole.admin],
        icon: Icons.article_outlined,
      ),
      (
        page: const AdminQuotesManagerView(),
        destination: NavigationRailDestination(
          icon: _pendingQuotesCount > 0
              ? Badge(label: Text('$_pendingQuotesCount'), child: const Icon(Icons.request_quote_outlined))
              : const Icon(Icons.request_quote_outlined),
          label: const Text("Devis"),
        ),
        roles: [UserRole.admin],
        icon: Icons.request_quote_outlined,
      ),
      (
        page: const AdminChatListView(),
        destination: const NavigationRailDestination(icon: Icon(Icons.chat_bubble_outline), label: Text("Chats")),
        roles: [UserRole.admin, UserRole.instructor],
        icon: Icons.chat_bubble_outline,
      ),
      (
        page: const AdminMeetingManagerView(),
        destination: const NavigationRailDestination(icon: Icon(Icons.video_call_outlined), label: Text("Séances")),
        roles: [UserRole.admin, UserRole.instructor],
        icon: Icons.video_call_outlined,
      ),
      (
        page: const AdminNotificationView(),
        destination: const NavigationRailDestination(icon: Icon(Icons.notifications_outlined), label: Text("Notifs")),
        roles: [UserRole.admin],
        icon: Icons.notifications_outlined,
      ),
    ];

    final accessibleItems = allNavItems.where((item) => item.roles.contains(widget.userRole)).toList();
    final pages = accessibleItems.map((item) => item.page).toList();
    final destinations = accessibleItems.map((item) => item.destination).toList();
    final icons = accessibleItems.map((item) => item.icon).toList();

    final int currentIndex = _selectedIndex < pages.length ? _selectedIndex : 0;

    return Scaffold(
      body: Row(
        children: [
          // MODERNE SIDEBAR
          Container(
            width: 260,
            decoration: const BoxDecoration(
              color: Color(0xFF1A1A2E),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(2, 0),
                ),
              ],
            ),
            child: Column(
              children: [
                // Logo/Brand Header
                Container(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFC107),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.business, color: Colors.black, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          "TOWER",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white12, height: 1),
                const SizedBox(height: 8),
                // Navigation Items
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: destinations.length,
                    itemBuilder: (context, index) {
                      final isSelected = currentIndex == index;
                      return _buildNavItem(
                        icon: icons[index],
                        label: (destinations[index].label as Text).data ?? '',
                        isSelected: isSelected,
                        onTap: () => setState(() => _selectedIndex = index),
                        badge: _getBadge(index),
                      );
                    },
                  ),
                ),
                // User Info at Bottom
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFF16162A),
                    border: Border(top: BorderSide(color: Colors.white12)),
                  ),
                  child: Consumer<AuthService>(
                    builder: (context, auth, child) {
                      final user = auth.appUser;
                      return Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: const Color(0xFFFFC107),
                            radius: 18,
                            child: Text(
                              (user != null && user.email.isNotEmpty ? user.email : 'A')[0].toUpperCase(),
                              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.email?.split('@').first ?? 'Admin',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 13),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  widget.userRole.name.toUpperCase(),
                                  style: const TextStyle(color: Color(0xFFFFC107), fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.logout, color: Colors.white54, size: 20),
                            onPressed: () => Provider.of<AuthService>(context, listen: false).signOut(),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // MAIN CONTENT
          Expanded(
            child: Container(
              color: const Color(0xFFF5F6FA),
              child: Column(
                children: [
                  // Modern Header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2))],
                    ),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Tableau de Bord ${widget.userRole.name == 'admin' ? 'Administrateur' : widget.userRole.name == 'instructor' ? 'Instructeur' : 'Étudiant'}",
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E)),
                            ),
                            Text(
                              "Bienvenue, here's your overview",
                              style: TextStyle(color: Colors.grey[600], fontSize: 14),
                            ),
                          ],
                        ),
                        const Spacer(),
                        // Search Bar
                        Container(
                          width: 300,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F6FA),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextField(
                            decoration: const InputDecoration(
                              hintText: "Rechercher...",
                              border: InputBorder.none,
                              icon: Icon(Icons.search, color: Colors.grey),
                            ),
                            onTap: _onSearchTap,
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Notification Bell
                        Stack(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.notifications_outlined, color: Color(0xFF1A1A2E)),
                              onPressed: () => _showNotifications(context),
                            ),
                            Positioned(
                              right: 8,
                              top: 8,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFFC107),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        // Profile
                        Consumer<AuthService>(
                          builder: (context, auth, child) {
                            final profilePicUrl = auth.appUser?.profilePic;
                            ImageProvider? backgroundImage;
                            if (profilePicUrl != null && profilePicUrl.isNotEmpty) {
                              backgroundImage = NetworkImage(profilePicUrl);
                            }
                            return InkWell(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const UserProfileView())),
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFFFFC107), width: 2),
                                ),
                                child: CircleAvatar(
                                  backgroundColor: const Color(0xFFFFC107),
                                  backgroundImage: backgroundImage,
                                  radius: 18,
                                  child: backgroundImage == null ? const Icon(Icons.person, color: Colors.black, size: 18) : null,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  // Admin Stats Cards (only for admin)
                  if (widget.userRole == UserRole.admin)
                    Container(
                      padding: const EdgeInsets.all(24),
                      child: AdminStatsCardRow(
                        stats: [
                          AdminStatsCardData(
                            title: "Utilisateurs",
                            value: _totalUsers.toString(),
                            icon: Icons.people,
                            iconColor: const Color(0xFF4CAF50),
                            onTap: () => setState(() => _selectedIndex = 7),
                          ),
                          AdminStatsCardData(
                            title: "Cours",
                            value: _totalCourses.toString(),
                            icon: Icons.school,
                            iconColor: const Color(0xFF2196F3),
                            onTap: () => setState(() => _selectedIndex = 8),
                          ),
                          AdminStatsCardData(
                            title: "Devis",
                            value: _pendingQuotesCount.toString(),
                            icon: Icons.request_quote,
                            iconColor: const Color(0xFFFFC107),
                            onTap: () => setState(() => _selectedIndex = 12),
                          ),
                          AdminStatsCardData(
                            title: "Soumissions",
                            value: _totalSubmissions.toString(),
                            icon: Icons.cloud_upload,
                            iconColor: const Color(0xFF9C27B0),
                            onTap: () => setState(() => _selectedIndex = 5),
                          ),
                        ],
                      ),
                    ),
                  // Page Content
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: pages[currentIndex],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    Widget? badge,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: isSelected ? const Color(0xFFFFC107).withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          hoverColor: const Color(0xFFFFC107).withOpacity(0.08),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isSelected ? const Color(0xFFFFC107) : Colors.white60,
                  size: 22,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? const Color(0xFFFFC107) : Colors.white70,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (badge != null) badge,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _getBadge(int index) {
    if (widget.userRole != UserRole.admin) return null;
    if (index == 12 && _pendingQuotesCount > 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFFFC107),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '$_pendingQuotesCount',
          style: const TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.bold),
        ),
      );
    }
    return null;
  }

  void _onSearchTap() async {
    final result = await showSearch(
      context: context,
      delegate: DashboardSearchDelegate(userRole: widget.userRole),
    );
    if (result != null && result is SearchResult) {
      if (result.type == 'module') {
        setState(() {
          _selectedIndex = 0;
          if (result.payload != null) _currentVideoId = result.payload!;
        });
      } else if (result.type == 'student') {
        if (widget.userRole == UserRole.admin && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatView(chatId: result.id, otherUserName: result.title),
            ),
          );
        }
      }
    }
  }

  void _showNotifications(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.notifications, color: Color(0xFFFFC107)),
            SizedBox(width: 10),
            Text("Notifications"),
          ],
        ),
        content: SizedBox(
          width: 400,
          height: 400,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('notifications').orderBy('createdAt', descending: true).limit(10).snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final docs = snapshot.data!.docs;
              if (docs.isEmpty) return const Center(child: Text("Aucune notification."));
              return ListView.builder(
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  return ListTile(
                    leading: const Icon(Icons.info_outline, color: Color(0xFFFFC107)),
                    title: Text(data['title'] ?? ''),
                    subtitle: Text(data['message'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
                  );
                },
              );
            },
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Fermer"))],
      ),
    );
  }

  Widget _buildVideoSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 350,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('modules').orderBy('createdAt').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snapshot.data?.docs ?? [];
              return Container(
                color: Colors.white,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Modules du cours", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                        if (widget.userRole == UserRole.admin)
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFC107),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.add, color: Colors.black, size: 20),
                          ),
                      ],
                    ),
                    const Divider(),
                    if (docs.isEmpty) 
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text("Aucun module disponible.", style: TextStyle(color: Colors.grey)),
                      ),
                    ...docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final videoId = data['videoId'] ?? '';
                      final pdfUrl = data['pdfUrl'] as String?;
                      Widget? trailingWidget;
                      if (widget.userRole == UserRole.admin) {
                        trailingWidget = IconButton(
                          icon: const Icon(Icons.edit, size: 20, color: Color(0xFF1A1A2E)),
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => AdminModuleFormView(moduleId: doc.id, initialData: data)));
                          },
                        );
                      } else if (pdfUrl != null && pdfUrl.isNotEmpty) {
                        trailingWidget = IconButton(
                          icon: const Icon(Icons.download_for_offline_outlined, color: Colors.blueGrey),
                          onPressed: () async {
                            final Uri url = Uri.parse(pdfUrl);
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url, mode: LaunchMode.externalApplication);
                            }
                          },
                        );
                      }
                      return ListTile(
                        title: Text(data['title'] ?? 'Sans titre', style: const TextStyle(fontWeight: FontWeight.w500)),
                        subtitle: Text(data['description'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[600])),
                        selected: _currentVideoId == videoId,
                        selectedTileColor: const Color(0xFFFFC107).withOpacity(0.1),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        onTap: () => setState(() => _currentVideoId = videoId),
                        trailing: trailingWidget,
                      );
                    }).toList(),
                  ],
                ),
              );
            },
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: VideoPlayerView(videoId: _currentVideoId),
            ),
          ),
        ),
      ],
    );
  }
}
