
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../widgets/profile_image.dart';
import 'user_form_page.dart';

class UsersListPage extends ConsumerStatefulWidget {
  const UsersListPage({super.key});

  @override
  ConsumerState<UsersListPage> createState() =>
      _UsersListPageState();
}

class _UsersListPageState extends ConsumerState<UsersListPage> {
  String get apiUrl =>
      '${AuthService.baseUrl}admin/manage_users.php';

  List<Map<String, dynamic>> users = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  // GET: Retrieve all users
  Future<void> fetchUsers() async {
    final user = ref.read(authProvider);

    if (user == null || user.role != 'admin') {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Access denied';
      });
      return;
    }

    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final client = await AuthService.secureClient;

      final response = await client.get(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer ${user.token}',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true) {
        final List<dynamic> receivedUsers =
            data['users'] ?? [];

        setState(() {
          users = receivedUsers
              .map((item) =>
          Map<String, dynamic>.from(item))
              .toList();
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage =
              data['message'] ?? 'Failed to retrieve users';
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Connection error: $e';
        isLoading = false;
      });
    }
  }

  // DELETE: Delete a user
  Future<void> deleteUser(int id) async {
    final user = ref.read(authProvider);

    if (user == null || user.role != 'admin') {
      return;
    }

    try {
      final client = await AuthService.secureClient;

      final response = await client.delete(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer ${user.token}',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'id': id,
        }),
      ).timeout(const Duration(seconds: 30));

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User deleted successfully'),
          ),
        );

        await fetchUsers();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              data['message'] ?? 'Delete failed',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connection error: $e'),
        ),
      );
    }
  }

  // Confirm deletion
  void confirmDelete(int id, String name) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete User'),
        content: Text(
          'Are you sure you want to delete $name?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              deleteUser(id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // Open form for adding or editing
  Future<void> openUserForm({
    Map<String, dynamic>? selectedUser,
  }) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserFormPage(
          user: selectedUser,
        ),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await fetchUsers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Users'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh users',
            onPressed: fetchUsers,
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          openUserForm();
        },
        backgroundColor: Colors.blue,
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : errorMessage != null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(errorMessage!),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: fetchUsers,
              child: const Text('Retry'),
            ),
          ],
        ),
      )
          : users.isEmpty
          ? const Center(
        child: Text('No users found'),
      )
          : RefreshIndicator(
        onRefresh: fetchUsers,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final item = users[index];

            final id = int.parse(
              item['id'].toString(),
            );

            final name =
                item['name']?.toString() ?? '';

            final email =
                item['email']?.toString() ?? '';

            final role =
                item['role']?.toString() ?? '';

            final profileImage =
            item['profile_image']?.toString();

            return Card(
              margin: const EdgeInsets.only(
                bottom: 12,
              ),
              child: ListTile(
                // Profile photo
                leading: ProfileImage(
                  imageUrl: profileImage,
                  radius: 28,
                ),

                title: Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                subtitle: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(email),
                    const SizedBox(height: 5),
                    Text(
                      'Role: $role',
                      style: const TextStyle(
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),

                isThreeLine: true,

                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      openUserForm(
                        selectedUser: Map<
                            String,
                            dynamic>.from(item),
                      );
                    }

                    if (value == 'delete') {
                      confirmDelete(id, name);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit,
                            color: Colors.blue,
                          ),
                          SizedBox(width: 10),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          SizedBox(width: 10),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
