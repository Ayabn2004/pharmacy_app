import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../screens/login_page.dart';
import 'users_list_page.dart';
import 'user_form_page.dart';

class AdminDashboard extends ConsumerWidget {
  final bool preview;

  const AdminDashboard({
    super.key,
    this.preview = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);

    // Check administrator access
    if (!preview && (user == null || user.role != 'admin')) {
      return const Scaffold(
        body: Center(
          child: Text('Access denied'),
        ),
      );
    }

    final adminName = user?.name ?? 'Administrator';
    final adminEmail = user?.email ?? 'admin@example.com';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,

        // Logout button
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();

              if (!context.mounted) return;

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginPage(),
                ),
                    (route) => false,
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // Welcome
            const Text(
              'Welcome Administrator',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Hello, $adminName',
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 25),

            // Admin information
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.admin_panel_settings,
                  color: Colors.blue,
                  size: 35,
                ),
                title: const Text('Administrator'),
                subtitle: Text(adminEmail),
              ),
            ),

            const SizedBox(height: 30),

            // Users Management
            const Text(
              'Users Management',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // ADD USER
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const UserFormPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.person_add),
                label: const Text('Add User'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // VIEW USERS
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const UsersListPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.people),
                label: const Text('View All Users'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Available actions
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Available Actions',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const ListTile(
                      leading: Icon(
                        Icons.add_circle,
                        color: Colors.green,
                        size: 30,
                      ),
                      title: Text('Add User'),
                      subtitle: Text(
                        'Create a new client or pharmacist',
                      ),
                    ),

                    const Divider(),

                    const ListTile(
                      leading: Icon(
                        Icons.edit,
                        color: Colors.orange,
                        size: 30,
                      ),
                      title: Text('Edit User'),
                      subtitle: Text(
                        'Modify existing user information',
                      ),
                    ),

                    const Divider(),

                    const ListTile(
                      leading: Icon(
                        Icons.delete,
                        color: Colors.red,
                        size: 30,
                      ),
                      title: Text('Delete User'),
                      subtitle: Text(
                        'Remove an existing user',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (preview) ...[
              const SizedBox(height: 15),
              const Text(
                'Preview mode: saving requires Admin authentication.',
                style: TextStyle(
                  color: Colors.orange,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}