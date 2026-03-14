import '../models/product_model.dart';

class ApiService {
  // Mock clothing products — replace with real API calls
  Future<List<ProductModel>> getProducts() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return _mockProducts;
  }

  Future<ProductModel?> getProduct(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _mockProducts.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<bool> placeOrder(Map<String, dynamic> orderData) async {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }

  final List<ProductModel> _mockProducts = [
    // ── TOPS ─────────────────────────────────────────────────────────────────
    ProductModel(
      id: '1',
      name: 'Oversized Drop-Shoulder Tee',
      brand: 'VØID',
      category: 'Tops',
      price: 39.99,
      originalPrice: 59.99,
      description:
          'Heavyweight 320 GSM cotton tee with a boxy, oversized silhouette. '
          'Garment-dyed for a lived-in, faded aesthetic that only gets better with age.',
      images: [
        'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=600',
        'https://images.unsplash.com/photo-1583743814966-8936f5b7be1a?w=600',
      ],
      sizes: ['XS', 'S', 'M', 'L', 'XL', 'XXL'],
      colors: ['Washed Black', 'Stone', 'Moss'],
      rating: 4.8,
      reviewCount: 312,
      isNew: false,
      isFeatured: true,
    ),
    ProductModel(
      id: '2',
      name: 'Essential Ribbed Tank',
      brand: 'LOOM',
      category: 'Tops',
      price: 24.99,
      description:
          'Slim-fit ribbed tank in breathable stretch cotton. Pairs with everything '
          'from tailored trousers to your favourite joggers.',
      images: [
        'https://images.unsplash.com/photo-1503341504253-dff4815485f1?w=600',
        'https://images.unsplash.com/photo-1562157873-818bc0726f68?w=600',
      ],
      sizes: ['XS', 'S', 'M', 'L', 'XL'],
      colors: ['White', 'Black', 'Cream', 'Sage'],
      rating: 4.6,
      reviewCount: 189,
      isNew: true,
      isFeatured: false,
    ),
    ProductModel(
      id: '3',
      name: 'Brushed Flannel Shirt',
      brand: 'TERRAIN',
      category: 'Tops',
      price: 64.99,
      originalPrice: 84.99,
      description:
          'Ultra-soft double-brushed flannel shirt with a relaxed fit. '
          'Traditional plaid pattern updated with a modern oversized collar.',
      images: [
        'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=600',
        'https://images.unsplash.com/photo-1598033129183-c4f50c736f10?w=600',
      ],
      sizes: ['S', 'M', 'L', 'XL', 'XXL'],
      colors: ['Navy Plaid', 'Burgundy Plaid', 'Olive Plaid'],
      rating: 4.7,
      reviewCount: 98,
      isNew: false,
      isFeatured: true,
    ),

    // ── BOTTOMS ───────────────────────────────────────────────────────────────
    ProductModel(
      id: '4',
      name: 'Cargo Utility Trousers',
      brand: 'STRATA',
      category: 'Bottoms',
      price: 89.99,
      description:
          'Relaxed-fit cargo trousers with six functional pockets. '
          'Ripstop cotton canvas — durable enough for the city, comfortable enough for the weekend.',
      images: [
        'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?w=600',
        'https://images.unsplash.com/photo-1542272604-787c3835535d?w=600',
      ],
      sizes: ['28', '30', '32', '34', '36', '38'],
      colors: ['Khaki', 'Olive', 'Black', 'Ecru'],
      rating: 4.9,
      reviewCount: 421,
      isNew: false,
      isFeatured: true,
    ),
    ProductModel(
      id: '5',
      name: 'Wide-Leg Linen Trousers',
      brand: 'LOOM',
      category: 'Bottoms',
      price: 74.99,
      originalPrice: 94.99,
      description:
          'Breathable 100% linen wide-leg trousers with a high-rise waist and '
          'a fluid drape. Perfect for warm weather dressing.',
      images: [
        'https://images.unsplash.com/photo-1551854838-212c50b4c184?w=600',
        'https://images.unsplash.com/photo-1560243563-062bfc001d68?w=600',
      ],
      sizes: ['XS', 'S', 'M', 'L', 'XL'],
      colors: ['Sand', 'White', 'Slate Blue'],
      rating: 4.5,
      reviewCount: 76,
      isNew: true,
      isFeatured: false,
    ),
    ProductModel(
      id: '6',
      name: 'Slim Raw-Denim Jeans',
      brand: 'TERRAIN',
      category: 'Bottoms',
      price: 119.99,
      description:
          'Selvedge raw denim slim-fit jeans that fade uniquely to your wear patterns. '
          '14oz Japanese denim from Kojima, Japan.',
      images: [
        'https://images.unsplash.com/photo-1555689502-c4b22d76c56f?w=600',
        'https://images.unsplash.com/photo-1475178626620-a4d074967452?w=600',
      ],
      sizes: ['28', '29', '30', '31', '32', '33', '34'],
      colors: ['Raw Indigo'],
      rating: 4.8,
      reviewCount: 203,
      isNew: false,
      isFeatured: false,
    ),

    // ── OUTERWEAR ─────────────────────────────────────────────────────────────
    ProductModel(
      id: '7',
      name: 'Boxy Coach Jacket',
      brand: 'VØID',
      category: 'Outerwear',
      price: 149.99,
      originalPrice: 189.99,
      description:
          'Nylon coach jacket with a boxy silhouette and snap-button placket. '
          'Mesh-lined interior keeps you comfortable from the commute to the weekend.',
      images: [
        'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=600',
        'https://images.unsplash.com/photo-1548126032-079a0fb0099d?w=600',
      ],
      sizes: ['XS', 'S', 'M', 'L', 'XL', 'XXL'],
      colors: ['Black', 'Navy', 'Sage Green'],
      rating: 4.7,
      reviewCount: 158,
      isNew: false,
      isFeatured: true,
    ),
    ProductModel(
      id: '8',
      name: 'Merino Wool Overcoat',
      brand: 'STRATA',
      category: 'Outerwear',
      price: 299.99,
      description:
          'Tailored-fit overcoat in a premium merino-blend wool. Single-breasted '
          'with a notched lapel and a clean, structured silhouette.',
      images: [
        'https://images.unsplash.com/photo-1539533018447-63fcce2678e3?w=600',
        'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=600',
      ],
      sizes: ['XS', 'S', 'M', 'L', 'XL'],
      colors: ['Camel', 'Charcoal', 'Ivory'],
      rating: 4.9,
      reviewCount: 87,
      isNew: true,
      isFeatured: true,
    ),

    // ── FOOTWEAR ──────────────────────────────────────────────────────────────
    ProductModel(
      id: '9',
      name: 'Chunky Lug-Sole Derby',
      brand: 'TERRAIN',
      category: 'Footwear',
      price: 169.99,
      description:
          'Genuine leather upper with an exaggerated lug sole. '
          'A wardrobe-anchor that elevates any outfit from casual to considered.',
      images: [
        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600',
        'https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=600',
      ],
      sizes: ['38', '39', '40', '41', '42', '43', '44', '45'],
      colors: ['Black', 'Tan', 'Oxblood'],
      rating: 4.6,
      reviewCount: 132,
      isNew: false,
      isFeatured: false,
    ),
    ProductModel(
      id: '10',
      name: 'Low-Profile Canvas Sneaker',
      brand: 'LOOM',
      category: 'Footwear',
      price: 79.99,
      originalPrice: 99.99,
      description:
          'Minimalist canvas sneaker with a vulcanised sole. '
          'Inspired by classic court designs, stripped back to the essentials.',
      images: [
        'https://images.unsplash.com/photo-1600185365926-3a2ce3cdb9eb?w=600',
        'https://images.unsplash.com/photo-1560769629-975ec94e6a86?w=600',
      ],
      sizes: ['36', '37', '38', '39', '40', '41', '42', '43', '44'],
      colors: ['White', 'Black', 'Navy', 'Clay'],
      rating: 4.8,
      reviewCount: 544,
      isNew: false,
      isFeatured: true,
    ),

    // ── ACCESSORIES ───────────────────────────────────────────────────────────
    ProductModel(
      id: '11',
      name: 'Lambswool Beanie',
      brand: 'VØID',
      category: 'Accessories',
      price: 34.99,
      description:
          'Chunky-knit lambswool beanie with a folded cuff. Warm, soft, '
          'and available in a range of season-right colours.',
      images: [
        'https://images.unsplash.com/photo-1576871337622-98d48d1cf531?w=600',
        'https://images.unsplash.com/photo-1510598155_19cebc216b53?w=600',
      ],
      sizes: ['One Size'],
      colors: ['Black', 'Oatmeal', 'Forest', 'Rust'],
      rating: 4.7,
      reviewCount: 231,
      isNew: true,
      isFeatured: false,
    ),
    ProductModel(
      id: '12',
      name: 'Woven Leather Belt',
      brand: 'STRATA',
      category: 'Accessories',
      price: 49.99,
      description:
          'Hand-woven full-grain leather belt with a matte brass buckle. '
          'A subtle, textural accent for tailored and casual looks alike.',
      images: [
        'https://images.unsplash.com/photo-1585386959984-a4155224a1ad?w=600',
        'https://images.unsplash.com/photo-1611312449408-fcece27cdbb7?w=600',
      ],
      sizes: ['S/M', 'M/L', 'L/XL'],
      colors: ['Tan', 'Black'],
      rating: 4.5,
      reviewCount: 67,
      isNew: false,
      isFeatured: false,
    ),
  ];
}
