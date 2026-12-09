import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import '../services/secure_storage.dart';
import 'product_details.dart';
import '../l10n/app_localizations.dart';

class ClientStorePage extends ConsumerStatefulWidget {
  const ClientStorePage({super.key});

  @override
  ConsumerState<ClientStorePage> createState() =>
      _ClientStorePageState();
}

class _ClientStorePageState
    extends ConsumerState<ClientStorePage> {

  // Secure Storage
  final SecureStorageService secureStorage =
  SecureStorageService();

  // Search variables
  String searchQuery = '';

  List<String> searchHistory = [];

  final TextEditingController searchController =
  TextEditingController();

  // Initialize search history
  @override
  void initState() {
    super.initState();
    loadSearchHistory();
  }

  // Load search history
  Future<void> loadSearchHistory() async {
    final history =
    await secureStorage.getSearchHistory();

    if (!mounted) return;

    setState(() {
      searchHistory = history;

      // Restore the last search
      if (history.isNotEmpty) {
        searchController.text = history.first;
        searchQuery = history.first;
      }
    });
  }

  // Save a search
  Future<void> saveSearch(String value) async {
    if (value.trim().isEmpty) return;

    await secureStorage.saveSearch(value);

    final history =
    await secureStorage.getSearchHistory();

    if (!mounted) return;

    setState(() {
      searchHistory = history;
    });
  }

  // Select a previous search
  void selectSearch(String value) {
    setState(() {
      searchController.text = value;
      searchQuery = value;
    });
  }

  // Clear search text only
  void clearSearch() {
    setState(() {
      searchController.clear();
      searchQuery = '';
    });
  }

  // Clear all search history
  Future<void> clearSearchHistory() async {
    await secureStorage.clearSearchHistory();

    if (!mounted) return;

    setState(() {
      searchHistory.clear();
    });
  }

  // Dispose controller
  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Filter products according to search text
  List<Product> filterProducts(List<Product> products) {
    if (searchQuery.trim().isEmpty) {
      return products;
    }

    return products.where((product) {
      return product.name
          .toLowerCase()
          .contains(searchQuery.trim().toLowerCase());
    }).toList();
  }

  // Open product details page
  void openProductDetails(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetails(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final lang = AppLocalizations.of(context)!;

    return Scaffold(
      body: Column(
        children: [

          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,

              textInputAction: TextInputAction.search,

              // Update search results while typing
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },

              // Save search when submitted
              onSubmitted: (value) {
                saveSearch(value);
              },

              decoration: InputDecoration(
                hintText: lang.searchMedicine,

                prefixIcon: const Icon(Icons.search),

                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: clearSearch,
                )
                    : null,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Search history
          if (searchHistory.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recent searches',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),

                      TextButton(
                        onPressed: clearSearchHistory,
                        child: const Text('Clear history'),
                      ),
                    ],
                  ),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: searchHistory.map((search) {
                      return ActionChip(
                        avatar: const Icon(
                          Icons.history,
                          size: 16,
                        ),

                        label: Text(search),

                        onPressed: () {
                          selectSearch(search);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

          // Products from REST API
          Expanded(
            child: productsAsync.when(

              // Loading
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),

              // Error
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 45,
                    ),

                    const SizedBox(height: 10),

                    Text(lang.failedLoad),

                    const SizedBox(height: 8),

                    ElevatedButton(
                      onPressed: () {
                        ref.invalidate(productsProvider);
                      },
                      child: Text(lang.retry),
                    ),
                  ],
                ),
              ),

              // Data
              data: (products) {
                final filteredProducts =
                filterProducts(products);

                if (products.isEmpty) {
                  return Center(
                    child: Text(lang.noMedicines),
                  );
                }

                if (filteredProducts.isEmpty) {
                  return Center(
                    child: Text(lang.noMedicineFound),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(productsProvider);
                    await ref.read(productsProvider.future);
                  },

                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      12,
                      0,
                      12,
                      16,
                    ),

                    itemCount: filteredProducts.length,

                    itemBuilder: (context, index) {
                      final product =
                      filteredProducts[index];

                      final isAvailable =
                          product.quantity > 0;

                      return Card(
                        elevation: 2,

                        margin: const EdgeInsets.only(
                          bottom: 12,
                        ),

                        child: ListTile(
                          contentPadding:
                          const EdgeInsets.all(12),

                          // Product icon
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade50,
                            child: Icon(
                              Icons.medication,
                              color: Colors.blue.shade700,
                            ),
                          ),

                          // Product name
                          title: Text(
                            product.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),

                          // Product information
                          subtitle: Padding(
                            padding: const EdgeInsets.only(
                              top: 8,
                            ),

                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,

                              children: [

                                // Price
                                Text(
                                  '${product.price.toStringAsFixed(2)} DA',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                // Availability
                                Text(
                                  isAvailable
                                      ? lang.available(product.quantity)
                                      : lang.outOfStock,

                                  style: TextStyle(
                                    color: isAvailable
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Navigation icon
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          ),

                          // Open product details
                          onTap: () {
                            openProductDetails(product);
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}