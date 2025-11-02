import 'package:amazon_clone/providers/user_provider.dart';
import 'package:amazon_clone/screens/home_screen.dart';
import 'package:amazon_clone/screens/login/sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return StreamBuilder<User?>(
      stream: userProvider.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;

        if (user != null) {
          if (userProvider.user == null) {
            userProvider.fetchUserData(user.uid);
          }
          return const HomeScreen();
        }

        return const SignInScreen();
      },
    );
  }
}
