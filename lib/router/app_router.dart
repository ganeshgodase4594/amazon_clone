import 'package:amazon_clone/screens/cart/cart_screen.dart';
import 'package:amazon_clone/screens/checkout/checkout_screen.dart';
import 'package:amazon_clone/screens/home_screen.dart';
import 'package:amazon_clone/screens/login/sign_in.dart';
import 'package:amazon_clone/screens/login/sign_up.dart';
import 'package:amazon_clone/screens/products/add_product_screen.dart';
import 'package:amazon_clone/screens/products/category_products_screen.dart';
import 'package:amazon_clone/screens/products/product_detail_screen.dart';
import 'package:amazon_clone/screens/profile/profile_screen.dart';
import 'package:amazon_clone/screens/search/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/signin',
    routes: [
      // Auth Routes
      GoRoute(
        path: '/signin',
        name: 'signin',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignUpScreen(),
      ),

      // Main App Routes
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/add-product',
        name: 'add-product',
        builder: (context, state) => const AddProductScreen(),
      ),
      GoRoute(
        path: '/category/:categoryName',
        name: 'category',
        builder: (context, state) {
          final categoryName = state.pathParameters['categoryName'] ?? '';
          return CategoryProductsScreen(category: categoryName);
        },
      ),
      GoRoute(
        path: '/product/:id',
        name: 'product-detail',
        builder: (context, state) {
          final productId = state.pathParameters['id'] ?? '';
          return ProductDetailScreen(productId: productId);
        },
      ),
      GoRoute(
        path: '/cart',
        name: 'cart',
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/checkout',
        name: 'checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/search',
        name: 'search',
        builder: (context, state) {
          final query = state.uri.queryParameters['q'];
          return SearchScreen(initialQuery: query);
        },
      ),
    ],
  );

  // Helper methods for navigation
  static void goToSignIn(BuildContext context) {
    context.go('/signin');
  }

  static void goToSignUp(BuildContext context) {
    context.go('/signup');
  }

  static void goToHome(BuildContext context) {
    context.go('/home');
  }
}
