import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyALxvR8gmloK3rHRvXO7SjK5p_wtCIvIPY',
      appId: '1:356377075725:android:08ac67a69b4f4732e6b544',
      messagingSenderId: '356377075725',
      projectId: 'zam-zam-sweet-and-bakers-e979f',
      storageBucket: 'zam-zam-sweet-and-bakers-e979f.firebasestorage.app',
    ),
  );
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
      ),
      home: const MainHomeScreen(),
    );
  }
}

class BakeryProduct {
  final String id, name, category, weight, ingredients, imageUrl;
  final double price;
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

  factory BakeryProduct.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return BakeryProduct(
      id: doc.id,
      name: (d['name'] ?? '').toString(),
      category: (d['category'] ?? 'Cakes').toString(),
      price: (d['price'] as num?)?.toDouble() ?? 0.0,
      weight: (d['weight'] ?? '1 Pack').toString(),
      ingredients: (d['ingredients'] ?? '').toString(),
      imageUrl: (d['imageUrl'] ?? '').toString(),
      supportsPounds: d['supportsPounds'] == true,
    );
  }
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

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  int _tabIndex = 0;
  String _selectedCat = 'All';
  String _searchQuery = '';
  String _orderType = 'Delivery';
  String _paymentMethod = 'Cash on Delivery';
  bool _roleSelected = false;
  bool _adminUnlocked = false;
  bool _placingOrder = false;
  bool _hasInternet = false;
  bool _checkingNet = true;
  Timer? _netTimer;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _orderAlertSub;
  String? _lastSeenOrderDocId;
  String _trackPhoneFilter = '';

  final List<CartItem> _cart = [];
  final List<String> _myOrderIds = [];

  final _searchCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _trackPhoneCtrl = TextEditingController();

  final List<String> _categories = [
    'All',
    'Cakes',
    'Pastries',
    'Bread',
    'Biscuits',
    'Snacks',
    'Cold Drinks',
    'Sajji',
    'Chawal',
    'Tikka Boti',
    'Fish',
    'Beef',
    'Roti',
    'Raita',
  ];

  static const List<Map<String, dynamic>> _defaultProducts = [
    {
      'id': '1', 'name': 'Chocolate Fudge Cake', 'category': 'Cakes', 'price': 1600,
      'weight': '1 Pound', 'supportsPounds': true,
      'ingredients': 'Belgian Cocoa, Fresh Cream, Eggs, Butter, Flour, Sugar',
      'imageUrl': 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=600',
    },
    {
      'id': '2', 'name': 'Pineapple Cream Cake', 'category': 'Cakes', 'price': 1450,
      'weight': '1 Pound', 'supportsPounds': true,
      'ingredients': 'Fresh Pineapple, Whipped Cream, Vanilla Sponge, Sugar Syrup',
      'imageUrl': 'https://images.unsplash.com/photo-1464349095431-e9a21285b5f3?w=600',
    },
    {
      'id': '3', 'name': 'Red Velvet Cake', 'category': 'Cakes', 'price': 1850,
      'weight': '1 Pound', 'supportsPounds': true,
      'ingredients': 'Cocoa, Cream Cheese Frosting, Buttermilk, Vanilla Extract',
      'imageUrl': 'https://images.unsplash.com/photo-1586788680434-30d324b2d46f?w=600',
    },
    {
      'id': '4', 'name': 'Chocolate Truffle Pastry', 'category': 'Pastries', 'price': 220,
      'weight': '1 Piece', 'supportsPounds': false,
      'ingredients': 'Dark Chocolate Ganache, Sponge Cake, Fresh Cream',
      'imageUrl': 'https://images.unsplash.com/photo-1551024601-bec78aea704b?w=600',
    },
    {
      'id': '5', 'name': 'Strawberry Cream Pastry', 'category': 'Pastries', 'price': 200,
      'weight': '1 Piece', 'supportsPounds': false,
      'ingredients': 'Fresh Strawberry Glaze, Soft Sponge, Dairy Cream',
      'imageUrl': 'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=600',
    },
    {
      'id': '6', 'name': 'Fresh Milky Bread', 'category': 'Bread', 'price': 180,
      'weight': 'Large Loaf', 'supportsPounds': false,
      'ingredients': 'Refined Flour, Fresh Milk, Butter, Yeast, Sugar, Salt',
      'imageUrl': 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=600',
    },
    {
      'id': '7', 'name': 'Almond Butter Biscuits', 'category': 'Biscuits', 'price': 550,
      'weight': '500g Box', 'supportsPounds': false,
      'ingredients': 'Desi Ghee / Butter, Roasted Almonds, Flour, Sugar',
      'imageUrl': 'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=600',
    },
    {
      'id': '8', 'name': 'Zeera Salted Biscuits', 'category': 'Biscuits', 'price': 420,
      'weight': '500g Box', 'supportsPounds': false,
      'ingredients': 'Roasted Cumin Seeds (Zeera), Butter, Flour, Sea Salt',
      'imageUrl': 'https://images.unsplash.com/photo-1499636136210-6f4ee915583e?w=600',
    },
    {
      'id': '9', 'name': 'Chicken Patties', 'category': 'Snacks', 'price': 160,
      'weight': '2 Pieces', 'supportsPounds': false,
      'ingredients': 'Puff Pastry, Shredded Chicken, Black Pepper, Cream Sauce',
      'imageUrl': 'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?w=600',
    },
    {
      'id': '10', 'name': 'Crispy Chicken Samosa', 'category': 'Snacks', 'price': 180,
      'weight': '3 Pieces', 'supportsPounds': false,
      'ingredients': 'Minced Chicken, Spices, Coriander, Crispy Pastry Sheet',
      'imageUrl': 'https://images.unsplash.com/photo-1601050690597-df0568f70950?w=600',
    },
    {
      'id': '11', 'name': 'Chilled Cola Drink', 'category': 'Cold Drinks', 'price': 220,
      'weight': '1.5 Liter', 'supportsPounds': false,
      'ingredients': 'Carbonated Water, Caramel Color, Chilled Bottle',
      'imageUrl': 'https://images.unsplash.com/photo-1581006852262-e4307cf6283a?w=600',
    },
  ];

  @override
  void initState() {
    super.initState();
    try {
      _db.settings = const Settings(persistenceEnabled: false);
    } catch (_) {}
    _verifyInternet();
    _netTimer = Timer.periodic(const Duration(seconds: 5), (_) => _verifyInternet());
    _orderAlertSub = _db
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .listen((snap) {
      if (snap.docs.isEmpty) return;
      final doc = snap.docs.first;
      if (_lastSeenOrderDocId == null) {
        _lastSeenOrderDocId = doc.id;
        return;
      }
      if (doc.id != _lastSeenOrderDocId) {
        _lastSeenOrderDocId = doc.id;
        if (_adminUnlocked && mounted) {
          final d = doc.data();
          SystemSound.play(SystemSoundType.alert);
          HapticFeedback.heavyImpact();
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Row(
                children: [
                  const Icon(Icons.notifications_active, color: Color(0xFFD48C2A)),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Naya Order #${d['orderId'] ?? ''}!')),
                ],
              ),
              content: Text(
                'Customer: ${d['customerName']} (${d['customerPhone']})\nTotal: Rs. ${(d['totalAmount'] as num?)?.toInt() ?? 0}\nType: ${d['orderType']}',
              ),
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5D3A1A),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Order Dekhein'),
                ),
              ],
            ),
          );
        }
      }
    });
    _initFirestoreData();
    _loadSavedCustomer();
  }
  Future<void> _loadSavedCustomer() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final phone = prefs.getString('customerPhone') ?? '';
      final ids = prefs.getStringList('myOrderIds') ?? [];
      if (mounted) {
        setState(() {
          if (phone.isNotEmpty) {
            _trackPhoneFilter = phone;
            _trackPhoneCtrl.text = phone;
          }
          for (final id in ids) {
            if (!_myOrderIds.contains(id)) _myOrderIds.add(id);
          }
        });
      }
    } catch (_) {}
  }

  Future<void> _checkUnratedDeliveredOrder() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedPhone = (prefs.getString('customerPhone') ?? '').trim();
      final savedIds = prefs.getStringList('myOrderIds') ?? [];
      if (savedPhone.isEmpty && savedIds.isEmpty) return;

      final snap = savedPhone.isNotEmpty
          ? await _db.collection('orders').where('customerPhone', isEqualTo: savedPhone).get()
          : await _db.collection('orders').orderBy('createdAt', descending: true).limit(20).get();

      QueryDocumentSnapshot<Map<String, dynamic>>? unratedDoc;
      int newestTs = -1;
      for (final d in snap.docs) {
        final data = d.data();
        final oid = (data['orderId'] ?? '').toString();
        final phone = (data['customerPhone'] ?? '').toString();
        final belongs = (savedPhone.isNotEmpty && phone == savedPhone) || savedIds.contains(oid);
        final st = (data['status'] ?? '').toString();
        final rt = (data['rating'] as num?)?.toInt() ?? 0;
        final ts = (data['createdAt'] as num?)?.toInt() ?? 0;
        if (belongs && st == 'Delivered' && rt == 0 && ts > newestTs) {
          newestTs = ts;
          unratedDoc = d;
        }
      }
      if (unratedDoc != null && mounted) {
        final oldId = (unratedDoc.data()['orderId'] ?? '').toString();
        _showRatingDialog(
          unratedDoc.id,
          0,
          'Pichle Order #$oldId ki Rating Dein',
        );
      }
    } catch (_) {}
  }
Future<void> _verifyInternet() async {
    bool ok = false;
    try {
      final res = await InternetAddress.lookup('firestore.googleapis.com')
          .timeout(const Duration(seconds: 4));
      ok = res.isNotEmpty && res[0].rawAddress.isNotEmpty;
    } catch (_) {
      ok = false;
    }
    if (mounted && (ok != _hasInternet || _checkingNet)) {
      setState(() {
        _hasInternet = ok;
        _checkingNet = false;
      });
    }
}
  Future<void> _initFirestoreData() async {
    try {
      final cfgRef = _db.collection('config').doc('settings');
      final cfg = await cfgRef.get();
      if (!cfg.exists) {
        await cfgRef.set({
          'seeded': true,
          'adminPin': '1234',
          'bakeryName': 'Zam Zam Sweet & Bakers',
          'bakerySubtitle': 'Fresh Cakes, Pastries & Bakery Items',
          'offerTitle': 'AAJ KI SPECIAL OFFER',
          'offerText': 'Fresh Chocolate Fudge Cake par 20% OFF!',
          'offerSubtext': 'Taza aur garam bakery items abhi order karein',
          'deliveryFee': 150,
          'paymentAccount': '0300-1234567 (Zam Zam Bakers)',
        });
        final now = DateTime.now().millisecondsSinceEpoch;
        for (int i = 0; i < _defaultProducts.length; i++) {
          final p = _defaultProducts[i];
          await _db.collection('products').doc(p['id'] as String).set({
            'name': p['name'],
            'category': p['category'],
            'price': p['price'],
            'weight': p['weight'],
            'ingredients': p['ingredients'],
            'imageUrl': p['imageUrl'],
            'supportsPounds': p['supportsPounds'],
            'createdAt': now - (i * 1000),
          });
        }
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _pinCtrl.dispose();
    _trackPhoneCtrl.dispose();
    _netTimer?.cancel();
    _orderAlertSub?.cancel();
    super.dispose();
  }

  int get _cartCount => _cart.fold(0, (s, e) => s + e.quantity);
  double get _cartSubtotal => _cart.fold(0, (s, e) => s + e.totalPrice);

bool _isKgCategory(String cat) =>
      cat == 'Sajji' || cat == 'Fish' || cat == 'Tikka Boti' || cat == 'Beef';

  void _addToCart(BakeryProduct p, String weight, double price, [int qty = 1]) {
    setState(() {
      final i = _cart.indexWhere((e) => e.product.id == p.id && e.selectedWeight == weight);
      if (i >= 0) {
        _cart[i].quantity += qty;
      } else {
        _cart.add(CartItem(product: p, selectedWeight: weight, unitPrice: price, quantity: qty));
      }
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${qty}x ${p.name} ($weight) cart mein add ho gaya!'),
        backgroundColor: const Color(0xFF5D3A1A),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showProductDetail(BakeryProduct p) {
    final isPound = p.supportsPounds || p.category == 'Cakes';
    final isKg = _isKgCategory(p.category);
    String selWeight = isPound ? '1 Pound' : (isKg ? '1 Kg' : p.weight);
    double selPrice = p.price;
    int qty = 1;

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
                child: _ProductImage(imageUrl: p.imageUrl, height: 180, width: double.infinity),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(p.name,
                        style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Color(0xFF3E2510))),
                  ),
                  Text('Rs. ${(selPrice * qty).toInt()}',
                      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A))),
                ],
              ),
              const SizedBox(height: 4),
              Text('Category: ${p.category}',
                  style: const TextStyle(fontSize: 15, color: Color(0xFF8C6239), fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              if (isPound) ...[
                const Text('Weight Select Karein (Pounds):',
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
                const SizedBox(height: 10),
              ] else if (isKg) ...[
                const Text('Weight Select Karein (Kg):',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF3E2510))),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    {'label': '0.5 Kg', 'mult': 0.5},
                    {'label': '1 Kg', 'mult': 1.0},
                    {'label': '2 Kg', 'mult': 2.0},
                  ].map((opt) {
                    final label = opt['label'] as String;
                    final mult = opt['mult'] as double;
                    final active = selWeight == label;
                    return ChoiceChip(
                      label: Text(label, style: const TextStyle(fontSize: 15)),
                      selected: active,
                      selectedColor: const Color(0xFF5D3A1A),
                      labelStyle: TextStyle(
                          color: active ? Colors.white : const Color(0xFF3E2510),
                          fontWeight: FontWeight.bold),
                      onSelected: (_) => setModal(() {
                        selWeight = label;
                        selPrice = p.price * mult;
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
              ] else ...[
                Text('Pack / Size: ${p.weight}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Quantity / Amount:',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF3E2510))),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF5D3A1A), size: 28),
                        onPressed: () {
                          if (qty > 1) setModal(() => qty--);
                        },
                      ),
                      Text('$qty', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, color: Color(0xFF5D3A1A), size: 28),
                        onPressed: () => setModal(() => qty++),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text('Ingredients (Ajza):',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF3E2510))),
              const SizedBox(height: 4),
              Text(p.ingredients, style: const TextStyle(fontSize: 15, color: Color(0xFF5C432D))),
              const SizedBox(height: 16),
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
                  label: Text('Add to Cart - Rs. ${(selPrice * qty).toInt()}',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _addToCart(p, selWeight, selPrice, qty);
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
    if (_checkingNet) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (!_hasInternet) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off, size: 72, color: Color(0xFF5D3A1A)),
                const SizedBox(height: 16),
                const Text(
                  'Internet Connection Nahi Hai!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF3E2510)),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Yeh app sirf online chalti hai. Baraye meherbani apna Mobile Data ya WiFi on karein.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Color(0xFF7A5B40)),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5D3A1A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Dobara Check Karein', style: TextStyle(fontSize: 16)),
                  onPressed: () {
                    setState(() => _checkingNet = true);
                    _verifyInternet();
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _db.collection('config').doc('settings').snapshots(),
      builder: (context, cfgSnap) {
        if (!cfgSnap.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final cfg = cfgSnap.data?.data() ?? {};
        final bakeryName = (cfg['bakeryName'] ?? 'Zam Zam Sweet & Bakers').toString();
        final bakerySubtitle = (cfg['bakerySubtitle'] ?? 'Fresh Cakes, Pastries & Bakery Items').toString();
        final offerTitle = (cfg['offerTitle'] ?? 'AAJ KI SPECIAL OFFER').toString();
        final offerText = (cfg['offerText'] ?? 'Fresh Chocolate Fudge Cake par 20% OFF!').toString();
        final offerSubtext = (cfg['offerSubtext'] ?? 'Taza aur garam bakery items abhi order karein').toString();
        final deliveryFee = (cfg['deliveryFee'] as num?)?.toDouble() ?? 150.0;
        final paymentAccount = (cfg['paymentAccount'] ?? '0300-1234567 (Zam Zam Bakers)').toString();
        final adminPin = (cfg['adminPin'] ?? '1234').toString();
        final offerImageUrl = (cfg['offerImageUrl'] ?? '').toString();

        if (!_roleSelected) {
          return _buildRoleSelectionScreen(bakeryName, bakerySubtitle, adminPin);
        }

        if (_adminUnlocked) {
          return Scaffold(
            body: SafeArea(child: _buildAdminPage(cfg, adminPin)),
          );
        }
final int nowHour = DateTime.now().hour;
        if (nowHour < 11) {
          return _buildBakeryClosedScreen(bakeryName, nowHour);
        }
        final pages = [
          _buildHomePage(bakeryName, bakerySubtitle, offerTitle, offerText, offerSubtext, offerImageUrl),
          _buildCartPage(deliveryFee, paymentAccount),
          _buildTrackingPage(),
        ];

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
                icon: Badge(
                  isLabelVisible: _cartCount > 0,
                  label: Text('$_cartCount'),
                  child: const Icon(Icons.shopping_cart),
                ),
                label: 'Cart',
              ),
              const NavigationDestination(icon: Icon(Icons.local_shipping), label: 'Track'),
            ],
          ),
        );
      },
    );
  }
  Widget _buildBakeryClosedScreen(String bakeryName, int hour) {
    final String msg = hour < 4
        ? 'Bakery Suba 11:00 AM Baje Khulegi!'
        : 'Bakery 11:00 AM Baje Khulegi!';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF5D3A1A), width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/logo.jpg',
                      height: 100,
                      width: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.access_time_filled,
                        color: Color(0xFF5D3A1A),
                        size: 80,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  bakeryName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3E2510),
                  ),
                ),
                const SizedBox(height: 24),
                const Icon(Icons.access_time_filled, size: 64, color: Color(0xFFD48C2A)),
                const SizedBox(height: 14),
                const Text(
                  'Bakery Abhi Band Hai',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5D3A1A),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  msg,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD48C2A),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Order Timing: Suba 11:00 AM se Raat 12:00 AM tak',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Color(0xFF7A5B40)),
                ),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5D3A1A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Dobara Check Karein', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    onPressed: () => setState(() {}),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF5D3A1A)),
                  label: const Text('Wapis Jayein', style: TextStyle(fontSize: 16, color: Color(0xFF5D3A1A))),
                  onPressed: () => setState(() => _roleSelected = false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildRoleSelectionScreen(String bakeryName, String bakerySubtitle, String adminPin) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF5D3A1A), width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/logo.jpg',
                      height: 110,
                      width: 110,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.bakery_dining,
                        color: Color(0xFF5D3A1A),
                        size: 80,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  bakeryName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3E2510),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  bakerySubtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF7A5B40)),
                ),
                const SizedBox(height: 36),
                const Text(
                  'Aap Kaun Hain?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5D3A1A),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5D3A1A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: const Icon(Icons.shopping_bag, size: 26),
                    label: const Text(
                      'Main Customer Hoon',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      setState(() {
                        _roleSelected = true;
                        _adminUnlocked = false;
                        _tabIndex = 0;
                      });
                      _checkUnratedDeliveredOrder();
                    },
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF5D3A1A),
                      side: const BorderSide(color: Color(0xFF5D3A1A), width: 2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: const Icon(Icons.admin_panel_settings, size: 26),
                    label: const Text(
                      'Main Admin / Owner Hoon',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () => _showAdminLoginDialog(adminPin),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

void _showAdminLoginDialog(String adminPin) {
    _pinCtrl.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Admin Login'),
        content: TextField(
          controller: _pinCtrl,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Secret PIN Darj Karein',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5D3A1A),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              String realPin = adminPin;
              try {
                final snap = await _db.collection('config').doc('settings').get();
                final p = snap.data()?['adminPin']?.toString();
                if (p != null && p.isNotEmpty) realPin = p;
              } catch (_) {}
              if (_pinCtrl.text.trim() == realPin) {
                _pinCtrl.clear();
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  setState(() {
                    _roleSelected = true;
                    _adminUnlocked = true;
                    _tabIndex = 0;
                  });
                }
              } else {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Galat PIN!'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('Login'),
          ),
        ],
      ),
    );
}
  Widget _buildHomePage(
    String bakeryName,
    String bakerySubtitle,
    String offerTitle,
    String offerText,
    String offerSubtext,
    String offerImageUrl,
  ) {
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
                 padding: const EdgeInsets.all(2),
                 decoration: BoxDecoration(color: const Color(0xFFFFF8EE), borderRadius: BorderRadius.circular(14)),
                 child: ClipRRect(
                   borderRadius: BorderRadius.circular(12),
                   child: Image.asset(
                     'assets/logo.jpg',
                     height: 48,
                     width: 48,
                     fit: BoxFit.cover,
                     errorBuilder: (_, __, ___) => const Icon(Icons.bakery_dining, color: Color(0xFF5D3A1A), size: 30),
                   ),
                 ),
               ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(bakeryName,
                            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        Text(bakerySubtitle,
                            style: const TextStyle(color: Color(0xFFF5DFC6), fontSize: 13)),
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
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _db.collection('products').orderBy('createdAt', descending: true).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('Internet check karein aur dobara koshish karein.'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final allProducts = snapshot.data!.docs.map((d) => BakeryProduct.fromDoc(d)).toList();
              final list = allProducts.where((p) {
                final catOk = _selectedCat == 'All' || p.category == _selectedCat;
                final qOk = _searchQuery.isEmpty ||
                    p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    p.category.toLowerCase().contains(_searchQuery.toLowerCase());
                return catOk && qOk;
              }).toList();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF8C5220), Color(0xFFD48C2A)]),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                      Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(offerTitle,
                                  style: const TextStyle(
                                      color: Color(0xFFFFF3E0), fontSize: 12, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              Text(offerText,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(offerSubtext,
                                  style: const TextStyle(color: Color(0xFFFFF3E0), fontSize: 13)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        offerImageUrl.isNotEmpty
                            ? Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: _ProductImage(imageUrl: offerImageUrl, height: 74, width: 74),
                                ),
                              )
                            : const Icon(Icons.cake, color: Colors.white, size: 50),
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
              );
            },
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
                    child: Text(
                    (p.supportsPounds || p.category == 'Cakes')
                    ? '1 Pound / 2 Pound'
                    : (_isKgCategory(p.category) ? '0.5 Kg / 1 Kg / 2 Kg' : p.weight),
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
                        onPressed: () => (p.supportsPounds || p.category == 'Cakes' || _isKgCategory(p.category))
                        ? _showProductDetail(p)
                        : _addToCart(p, p.weight, p.price),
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

  Widget _buildCartPage(double baseDeliveryFee, String paymentAccount) {
    final double fee = (_orderType == 'Delivery' && _cart.isNotEmpty) ? baseDeliveryFee : 0;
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
                        final label = t == 'Delivery'
                            ? (baseDeliveryFee == 0 ? 'Delivery (Free)' : 'Delivery (Rs. ${baseDeliveryFee.toInt()})')
                            : 'Takeaway (Free)';
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Center(child: Text(label)),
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
                        child: Text('$_paymentMethod Account: $paymentAccount',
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
                        onPressed: _placingOrder ? null : () => _submitOrder(total),
                        child: _placingOrder
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Order Confirm Karein',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Future<void> _submitOrder(double total) async {
    final int hour = DateTime.now().hour;
    if (hour < 11) {
      final String msg = hour < 6
          ? 'Bakery Suba 11:00 AM baje khulegi!'
          : 'Bakery 11:00 AM baje khulegi!';
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.access_time_filled, color: Color(0xFFD48C2A)),
              SizedBox(width: 8),
              Expanded(child: Text('Bakery Abhi Band Hai')),
            ],
          ),
          content: Text(
            '$msg\n\nOrder sirf suba 11:00 AM se raat 12:00 AM tak hota hai.',
            style: const TextStyle(fontSize: 16),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5D3A1A),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Theek Hai'),
            ),
          ],
        ),
      );
      return;
    }
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final address = _orderType == 'Takeaway' ? 'Bakery se Takeaway' : _addressCtrl.text.trim();

    if (name.isEmpty || phone.isEmpty || (_orderType == 'Delivery' && address.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Naam, Phone aur Address zaroor likhein!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _placingOrder = true);
    try {
      final prevSnap = await _db
          .collection('orders')
          .where('customerPhone', isEqualTo: phone)
          .get();
      QueryDocumentSnapshot<Map<String, dynamic>>? unratedDoc;
      int newestTs = -1;
      for (final d in prevSnap.docs) {
        final data = d.data();
        final st = (data['status'] ?? '').toString();
        final rt = (data['rating'] as num?)?.toInt() ?? 0;
        final ts = (data['createdAt'] as num?)?.toInt() ?? 0;
        if (st == 'Delivered' && rt == 0 && ts > newestTs) {
          newestTs = ts;
          unratedDoc = d;
        }
      }
      if (unratedDoc != null) {
        if (!mounted) return;
        setState(() => _placingOrder = false);
        final oldId = (unratedDoc.data()['orderId'] ?? '').toString();
        _showRatingDialog(
          unratedDoc.id,
          0,
          'Pichle Order #$oldId ki Rating Dein',
          () => _submitOrder(total),
        );
        return;
      }
      final orderId = 'ZZB-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}';
      await _db.collection('orders').add({
        'orderId': orderId,
        'customerName': name,
        'customerPhone': phone,
        'address': address,
        'orderType': _orderType,
        'paymentMethod': _paymentMethod,
        'totalAmount': total,
        'status': 'Pending',
        'createdAt': DateTime.now().millisecondsSinceEpoch,
        'items': _cart
            .map((e) => {
                  'name': e.product.name,
                  'weight': e.selectedWeight,
                  'unitPrice': e.unitPrice,
                  'quantity': e.quantity,
                })
            .toList(),
      });
      final summary = _cart.map((e) => '${e.quantity}x ${e.product.name}').join(', ');
      _sendNtfyAlert(orderId, name, phone, total, summary);
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('customerPhone', phone);
        final savedIds = prefs.getStringList('myOrderIds') ?? [];
        if (!savedIds.contains(orderId)) savedIds.add(orderId);
        await prefs.setStringList('myOrderIds', savedIds);
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _myOrderIds.add(orderId);
        _trackPhoneFilter = phone;
        _trackPhoneCtrl.text = phone;
        _cart.clear();
        _placingOrder = false;
        _tabIndex = 2;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aapka order bakery ko bhej diya gaya hai!'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _placingOrder = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }
Future<void> _sendNtfyAlert(
      String orderId, String name, String phone, double total, String summary) async {
    try {
      final client = HttpClient();
      final req = await client.postUrl(Uri.parse('https://ntfy.sh/zamzam-bakers-356377'));
      req.headers.set('Title', 'Naya Order #$orderId!');
      req.headers.set('Priority', 'urgent');
      req.headers.set('Tags', 'cake,bell');
      req.add(utf8.encode('$name ($phone)\nTotal: Rs. ${total.toInt()}\nItems: $summary'));
      await req.close().timeout(const Duration(seconds: 5));
      client.close();
    } catch (_) {}
}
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
        Padding(
          padding: const EdgeInsets.all(14),
          child: TextField(
            controller: _trackPhoneCtrl,
            keyboardType: TextInputType.phone,
            onChanged: (v) => setState(() => _trackPhoneFilter = v.trim()),
            decoration: InputDecoration(
              hintText: 'Apna Mobile Number likh kar order track karein',
              prefixIcon: const Icon(Icons.phone, color: Color(0xFF5D3A1A)),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _db.collection('orders').orderBy('createdAt', descending: true).limit(50).snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final docs = snapshot.data!.docs.where((d) {
                final data = d.data();
                final oid = (data['orderId'] ?? '').toString();
                final phone = (data['customerPhone'] ?? '').toString();
                return _myOrderIds.contains(oid) ||
                    (_trackPhoneFilter.isNotEmpty && phone.contains(_trackPhoneFilter));
              }).toList();

              if (docs.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Koi order nahi mila. Order karne ke baad ya Mobile Number likh kar status dekhein.',
                        textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: docs.length,
                itemBuilder: (_, i) {
                  final o = docs[i].data();
                  final status = (o['status'] ?? 'Pending').toString();
                  final step = stages.indexOf(status);
                  final total = (o['totalAmount'] as num?)?.toDouble() ?? 0.0;
                  final rating = (o['rating'] as num?)?.toInt() ?? 0;
                  final review = (o['review'] ?? '').toString();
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
                              Row(
                                children: [
                                  Text('Order #${o['orderId'] ?? ''}',
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  if (status == 'Delivered') ...[
                                    const SizedBox(width: 6),
                                    const Icon(Icons.check_circle, color: Colors.green, size: 22),
                                  ],
                                ],
                              ),
                              Text(
                                status,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: status == 'Delivered' ? Colors.green : const Color(0xFF5D3A1A),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('${o['customerName']} (${o['customerPhone']})'),
                          Text('${o['orderType']} • ${o['paymentMethod']}'),
                          Text('Address: ${o['address']}'),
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
                          Text('Total Bill: Rs. ${total.toInt()}',
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A))),
                          if (status == 'Delivered') ...[
                            const Divider(height: 20),
                            if (rating == 0)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Order Kaisa Laga? Stars & Comment Dein:',
                                      style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF3E2510))),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(
                                      5,
                                      (s) => IconButton(
                                        icon: const Icon(Icons.star_border,
                                            color: Color(0xFFD48C2A), size: 32),
                                        onPressed: () => _showRatingDialog(docs[i].id, s + 1),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFD48C2A),
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                      icon: const Icon(Icons.rate_review),
                                      label: const Text('Rating aur Comment Likhein',
                                          style: TextStyle(fontWeight: FontWeight.bold)),
                                      onPressed: () => _showRatingDialog(docs[i].id),
                                    ),
                                  ),
                                ],
                              )
                            else
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Text('Aapki Rating: ',
                                          style: TextStyle(fontWeight: FontWeight.bold)),
                                      ...List.generate(
                                        5,
                                        (s) => Icon(
                                          s < rating ? Icons.star : Icons.star_border,
                                          color: const Color(0xFFD48C2A),
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (review.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text('Review: "$review"',
                                          style: const TextStyle(
                                              fontStyle: FontStyle.italic, color: Color(0xFF5C432D))),
                                    ),
                                ],
                              ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
void _showRatingDialog(
    String docId, [
    int initialStars = 0,
    String? customTitle,
    VoidCallback? onRated,
  ]) {
    int stars = initialStars;
    final revCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(customTitle ?? 'Order Kaisa Laga?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Stars tap karke select karein:'),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final val = i + 1;
                  return IconButton(
                    icon: Icon(
                      val <= stars ? Icons.star : Icons.star_border,
                      color: const Color(0xFFD48C2A),
                      size: 36,
                    ),
                    onPressed: () => setD(() => stars = val),
                  );
                }),
              ),
              Text(
                stars == 0 ? 'Koi star select karein (1-5)' : '$stars / 5 Stars selected',
                style: const TextStyle(fontSize: 13, color: Color(0xFF7A5B40)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: revCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Apna Comment / Review likhein',
                  hintText: 'Khana ya service kaisi lagi...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5D3A1A),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (stars == 0) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Pehle kam az kam 1 star select karein!')),
                  );
                  return;
                }
                await _db.collection('orders').doc(docId).update({
                  'rating': stars,
                  'review': revCtrl.text.trim(),
                });
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Rating aur comment dene ka shukriya!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
                if (onRated != null) onRated();
              },
              child: Text(onRated != null ? 'Submit & Order Karein' : 'Submit'),
            ),
          ],
        ),
      ),
    );
}
  Widget _buildAdminPage(Map<String, dynamic> cfg, String adminPin) {
    if (!_adminUnlocked) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock, size: 52, color: Color(0xFF5D3A1A)),
                  const SizedBox(height: 12),
                  const Text('Admin Panel Locked', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Owner PIN darj karein (Default: 1234)', style: TextStyle(color: Color(0xFF7A5B40))),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _pinCtrl,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Secret PIN', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5D3A1A), foregroundColor: Colors.white),
                      onPressed: () {
                        if (_pinCtrl.text.trim() == adminPin) {
                          _pinCtrl.clear();
                          setState(() => _adminUnlocked = true);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Galat PIN!'), backgroundColor: Colors.red),
                          );
                        }
                      },
                      child: const Text('Unlock Admin Panel', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            color: const Color(0xFF5D3A1A),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 10, 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Admin Panel (Live)',
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.lock, color: Colors.white),
                        onPressed: () => setState(() { _adminUnlocked = false; _roleSelected = false; _tabIndex = 0; }),
                      ),
                    ],
                  ),
                ),
                const TabBar(
                  labelColor: Colors.white,
                  unselectedLabelColor: Color(0xFFD7C2AD),
                  indicatorColor: Color(0xFFD48C2A),
                  tabs: [
                    Tab(text: 'Products'),
                    Tab(text: 'Orders'),
                    Tab(text: 'Settings'),
                  ],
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
                      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: _db.collection('products').orderBy('createdAt', descending: true).snapshots(),
                        builder: (_, snap) {
                          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                          final list = snap.data!.docs.map((d) => BakeryProduct.fromDoc(d)).toList();
                          return ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            itemCount: list.length,
                            itemBuilder: (_, i) {
                              final p = list[i];
                              return Card(
                                color: Colors.white,
                                child: ListTile(
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: _ProductImage(imageUrl: p.imageUrl, height: 48, width: 48),
                                  ),
                                  title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text('${p.category} • Rs. ${p.price.toInt()}'),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit, color: Color(0xFF5D3A1A)),
                                        onPressed: () => _showEditPriceDialog(p),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                                        onPressed: () => _db.collection('products').doc(p.id).delete(),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _db.collection('orders').orderBy('createdAt', descending: true).limit(50).snapshots(),
                  builder: (_, snap) {
                    if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                    final docs = snap.data!.docs;
                    if (docs.isEmpty) {
                      return const Center(child: Text('Abhi koi order nahi aaya.', style: TextStyle(fontSize: 17)));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: docs.length,
                      itemBuilder: (_, i) => _buildAdminOrderCard(docs[i]),
                    );
                  },
                ),
                _AdminSettingsTab(db: _db, initialCfg: cfg),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminOrderCard(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final o = doc.data();
    final items = (o['items'] as List<dynamic>?) ?? [];
    final total = (o['totalAmount'] as num?)?.toDouble() ?? 0.0;
    final rawStatus = (o['status'] ?? 'Pending').toString();
    final status = const ['Pending', 'Baking', 'On The Way', 'Delivered'].contains(rawStatus)
        ? rawStatus
        : 'Pending';
    final rating = (o['rating'] as num?)?.toInt() ?? 0;
    final review = (o['review'] ?? '').toString();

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
                Row(
                  children: [
                    Text('Order #${o['orderId'] ?? ''}',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    if (status == 'Delivered') ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.check_circle, color: Colors.green, size: 20),
                    ],
                  ],
                ),
                Text('Rs. ${total.toInt()}',
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF5D3A1A))),
              ],
            ),
            Text('${o['customerName']} | ${o['customerPhone']}'),
            Text('${o['orderType']} • ${o['paymentMethod']}'),
            Text('Address: ${o['address']}'),
            const SizedBox(height: 6),
            Text(
              items.map((e) => '${e['quantity']}x ${e['name']} (${e['weight']})').join(', '),
              style: const TextStyle(color: Color(0xFF5C432D)),
            ),
            if (status != 'Delivered') ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Status Change:', style: TextStyle(fontWeight: FontWeight.bold)),
                  DropdownButton<String>(
                    value: status,
                    items: const [
                      DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                      DropdownMenuItem(value: 'Baking', child: Text('Baking')),
                      DropdownMenuItem(value: 'On The Way', child: Text('On The Way')),
                      DropdownMenuItem(value: 'Delivered', child: Text('Delivered')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        _db.collection('orders').doc(doc.id).update({'status': v});
                      }
                    },
                  ),
                ],
              ),
            ],
            if (rating > 0) ...[
              const Divider(height: 16),
              Row(
                children: [
                  const Text('Customer Rating: ', style: TextStyle(fontWeight: FontWeight.bold)),
                  ...List.generate(
                    5,
                    (s) => Icon(
                      s < rating ? Icons.star : Icons.star_border,
                      color: const Color(0xFFD48C2A),
                      size: 18,
                    ),
                  ),
                ],
              ),
              if (review.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('"$review"', style: const TextStyle(color: Color(0xFF5C432D))),
                ),
            ],
          ],
        ),
      ),
    );
  }

  void _showEditPriceDialog(BakeryProduct p) {
    final ctrl = TextEditingController(text: p.price.toInt().toString());
    String? newBase64;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text('${p.name} Edit Karein'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price (Rs.)'),
              ),
              const SizedBox(height: 12),
              if (newBase64 != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: _ProductImage(imageUrl: newBase64!, height: 90, width: 90),
                  ),
                ),
              ElevatedButton.icon(
                icon: const Icon(Icons.photo_library),
                label: Text(newBase64 == null ? 'Nayi Photo Chunein' : 'Photo Select Ho Gayi'),
                onPressed: () async {
                  final XFile? img = await ImagePicker().pickImage(
                    source: ImageSource.gallery,
                    maxWidth: 480,
                    maxHeight: 480,
                    imageQuality: 55,
                  );
                  if (img != null) {
                    final bytes = await img.readAsBytes();
                    if (bytes.lengthInBytes <= 450000) {
                      setD(() => newBase64 = 'data:image/jpeg;base64,${base64Encode(bytes)}');
                    }
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final val = double.tryParse(ctrl.text.trim());
                if (val != null && val > 0) {
                  final Map<String, dynamic> updates = {'price': val};
                  if (newBase64 != null) updates['imageUrl'] = newBase64;
                  await _db.collection('products').doc(p.id).update(updates);
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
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
    String? pickedBase64;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Naya Product Add Karein'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (pickedBase64 != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _ProductImage(imageUrl: pickedBase64!, height: 110, width: 110),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5D3A1A),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.photo_library),
                    label: Text(pickedBase64 == null ? 'Gallery se Photo Chunein' : 'Photo Badlein'),
                    onPressed: () async {
                      final XFile? img = await ImagePicker().pickImage(
                        source: ImageSource.gallery,
                        maxWidth: 480,
                        maxHeight: 480,
                        imageQuality: 55,
                      );
                      if (img != null) {
                        final bytes = await img.readAsBytes();
                        if (bytes.lengthInBytes > 450000) {
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(content: Text('Photo bohot badi hai, koi aur chunein!')),
                            );
                          }
                          return;
                        }
                        setD(() => pickedBase64 = 'data:image/jpeg;base64,${base64Encode(bytes)}');
                      }
                    },
                  ),
                ),
                const SizedBox(height: 8),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Product Naam')),
                DropdownButtonFormField<String>(
                  value: cat,
                  items: _categories.where((c) => c != 'All').map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) {
                 if (v != null) {
                   setD(() {
                     cat = v;
                     if (v == 'Cakes') {
                       weightCtrl.text = '1 Pound';
                     } else if (_isKgCategory(v)) {
                       weightCtrl.text = '1 Kg';
                     } else if (v == 'Cold Drinks') {
                       weightCtrl.text = '1.5 Liter';
                     } else if (v == 'Chawal') {
                       weightCtrl.text = '1 Plate';
                     } else if (v == 'Roti') {
                       weightCtrl.text = '1 Piece';
                     } else if (v == 'Raita') {
                       weightCtrl.text = '1 Bowl';
                     } else {
                       weightCtrl.text = '1 Pack';
                     }
                   });
                 }
               },
                ),
                TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price (Rs.)')),
                TextField(controller: weightCtrl, decoration: const InputDecoration(labelText: 'Weight')),
                TextField(controller: ingCtrl, decoration: const InputDecoration(labelText: 'Ingredients')),
                if (pickedBase64 == null)
                  TextField(controller: imgCtrl, decoration: const InputDecoration(labelText: 'Ya Photo URL (Optional)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final price = double.tryParse(priceCtrl.text.trim());
                if (nameCtrl.text.trim().isNotEmpty && price != null && price > 0) {
                  await _db.collection('products').add({
                    'name': nameCtrl.text.trim(),
                    'category': cat,
                    'price': price,
                    'weight': weightCtrl.text.trim().isEmpty ? '1 Pack' : weightCtrl.text.trim(),
                    'supportsPounds': cat == 'Cakes',
                    'ingredients': ingCtrl.text.trim(),
                    'imageUrl': pickedBase64 ?? imgCtrl.text.trim(),
                    'createdAt': DateTime.now().millisecondsSinceEpoch,
                  });
                  if (ctx.mounted) Navigator.pop(ctx);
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

class _AdminSettingsTab extends StatefulWidget {
  final FirebaseFirestore db;
  final Map<String, dynamic> initialCfg;

  const _AdminSettingsTab({required this.db, required this.initialCfg});

  @override
  State<_AdminSettingsTab> createState() => _AdminSettingsTabState();
}

class _AdminSettingsTabState extends State<_AdminSettingsTab> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _subCtrl;
  late final TextEditingController _offerTitleCtrl;
  late final TextEditingController _offerTextCtrl;
  late final TextEditingController _offerSubCtrl;
  late final TextEditingController _feeCtrl;
  late final TextEditingController _payCtrl;
  late final TextEditingController _pinCtrl;
  late String _offerImageUrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final c = widget.initialCfg;
    _nameCtrl = TextEditingController(text: (c['bakeryName'] ?? 'Zam Zam Sweet & Bakers').toString());
    _subCtrl = TextEditingController(text: (c['bakerySubtitle'] ?? 'Fresh Cakes, Pastries & Bakery Items').toString());
    _offerTitleCtrl = TextEditingController(text: (c['offerTitle'] ?? 'AAJ KI SPECIAL OFFER').toString());
    _offerTextCtrl = TextEditingController(text: (c['offerText'] ?? 'Fresh Chocolate Fudge Cake par 20% OFF!').toString());
    _offerSubCtrl = TextEditingController(text: (c['offerSubtext'] ?? 'Taza aur garam bakery items abhi order karein').toString());
    _feeCtrl = TextEditingController(text: ((c['deliveryFee'] as num?)?.toInt() ?? 150).toString());
    _payCtrl = TextEditingController(text: (c['paymentAccount'] ?? '0300-1234567 (Zam Zam Bakers)').toString());
    _pinCtrl = TextEditingController(text: (c['adminPin'] ?? '1234').toString());
    _offerImageUrl = (c['offerImageUrl'] ?? '').toString();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _subCtrl.dispose();
    _offerTitleCtrl.dispose();
    _offerTextCtrl.dispose();
    _offerSubCtrl.dispose();
    _feeCtrl.dispose();
    _payCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    setState(() => _saving = true);
    try {
      final fee = double.tryParse(_feeCtrl.text.trim()) ?? 150;
      final pin = _pinCtrl.text.trim().length >= 4 ? _pinCtrl.text.trim() : '1234';
      await widget.db.collection('config').doc('settings').set({
        'bakeryName': _nameCtrl.text.trim(),
        'bakerySubtitle': _subCtrl.text.trim(),
        'offerTitle': _offerTitleCtrl.text.trim(),
        'offerText': _offerTextCtrl.text.trim(),
        'offerSubtext': _offerSubCtrl.text.trim(),
        'offerImageUrl': _offerImageUrl,
        'deliveryFee': fee,
        'paymentAccount': _payCtrl.text.trim(),
        'adminPin': pin,
      }, SetOptions(merge: true));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saari settings live save ho gayi hain!'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Bakery & Offer Settings (Live)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF3E2510))),
        const SizedBox(height: 12),
        TextField(
          controller: _nameCtrl,
         decoration: const InputDecoration(labelText: 'Bakery Ka Naam', filled: true, fillColor: Colors.white),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _subCtrl,
          decoration: const InputDecoration(labelText: 'Bakery Tagline', filled: true, fillColor: Colors.white),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _offerTitleCtrl,
          decoration: const InputDecoration(labelText: 'Offer Banner Title', filled: true, fillColor: Colors.white),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _offerTextCtrl,
          decoration: const InputDecoration(labelText: 'Aaj Ki Special Offer', filled: true, fillColor: Colors.white),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _offerSubCtrl,
          decoration: const InputDecoration(labelText: 'Offer Subtitle', filled: true, fillColor: Colors.white),
        ),
        const SizedBox(height: 10),
        const Text('Offer Par Kis Item Ki Photo/Icon Show Ho:',
            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF3E2510))),
        const SizedBox(height: 6),
        if (_offerImageUrl.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _ProductImage(imageUrl: _offerImageUrl, height: 60, width: 60),
                ),
                const SizedBox(width: 10),
                TextButton(
                  onPressed: () => setState(() => _offerImageUrl = ''),
                  child: const Text('Photo Hatayein', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: widget.db.collection('products').orderBy('createdAt', descending: true).snapshots(),
          builder: (_, snap) {
            final docs = snap.data?.docs ?? [];
            if (docs.isEmpty) return const SizedBox.shrink();
            return DropdownButtonFormField<String>(
              value: null,
              decoration: const InputDecoration(
                labelText: 'Product se Photo Chunein (Optional)',
                filled: true,
                fillColor: Colors.white,
              ),
              items: docs.map((d) {
                final data = d.data();
                return DropdownMenuItem<String>(
                  value: d.id,
                  child: Text((data['name'] ?? '').toString()),
                );
              }).toList(),
              onChanged: (id) {
                if (id != null) {
                  final found = docs.firstWhere((d) => d.id == id).data();
                  setState(() => _offerImageUrl = (found['imageUrl'] ?? '').toString());
                }
              },
            );
          },
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          icon: const Icon(Icons.photo_library),
          label: const Text('Ya Gallery se Offer Photo Chunein'),
          onPressed: () async {
            final XFile? img = await ImagePicker().pickImage(
              source: ImageSource.gallery,
              maxWidth: 480,
              maxHeight: 480,
              imageQuality: 55,
            );
            if (img != null) {
              final bytes = await img.readAsBytes();
              if (bytes.lengthInBytes <= 450000) {
                setState(() => _offerImageUrl = 'data:image/jpeg;base64,${base64Encode(bytes)}');
              }
            }
          },
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _feeCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Delivery Fee (Rs.)', filled: true, fillColor: Colors.white),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _payCtrl,
          decoration: const InputDecoration(labelText: 'JazzCash / EasyPaisa Account', filled: true, fillColor: Colors.white),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _pinCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Admin Secret PIN (kam az kam 4 digits)', filled: true, fillColor: Colors.white),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5D3A1A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: _saving ? null : _saveSettings,
            child: _saving
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Save All Settings', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String imageUrl;
  final double height, width;

  const _ProductImage({required this.imageUrl, required this.height, required this.width});

  @override
  Widget build(BuildContext context) {
    if (imageUrl.startsWith('data:image')) {
      try {
        final base64Str = imageUrl.split(',').last;
        return Image.memory(
          base64Decode(base64Str),
          height: height,
          width: width,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback(),
        );
      } catch (_) {
        return _fallback();
      }
    }
    return Image.network(
      imageUrl,
      height: height,
      width: width,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _fallback(),
    );
  }

  Widget _fallback() {
    return Container(
      height: height,
      width: width,
      color: const Color(0xFFF0DFCA),
      child: const Icon(Icons.bakery_dining, color: Color(0xFF5D3A1A), size: 36),
    );
  }
}
