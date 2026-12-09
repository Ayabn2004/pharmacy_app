import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../widgets/profile_image.dart';
import 'login_page.dart';
import '../products/product_list.dart';
import 'profile_page.dart';

class PharmacistDashboard extends ConsumerWidget {
  const PharmacistDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pharmacist Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              try {
                await ref
                    .read(authProvider.notifier)
                    .logout();

                if (!context.mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LoginPage(),
                  ),
                      (route) => false,
                );
              } catch (e) {
                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.toString()),
                  ),
                );
              }
            },
          ),
        ],
      ),

      body: Column(
        children: [
          // Informations du pharmacien et photo de profil
          ListTile(
            leading: ProfileImage(
              imageUrl: user?.profileImage,
              radius: 28,
            ),
            title: Text(
              user?.name ?? 'Pharmacist',
            ),
            subtitle: Text(
              user?.role ?? '',
            ),
          ),

          const Divider(),

          // Accès au profil
          ListTile(
            leading: const Icon(
              Icons.account_circle,
              color: Colors.green,
            ),
            title: const Text('My Profile'),
            subtitle: const Text(
              'View and edit your personal information',
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
            ),
            onTap: () {
              final currentUser = ref.read(authProvider);

              if (currentUser == null) return;

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfilePage(
                    user: currentUser,
                  ),
                ),
              );
            },
          ),

          const Divider(),

          // Liste des produits
          const Expanded(
            child: ProductList(),
          ),
        ],
      ),
    );
  }
}