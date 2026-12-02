import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_widgets.dart';
import '../models/app_models.dart';
import '../providers/app_state.dart';

class MarketplaceScreen extends StatefulWidget {
  final AppStateProvider state;

  const MarketplaceScreen({
    super.key,
    required this.state,
  });

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  String _activeCategory = 'All';

  void _showAddListingModal(BuildContext context, bool isBn) {
    final titleController = TextEditingController();
    final priceController = TextEditingController();
    final locationController = TextEditingController(text: isBn ? 'দিনাজপুর সদর' : 'Dinajpur Sadar');
    String category = 'Fresh Produce';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isBn ? 'নতুন ফসল বা পণ্যের বিজ্ঞাপন' : 'Post New Agricultural Listing',
                    style: AppTypography.headlineSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(isBn ? 'ফসলের নাম ও বিবরণ' : 'Produce Title', style: AppTypography.bodyMedium),
              const SizedBox(height: 6),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  hintText: isBn ? 'যেমন: ব্রি ধান-২৮ (১০০ মণ)' : 'e.g. Fresh BRRI dhan-28 (100 Maunds)',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isBn ? 'দর (টাকা)' : 'Price (BDT)', style: AppTypography.bodyMedium),
                        const SizedBox(height: 6),
                        TextField(
                          controller: priceController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: isBn ? '১২৫০' : '1250',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isBn ? 'লোকেশন' : 'Market Location', style: AppTypography.bodyMedium),
                        const SizedBox(height: 6),
                        TextField(
                          controller: locationController,
                          decoration: const InputDecoration(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    if (titleController.text.trim().isNotEmpty) {
                      final p = double.tryParse(priceController.text) ?? 1000.0;
                      widget.state.addMarketProduct(
                        MarketProduct(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          titleEn: titleController.text,
                          titleBn: titleController.text,
                          categoryEn: category,
                          categoryBn: isBn ? 'তাজা ফসল' : 'Fresh Produce',
                          price: p,
                          unitEn: 'per maund',
                          unitBn: 'প্রতি মণ',
                          marketEn: locationController.text,
                          marketBn: locationController.text,
                          sellerName: isBn ? 'মোঃ রফিকুল ইসলাম' : 'Md. Rafiqul Islam',
                          sellerPhone: '01712-000111',
                          isVerified: true,
                          timeAgoEn: 'Just now',
                          timeAgoBn: 'এইমাত্র',
                        ),
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isBn ? 'বিজ্ঞাপন সফলভাবে পোস্ট করা হয়েছে!' : 'Listing published successfully!',
                          ),
                          backgroundColor: AppColors.primaryForest,
                        ),
                      );
                    }
                  },
                  child: Text(
                    isBn ? 'বিজ্ঞাপন প্রকাশ করুন' : 'Publish Listing',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final isBn = state.currentLanguage == 'bn';
    final products = state.marketProducts;

    final filteredProducts = _activeCategory == 'All'
        ? products
        : products.where((p) => p.categoryEn == _activeCategory).toList();

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(
          state.tr('market_title'),
          style: AppTypography.headlineSmall.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Language Toggle',
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryWash,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primaryMint.withOpacity(0.4)),
              ),
              child: Text(
                isBn ? 'EN' : 'বাং',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.primaryForest,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            onPressed: state.toggleLanguage,
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddListingModal(context, isBn),
        backgroundColor: AppColors.primaryForest,
        icon: const Icon(Icons.add_shopping_cart_rounded, color: Colors.white, size: 20),
        label: Text(
          state.tr('sell_button'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.tr('market_sub'),
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),

            // Live DAM Wholesale Price Ticker
            _buildDamTicker(isBn),
            const SizedBox(height: 18),

            // Categories Filter Chips
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildCategoryChip('All', state.tr('category_all')),
                  _buildCategoryChip('Fresh Produce', state.tr('category_crops')),
                  _buildCategoryChip('Certified Seeds', state.tr('category_seeds')),
                  _buildCategoryChip('Organic Inputs', state.tr('category_fertilizer')),
                  _buildCategoryChip('Machinery Rental', state.tr('category_machinery')),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Product Cards List
            ...filteredProducts.map((p) => _buildProductCard(p, isBn)),
            const SizedBox(height: 80), // Fab space
          ],
        ),
      ),
    );
  }

  Widget _buildDamTicker(bool isBn) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primaryWash,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primaryMint.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.trending_up_rounded, color: AppColors.primaryForest, size: 18),
              const SizedBox(width: 8),
              Text(
                widget.state.tr('dam_ticker'),
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.primaryForest,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Text(
                isBn ? 'আজকের বাজার' : 'Today DAM',
                style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildPriceTickerBadge(isBn ? 'আমন ধান' : 'Aman Paddy', '৳১,৩২০/মণ'),
                const SizedBox(width: 8),
                _buildPriceTickerBadge(isBn ? 'গোল আলু' : 'Potato', '৳৩২/কেজি'),
                const SizedBox(width: 8),
                _buildPriceTickerBadge(isBn ? 'পেঁয়াজ' : 'Onion', '৳৭৫/কেজি'),
                const SizedBox(width: 8),
                _buildPriceTickerBadge(isBn ? 'কাঁচা মরিচ' : 'Green Chili', '৳৯০/কেজি'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceTickerBadge(String item, String price) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(item, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(width: 4),
          Text(
            price,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryForest,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String catKey, String label) {
    final isSelected = _activeCategory == catKey;

    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        selected: isSelected,
        label: Text(label),
        labelStyle: AppTypography.labelSmall.copyWith(
          color: isSelected ? Colors.white : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        ),
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primaryForest,
        side: BorderSide(
          color: isSelected ? AppColors.primaryForest : AppColors.borderDefault,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onSelected: (_) => setState(() => _activeCategory = catKey),
      ),
    );
  }

  Widget _buildProductCard(MarketProduct product, bool isBn) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryWash,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isBn ? product.categoryBn : product.categoryEn,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.primaryForest,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (product.isVerified)
                Row(
                  children: [
                    const Icon(Icons.verified_rounded, size: 14, color: AppColors.primaryEmerald),
                    const SizedBox(width: 4),
                    Text(
                      isBn ? 'যাচাইকৃত কৃষক' : 'Verified Farmer',
                      style: AppTypography.labelSmall.copyWith(color: AppColors.primaryEmerald),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isBn ? product.titleBn : product.titleEn,
            style: AppTypography.titleMedium.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                isBn ? product.marketBn : product.marketEn,
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted, fontSize: 12),
              ),
              const Spacer(),
              Text(
                isBn ? product.timeAgoBn : product.timeAgoEn,
                style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '৳${product.price.toStringAsFixed(0)}',
                    style: AppTypography.headlineSmall.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryForest,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    isBn ? product.unitBn : product.unitEn,
                    style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isBn
                            ? '${product.sellerName} এর সাথে কল যুক্ত হচ্ছে: ${product.sellerPhone}'
                            : 'Dialing seller: ${product.sellerPhone}',
                      ),
                      backgroundColor: AppColors.primaryForest,
                    ),
                  );
                },
                icon: const Icon(Icons.phone_rounded, size: 16),
                label: Text(
                  widget.state.tr('contact_seller'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(130, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
