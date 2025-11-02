import 'dart:developer';

import 'package:amazon_clone/providers/cart_provider.dart';
import 'package:amazon_clone/providers/user_provider.dart';
import 'package:amazon_clone/services/auth_service.dart';
import 'package:amazon_clone/services/location_service.dart';
import 'package:amazon_clone/utils/color_themes.dart';
import 'package:amazon_clone/utils/constants.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentPage = 0;
  int _selectedIndex = 0;
  late PageController _pageController;
  String? _currentUserId;
  String _deliveryLocation = 'Loading location...';
  final LocationService _locationService = LocationService();

  final List<Map<String, dynamic>> _quickAccessButtons = [
    {'title': 'Pay', 'icon': Icons.wallet, 'color': const Color(0xFFFFD700)},
    {
      'title': 'Bazaar',
      'icon': Icons.local_grocery_store,
      'color': const Color(0xFFFF0000),
    },
    {
      'title': 'FREE MX Player',
      'icon': Icons.play_circle_outline,
      'color': const Color(0xFF0066FF),
    },
    {
      'title': 'Pharmacy',
      'icon': Icons.healing,
      'color': const Color(0xFF00AA00),
    },
  ];

  final List<Map<String, String>> _dealProducts = [
    {
      'image':
          'https://bunkari.in/cdn/shop/products/DSC04775copy.jpg?v=1663065363',
      'discount': '60%',
      'text': 'Limited time deal',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1625246333195-78d9c38ad449?w=400',
      'discount': '60%',
      'text': 'Limited time deal',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1592078615290-033ee584e267?w=400',
      'discount': '70%',
      'text': 'Limited time deal',
    },
    {
      'image':
          'https://shop.teamsg.in/cdn/shop/files/19-7-2402442.png?v=1744374583&width=1445',
      'discount': '78%',
      'text': 'Limited time deal',
    },
  ];

  final List<Map<String, dynamic>> _midCategories = [
    {'label': 'Prime', 'icon': Icons.important_devices, 'category': 'Prime'},
    {'label': 'Mobiles', 'icon': Icons.smartphone, 'category': 'Mobiles'},
    {'label': 'Gift cards', 'icon': Icons.card_giftcard, 'category': 'Prime'},
    {'label': 'Rewards', 'icon': Icons.stars, 'category': 'Prime'},
    {'label': 'Fashion', 'icon': Icons.checkroom, 'category': 'Fashion'},
    {
      'label': 'Electronics',
      'icon': Icons.headphones,
      'category': 'Electronics',
    },
    {'label': 'Home', 'icon': Icons.home, 'category': 'Home'},
    {'label': 'Deals', 'icon': Icons.local_offer, 'category': 'Prime'},
  ];

  final List<Map<String, String>> _keepShoppingProducts = [
    {
      'title': 'Audio',
      'subtitle': 'Headphones',
      'image':
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400',
    },
    {
      'title': 'Smartphones',
      'subtitle': 'Latest models',
      'image':
          'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=400',
    },
    {
      'title': 'Toys and Games',
      'subtitle': 'Fun for all ages',
      'image':
          'https://assets.blog.engoo.com/wp-content/uploads/sites/9/2023/06/02081603/toys_games_cover-1024x655.jpg',
    },
  ];

  final List<String> _freeDeliveryImages = [
    'https://m.media-amazon.com/images/I/71jYctugZML.jpg',
    'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=400',
    'https://images.unsplash.com/photo-1445205170230-053b83016050?w=400',
    'https://images.unsplash.com/photo-1469334031218-e382a71b716b?w=400',
    'https://images.unsplash.com/photo-1552374196-c4e7ffc6e126?w=400',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _fetchCurrentLocation();
  }

  Future<void> _fetchCurrentLocation() async {
    String? address = await _locationService.getCurrentAddress();
    if (mounted) {
      setState(() {
        _deliveryLocation = address ?? 'Location permission needed';
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);
    final authService = AuthService();
    final screenSize = MediaQuery.of(context).size;

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.go('/signin');
          });
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (userProvider.user == null) {
          userProvider.fetchUserData(user.uid);
        }

        if (_currentUserId != user.uid) {
          _currentUserId = user.uid;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            cartProvider.loadCart(user.uid);
          });
        }

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: backgroundGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 85,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: _quickAccessButtons.length,
                          itemBuilder: (context, index) {
                            final button = _quickAccessButtons[index];
                            return Container(
                              width: 100,
                              margin: const EdgeInsets.only(right: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: button['color'] as Color,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      button['icon'] as IconData,
                                      color: Colors.white,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    button['title'] as String,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),

                      GestureDetector(
                        onTap: () {
                          context.push('/search');
                        },
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 15),
                              const Icon(Icons.search, color: Colors.grey),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'Search Amazon.in',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.camera_alt_outlined),
                                onPressed: () {},
                              ),
                              IconButton(
                                icon: const Icon(Icons.mic_outlined),
                                onPressed: () {},
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.qr_code_scanner_outlined,
                                ),
                                onPressed: () {},
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      Container(
                        height: 30,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: Colors.black87,
                              size: 18,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                'Delivering to $_deliveryLocation',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'logout') {
                                  final cartProvider =
                                      Provider.of<CartProvider>(
                                        context,
                                        listen: false,
                                      );
                                  cartProvider.clearCartState();

                                  await authService.signOut();
                                  userProvider.clearUser();
                                  if (context.mounted) {
                                    context.go('/signin');
                                  }
                                } else if (value == 'profile') {
                                  context.push('/profile');
                                } else if (value == 'add-product') {
                                  context.push('/add-product');
                                }
                              },
                              itemBuilder:
                                  (context) => [
                                    const PopupMenuItem(
                                      value: 'profile',
                                      child: Text('My Profile'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'add-product',
                                      child: Text('Add Product'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'logout',
                                      child: Text('Sign Out'),
                                    ),
                                  ],
                              child: const Icon(Icons.arrow_drop_down),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        RepaintBoundary(
                          child: Container(
                            height: screenSize.height * 0.3,
                            key: const ValueKey('ad_carousel'),
                            child: Stack(
                              children: [
                                PageView.builder(
                                  controller: _pageController,
                                  onPageChanged: (index) {
                                    setState(() {
                                      _currentPage = index;
                                    });
                                  },
                                  itemCount: largeAds.length,
                                  itemBuilder: (context, index) {
                                    return Image.network(
                                      largeAds[index],
                                      fit: BoxFit.cover,
                                      cacheWidth: 1000,
                                      cacheHeight: 500,
                                      loadingBuilder: (
                                        context,
                                        child,
                                        loadingProgress,
                                      ) {
                                        if (loadingProgress == null) {
                                          return child;
                                        }

                                        return Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                Colors.grey.shade200,
                                                Colors.grey.shade100,
                                              ],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ),
                                          ),
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 3,
                                              value:
                                                  loadingProgress
                                                              .expectedTotalBytes !=
                                                          null
                                                      ? loadingProgress
                                                              .cumulativeBytesLoaded /
                                                          loadingProgress
                                                              .expectedTotalBytes!
                                                      : null,
                                            ),
                                          ),
                                        );
                                      },
                                      errorBuilder: (
                                        context,
                                        error,
                                        stackTrace,
                                      ) {
                                        log(
                                          ' HomeScreen: Error loading image at index $index: $error',
                                        );
                                        return Container(
                                          color: Colors.grey.shade300,
                                          child: const Center(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.image_not_supported,
                                                  size: 50,
                                                  color: Colors.grey,
                                                ),
                                                SizedBox(height: 8),
                                                Text(
                                                  'Failed to load image',
                                                  style: TextStyle(
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),

                                Positioned(
                                  bottom: 10,
                                  left: 0,
                                  right: 0,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(largeAds.length, (
                                      index,
                                    ) {
                                      return AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color:
                                              _currentPage == index
                                                  ? Colors.white
                                                  : Colors.white.withOpacity(
                                                    0.4,
                                                  ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),

                        Container(
                          height: 180,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            itemCount: _keepShoppingProducts.length,
                            itemBuilder: (context, index) {
                              final product = _keepShoppingProducts[index];
                              return Container(
                                width: 150,
                                margin: const EdgeInsets.only(right: 15),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(8),
                                          topRight: Radius.circular(8),
                                        ),
                                        child: Image.network(
                                          product['image'] as String,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) {
                                            return Container(
                                              color: Colors.grey.shade200,
                                              child: const Icon(Icons.image),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            product['title'] as String,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            product['subtitle'] as String,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 15),

                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children:
                                _midCategories.map((category) {
                                  return GestureDetector(
                                    onTap: () {
                                      final categoryName =
                                          category['category'] as String;
                                      log(
                                        ' HomeScreen: Category tapped - Label: "${category['label']}", Category: "$categoryName"',
                                      );
                                      log(
                                        ' HomeScreen: Navigating to /category/$categoryName',
                                      );
                                      try {
                                        context.push('/category/$categoryName');
                                        log(
                                          ' HomeScreen: Navigation successful',
                                        );
                                      } catch (e, stackTrace) {
                                        log(
                                          ' HomeScreen: Navigation error: $e',
                                        );
                                        log(' Stack trace: $stackTrace');
                                      }
                                    },
                                    child: Column(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade200,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            category['icon'] as IconData,
                                            size: 24,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          category['label'] as String,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                          ),
                        ),
                        const SizedBox(height: 15),

                        Container(
                          padding: const EdgeInsets.all(15),
                          color: Colors.white,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Deals for you',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 15),
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 10,
                                      mainAxisSpacing: 10,
                                      childAspectRatio: 0.75,
                                    ),
                                itemCount: _dealProducts.length,
                                itemBuilder: (context, index) {
                                  final product = _dealProducts[index];
                                  return Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.grey.shade300,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius:
                                                const BorderRadius.only(
                                                  topLeft: Radius.circular(8),
                                                  topRight: Radius.circular(8),
                                                ),
                                            child: Image.network(
                                              product['image'] as String,
                                              fit: BoxFit.cover,
                                              width: double.infinity,
                                              errorBuilder: (
                                                context,
                                                error,
                                                stackTrace,
                                              ) {
                                                return Container(
                                                  color: Colors.grey.shade200,
                                                  child: const Icon(
                                                    Icons.image,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(10),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: Colors.red.shade700,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  '${product['discount']} off',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 5),
                                              Text(
                                                product['text'] as String,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.red.shade700,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                              Center(
                                child: TextButton(
                                  onPressed: () {},
                                  child: const Text(
                                    'See more deals',
                                    style: TextStyle(
                                      color: activeCyanColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 15),

                        Container(
                          padding: const EdgeInsets.all(15),
                          color: Colors.white,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Free delivery always + Extra ₹100 cashback',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 15),
                              Container(
                                height: 200,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: _freeDeliveryImages.length,
                                  itemBuilder: (context, index) {
                                    return Container(
                                      width: 150,
                                      margin: const EdgeInsets.only(right: 15),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          _freeDeliveryImages[index],
                                          fit: BoxFit.cover,
                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) {
                                            return Container(
                                              color: Colors.grey.shade200,
                                              child: const Icon(Icons.image),
                                            );
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 50),
                      ],
                    ),
                  ),
                ),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade300,
                        blurRadius: 5,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavItem(Icons.home, 'Home', 0, onTap: () {}),
                      _buildNavItem(
                        Icons.person_outline,
                        'You',
                        1,
                        onTap: () => context.push('/profile'),
                      ),
                      _buildNavItem(
                        Icons.shopping_cart_outlined,
                        'Cart',
                        2,
                        onTap: () => context.push('/cart'),
                      ),
                      _buildNavItem(Icons.menu, 'Menu', 3, onTap: () {}),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    int index, {
    int? badgeCount,
    VoidCallback? onTap,
  }) {
    final isSelected = _selectedIndex == index;
    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        final actualBadgeCount =
            icon == Icons.shopping_cart_outlined
                ? cartProvider.itemCount
                : badgeCount;

        return GestureDetector(
          onTap:
              onTap ??
              () {
                setState(() {
                  _selectedIndex = index;
                });
              },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  children: [
                    Icon(
                      icon,
                      color:
                          isSelected ? activeCyanColor : Colors.grey.shade600,
                      size: 28,
                    ),
                    if (actualBadgeCount != null && actualBadgeCount > 0)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Center(
                            child: Text(
                              '$actualBadgeCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? activeCyanColor : Colors.grey.shade600,
                    fontSize: 12,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
