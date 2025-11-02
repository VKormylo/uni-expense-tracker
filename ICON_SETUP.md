# 📱 Як додати власну іконку до ExpenseTracker

## 🎯 Автоматичний спосіб (рекомендований)

### Крок 1: Підготовка іконки

1. **Створіть іконку** розміром **1024x1024 пікселів** у форматі PNG
2. **Збережіть її** як `app_icon.png` у папку `assets/icon/`
3. **Рекомендації для іконки:**
   - Розмір: 1024x1024 пікселів
   - Формат: PNG з прозорим фоном
   - Стиль: Простий, зрозумілий на маленьких розмірах
   - Кольори: Яскраві, контрастні

### Крок 2: Генерація іконок

Після того, як ви розмістите свою іконку в `assets/icon/app_icon.png`, запустіть команду:

```bash
flutter pub get
flutter pub run flutter_launcher_icons:main
```

### Крок 3: Перевірка

Після генерації іконки будуть автоматично створені для всіх платформ:

- **Android**: різні розміри в `android/app/src/main/res/mipmap-*/`
- **iOS**: різні розміри в `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- **Web**: іконки в `web/icons/`
- **Windows**: іконка в `windows/runner/`
- **macOS**: іконки в `macos/Runner/Assets.xcassets/AppIcon.appiconset/`

## 🛠️ Ручний спосіб

### Для Android:

1. Створіть іконки різних розмірів:

   - `mipmap-mdpi/ic_launcher.png` (48x48)
   - `mipmap-hdpi/ic_launcher.png` (72x72)
   - `mipmap-xhdpi/ic_launcher.png` (96x96)
   - `mipmap-xxhdpi/ic_launcher.png` (144x144)
   - `mipmap-xxxhdpi/ic_launcher.png` (192x192)

2. Розмістіть їх у відповідних папках в `android/app/src/main/res/`

### Для iOS:

1. Створіть іконки для всіх необхідних розмірів iOS
2. Розмістіть їх у `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

## 🎨 Приклад іконки для ExpenseTracker

Для вашого додатку ExpenseTracker рекомендую іконку з:

- **Символом**: гаманець, кредитна картка, або символ ₴
- **Кольорами**: синій градієнт (як у вашому дизайні)
- **Стилем**: мінімалістичний, сучасний

## ⚙️ Налаштування конфігурації

У файлі `pubspec.yaml` вже налаштована конфігурація:

```yaml
flutter_launcher_icons:
  android: "launcher_icon"
  ios: true
  image_path: "assets/icon/app_icon.png"
  min_sdk_android: 21
  web:
    generate: true
    image_path: "assets/icon/app_icon.png"
    background_color: "#hexcode"
    theme_color: "#hexcode"
  windows:
    generate: true
    image_path: "assets/icon/app_icon.png"
    icon_size: 48
  macos:
    generate: true
    image_path: "assets/icon/app_icon.png"
```

## 🚀 Після додавання іконки

1. **Перезапустіть додаток**: `flutter run`
2. **Перевірте іконку** на домашньому екрані пристрою
3. **Для повного оновлення** може знадобитися:
   - Видалити додаток з пристрою
   - Переустановити: `flutter install`

## 📝 Примітки

- **Розмір файлу**: іконка повинна бути не більше 1MB
- **Формат**: PNG з прозорим фоном працює найкраще
- **Тестування**: перевірте іконку на різних розмірах екранів
- **Брендинг**: іконка повинна відображати суть вашого додатку
