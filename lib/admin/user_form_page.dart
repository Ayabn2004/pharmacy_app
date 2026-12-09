import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../services/auth_service.dart';

class UserFormPage extends ConsumerStatefulWidget {
  final Map? user;

  const UserFormPage({
    super.key,
    this.user,
  });

  @override
  ConsumerState<UserFormPage> createState() =>
      _UserFormPageState();
}

class _UserFormPageState extends ConsumerState<UserFormPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String selectedRole = 'client';
  bool isLoading = false;

  bool get isEditing => widget.user != null;

  String get apiUrl =>
      '${AuthService.baseUrl}admin/manage_users.php';

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      nameController.text = widget.user!['name'] ?? '';
      emailController.text = widget.user!['email'] ?? '';
      selectedRole = widget.user!['role'] ?? 'client';
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> saveUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final currentUser = ref.read(authProvider);

    if (currentUser == null) {
      showMessage('Please login as administrator');
      return;
    }

    if (currentUser.role.trim().toLowerCase() != 'admin') {
      showMessage('Access denied: Admin only');
      return;
    }

    if (currentUser.token.isEmpty) {
      showMessage('Admin authentication token is missing');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final Map<String, dynamic> body = {
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'role': selectedRole,
      };

      if (isEditing) {
        body['id'] = widget.user!['id'];

        if (passwordController.text.isNotEmpty) {
          body['password'] = passwordController.text;
        }
      } else {
        body['password'] = passwordController.text;
      }

      final uri = Uri.parse(apiUrl);

      debugPrint('========== ADD / UPDATE USER ==========');
      debugPrint('API URL: $uri');
      debugPrint('Method: ${isEditing ? 'PUT' : 'POST'}');
      debugPrint('Admin role: ${currentUser.role}');
      debugPrint(
        'Token available: ${currentUser.token.isNotEmpty}',
      );

      // Utilisation du client HTTP sécurisé SSL
      final client = await AuthService.secureClient;

      final response = isEditing
          ? await client.put(
        uri,
        headers: {
          'Authorization': 'Bearer ${currentUser.token}',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 30))
          : await client.post(
        uri,
        headers: {
          'Authorization': 'Bearer ${currentUser.token}',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 30));

      debugPrint('HTTP Status: ${response.statusCode}');
      debugPrint('Response: ${response.body}');

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid server response');
      }

      if ((response.statusCode == 200 ||
          response.statusCode == 201) &&
          decoded['success'] == true) {
        if (!mounted) return;

        showMessage(
          isEditing
              ? 'User updated successfully'
              : 'User added successfully',
        );

        Navigator.pop(context, true);
      } else {
        if (!mounted) return;

        showMessage(
          decoded['message']?.toString() ??
              'Operation failed: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      debugPrint('USER REQUEST TIMEOUT');

      if (!mounted) return;

      showMessage(
        'Server timeout. Check the PHP API and database connection.',
      );
    } catch (e) {
      debugPrint('SAVE USER ERROR: $e');

      if (!mounted) return;

      showMessage('Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit User' : 'Add User'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),

              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the email';
                  }

                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                      .hasMatch(value.trim())) {
                    return 'Invalid email address';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: isEditing
                      ? 'New Password (optional)'
                      : 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (!isEditing &&
                      (value == null || value.isEmpty)) {
                    return 'Please enter a password';
                  }

                  if (value != null &&
                      value.isNotEmpty &&
                      value.length < 6) {
                    return 'Password must contain at least 6 characters';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                initialValue: selectedRole,
                decoration: const InputDecoration(
                  labelText: 'User Role',
                  prefixIcon: Icon(Icons.admin_panel_settings),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'client',
                    child: Text('Client'),
                  ),
                  DropdownMenuItem(
                    value: 'pharmacist',
                    child: Text('Pharmacist'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedRole = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: isLoading ? null : saveUser,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 15,
                  ),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : Text(
                  isEditing ? 'Update User' : 'Add User',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
