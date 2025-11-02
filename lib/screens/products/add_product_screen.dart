import 'dart:developer';
import 'dart:io';

import 'package:amazon_clone/models/product_model.dart';
import 'package:amazon_clone/providers/product_provider.dart';
import 'package:amazon_clone/utils/color_themes.dart';
import 'package:amazon_clone/utils/constants.dart';
import 'package:amazon_clone/widgets/custom_button.dart';
import 'package:amazon_clone/widgets/custom_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();

  String? _selectedCategory;
  File? _selectedImage;
  XFile? _selectedXFile;
  bool _isLoading = false;
  bool _useImagePicker = true;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _discountController.dispose();
    _brandController.dispose();
    _stockController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        setState(() {
          _selectedXFile = image;
          try {
            _selectedImage = File(image.path);
          } catch (e) {
            _selectedImage = null;
          }
          _useImagePicker = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to pick image: $e')));
      }
    }
  }

  Future<void> _addProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a category')));
      return;
    }

    if (_useImagePicker && _selectedImage == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select an image')));
      return;
    }

    if (!_useImagePicker && _imageUrlController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter image URL')));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );
    final user = FirebaseAuth.instance.currentUser;

    String? finalImageUrl;

    if (_useImagePicker && (_selectedImage != null || _selectedXFile != null)) {
      String fileName;
      String imagePath;

      if (_selectedXFile != null) {
        imagePath = _selectedXFile!.path;
        try {
          final pathParts = _selectedXFile!.name.split('/');
          fileName =
              '${DateTime.now().millisecondsSinceEpoch}_${pathParts.last}';
        } catch (e) {
          fileName =
              '${DateTime.now().millisecondsSinceEpoch}_${_selectedXFile!.name}';
        }
      } else if (_selectedImage != null) {
        imagePath = _selectedImage!.path;
        try {
          final pathParts = _selectedImage!.path.split('/');
          fileName =
              '${DateTime.now().millisecondsSinceEpoch}_${pathParts.last}';
        } catch (e) {
          fileName =
              '${DateTime.now().millisecondsSinceEpoch}_product_image.jpg';
        }
      } else {
        fileName = '${DateTime.now().millisecondsSinceEpoch}_product_image.jpg';
        imagePath = '';
      }

      String? uploadedUrl;
      if (_selectedXFile != null) {
        try {
          final bytes = await _selectedXFile!.readAsBytes();
          uploadedUrl = await productProvider.uploadImageBytes(bytes, fileName);
        } catch (e) {
          log('Error reading XFile bytes: $e');

          uploadedUrl = await productProvider.uploadImage(imagePath, fileName);
        }
      } else {
        uploadedUrl = await productProvider.uploadImage(imagePath, fileName);
      }

      if (uploadedUrl == null) {
        setState(() {
          _isLoading = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Failed to upload image. Please check console for details.',
              ),
            ),
          );
        }
        return;
      }
      finalImageUrl = uploadedUrl;
      log(' Image uploaded successfully: $finalImageUrl');
    } else {
      finalImageUrl = _imageUrlController.text.trim();
    }

    final product = ProductModel(
      name: _nameController.text.trim(),
      category: _selectedCategory!,
      description: _descriptionController.text.trim(),
      price: double.tryParse(_priceController.text.trim()) ?? 0,
      discountPercent: double.tryParse(_discountController.text.trim()),
      imageUrl: finalImageUrl,
      brand:
          _brandController.text.trim().isEmpty
              ? null
              : _brandController.text.trim(),
      stock: int.tryParse(_stockController.text.trim()),
      createdAt: DateTime.now(),
      sellerId: user?.uid,
    );

    final error = await productProvider.addProduct(product);

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      if (error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Product'),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Category *',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 5),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(3),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items:
                    categoriesList.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select a category';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              const Text(
                'Product Image *',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _useImagePicker = true;
                        });
                      },
                      icon: const Icon(Icons.image),
                      label: const Text('Gallery'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _useImagePicker
                                ? Colors.orange
                                : Colors.grey.shade300,
                        foregroundColor:
                            _useImagePicker ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _useImagePicker = false;
                        });
                      },
                      icon: const Icon(Icons.link),
                      label: const Text('URL'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            !_useImagePicker
                                ? Colors.orange
                                : Colors.grey.shade300,
                        foregroundColor:
                            !_useImagePicker ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Replace the image display section (around line 305-325) with this:
              if (_useImagePicker)
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child:
                        (_selectedImage != null || _selectedXFile != null)
                            ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child:
                                  _selectedImage != null
                                      ? Image.file(
                                        _selectedImage!,
                                        fit: BoxFit.cover,
                                      )
                                      : _selectedXFile != null
                                      ? Image.file(
                                        File(_selectedXFile!.path),
                                        fit: BoxFit.cover,
                                      )
                                      : const Center(
                                        child: Text(
                                          'Image selected but cannot be displayed',
                                        ),
                                      ),
                            )
                            : const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate, size: 50),
                                  SizedBox(height: 10),
                                  Text('Tap to select image'),
                                ],
                              ),
                            ),
                  ),
                )
              else
                CustomTextField(
                  label: 'Image URL',
                  controller: _imageUrlController,
                  hintText: 'Enter image URL',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter image URL';
                    }
                    return null;
                  },
                ),

              const SizedBox(height: 20),

              CustomTextField(
                label: 'Product Name *',
                controller: _nameController,
                hintText: 'Enter product name',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter product name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              CustomTextField(
                label: 'Brand (Optional)',
                controller: _brandController,
                hintText: 'Enter brand name',
              ),
              const SizedBox(height: 15),

              CustomTextField(
                label: 'Description *',
                controller: _descriptionController,
                hintText: 'Enter product description',
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter product description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Price (₹) *',
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      hintText: '0.00',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Invalid price';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CustomTextField(
                      label: 'Discount (%)',
                      controller: _discountController,
                      keyboardType: TextInputType.number,
                      hintText: '0',
                      validator: (value) {
                        if (value != null &&
                            value.isNotEmpty &&
                            double.tryParse(value) == null) {
                          return 'Invalid';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              CustomTextField(
                label: 'Stock (Optional)',
                controller: _stockController,
                keyboardType: TextInputType.number,
                hintText: 'Quantity available',
                validator: (value) {
                  if (value != null &&
                      value.isNotEmpty &&
                      int.tryParse(value) == null) {
                    return 'Invalid stock';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),

              CustomButton(
                text: 'Add Product',
                onPressed: _isLoading ? () {} : () => _addProduct(),
                isLoading: _isLoading,
                backgroundColor: yellowColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
