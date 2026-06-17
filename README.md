# Dinerox 🦊💸

**Dinerox** is a completely free, open-source, and offline-first personal finance app built with Flutter. It focuses on absolute privacy, intuitive design, and empowering users to take control of their finances without subscriptions or data tracking.

<p align="center">
  <i>Your money, your rules, your privacy.</i>
</p>

## ✨ Why Dinerox?

Unlike most personal finance apps that require cloud accounts, track your spending habits, or lock essential features behind premium subscriptions, **Dinerox** is different:

- **100% Free & Open Source:** No paywalls, no subscriptions, no ads. All features are unlocked for everyone.
- **Offline-First & Private:** Your financial data never leaves your device. Everything is stored locally using SQLite.
- **Beautiful & Modern:** Built with Flutter and Material 3, featuring a premium design with smooth animations, dark mode, and a polished user interface.
- **Financial Intelligence:** Includes **Finny**, an AI-powered assistant (via local/API integration) that analyzes your spending and offers smart insights without compromising your data.

## 🚀 Key Features

* **Accounts & Jars:** Manage multiple bank accounts and organize your money into specific "jars" (envelope budgeting method).
* **Financial Cycles:** Track your money from payday to payday instead of calendar months.
* **Smart Dashboard:** Get a quick overview of your balance, recent movements, cash flow, and Finny's daily insights.
* **Night Review:** A guided daily summary to categorize your unreviewed transactions and stay on top of your budget.
* **Financial Academy & Tools:** Learn about personal finance through built-in articles and use interactive tools like compound interest, inflation, and emergency fund calculators.
* **Rich Statistics:** Visualize your cash flow and spending patterns with beautiful, interactive charts.

## 🛠️ Tech Stack

- **Framework:** Flutter (Dart 3)
- **Local Database:** Drift (SQLite)
- **State Management:** Riverpod
- **Routing:** GoRouter
- **Charts:** fl_chart
- **Secure Storage:** flutter_secure_storage

## 📱 Getting Started

### Prerequisites

- Flutter SDK (latest stable version recommended)
- Android Studio / Xcode for emulators or device testing

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/dinerox.git
   cd dinerox
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Generate code (Drift, Riverpod, etc.):**
   ```bash
   dart run build_runner build -d
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```

## 🤝 Contributing

Contributions are welcome! Whether it's fixing a bug, translating the app to a new language, or suggesting a new feature, your help is appreciated. 

1. Fork the project.
2. Create your feature branch (`git checkout -b feature/AmazingFeature`).
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`).
4. Push to the branch (`git push origin feature/AmazingFeature`).
5. Open a Pull Request.

## 📄 License

This project is open-source and available under the [MIT License](LICENSE).

---
*Dinerox was originally designed as a commercial app but has been fully transitioned to an open-source project to benefit the developer community and users looking for a truly private finance tracker.*
