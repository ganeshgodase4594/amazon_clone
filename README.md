# Amazon Clone - Flutter E-commerce App

A cross-platform e-commerce application built with Flutter and Firebase, mimicking core features of Amazon. The app works seamlessly on Android, iOS, and Web from a single codebase.

## 🚀 Features

### ✅ Completed
- **User Authentication**: Email/Password and Google Sign-In
- **Firebase Integration**: Real-time data synchronization
- **Go Router**: Declarative routing with deep linking support
- **Cross-platform**: Works on Android, iOS, and Web
- **Modern UI**: Material Design with responsive layout
- **Form Validation**: Comprehensive input validation
- **Error Handling**: User-friendly error messages

### 🚧 In Progress
- Home Screen with product listing
- Product Detail Screen
- Shopping Cart with real-time sync
- Categories Screen
- User Profile Management

## 📋 Requirements

- Flutter SDK (3.7.0 or higher)
- Dart SDK (3.7.0 or higher)
- Firebase Account
- Android Studio / Xcode (for mobile platforms)
- Chrome / Edge (for web platform)

## 🛠️ Setup Instructions

### 1. Clone the Repository
```bash
git clone <repository-url>
cd amazon_clone
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Firebase Setup
Follow the detailed instructions in [SETUP_GUIDE.md](SETUP_GUIDE.md)

**Quick Steps:**
1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Enable Authentication (Email/Password and Google)
3. Enable Firestore Database
4. Add your platforms (Android, iOS, Web)
5. Download and add configuration files

### 4. Configure Firebase

#### For Android:
- Add `google-services.json` to `android/app/`
- Configure `build.gradle` files

#### For iOS:
- Add `GoogleService-Info.plist` to `ios/Runner/`
- Configure in Xcode

#### For Web:
- Create `lib/firebase_options.dart` with your Firebase config
- Update `main.dart` to use Firebase options

### 5. Run the App

```bash
# Android
flutter run

# iOS
flutter run -d ios

# Web
flutter run -d chrome
```

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
├── providers/                # State management providers
├── router/                   # Routing configuration
│   └── app_router.dart      # Go router setup
├── screens/                  # UI screens
│   ├── login/
│   │   ├── sign_in.dart     # Sign in screen
│   │   └── sign_up.dart     # Sign up screen
│   └── home_screen.dart     # Home screen (placeholder)
├── services/                 # Business logic
│   └── auth_service.dart    # Authentication service
├── utils/                    # Utilities
│   ├── color_themes.dart    # App colors
│   ├── constants.dart       # App constants
│   └── utils.dart           # Helper functions
└── widgets/                  # Reusable widgets
    ├── custom_button.dart   # Custom button widget
    └── custom_text_field.dart # Custom text field widget
```

## 🔥 Firebase Configuration

### Authentication Methods Enabled:
- Email/Password
- Google Sign-In

### Firestore Collections:
- `users`: User profile data
- `products`: Product catalog (to be added)
- `cart`: User shopping cart (to be added)

## 🎨 UI/UX Features

- **Responsive Design**: Adapts to different screen sizes
- **Material Design**: Follows Material Design guidelines
- **Form Validation**: Real-time validation feedback
- **Loading States**: Visual feedback during async operations
- **Error Handling**: User-friendly error messages
- **Password Visibility**: Toggle password visibility
- **Cross-platform Navigation**: Seamless navigation across platforms

## 🧪 Testing

```bash
# Run tests
flutter test

# Analyze code
flutter analyze

# Check for formatting
flutter format .
```

## 📱 Platform-Specific Features

### Android
- Material Design
- Adaptive navigation

### iOS
- Cupertino Design (when implemented)
- Native gestures

### Web
- Responsive layout
- Pop-up handling for OAuth

## 🚀 Deployment

### Web Deployment (GitHub Pages)
```bash
# Build for web
flutter build web

# Deploy to GitHub Pages (follow GitHub Actions or manual deployment)
```

### Android Deployment
```bash
flutter build apk --release
```

### iOS Deployment
```bash
flutter build ios --release
```

## 🛡️ Security

- Firebase Authentication for secure user management
- Firestore Security Rules (configure in Firebase Console)
- Input validation and sanitization
- HTTPS for all network requests

## 📊 State Management

Currently using **Provider** for state management. The app architecture supports:
- Authentication state
- User session management
- Real-time data synchronization

## 🎯 Future Enhancements

- [ ] Product search and filtering
- [ ] Wishlist functionality
- [ ] Product reviews and ratings
- [ ] Push notifications (Firebase Cloud Messaging)
- [ ] Payment gateway integration (mock)
- [ ] Order history
- [ ] Admin panel
- [ ] Offline support

## 🤝 Contributing

This is a learning project. Feel free to fork and experiment!

## 📝 License

This project is for educational purposes only.

## 👨‍💻 Author

Developed for learning Flutter and Firebase best practices.

## 📚 Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Material Design](https://material.io/design)
- [Provider Package](https://pub.dev/packages/provider)
- [Go Router Package](https://pub.dev/packages/go_router)
- [Routing Guide](ROUTING_GUIDE.md)

## ⚠️ Important Notes

- This is a simplified clone for demonstration purposes
- No actual payment processing
- Some features use mock data initially
- Real-time sync implemented using Firestore
- Follow Firebase security best practices in production

## 🐛 Troubleshooting

See [SETUP_GUIDE.md](SETUP_GUIDE.md) for detailed troubleshooting steps.

## 📞 Support

For issues or questions, please open an issue in the repository.

---

**Happy Coding! 🎉**
