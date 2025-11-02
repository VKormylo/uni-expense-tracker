# 🎯 Quick Setup for Custom Logo

## What I've Done:

✅ Modified `AppLogo` widget to support custom images  
✅ Added `assets/images/` folder to your project  
✅ Updated `pubspec.yaml` to include assets  
✅ Created setup guide

## 🚀 How to Use Your Custom Icon:

### Step 1: Add Your Image

Place your custom logo image in: `assets/images/your_logo.png`

### Step 2: Update Login Screen

In `lib/screens/login_screen.dart`, change line 64:

```dart
// From:
const AppLogo(size: 80),

// To:
const AppLogo(size: 80, imagePath: 'assets/images/your_logo.png'),
```

### Step 3: Update Registration Screen

In `lib/screens/registration_screen.dart`, change line 70:

```dart
// From:
const AppLogo(size: 80),

// To:
const AppLogo(size: 80, imagePath: 'assets/images/your_logo.png'),
```

### Step 4: Run the App

```bash
flutter run
```

## 🎨 Example with Different Options:

### Simple custom logo:

```dart
const AppLogo(size: 80, imagePath: 'assets/images/logo.png'),
```

### Custom logo with white background:

```dart
const AppLogo(
  size: 80,
  imagePath: 'assets/images/logo.png',
  backgroundColor: Colors.white,
),
```

### Custom logo with fallback icon:

```dart
const AppLogo(
  size: 80,
  imagePath: 'assets/images/logo.png',
  icon: Icons.account_balance_wallet_outlined,
  backgroundColor: Colors.black,
  iconColor: Colors.white,
),
```

## 📁 Your Project Structure:

```
expense_tracker/
├── assets/
│   ├── images/          # ← Put your logo here
│   │   └── your_logo.png
│   └── icon/
└── lib/
    ├── screens/
    │   ├── login_screen.dart
    │   └── registration_screen.dart
    └── widgets/
        └── app_logo.dart
```

Just add your image and update the two screen files! 🎉
