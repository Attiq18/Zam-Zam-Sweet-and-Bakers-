import 'package:flutter/material.dart';

void main() {
  runApp(const ZamZamBakersApp());
}

class ZamZamBakersApp extends StatelessWidget {
  const ZamZamBakersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zam Zam Sweet & Bakers',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5D3A1A),
          primary: const Color(0xFF5D3A1A),
          secondary: const Color(0xFFD48C2A),
          surface: const Color(0xFFFFF8EE),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF8EE),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF5D3A1A),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const MainHomeScreen(),
    );
  }
}

class BakeryProduct {
  final String id;
  final String name;
  final String category;
  double price;
  final String weight;
  final String ingredients;
  final String imageUrl;
  final bool supportsPounds;

  BakeryProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.weight,
    required this.ingredients,
    required this.imageUrl,
    this.supportsPounds = false,
  });
}

class CartItem {
  final BakeryProduct product;
  final String selectedWeight;
  final double unitPrice;
  int quantity;

  CartItem({
    required this.product,
    required this.selectedWeight,
    required this.unitPrice,
    this.quantity = 1,
  });

  double get totalPrice => unitPrice * quantity;
}

class BakeryOrder {
  final String orderId;
  final String customerName;
  final String customerPhone;
  final String address;
  final String orderType; // Delivery or Takeaway
  final String paymentMethod; // Cash on Delivery, JazzCash, EasyPaisa
  final List<CartItem> items;
  final double totalAmount;
  String status; // Pending, Baking, On The Way, Delivered
  final DateTime createdAt;

  BakeryOrder({
    required this.orderId,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.orderType,
    required this.paymentMethod,
    required this.items,
    required this.totalAmount,
    this.status = 'Pending',
    required this.createdAt,
  });
}

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _currentTabIndex = 0;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'All',
    'Cakes',
    'Pastries',
    'Bread',
    'Biscuits',
    'Snacks',
    'Cold Drinks',
  ];

  final List<BakeryProduct> _products = [
    BakeryProduct(
      id: '1',
      name: 'Chocolate Fudge Cake',
      category: 'Cakes',
      price: 1600,
      weight: '1 Pound',
      supportsPounds: true,
      ingredients: 'Belgian Cocoa, Fresh Cream, Eggs, Butter, Flour, Sugar',
      imageUrl: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=600',
    ),
    BakeryProduct(
      id: '2',
      name: 'Pineapple Cream Cake',
      category: 'Cakes',
      price: 1450,
      weight: '1 Pound',
      supportsPounds: true,
      ingredients: 'Fresh Pineapple, Whipped Cream, Vanilla Sponge, Sugar Syrup',
      imageUrl: 'https://images.unsplash.com/photo-1464349095431-e9a21285b5f3?w=600',
    ),
    BakeryProduct(
      id: '3',
      name: 'Red Velvet Cake',
      category: 'Cakes',
      price: 1850,
      weight: '1 Pound',
      supportsPounds: true,
      ingredients: 'Cocoa, Cream Cheese Frosting, Buttermilk, Vanilla Extract',
      imageUrl: 'https://images.unsplash.com/photo-1586788680434-30d324b2d46f?w=600',
    ),
    BakeryProduct(
      id: '4',
      name: 'Chocolate Truffle Pastry',
      category: 'Pastries',
      price: 220,
      weight: '1 Piece',
      ingredients: 'Dark Chocolate Ganache, Sponge Cake, Fresh Cream',
      imageUrl: 'https://images.unsplash.com/photo-1551024601-bec78aea704b?w=600',
    ),
    BakeryProduct(
      id: '5',
      name: 'Strawberry Cream Pastry',
      category: 'Pastries',
      price: 200,
      weight: '1 Piece',
      ingredients: 'Fresh Strawberry Glaze, Soft Sponge, Dairy Cream',
      imageUrl: 'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=600',
    ),
    BakeryProduct(
      id: '6',
      name: 'Fresh Milky Bread',
      category: 'Bread',
      price: 180,
      weight: 'Large Loaf',
      ingredients: 'Refined Flour, Fresh Milk, Butter, Yeast, Sugar, Salt',
      imageUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=600',
    ),
    BakeryProduct(
      id: '7',
      name: 'Garlic Butter Buns',
      category: 'Bread',
      price: 250,
      weight: '4 Pieces',
      ingredients: 'Wheat Flour, Fresh Garlic, Parsley, Pure Butter',
      imageUrl: 'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=600',
    ),
    BakeryProduct(
      id: '8',
      name: 'Almond Butter Biscuits',
      category: 'Biscuits',
      price: 550,
      weight: '500g Box',
      ingredients: 'Desi Ghee / Butter, Roasted Almonds, Flour, Powdered Sugar',
      imageUrl: 'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=600',
    ),
    BakeryProduct(
      id: '9',
      name: 'Zeera Salted Biscuits',
      category: 'Biscuits',
      price: 420,
      weight: '500g Box',
      ingredients: 'Roasted Cumin Seeds (Zeera), Butter, Flour, Sea Salt',
      imageUrl: 'https://images.unsplash.com/photo-1499636136210-6f4ee915583e?w=600',
    ),
    BakeryProduct(
      id: '10',
      name: 'Chicken Patties',
      category: 'Snacks',
      price: 160,
      weight: '2 Pieces',
      ingredients: 'Puff Pastry, Shredded Chicken, Black Pepper, Cream Sauce',
      imageUrl: 'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?w=600',
    ),
    BakeryProduct(
      id: '11',
      name: 'Crispy Chicken Samosa',
      category: 'Snacks',
      price: 180,
      weight: '3 Pieces',
      ingredients: 'Minced Chicken, Spices, Coriander, Crispy Pastry Sheet',
      imageUrl: 'https://images.unsplash.com/photo-1601050690597-df0568f70950?w=600',
    ),
    BakeryProduct(
      id: '12',
      name: 'Chilled Cola Drink',
      category: 'Cold Drinks',
      price: 220,
      weight: '1.5 Liter',
      ingredients: 'Carbonated Water, Caramel Color, Chilled Bottle',
      imageUrl: 'https://images.unsplash.com/photo-1581006852262-e4307cf6283a?w=600',
    ),
  ];

  final List<CartItem> _cart = [];
  final List<BakeryOrder> _orders = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _totalCartCount =>
      _cart.fold(0, (sum, item) => sum + item.quantity);

  double get _cartSubtotal =>
      _cart.fold(0, (sum, item) => sum + item.totalPrice);

  void _addToCart(BakeryProduct product, String weight, double price) {
    setState(() {
      final index = _cart.indexWhere(
        (item) =>
            item.product.id == product.id && item.selectedWeight == weight,
      );
      if (index >= 0) {
        _cart[index].quantity += 1;
      } else {
        _cart.add(CartItem(
          product: product,
          selectedWeight: weight,
          unitPrice: price,
        ));
      }
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} ($weight) cart mein add ho gaya!'),
        backgroundColor: const Color(0xFF5D3A1A),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showProductDetail(BakeryProduct product) {
    String selectedWeight = product.weight;
    double selectedPrice = product.price;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFF8EE),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD7C2AD),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _ProductImage(
                      imageUrl: product.imageUrl,
                      height: 200,
                      width: double.infinity,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3E2510),
                          ),
                        ),
                      ),
                      Text(
                        'Rs. ${selectedPrice.toInt()}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF5D3A1A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Category: ${product.category}',
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF8C6239),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (product.supportsPounds) ...[
                    const Text(
                      'Weight Select Karein:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3E2510),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ChoiceChip(
                          label: const Text('1 Pound',
                              style: TextStyle(fontSize: 15)),
                          selected: selectedWeight == '1 Pound',
                          selectedColor: const Color(0xFF5D3A1A),
                          labelStyle: TextStyle(
                            color: selectedWeight == '1 Pound'
                                ? Colors.white
                                : const Color(0xFF3E2510),
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (_) {
                            setModalState(() {
                              selectedWeight = '1 Pound';
                              selectedPrice = product.price;
                            });
                          },
                        ),
                        const SizedBox(width: 10),
                        ChoiceChip(
                          label: const Text('2 Pound',
                              style: TextStyle(fontSize: 15)),
                          selected: selectedWeight == '2 Pound',
                          selectedColor: const Color(0xFF5D3A1A),
                          labelStyle: TextStyle(
                            color: selectedWeight == '2 Pound'
                                ? Colors.white
                                : const Color(0xFF3E2510),
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (_) {
                            setModalState(() {
                              selectedWeight = '2 Pound';
                              selectedPrice = product.price * 2;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ] else ...[
                    Text(
                      'Pack / Weight: ${product.weight}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3E2510),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const Text(
                    'Ingredients (Ajza):',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3E2510),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.ingredients,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF5C432D),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5D3A1A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.add_shopping_cart),
                      label: Text(
                        'Add to Cart - Rs. ${selectedPrice.toInt()}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _addToCart(product, selectedWeight, selectedPrice);
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomePage(),
      _buildCartPage(),
      _buildTrackingPage(),
      _buildAdminPage(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_currentTabIndex]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFF0DFCA),
        selectedIndex: _currentTabIndex,
        onDestinationSelected: (index) {
          setState(() => _currentTabIndex = index);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront, color: Color(0xFF5D3A1A)),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _totalCartCount > 0,
              label: Text('$_totalCartCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: _totalCartCount > 0,
              label: Text('$_totalCartCount'),
              child: const Icon(Icons.shopping_cart, color: Color(0xFF5D3A1A)),
            ),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _orders.isNotEmpty,
              label: Text('${_orders.length}'),
              child: const Icon(Icons.local_shipping_outlined),
            ),
            selectedIcon: const Icon(Icons.local_shipping, color: Color(0xFF5D3A1A)),
            label: 'Track',
          ),
          const NavigationDestination(
            icon: Icon(Icons.admin_panel_settings_outlined),
            selectedIcon:
                Icon(Icons.admin_panel_settings, color: Color(0xFF5D3A1A)),
            label: 'Admin',
          ),
        ],
      ),
    );
  }

  // ==================== 1. HOME & MENU PAGE ====================
  Widget _buildHomePage() {
    final filteredProducts = _products.where((p) {
      final matchesCategory =
          _selectedCategory == 'All' || p.category == _selectedCategory;
      final matchesQuery = _searchQuery.isEmpty ||
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.category.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesQuery;
    }).toList();

    return Column(
      children: [
        // Bakery Header with Logo & Name
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          decoration: const BoxDecoration(
            color: Color(0xFF5D3A1A),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8EE),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.bakery_dining,
                      color: Color(0xFF5D3A1A),
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Zam Zam Sweet & Bakers',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Fresh Cakes, Pastries & Bakery Items',
                          style: TextStyle(
                            color: Color(0xFFF5DFC6),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Search Bar
              TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val),
                style: const TextStyle(fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Cake, pastry, bread search karein...',
                  hintStyle: const TextStyle(color: Color(0xFF8E745B)),
                  prefixIcon: const Icon(Icons.search, color: Color(0xFF5D3A1A)),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Special Offer Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8C5220), Color(0xFFD48C2A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'AAJ KI SPECIAL OFFER',
                              style: TextStyle(
                                color: Color(0xFF5D3A1A),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Fresh Chocolate Fudge Cake par 20% Discount!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Garam aur taza bakery se seedha aapke ghar',
                            style: TextStyle(
                              color: Color(0xFFFFF3E0),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(Icons.cake, color: Colors.white, size: 54),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Categories
              const Text(
                'Categories',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3E2510),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (ctx, i) {
                    final cat = _categories[i];
                    final isSelected = _selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF5D3A1A),
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: const Color(0xFF5D3A1A),
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFE0CBB5)),
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),

              // Menu List Header
              Text(
                'Menu (${filteredProducts.length} Items)',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3E2510),
                ),
              ),
              const SizedBox(height: 10),

              if (filteredProducts.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text(
                      'Koi product nahi mila.',
                      style: TextStyle(fontSize: 17, color: Color(0xFF7A5B40)),
                    ),
                  ),
                )
              else
                ...filteredProducts.map((product) => _buildProductCard(product)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(BakeryProduct product) {
    return GestureDetector(
      onTap: () => _showProductDetail(product),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEDE0D1)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: _ProductImage(
                imageUrl: product.imageUrl,
                height: 105,
                width: 105,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3E2510),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5E6D3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      product.supportsPounds
                          ? '1 Pound / 2 Pound'
                          : product.weight,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5D3A1A),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Rs. ${product.price.toInt()}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF5D3A1A),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5D3A1A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          if (product.supportsPounds) {
                            _showProductDetail(product);
                          } else {
                            _addToCart(product, product.weight, product.price);
                          }
                        },
                        child: const Text(
                          'Add',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 2. CART & CHECKOUT PAGE ====================
  String _orderType = 'Delivery';
  String _paymentMethod = 'Cash on Delivery';
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  Widget _buildCartPage() {
    final double deliveryFee = _orderType == 'Delivery' && _cart.isNotEmpty ? 150 : 0;
    final double totalBill = _cartSubtotal + deliveryFee;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          color: const Color(0xFF5D3A1A),
          child: const Text(
            'Aapka Cart & Order',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: _cart.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_cart_outlined,
                          size: 72, color: Color(0xFFB89B7E)),
                      SizedBox(height: 12),
                      Text(
                        'Aapka cart khali hai!',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF5D3A1A),
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Home tab se cake ya bakery items add karein.',
                        style: TextStyle(fontSize: 15, color: Color(0xFF7A5B40)),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Cart Items
                    ..._cart.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final item = entry.value;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFEDE0D1)),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: _ProductImage(
                                imageUrl: item.product.imageUrl,
                                height: 65,
                                width: 65,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF3E2510),
                                    ),
                                  ),
                                  Text(
                                    '${item.selectedWeight} • Rs. ${item.unitPrice.toInt()}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF7A5B40),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline,
                                      color: Color(0xFF5D3A1A)),
                                  onPressed: () {
                                    setState(() {
                                      if (item.quantity > 1) {
                                        item.quantity--;
                                      } else {
                                        _cart.removeAt(idx);
                                      }
                                    });
                                  },
                                ),
                                Text(
                                  '${item.quantity}',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline,
                                      color: Color(0xFF5D3A1A)),
                                  onPressed: () {
                                    setState(() => item.quantity++);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 10),
                    // Order Type
                    const Text(
                      'Order Type:',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3E2510),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(
                              child: Text('Delivery (Rs. 150)',
                                  style: TextStyle(fontSize: 15)),
                            ),
                            selected: _orderType == 'Delivery',
                            selectedColor: const Color(0xFF5D3A1A),
                            labelStyle: TextStyle(
                              color: _orderType == 'Delivery'
                                  ? Colors.white
                                  : const Color(0xFF3E2510),
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (_) =>
                                setState(() => _orderType = 'Delivery'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(
                              child: Text('Takeaway (Free)',
                                  style: TextStyle(fontSize: 15)),
                            ),
                            selected: _orderType == 'Takeaway',
                            selectedColor: const Color(0xFF5D3A1A),
                            labelStyle: TextStyle(
                              color: _orderType == 'Takeaway'
                                  ? Colors.white
                                  : const Color(0xFF3E2510),
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (_) =>
                                setState(() => _orderType = 'Takeaway'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Payment Method
                    const Text(
                      'Payment Method:',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3E2510),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        'Cash on Delivery',
                        'JazzCash',
                        'EasyPaisa',
                      ].map((method) {
                        final selected = _paymentMethod == method;
                        return ChoiceChip(
                          label: Text(method, style: const TextStyle(fontSize: 14)),
                          selected: selected,
                          selectedColor: const Color(0xFF5D3A1A),
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : const Color(0xFF3E2510),
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (_) =>
                              setState(() => _paymentMethod = method),
                        );
                      }).toList(),
                    ),
                    if (_paymentMethod == 'JazzCash' ||
                        _paymentMethod == 'EasyPaisa')
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFF5E6D3), borderRadius: BorderRadius.circular(10)), child: Text('$_paymentMethod Account: 0300-1234567 (Zam Zam Bakers)', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A)))),
                    const SizedBox(height: 16),
                    TextField(controller: _nameController, decoration: InputDecoration(labelText: 'Aapka Naam', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                    const SizedBox(height: 10),
                    TextField(controller: _phoneController, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: 'Mobile Number', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                    if (_orderType == 'Delivery') ...[const SizedBox(height: 10), TextField(controller: _addressController, maxLines: 2, decoration: InputDecoration(labelText: 'Mukammal Delivery Address', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))))],
                    const SizedBox(height: 18),
                    Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE0CBB5))), child: Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Items Total:', style: TextStyle(fontSize: 16)), Text('Rs. ${_cartSubtotal.toInt()}', style: const TextStyle(fontSize: 16))]), const SizedBox(height: 6), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Delivery Fee:', style: TextStyle(fontSize: 16)), Text('Rs. ${deliveryFee.toInt()}', style: const TextStyle(fontSize: 16))]), const Divider(height: 20), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total Bill:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF3E2510))), Text('Rs. ${totalBill.toInt()}', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A)))])])),
                    const SizedBox(height: 16),
                    SizedBox(width: double.infinity, height: 54, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5D3A1A), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), onPressed: () { if (_nameController.text.trim().isEmpty || _phoneController.text.trim().isEmpty || (_orderType == 'Delivery' && _addressController.text.trim().isEmpty)) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Baraye meherbani Naam, Phone aur Address likhein!'), backgroundColor: Colors.red)); return; } setState(() { _orders.insert(0, BakeryOrder(orderId: 'ZZB-${101 + _orders.length}', customerName: _nameController.text.trim(), customerPhone: _phoneController.text.trim(), address: _orderType == 'Takeaway' ? 'Bakery se Takeaway' : _addressController.text.trim(), orderType: _orderType, paymentMethod: _paymentMethod, items: List.from(_cart), totalAmount: totalBill, createdAt: DateTime.now())); _cart.clear(); _currentTabIndex = 2; }); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aapka order confirm ho gaya hai!'), backgroundColor: Colors.green)); }, child: const Text('Order Confirm Karein', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
                  ],
                ),
        ),
      ],
    );
  }

  // ==================== 3. ORDER TRACKING PAGE ====================
  Widget _buildTrackingPage() {
    const stages = ['Pending', 'Baking', 'On The Way', 'Delivered'];
    return Column(
      children: [
        Container(width: double.infinity, padding: const EdgeInsets.all(18), color: const Color(0xFF5D3A1A), child: const Text('Order Tracking', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold))),
        Expanded(
          child: _orders.isEmpty
              ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.local_shipping_outlined, size: 72, color: Color(0xFFB89B7E)), SizedBox(height: 12), Text('Abhi koi order nahi hai', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A))), SizedBox(height: 6), Text('Order karne ke baad yahan live status dikhega.', style: TextStyle(fontSize: 15, color: Color(0xFF7A5B40)))]))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _orders.length,
                  itemBuilder: (ctx, i) {
                    final order = _orders[i];
                    final currentStep = stages.indexOf(order.status);
                    return Container(margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE0CBB5))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Order #${order.orderId}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF3E2510))), Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFF5E6D3), borderRadius: BorderRadius.circular(10)), child: Text(order.status, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A))))]), const SizedBox(height: 6), Text('${order.customerName} (${order.customerPhone})', style: const TextStyle(fontSize: 15, color: Color(0xFF5C432D))), Text('${order.orderType} • ${order.paymentMethod}', style: const TextStyle(fontSize: 14, color: Color(0xFF7A5B40))), Text('Address: ${order.address}', style: const TextStyle(fontSize: 14, color: Color(0xFF7A5B40))), const Divider(height: 20), Row(children: List.generate(stages.length, (idx) { final done = idx <= currentStep; return Expanded(child: Column(children: [Icon(done ? Icons.check_circle : Icons.radio_button_unchecked, color: done ? const Color(0xFF5D3A1A) : const Color(0xFFD2BFA9), size: 24), const SizedBox(height: 4), Text(stages[idx], textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: done ? FontWeight.bold : FontWeight.normal, color: done ? const Color(0xFF3E2510) : const Color(0xFF9E8772)))])); })), const Divider(height: 20), Text('Total Bill: Rs. ${order.totalAmount.toInt()}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A)))]));
                  },
                ),
        ),
      ],
    );
  }

  // ==================== 4. ADMIN PANEL PAGE ====================
  Widget _buildAdminPage() {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            color: const Color(0xFF5D3A1A),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: EdgeInsets.fromLTRB(18, 16, 18, 8), child: Text('Admin Panel', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold))),
                TabBar(labelColor: Colors.white, unselectedLabelColor: Color(0xFFD7C2AD), indicatorColor: Color(0xFFD48C2A), tabs: [Tab(text: 'Products & Price'), Tab(text: 'Manage Orders')]),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                Column(
                  children: [
                    Padding(padding: const EdgeInsets.all(14), child: SizedBox(width: double.infinity, height: 48, child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5D3A1A), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), icon: const Icon(Icons.add), label: const Text('Naya Product Add Karein', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), onPressed: _showAddProductDialog))),
                    Expanded(child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 14), itemCount: _products.length, itemBuilder: (ctx, i) { final p = _products[i]; return Card(color: Colors.white, margin: const EdgeInsets.only(bottom: 10), child: ListTile(leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: _ProductImage(imageUrl: p.imageUrl, height: 50, width: 50)), title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('${p.category} • Rs. ${p.price.toInt()}'), trailing: IconButton(icon: const Icon(Icons.edit, color: Color(0xFF5D3A1A)), onPressed: () => _showEditPriceDialog(p)))); })),
                  ],
                ),
                _orders.isEmpty
                    ? const Center(child: Text('Abhi koi order nahi aaya.', style: TextStyle(fontSize: 17, color: Color(0xFF7A5B40))))
                    : ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: _orders.length,
                        itemBuilder: (ctx, i) {
                          final order = _orders[i];
                          return Card(color: Colors.white, margin: const EdgeInsets.only(bottom: 12), child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Order #${order.orderId}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), Text('Rs. ${order.totalAmount.toInt()}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A)))]), const SizedBox(height: 4), Text('${order.customerName} | ${order.customerPhone}'), Text('Address: ${order.address}'), const SizedBox(height: 6), Text(order.items.map((e) => '${e.quantity}x ${e.product.name} (${e.selectedWeight})').join(', '), style: const TextStyle(color: Color(0xFF5C432D))), const SizedBox(height: 10), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Status Change:', style: TextStyle(fontWeight: FontWeight.bold)), DropdownButton<String>(value: order.status, items: const [DropdownMenuItem(value: 'Pending', child: Text('Pending')), DropdownMenuItem(value: 'Baking', child: Text('Baking')), DropdownMenuItem(value: 'On The Way', child: Text('On The Way')), DropdownMenuItem(value: 'Delivered', child: Text('Delivered'))], onChanged: (val) { if (val != null) { setState(() => order.status = val); } })])]))));
                        },
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEditPriceDialog(BakeryProduct product) {
    final priceCtrl = TextEditingController(text: product.price.toInt().toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${product.name} ki Price Change Karein'),
        content: TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nayi Price (Rs.)', border: OutlineInputBorder())),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5D3A1A), foregroundColor: Colors.white), onPressed: () { final newPrice = double.tryParse(priceCtrl.text.trim()); if (newPrice != null && newPrice > 0) { setState(() => product.price = newPrice); Navigator.pop(ctx); } }, child: const Text('Save'))],
      ),
    );
  }

  void _showAddProductDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final weightCtrl = TextEditingController(text: '1 Pound');
    final ingCtrl = TextEditingController(text: 'Fresh Cream, Flour, Butter, Sugar');
    final imgCtrl = TextEditingController(text: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=600');
    String selectedCat = 'Cakes';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Naya Product Add Karein'),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Product Naam')), const SizedBox(height: 8), DropdownButtonFormField<String>(value: selectedCat, decoration: const InputDecoration(labelText: 'Category'), items: _categories.where((c) => c != 'All').map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) { if (v != null) setDialogState(() => selectedCat = v); }), const SizedBox(height: 8), TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price (Rs.)')), const SizedBox(height: 8), TextField(controller: weightCtrl, decoration: const InputDecoration(labelText: 'Weight (e.g. 1 Pound)')), const SizedBox(height: 8), TextField(controller: ingCtrl, decoration: const InputDecoration(labelText: 'Ingredients')), const SizedBox(height: 8), TextField(controller: imgCtrl, decoration: const InputDecoration(labelText: 'Photo URL (Optional)'))])),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5D3A1A), foregroundColor: Colors.white), onPressed: () { final price = double.tryParse(priceCtrl.text.trim()); if (nameCtrl.text.trim().isNotEmpty && price != null && price > 0) { setState(() { _products.insert(0, BakeryProduct(id: DateTime.now().millisecondsSinceEpoch.toString(), name: nameCtrl.text.trim(), category: selectedCat, price: price, weight: weightCtrl.text.trim().isEmpty ? '1 Pack' : weightCtrl.text.trim(), supportsPounds: selectedCat == 'Cakes', ingredients: ingCtrl.text.trim(), imageUrl: imgCtrl.text.trim())); }); Navigator.pop(ctx); } }, child: const Text('Add Product'))],
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String imageUrl;
  final double height;
  final double width;
  const _ProductImage({required this.imageUrl, required this.height, required this.width});
  @override
  Widget build(BuildContext context) {
    return Image.network(imageUrl, height: height, width: width, fit: BoxFit.cover, errorBuilder: (ctx, error, stack) { return Container(height: height, width: width, color: const Color(0xFFF0DFCA), child: const Icon(Icons.bakery_dining, color: Color(0xFF5D3A1A), size: 38)); });
  }
}
                        
