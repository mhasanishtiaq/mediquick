# 💊 MediQuick — Phase 1

A clean, modern Flutter mobile app for medical sales representatives to manage store orders on the go.

---

## 🚀 How to Run

### Prerequisites
- Flutter SDK ≥ 3.0.0 (latest stable)
- Dart ≥ 3.0.0
- Android Studio / Xcode (or a connected device/emulator)

### Steps

```bash
# 1. Navigate into the project
cd mediquick

# 2. Install dependencies
flutter pub get

# 3. Run on connected device or emulator
flutter run
```

---

## 📁 Project Structure

```
lib/
 ├── main.dart                    # App entry point, Provider setup
 ├── models/
 │   ├── medicine.dart            # Medicine data model
 │   ├── order_item.dart          # OrderItem (medicine + qty)
 │   └── order.dart               # Order (store + items + total)
 ├── providers/
 │   └── order_provider.dart      # ChangeNotifier state management
 ├── data/
 │   └── medicines_data.dart      # Hardcoded list of 20 medicines
 ├── screens/
 │   ├── login_screen.dart        # Auth login (UI only)
 │   ├── signup_screen.dart       # Auth signup (UI only)
 │   ├── home_screen.dart         # Store entry + daily stats
 │   ├── medicine_list_screen.dart # Searchable medicine catalogue
 │   ├── product_detail_screen.dart# Medicine detail + qty selector
 │   ├── order_summary_screen.dart # Per-store order review
 │   └── daily_summary_screen.dart # All orders + daily total
 ├── widgets/
 │   ├── primary_button.dart      # Reusable CTA button
 │   ├── medicine_card.dart       # Medicine list tile
 │   └── order_item_row.dart      # Order item row in summaries
 └── utils/
     └── app_theme.dart           # Colors, typography, shadows
```

---

## 📦 Dependencies

| Package | Version | Purpose |
|---|---|---|
| `provider` | ^6.1.1 | State management |
| `google_fonts` | ^6.1.0 | Plus Jakarta Sans typography |
| `iconsax` | ^0.0.8 | Modern icon set |

---

## 🎨 Design System

- **Primary:** `#0B7FD4` (Blue)
- **Accent:** `#00C9A7` (Teal/Green)
- **Font:** Plus Jakarta Sans (Google Fonts)
- **Design:** Material 3, rounded cards, soft shadows

---

## ✅ Phase 1 Features

- [x] Login & Signup UI
- [x] Medical store name entry with validation
- [x] 20 hardcoded medicines across 10 categories
- [x] Real-time search & filtering
- [x] Medicine detail with +/- quantity selector
- [x] Add/update items in current order
- [x] Order summary with remove items
- [x] Save order to daily list
- [x] Daily summary with expandable orders
- [x] Overall daily sales total

## 🔮 Phase 2 (Firebase Integration Ready)
- Replace `OrderProvider` memory lists with Firestore
- Add real Firebase Authentication
- Cloud sync of daily orders
