import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/cart_provider.dart';
import '../orders/cart_page.dart';
import '../providers/auth_provider.dart';
import 'login_page.dart';
import '../products/client_store_page.dart';
import '../orders/order_history_page.dart';
import 'settings_page.dart';
import '../l10n/app_localizations.dart';
import 'profile_page.dart';
import '../widgets/profile_image.dart';

class ClientDashboard extends ConsumerWidget {
  const ClientDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);

    final cartCount =
        ref.watch(cartProvider.notifier).totalItems;

    final lang = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.medicineStore),
        actions: [
          // Panier
          IconButton(
            icon: Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart),
            ),
            tooltip: 'Shopping Cart',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CartPage(),
                ),
              );
            },
          ),

          // Paramètres
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: lang.settings,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsPage(),
                ),
              );
            },
          ),

          // Déconnexion
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: lang.logout,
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
          // Bienvenue
          ListTile(
            leading: const Icon(
              Icons.person,
              color: Colors.blue,
            ),
            title: Text(
              lang.welcome(user?.name ?? 'Client'),
            ),
            subtitle: Text(lang.viewOrders),
          ),

          // Accès au profil avec la photo
          ListTile(
            leading: ProfileImage(
              imageUrl: user?.profileImage,
              radius: 28,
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

          // Historique des commandes
          ListTile(
            leading: const Icon(
              Icons.receipt_long,
              color: Colors.blue,
            ),
            title: Text(lang.orderHistory),
            subtitle: Text(lang.viewOrders),
            trailing: const Icon(
              Icons.arrow_forward_ios,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const OrderHistoryPage(),
                ),
              );
            },
          ),

          // Boutique
          const Expanded(
            child: ClientStorePage(),
          ),
        ],
      ),
    );
  }
}