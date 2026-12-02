# PocketPantry

**Student Name:** Jean Michel Otayeck  
**Student ID:** `202300940`  
**Course:** GIN528 - Mobile Programming (Fall 2026/2027)  

---

## Personal Rules Derived from Student ID (`202300940`)

| Rule | Derivation Method | Result |
| :--- | :--- | :--- |
| **A. Soon Threshold** | Last digit of ID is **`0`** (`0` or `5` $\rightarrow$ `2 days`) | **2 days** (`< 0` = Expired, `0–2` = Soon, `> 2` = OK) |
| **B. List Sort Order** | Second-to-last digit is **`4`** (even) | **By expiry date** (fewest days left first; tie-break A–Z by name) |
| **C. Extra Field** | Sum of digits $= 2+0+2+3+0+0+9+4+0 = 20$; $20 \div 3 = 6$ remainder **`2`** | **Quantity and unit** (whole number $> 0$ + unit from `pcs`, `kg`, `L`, e.g., `2 kg`) |

---

## Framework Choice

I built **PocketPantry** using **Flutter (Dart)** because:
* It compiles natively to an Android APK from a single codebase with smooth Material UI components (`DatePicker`, `AlertDialog`, validation forms).
* It offers lightweight local persistence via `shared_preferences` so pantry items survive app restarts without complex native boilerplate.
* Its built-in `flutter_test` framework allows fast, deterministic unit testing of calendar-day calculations and multi-criteria sorting rules.

---

## How to Run the App

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```
2. **Run on a connected Android device or emulator:**
   ```bash
   flutter run
   ```
3. **Build the release APK:**
   ```bash
   flutter build apk --release
   ```
   *(Output located at `build/app/outputs/flutter-apk/app-release.apk`)*

---

## How to Run the Tests

Run all automated unit tests with:
```bash
flutter test
```
The test suite verifies:
* Status boundaries (`daysLeft` values of `-1` Expired, `0` Soon, `2` Soon, and `3` OK).
* List sorting order (ascending by `daysLeft`, with alphabetical A–Z tie-breaking on identical expiry dates).

---

## Screenshots

| Empty State | Sorted Pantry List | Add / Edit Form & Validation |
| :---: | :---: | :---: |
| ![Empty List](screenshots/empty_list.png) | ![Pantry List](screenshots/pantry_list.png) | ![Add Edit Form](screenshots/add_edit_form.png) |

| Barcode Lookup | Item Detail Screen | Delete Confirmation Dialog |
| :---: | :---: | :---: |
| ![Barcode Lookup](screenshots/barcode_lookup.png) | ![Detail Screen](screenshots/detail_screen.png) | ![Delete Dialog](screenshots/delete_dialog.png) |

---

## One Thing I Would Improve

I would integrate **local push notifications** (`flutter_local_notifications`) scheduled daily to alert the user when any item enters the **2-day Soon threshold**, alongside a live camera barcode scanner so users can scan groceries directly without typing the barcode digits manually.
