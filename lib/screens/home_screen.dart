import 'package:flutter/material.dart';
import 'survey_list_screen.dart';
import 'respond_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  Map<String, dynamic>? _userInfo;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get user info from navigation arguments
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      setState(() {
        _userInfo = args;
        // Users default to Respond tab (index 0), admins to Surveys (index 0)
        _selectedIndex = (_userInfo!['role'] == 'admin') ? 0 : 0;
      });
    }
  }

  void _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sky Survey Platform'),
        elevation: 2,
        actions: [
          if (_userInfo != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Row(
                  children: [
                    Text(
                      _userInfo!['email'] ?? 'User',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(width: 8),
                    Chip(
                      label: Text(
                        (_userInfo!['role'] ?? 'user').toUpperCase(),
                        style: const TextStyle(fontSize: 10, color: Colors.white),
                      ),
                      backgroundColor: _userInfo!['role'] == 'admin'
                          ? const Color(0xFF1340a0)
                          : const Color(0xFF7c3aed),
                      padding: EdgeInsets.zero,
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      icon: const Icon(Icons.logout),
                      tooltip: 'Logout',
                      onPressed: _logout,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // Always show both widgets to keep IndexedStack indices in sync with BottomNavigationBar
          _userInfo?['role'] == 'admin'
              ? SurveyListScreen(userInfo: _userInfo)
              : const Center(child: Text('Admin access required')),
          RespondScreen(userInfo: _userInfo),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _userInfo?['role'] == 'admin' ? _selectedIndex : 0,
        onTap: (index) {
          setState(() {
            if (_userInfo?['role'] == 'admin') {
              _selectedIndex = index;
            } else {
              // Non-admin users can only access Respond tab
              _selectedIndex = index == 0 ? 1 : index; // Skip disabled Surveys tab
              if (index == 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Admin access required for Surveys'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            }
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Surveys',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.edit),
            label: 'Respond',
          ),
        ],
      ),
    );
  }
}
