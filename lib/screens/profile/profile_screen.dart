import 'package:amazon_clone/models/user_model.dart';
import 'package:amazon_clone/providers/cart_provider.dart';
import 'package:amazon_clone/providers/user_provider.dart';
import 'package:amazon_clone/services/auth_service.dart';
import 'package:amazon_clone/utils/utils.dart';
import 'package:amazon_clone/widgets/custom_button.dart';
import 'package:amazon_clone/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.user;

    if (user != null) {
      _nameController.text = user.name;
      _emailController.text = user.email;
      _mobileController.text = user.mobileNumber ?? '';
      _addressController.text = user.address ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final currentUser = userProvider.user;

    if (currentUser == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final updatedUser = UserModel(
      uid: currentUser.uid,
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      mobileNumber: _mobileController.text.trim(),
      address:
          _addressController.text.trim().isEmpty
              ? null
              : _addressController.text.trim(),
      createdAt: currentUser.createdAt,
    );

    await userProvider.updateUserData(updatedUser);

    setState(() {
      _isLoading = false;
      _isEditing = false;
    });

    if (mounted) {
      final utils = Utils();
      utils.showSnackBar(
        context: context,
        content: 'Profile updated successfully',
      );
    }
  }

  Future<void> _handleSignOut() async {
    final authService = AuthService();
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final utils = Utils();

    cartProvider.clearCartState();

    await authService.signOut();
    userProvider.clearUser();

    if (mounted) {
      context.go('/signin');
      utils.showSnackBar(context: context, content: 'Signed out successfully');
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Account'),
        backgroundColor: Colors.orange,
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
            ),
        ],
      ),
      body:
          user == null
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: Colors.orange.shade100,
                                child: Text(
                                  (user.name.isNotEmpty)
                                      ? user.name[0].toUpperCase()
                                      : 'U',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange.shade700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.name.isNotEmpty ? user.name : 'User',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      user.email.isNotEmpty ? user.email : '',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        const Text(
                          'Account Settings',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),

                        AbsorbPointer(
                          absorbing: !_isEditing,
                          child: CustomTextField(
                            label: 'Name',
                            controller: _nameController,
                            validator:
                                _isEditing
                                    ? (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter your name';
                                      }
                                      return null;
                                    }
                                    : null,
                          ),
                        ),
                        const SizedBox(height: 15),

                        AbsorbPointer(
                          absorbing: true,
                          child: Opacity(
                            opacity: 0.6,
                            child: CustomTextField(
                              label: 'Email',
                              controller: _emailController,
                              hintText: 'Email cannot be changed',
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),

                        AbsorbPointer(
                          absorbing: !_isEditing,
                          child: CustomTextField(
                            label: 'Mobile Number',
                            controller: _mobileController,
                            keyboardType: TextInputType.phone,
                            validator:
                                _isEditing
                                    ? (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter mobile number';
                                      }
                                      if (value.length < 10) {
                                        return 'Please enter a valid mobile number';
                                      }
                                      return null;
                                    }
                                    : null,
                          ),
                        ),
                        const SizedBox(height: 15),

                        AbsorbPointer(
                          absorbing: !_isEditing,
                          child: CustomTextField(
                            label: 'Address (Optional)',
                            controller: _addressController,
                            maxLines: 3,
                          ),
                        ),
                        const SizedBox(height: 20),

                        if (_isEditing) ...[
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    setState(() {
                                      _isEditing = false;
                                      _loadUserData();
                                    });
                                  },
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 15,
                                    ),
                                    side: BorderSide(
                                      color: Colors.grey.shade400,
                                    ),
                                  ),
                                  child: const Text('Cancel'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: CustomButton(
                                  text: 'Save',
                                  onPressed: _isLoading ? () {} : _saveProfile,
                                  isLoading: _isLoading,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],

                        const Divider(height: 40),

                        const Text(
                          'Quick Actions',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),

                        _buildMenuItem(
                          icon: Icons.shopping_bag_outlined,
                          title: 'Your Orders',
                          subtitle: 'Track, return, or buy things again',
                          onTap: () {
                            Utils().showSnackBar(
                              context: context,
                              content: 'Orders feature coming soon',
                            );
                          },
                        ),
                        const SizedBox(height: 8),

                        _buildMenuItem(
                          icon: Icons.location_on_outlined,
                          title: 'Your Addresses',
                          subtitle: 'Edit addresses for orders',
                          onTap: () {
                            Utils().showSnackBar(
                              context: context,
                              content: 'Addresses feature coming soon',
                            );
                          },
                        ),
                        const SizedBox(height: 8),

                        _buildMenuItem(
                          icon: Icons.payment_outlined,
                          title: 'Payment Options',
                          subtitle: 'Manage payment methods',
                          onTap: () {
                            Utils().showSnackBar(
                              context: context,
                              content: 'Payment options coming soon',
                            );
                          },
                        ),
                        const SizedBox(height: 20),

                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _handleSignOut,
                            icon: const Icon(Icons.logout),
                            label: const Text('Sign Out'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              side: BorderSide(color: Colors.red.shade400),
                              foregroundColor: Colors.red.shade700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.orange.shade700),
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
