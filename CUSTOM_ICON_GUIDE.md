# 🎨 Custom Icon Setup for ExpenseTracker

## 📁 Folder Structure

```
assets/
├── images/           # Your custom logo images go here
│   └── logo.png     # Example: your custom logo
└── icon/            # App launcher icons
    └── app_icon.png
```

## 🚀 How to Add Your Custom Icon

### Step 1: Prepare Your Image

- **Format**: PNG (recommended) or JPG
- **Size**: 80x80 pixels or larger (will be scaled automatically)
- **Background**: Transparent or solid color
- **Style**: Square format works best

### Step 2: Add Your Image

1. **Save your image** as `logo.png` in the `assets/images/` folder
2. **Or use any name** like `my_logo.png`, `custom_icon.png`, etc.

### Step 3: Update the Screens

In both `login_screen.dart` and `registration_screen.dart`, change:

```dart
// Current:
const AppLogo(size: 80),

// To use your custom image:
const AppLogo(size: 80, imagePath: 'assets/images/logo.png'),
```

### Step 4: Run the App

```bash
flutter pub get
flutter run
```

## 🎯 Example Usage

### Using a custom logo:

```dart
const AppLogo(
  size: 80,
  imagePath: 'assets/images/my_logo.png',
),
```

### Using a custom logo with different background:

```dart
const AppLogo(
  size: 80,
  imagePath: 'assets/images/my_logo.png',
  backgroundColor: Colors.white,
),
```

### Fallback to icon if image not found:

```dart
const AppLogo(
  size: 80,
  imagePath: 'assets/images/my_logo.png',
  icon: Icons.account_balance_wallet_outlined,
  backgroundColor: Colors.black,
  iconColor: Colors.white,
),
```

## 📝 Quick Setup Commands

1. **Add your image** to `assets/images/your_logo.png`
2. **Update login screen**:
   ```dart
   const AppLogo(size: 80, imagePath: 'assets/images/your_logo.png'),
   ```
3. **Update registration screen**:
   ```dart
   const AppLogo(size: 80, imagePath: 'assets/images/your_logo.png'),
   ```
4. **Run**: `flutter pub get && flutter run`

## 🎨 Image Recommendations

- **Square format** (1:1 aspect ratio)
- **High resolution** (at least 80x80, preferably 256x256)
- **Simple design** that works at small sizes
- **High contrast** colors
- **Transparent background** (PNG) or solid color background

## ⚠️ Troubleshooting

### Image not showing?

1. Check the file path is correct
2. Make sure the image is in `assets/images/` folder
3. Run `flutter pub get` after adding assets
4. Check the image format (PNG/JPG)

### Image too small/large?

- The image will be scaled to fit the container
- Use `BoxFit.cover` for cropping, `BoxFit.contain` for fitting
- Adjust the `size` parameter to change the container size
