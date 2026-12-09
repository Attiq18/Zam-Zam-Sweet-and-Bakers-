import 'package:flutter/material.dart';

void main() => runApp(const ZamZamBakersApp());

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
      ),
      home: const MainHomeScreen(),
    );
  }
}

class BakeryProduct {
  final String id, name, category, weight, ingredients, imageUrl;
  double price;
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
  final String orderId, customerName, customerPhone, address, orderType, paymentMethod;
  final List<CartItem> items;
  final double totalAmount;
  String status;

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
  });
}

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _tabIndex = 0;
  String _selectedCat = 'All';
  String _searchQuery = '';
  String _orderType = 'Delivery';
  String _paymentMethod = 'Cash on Delivery';

  final _searchCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  final List<String> _categories = [
    'All', 'Cakes', 'Pastries', 'Bread', 'Biscuits', 'Snacks', 'Cold Drinks'
  ];

  final List<BakeryProduct> _products = [
    BakeryProduct(
      id: '1', name: 'Chocolate Fudge Cake', category: 'Cakes', price: 1600,
      weight: '1 Pound', supportsPounds: true,
      ingredients: 'Belgian Cocoa, Fresh Cream, Eggs, Butter, Flour, Sugar',
      imageUrl: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=600',
    ),
    BakeryProduct(
      id: '2', name: 'Pineapple Cream Cake', category: 'Cakes', price: 1450,
      weight: '1 Pound', supportsPounds: true,
      ingredients: 'Fresh Pineapple, Whipped Cream, Vanilla Sponge, Sugar Syrup',
      imageUrl: 'https://images.unsplash.com/photo-1464349095431-e9a21285b5f3?w=600',
    ),
    BakeryProduct(
      id: '3', name: 'Red Velvet Cake', category: 'Cakes', price: 1850,
      weight: '1 Pound', supportsPounds: true,
      ingredients: 'Cocoa, Cream Cheese Frosting, Buttermilk, Vanilla Extract',
      imageUrl: 'https://images.unsplash.com/photo-1586788680434-30d324b2d46f?w=600',
    ),
    BakeryProduct(
      id: '4', name: 'Chocolate Truffle Pastry', category: 'Pastries', price: 220,
      weight: '1 Piece',
      ingredients: 'Dark Chocolate Ganache, Sponge Cake, Fresh Cream',
      imageUrl: 'https://images.unsplash.com/photo-1551024601-bec78aea704b?w=600',
    ),
    BakeryProduct(
      id: '5', name: 'Strawberry Cream Pastry', category: 'Pastries', price: 200,
      weight: '1 Piece',
      ingredients: 'Fresh Strawberry Glaze, Soft Sponge, Dairy Cream',
      imageUrl: 'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=600',
    ),
    BakeryProduct(
      id: '6', name: 'Fresh Milky Bread', category: 'Bread', price: 180,
      weight: 'Large Loaf',
      ingredients: 'Refined Flour, Fresh Milk, Butter, Yeast, Sugar, Salt',
      imageUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=600',
    ),
    BakeryProduct(
      id: '7', name: 'Almond Butter Biscuits', category: 'Biscuits', price: 550,
      weight: '500g Box',
      ingredients: 'Desi Ghee / Butter, Roasted Almonds, Flour, Sugar',
      imageUrl: 'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=600',
    ),
    BakeryProduct(
      id: '8', name: 'Zeera Salted Biscuits', category: 'Biscuits', price: 420,
      weight: '500g Box',
      ingredients: 'Roasted Cumin Seeds (Zeera), Butter, Flour, Sea Salt',
      imageUrl: 'https://images.unsplash.com/photo-1499636136210-6f4ee915583e?w=600',
    ),
    BakeryProduct(
      id: '9', name: 'Chicken Patties', category: 'Snacks', price: 160,
      weight: '2 Pieces',
      ingredients: 'Puff Pastry, Shredded Chicken, Black Pepper, Cream Sauce',
      imageUrl: 'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?w=600',
    ),
    BakeryProduct(
      id: '10', name: 'Crispy Chicken Samosa', category: 'Snacks', price: 180,
      weight: '3 Pieces',
      ingredients: 'Minced Chicken, Spices, Coriander, Crispy Pastry Sheet',
      imageUrl: 'https://images.unsplash.com/photo-1601050690597-df0568f70950?w=600',
    ),
    BakeryProduct(
      id: '11', name: 'Chilled Cola Drink', category: 'Cold Drinks', price: 220,
      weight: '1.5 Liter',
      ingredients: 'Carbonated Water, Caramel Color, Chilled Bottle',
      imageUrl: 'https://images.unsplash.com/photo-1581006852262-e4307cf6283a?w=600',
    ),
  ];

  final List<CartItem> _cart = [];
  final List<BakeryOrder> _orders = [];

  @override
  void dispose() {
    _searchCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  int get _cartCount => _cart.fold(0, (s, e) => s + e.quantity);
  double get _cartSubtotal => _cart.fold(0, (s, e) => s + e.totalPrice);

  void _addToCart(BakeryProduct p, String weight, double price) {
    setState(() {
      final i = _cart.indexWhere((e) => e.product.id == p.id && e.selectedWeight == weight);
      if (i >= 0) {
        _cart[i].quantity++;
      } else {
        _cart.add(CartItem(product: p, selectedWeight: weight, unitPrice: price));
      }
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${p.name} ($weight) cart mein add ho gaya!'),
        backgroundColor: const Color(0xFF5D3A1A),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showProductDetail(BakeryProduct p) {
    String selWeight = p.weight;
    double selPrice = p.price;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFF8EE),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: _ProductImage(imageUrl: p.imageUrl, height: 190, width: double.infinity),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(p.name,
                        style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Color(0xFF3E2510))),
                  ),
                  Text('Rs. ${selPrice.toInt()}',
                      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A))),
                ],
              ),
              const SizedBox(height: 6),
              Text('Category: ${p.category}',
                  style: const TextStyle(fontSize: 15, color: Color(0xFF8C6239), fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              if (p.supportsPounds) ...[
                const Text('Weight Select Karein:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF3E2510))),
                const SizedBox(height: 8),
                Row(
                  children: ['1 Pound', '2 Pound'].map((w) {
                    final active = selWeight == w;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ChoiceChip(
                        label: Text(w, style: const TextStyle(fontSize: 15)),
                        selected: active,
                        selectedColor: const Color(0xFF5D3A1A),
                        labelStyle: TextStyle(
                            color: active ? Colors.white : const Color(0xFF3E2510),
                            fontWeight: FontWeight.bold),
                        onSelected: (_) => setModal(() {
                          selWeight = w;
                          selPrice = w == '2 Pound' ? p.price * 2 : p.price;
                        }),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
              ] else ...[
                Text('Weight / Pack: ${p.weight}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
              ],
              const Text('Ingredients (Ajza):',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF3E2510))),
              const SizedBox(height: 4),
              Text(p.ingredients, style: const TextStyle(fontSize: 15, color: Color(0xFF5C432D))),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5D3A1A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text('Add to Cart - Rs. ${selPrice.toInt()}',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _addToCart(p, selWeight, selPrice);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_buildHomePage(), _buildCartPage(), _buildTrackingPage(), _buildAdminPage()];
    return Scaffold(
      body: SafeArea(child: pages[_tabIndex]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFF0DFCA),
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.storefront), label: 'Home'),
          NavigationDestination(
            icon: Badge(isLabelVisible: _cartCount > 0, label: Text('$_cartCount'), child: const Icon(Icons.shopping_cart)),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Badge(isLabelVisible: _orders.isNotEmpty, label: Text('${_orders.length}'), child: const Icon(Icons.local_shipping)),
            label: 'Track',
          ),
          const NavigationDestination(icon: Icon(Icons.admin_panel_settings), label: 'Admin'),
        ],
      ),
    );
  }

  Widget _buildHomePage() {
    final list = _products.where((p) {
      final catOk = _selectedCat == 'All' || p.category == _selectedCat;
      final qOk = _searchQuery.isEmpty ||
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.category.toLowerCase().contains(_searchQuery.toLowerCase());
      return catOk && qOk;
    }).toList();

    return Column(
      children: [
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
                    decoration: BoxDecoration(color: const Color(0xFFFFF8EE), borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.bakery_dining, color: Color(0xFF5D3A1A), size: 30),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Zam Zam Sweet & Bakers',
                            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        Text('Fresh Cakes, Pastries & Bakery Items',
                            style: TextStyle(color: Color(0xFFF5DFC6), fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Cake, pastry, bread search karein...',
                  prefixIcon: const Icon(Icons.search, color: Color(0xFF5D3A1A)),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _searchQuery = '');
                          })
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF8C5220), Color(0xFFD48C2A)]),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('AAJ KI SPECIAL OFFER',
                              style: TextStyle(color: Color(0xFFFFF3E0), fontSize: 12, fontWeight: FontWeight.bold)),
                          SizedBox(height: 6),
                          Text('Fresh Chocolate Fudge Cake par 20% OFF!',
                              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                          SizedBox(height: 4),
                          Text('Taza aur garam bakery items abhi order karein',
                              style: TextStyle(color: Color(0xFFFFF3E0), fontSize: 13)),
                        ],
                      ),
                    ),
                    Icon(Icons.cake, color: Colors.white, size: 50),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Categories',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF3E2510))),
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final cat = _categories[i];
                    final sel = _selectedCat == cat;
                    return ChoiceChip(
                      label: Text(cat,
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: sel ? Colors.white : const Color(0xFF5D3A1A))),
                      selected: sel,
                      selectedColor: const Color(0xFF5D3A1A),
                      backgroundColor: Colors.white,
                      onSelected: (_) => setState(() => _selectedCat = cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Text('Menu (${list.length} Items)',
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF3E2510))),
              const SizedBox(height: 10),
              if (list.isEmpty)
                const Center(child: Padding(padding: EdgeInsets.all(30), child: Text('Koi item nahi mila.')))
              else
                ...list.map(_buildProductCard),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(BakeryProduct p) {
    return GestureDetector(
      onTap: () => _showProductDetail(p),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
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
              child: _ProductImage(imageUrl: p.imageUrl, height: 100, width: 100),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF3E2510))),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: const Color(0xFFF5E6D3), borderRadius: BorderRadius.circular(8)),
                    child: Text(p.supportsPounds ? '1 Pound / 2 Pound' : p.weight,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF5D3A1A))),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Rs. ${p.price.toInt()}',
                                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A))),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5D3A1A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => p.supportsPounds ? _showProductDetail(p) : _addToCart(p, p.weight, p.price),
                        child: const Text('Add', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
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

  // ==================== 2. CART PAGE ====================
  Widget _buildCartPage() {
    final double fee = (_orderType == 'Delivery' && _cart.isNotEmpty) ? 150 : 0;
    final double total = _cartSubtotal + fee;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          color: const Color(0xFF5D3A1A),
          child: const Text('Aapka Cart & Order',
              style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: _cart.isEmpty
              ? const Center(
                  child: Text('Aapka cart khali hai! Home se items add karein.',
                      style: TextStyle(fontSize: 17, color: Color(0xFF5D3A1A))),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ..._cart.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final item = entry.value;
                      return Card(
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: _ProductImage(imageUrl: item.product.imageUrl, height: 55, width: 55),
                          ),
                          title: Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${item.selectedWeight} • Rs. ${item.unitPrice.toInt()}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () => setState(() {
                                  if (item.quantity > 1) {
                                    item.quantity--;
                                  } else {
                                    _cart.removeAt(idx);
                                  }
                                }),
                              ),
                              Text('${item.quantity}',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () => setState(() => item.quantity++),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 10),
                    const Text('Order Type:', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Row(
                      children: ['Delivery', 'Takeaway'].map((t) {
                        final sel = _orderType == t;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Center(child: Text(t == 'Delivery' ? 'Delivery (Rs. 150)' : 'Takeaway (Free)')),
                              selected: sel,
                              selectedColor: const Color(0xFF5D3A1A),
                              labelStyle: TextStyle(
                                  color: sel ? Colors.white : const Color(0xFF3E2510),
                                  fontWeight: FontWeight.bold),
                              onSelected: (_) => setState(() => _orderType = t),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    const Text('Payment Method:', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: ['Cash on Delivery', 'JazzCash', 'EasyPaisa'].map((m) {
                        final sel = _paymentMethod == m;
                        return ChoiceChip(
                          label: Text(m),
                          selected: sel,
                          selectedColor: const Color(0xFF5D3A1A),
                          labelStyle: TextStyle(
                              color: sel ? Colors.white : const Color(0xFF3E2510),
                              fontWeight: FontWeight.bold),
                          onSelected: (_) => setState(() => _paymentMethod = m),
                        );
                      }).toList(),
                    ),
                    if (_paymentMethod != 'Cash on Delivery')
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: const Color(0xFFF5E6D3), borderRadius: BorderRadius.circular(10)),
                        child: Text('$_paymentMethod Account: 0300-1234567 (Zam Zam Bakers)',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A))),
                      ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Aapka Naam', filled: true, fillColor: Colors.white),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Mobile Number', filled: true, fillColor: Colors.white),
                    ),
                    if (_orderType == 'Delivery') ...[
                      const SizedBox(height: 10),
                      TextField(
                        controller: _addressCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                            labelText: 'Delivery Address', filled: true, fillColor: Colors.white),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Card(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                              const Text('Items Total:', style: TextStyle(fontSize: 16)),
                              Text('Rs. ${_cartSubtotal.toInt()}', style: const TextStyle(fontSize: 16)),
                            ]),
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                              const Text('Delivery Fee:', style: TextStyle(fontSize: 16)),
                              Text('Rs. ${fee.toInt()}', style: const TextStyle(fontSize: 16)),
                            ]),
                            const Divider(),
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                              const Text('Total Bill:', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                              Text('Rs. ${total.toInt()}',
                                  style: const TextStyle(
                                      fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A))),
                            ]),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5D3A1A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () {
                          if (_nameCtrl.text.trim().isEmpty ||
                              _phoneCtrl.text.trim().isEmpty ||
                              (_orderType == 'Delivery' && _addressCtrl.text.trim().isEmpty)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Naam, Phone aur Address zaroor likhein!'),
                                  backgroundColor: Colors.red),
                            );
                            return;
                          }
                          setState(() {
                            _orders.insert(
                              0,
                              BakeryOrder(
                                orderId: 'ZZB-${101 + _orders.length}',
                                customerName: _nameCtrl.text.trim(),
                                customerPhone: _phoneCtrl.text.trim(),
                                address: _orderType == 'Takeaway' ? 'Takeaway' : _addressCtrl.text.trim(),
                                orderType: _orderType,
                                paymentMethod: _paymentMethod,
                                items: List.from(_cart),
                                totalAmount: total,
                              ),
                            );
                            _cart.clear();
                            _tabIndex = 2;
                          });
                        },
                        child: const Text('Order Confirm Karein',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  // ==================== 3. TRACKING PAGE ====================
  Widget _buildTrackingPage() {
    const stages = ['Pending', 'Baking', 'On The Way', 'Delivered'];
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          color: const Color(0xFF5D3A1A),
          child: const Text('Order Tracking',
              style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: _orders.isEmpty
              ? const Center(child: Text('Abhi koi order nahi hai', style: TextStyle(fontSize: 18)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _orders.length,
                  itemBuilder: (_, i) {
                    final o = _orders[i];
                    final step = stages.indexOf(o.status);
                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 14),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Order #${o.orderId}',
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                Text(o.status,
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A))),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text('${o.customerName} (${o.customerPhone})'),
                            Text('${o.orderType} • ${o.paymentMethod}'),
                            Text('Address: ${o.address}'),
                            const Divider(height: 20),
                            Row(
                              children: List.generate(stages.length, (idx) {
                                final done = idx <= step;
                                return Expanded(
                                  child: Column(
                                    children: [
                                      Icon(done ? Icons.check_circle : Icons.radio_button_unchecked,
                                          color: done ? const Color(0xFF5D3A1A) : Colors.grey),
                                      const SizedBox(height: 4),
                                      Text(stages[idx],
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: done ? FontWeight.bold : FontWeight.normal)),
                                    ],
                                  ),
                                );
                              }),
                            ),
                            const Divider(height: 20),
                            Text('Total Bill: Rs. ${o.totalAmount.toInt()}',
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A))),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ==================== 4. ADMIN PAGE ====================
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
                Padding(
                  padding: EdgeInsets.fromLTRB(18, 16, 18, 8),
                  child: Text('Admin Panel',
                      style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
                ),
                TabBar(
                  labelColor: Colors.white,
                  unselectedLabelColor: Color(0xFFD7C2AD),
                  indicatorColor: Color(0xFFD48C2A),
                  tabs: [Tab(text: 'Products & Price'), Tab(text: 'Manage Orders')],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF5D3A1A), foregroundColor: Colors.white),
                          icon: const Icon(Icons.add),
                          label: const Text('Naya Product Add Karein',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          onPressed: _showAddProductDialog,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        itemCount: _products.length,
                        itemBuilder: (_, i) {
                          final p = _products[i];
                          return Card(
                            color: Colors.white,
                            child: ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: _ProductImage(imageUrl: p.imageUrl, height: 48, width: 48),
                              ),
                              title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${p.category} • Rs. ${p.price.toInt()}'),
                              trailing: IconButton(
                                icon: const Icon(Icons.edit, color: Color(0xFF5D3A1A)),
                                onPressed: () => _showEditPriceDialog(p),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                _orders.isEmpty
                    ? const Center(child: Text('Abhi koi order nahi aaya.', style: TextStyle(fontSize: 17)))
                    : ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: _orders.length,
                        itemBuilder: (_, i) => _buildAdminOrderCard(_orders[i]),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminOrderCard(BakeryOrder o) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Order #${o.orderId}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                Text('Rs. ${o.totalAmount.toInt()}',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A))),
              ],
            ),
            Text('${o.customerName} | ${o.customerPhone}'),
            Text('Address: ${o.address}'),
            const SizedBox(height: 4),
            Text(o.items.map((e) => '${e.quantity}x ${e.product.name} (${e.selectedWeight})').join(', ')),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Status Change:', style: TextStyle(fontWeight: FontWeight.bold)),
                          DropdownButton<String>(
                  value: o.status,
                  items: const [
                    DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                    DropdownMenuItem(value: 'Baking', child: Text('Baking')),
                    DropdownMenuItem(value: 'On The Way', child: Text('On The Way')),
                    DropdownMenuItem(value: 'Delivered', child: Text('Delivered')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => o.status = v);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEditPriceDialog(BakeryProduct p) {
    final ctrl = TextEditingController(text: p.price.toInt().toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${p.name} ki Price'),
        content: TextField(controller: ctrl, keyboardType: TextInputType.number),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(ctrl.text.trim());
              if (val != null && val > 0) {
                setState(() => p.price = val);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddProductDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final weightCtrl = TextEditingController(text: '1 Pound');
    final ingCtrl = TextEditingController(text: 'Fresh Cream, Flour, Butter, Sugar');
    final imgCtrl = TextEditingController(
        text: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=600');
    String cat = 'Cakes';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Naya Product Add Karein'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Product Naam')),
                DropdownButtonFormField<String>(
                  value: cat,
                  items: _categories.where((c) => c != 'All').map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) {
                    if (v != null) setD(() => cat = v);
                  },
                ),
                TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price (Rs.)')),
                TextField(controller: weightCtrl, decoration: const InputDecoration(labelText: 'Weight')),
                TextField(controller: ingCtrl, decoration: const InputDecoration(labelText: 'Ingredients')),
                TextField(controller: imgCtrl, decoration: const InputDecoration(labelText: 'Photo URL')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final price = double.tryParse(priceCtrl.text.trim());
                if (nameCtrl.text.trim().isNotEmpty && price != null && price > 0) {
                  setState(() {
                    _products.insert(
                      0,
                      BakeryProduct(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        name: nameCtrl.text.trim(),
                        category: cat,
                        price: price,
                        weight: weightCtrl.text.trim().isEmpty ? '1 Pack' : weightCtrl.text.trim(),
                        supportsPounds: cat == 'Cakes',
                        ingredients: ingCtrl.text.trim(),
                        imageUrl: imgCtrl.text.trim(),
                      ),
                    );
                  });
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String imageUrl;
  final double height, width;

  const _ProductImage({required this.imageUrl, required this.height, required this.width});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      height: height,
      width: width,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        height: height,
        width: width,
        color: const Color(0xFFF0DFCA),
        child: const Icon(Icons.bakery_dining, color: Color(0xFF5D3A1A), size: 36),
      ),
    );
  }
}
