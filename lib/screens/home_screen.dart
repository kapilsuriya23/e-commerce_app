import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onProfileTap;
  const HomeScreen({super.key, this.onProfileTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  final List<Map<String, String>> _categoryIcons = [
    {'label': 'Mens', 'icon': '👔'},
    {'label': 'Womens', 'icon': '👗'},
    {'label': 'Boys', 'icon': '🧒'},
    {'label': 'Girls', 'icon': '👧'},
    {'label': 'Footwear', 'icon': '👟'},
    {'label': 'Accessories', 'icon': '👜'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            _buildHeader(),
            _buildSearchBar(),
            //_buildBanner(),
            _buildCategoryRow(),
            _buildSectionTitle('Most Popular'),
            _buildFeaturedList(),
            _buildSectionTitle('All Products'),
            _buildProductGrid(),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  // ── header ────────────────────────────────────────────────────────────────

  SliverToBoxAdapter _buildHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SWIPE RIGHT',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        letterSpacing: 3,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                Text('Explore new arrivals',
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
            GestureDetector(
              onTap: widget.onProfileTap,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                  color: AppColors.surface,
                ),
                child: const Icon(Icons.person_outline,
                    color: AppColors.accent, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── search ────────────────────────────────────────────────────────────────

  SliverToBoxAdapter _buildSearchBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: TextField(
          controller: _searchController,
          onChanged: (v) => context.read<ProductProvider>().setSearch(v),
          style: const TextStyle(color: AppColors.accentBright),
          decoration: InputDecoration(
            hintText: 'Search the Products...',
            prefixIcon:
                const Icon(Icons.search, color: AppColors.muted, size: 20),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close,
                        color: AppColors.muted, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      context.read<ProductProvider>().setSearch('');
                      setState(() {});
                    },
                  )
                : null,
          ),
        ),
      ),
    );
  }

  // ── banner ────────────────────────────────────────────────────────────────

  // SliverToBoxAdapter _buildBanner() {
  //   return SliverToBoxAdapter(
  //     child: Padding(
  //       padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
  //       child: Container(
  //         height: 160,
  //         decoration: BoxDecoration(
  //           borderRadius: BorderRadius.circular(16),
  //           gradient: const LinearGradient(
  //             begin: Alignment.topLeft,
  //             end: Alignment.bottomRight,
  //             colors: [Color(0xFF1E1E1E), Color(0xFF2A2A2A)],
  //           ),
  //           border: Border.all(color: AppColors.border),
  //         ),
  //         clipBehavior: Clip.antiAlias,
  //         child: Stack(
  //           children: [
  //             Positioned(
  //               right: -20,
  //               top: -20,
  //               child: Container(
  //                 width: 180,
  //                 height: 180,
  //                 decoration: BoxDecoration(
  //                   shape: BoxShape.circle,
  //                   color: Colors.white.withValues(alpha: 0.03),
  //                 ),
  //               ),
  //             ),
  //             Padding(
  //               padding: const EdgeInsets.all(20),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   Container(
  //                     padding: const EdgeInsets.symmetric(
  //                         horizontal: 10, vertical: 4),
  //                     decoration: BoxDecoration(
  //                       color: AppColors.accentBright,
  //                       borderRadius: BorderRadius.circular(20),
  //                     ),
  //                     child: const Text(
  //                       'SEASON SALE',
  //                       style: TextStyle(
  //                         fontSize: 10,
  //                         fontWeight: FontWeight.w700,
  //                         color: AppColors.background,
  //                         letterSpacing: 1.5,
  //                       ),
  //                     ),
  //                   ),
  //                   const SizedBox(height: 10),
  //                   const Text(
  //                     'Up to 40% off\nselected styles',
  //                     style: TextStyle(
  //                       fontSize: 22,
  //                       fontWeight: FontWeight.w700,
  //                       color: AppColors.accentBright,
  //                       height: 1.2,
  //                     ),
  //                   ),
  //                   const SizedBox(height: 14),
  //                   Container(
  //                     padding: const EdgeInsets.symmetric(
  //                         horizontal: 16, vertical: 8),
  //                     decoration: BoxDecoration(
  //                       border: Border.all(color: AppColors.border),
  //                       borderRadius: BorderRadius.circular(8),
  //                     ),
  //                     child: const Text(
  //                       'Shop Now',
  //                       style: TextStyle(
  //                         fontSize: 12,
  //                         fontWeight: FontWeight.w600,
  //                         color: AppColors.accentBright,
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  // ── categories ────────────────────────────────────────────────────────────

  SliverToBoxAdapter _buildCategoryRow() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
            child: Text('Category',
                style: Theme.of(context).textTheme.titleMedium),
          ),
          SizedBox(
            height: 80,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _categoryIcons.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final cat = _categoryIcons[i];
                return Consumer<ProductProvider>(
                  builder: (context, prov, _) {
                    final selected = prov.selectedCategory == cat['label'];
                    return GestureDetector(
                      onTap: () => prov.setCategory(cat['label']!),
                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.accentBright
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? AppColors.accentBright
                                    : AppColors.border,
                              ),
                            ),
                            child: Center(
                              child: Text(cat['icon']!,
                                  style: const TextStyle(fontSize: 22)),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            cat['label']!,
                            style: TextStyle(
                              fontSize: 10,
                              color: selected
                                  ? AppColors.accentBright
                                  : AppColors.muted,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── section title ─────────────────────────────────────────────────────────

  SliverToBoxAdapter _buildSectionTitle(String title) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            Text(
              'See all',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.accentBright),
            ),
          ],
        ),
      ),
    );
  }

  // ── featured horizontal list ──────────────────────────────────────────────

  SliverToBoxAdapter _buildFeaturedList() {
    return SliverToBoxAdapter(
      child: Consumer<ProductProvider>(
        builder: (context, prov, _) {
          if (prov.isLoading) {
            return const SizedBox(
              height: 200,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.accentBright),
              ),
            );
          }
          final featured = prov.featured;
          if (featured.isEmpty) return const SizedBox.shrink();
          return SizedBox(
            height: 220,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: featured.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) => SizedBox(
                width: 160,
                child: ProductCard(
                  product: featured[i],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(product: featured[i]),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── all-products grid ─────────────────────────────────────────────────────

  SliverToBoxAdapter _buildProductGrid() {
    return SliverToBoxAdapter(
      child: Consumer<ProductProvider>(
        builder: (context, prov, _) {
          if (prov.isLoading) {
            return const SizedBox(
              height: 200,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.accentBright),
              ),
            );
          }
          final products = prov.products;
          if (products.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Text('No products found.',
                    style: TextStyle(color: AppColors.muted)),
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              itemCount: products.length,
              itemBuilder: (context, i) => ProductCard(
                product: products[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailScreen(product: products[i]),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
