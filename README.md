# Ledger Go — Premium Expense Tracker

Ledger Go is a high-end, responsive Flutter application designed to track income, spending, and budgets. The UI features a premium dark theme utilizing glowing gradients, frosted glassmorphism elements, and sleek custom animations to ensure the interface looks bespoke and modern.

---

## 📸 Screenshots

Here is a visual overview of Ledger Go:

| **Dashboard Screen** | **Visual Analytics** | **Home Widget Preview** |
|:---:|:---:|:---:|
| <img src="assets/screenshots/dashboard_screen.jpg" width="260" alt="Dashboard Screen"/> | <img src="assets/screenshots/charts_screen.jpg" width="260" alt="Visual Analytics"/> | <img src="assets/screenshots/widget_preview.jpg" width="260" alt="Home Widget"/> |

---

## ✨ Key Features

1. **Dashboard & Balance Tracking**:
   - Dynamic real-time calculation of net balance, total income, and total expenses.
   - Meticulously designed category icons with harmonized glowing colors.
   - Quick action panel to easily record expenses and income via a glassmorphic bottom sheet.
   
2. **Interactive Visual Charts**:
   - Powered by `fl_chart` for custom-styled graphs.
   - **Spend Trend**: An animated, curved line graph plotting daily expenses with glowing gradient fills.
   - **Categories**: A center-spaced segmented pie chart displaying category percentage ratios with a side-by-side color legend.

3. **Weekly Monday & Monthly Reports**:
   - **Weekly Monday Reports**: Reviews generated automatically every Monday, grouping transactions from Monday to Sunday. Features **Week-over-Week (WoW)** relative comparisons (e.g., "-12% less than last week").
   - **Monthly Reports**: Shows month-by-month summaries highlighting savings rates (e.g., "Savings Rate: 34%") and the primary expense area.

4. **Budget Alerts**:
   - Progressive warning thresholds (Normal, Warning at 80% used, and Exceeded at 100%+).
   - Prominent, context-aware gradient banner alerts that automatically show up on the dashboard if limits are breached.

5. **Home Screen Widget**:
   - Simulated interactive widget screen that mimics a real Android/iOS home screen widget.
   - Provides one-tap shortcut buttons directly inside the simulation (+15 Food, +12 Transit, etc.) which update the app state in real-time.
   - Configured native Kotlin integration that updates the system preferences cache.

---

## 🛠️ Tech Stack & Packages

- **State Management**: `provider`
- **Charts**: `fl_chart`
- **Typography**: `google_fonts` (Outfit Font Family)
- **Utilities**: `intl`, `uuid`, `path_provider`, `shared_preferences`
- **System Extensions**: `home_widget`

---

## 🚀 How to Run the Project

### Prerequisites
Make sure Flutter is installed and set up on your machine. You can verify this by running:
```bash
flutter doctor
```

### Setup & Launch
1. **Clone the repository**:
   ```bash
   git clone <your-repository-url>
   cd "Expense tracker"
   ```
2. **Fetch dependencies**:
   ```bash
   flutter pub get
   ```
3. **Run the app**:
   - Run in your default browser (Web):
     ```bash
     flutter run -d chrome
     ```
   - Run on an Android emulator or connected device:
     ```bash
     flutter run
     ```
4. **Build Release APK**:
   ```bash
   flutter build apk --no-tree-shake-icons
   ```
