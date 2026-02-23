import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_provider.dart';
import '../../../auth/domain/entities/user_entity.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  String _selectedTab = "All Users";
  String _searchQuery = "";
  final TextEditingController _searchCtrl = TextEditingController();

  List<UserEntity> _applyFilters(List<UserEntity> users) {
    return users.where((user) {
      final matchesSearch = user.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                            user.email.toLowerCase().contains(_searchQuery.toLowerCase());
      
      if (!matchesSearch) return false;

      if (_selectedTab == "All Users") return true;
      if (_selectedTab == "Customers") return user.role.toLowerCase() == "customer";
      if (_selectedTab == "Auditors") return user.role.toLowerCase() == "auditor";
      
      return true;
    }).toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "User Management",
          style: TextStyle(
            color: Color(0xFF0D1B2A),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            // Search Bar
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
                decoration: const InputDecoration(
                  hintText: "Search users...",
                  hintStyle: TextStyle(color: Colors.grey),
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildTab("All Users"),
                  const SizedBox(width: 12),
                  _buildTab("Customers"),
                  const SizedBox(width: 12),
                  _buildTab("Auditors"),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // User List
            Expanded(
              child: StreamBuilder<List<UserEntity>>(
                stream: context.read<AdminProvider>().getUsersStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  }
                  
                  final users = snapshot.data ?? [];
                  final filteredUsers = _applyFilters(users);

                  if (filteredUsers.isEmpty) {
                    return const Center(child: Text("No users found."));
                  }

                  return ListView.builder(
                    itemCount: filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = filteredUsers[index];
                      // Determine Styles
                      final isAuditor = user.role.toLowerCase() == "auditor";
                      final isActive = user.isActive;

                      // Role Colors
                      final roleBg = isAuditor ? const Color(0xFFF3E5F5) : const Color(0xFFE8F5E9);
                      final roleText = isAuditor ? const Color(0xFF9C27B0) : const Color(0xFF00C853);
                      
                      // Status Colors
                      final statusBg = isActive ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE);
                      final statusText = isActive ? const Color(0xFF00C853) : const Color(0xFFD32F2F);
                      final statusLabel = isActive ? "Active" : "Inactive";
                      
                      // Icon
                      final icon = isAuditor ? Icons.person_search_outlined : Icons.person_outline;
                      final iconColor = isAuditor ? const Color(0xFF9C27B0) : const Color(0xFF00C853);
                      final iconBg = isAuditor ? const Color(0xFFF3E5F5) : const Color(0xFFE8F5E9);

                      return _buildUserCard(
                        user: user,
                        roleColor: roleBg,
                        roleTextColor: roleText,
                        statusText: statusLabel,
                        statusColor: statusBg,
                        statusTextColor: statusText,
                        icon: icon,
                        iconColor: iconColor,
                        iconBg: iconBg,
                        onToggle: () {
                          context.read<AdminProvider>().toggleUserStatus(user.id, user.isActive);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String text) {
    final isActive = _selectedTab == text;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = text;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1A73E8) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isActive ? Colors.white : const Color(0xFF64748B),
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildUserCard({
    required UserEntity user,
    required Color roleColor,
    required Color roleTextColor,
    required String statusText,
    required Color statusColor,
    required Color statusTextColor,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required VoidCallback onToggle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBg, 
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 16),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        // Toggle
                        GestureDetector(
                          onTap: onToggle,
                          child: Icon(
                            user.isActive ? Icons.toggle_on : Icons.toggle_off_outlined,
                            color: user.isActive ? const Color(0xFF00C853) : Colors.grey,
                            size: 36,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      user.email,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Badges
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: roleColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  user.role,
                  style: TextStyle(
                    color: roleTextColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusTextColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
