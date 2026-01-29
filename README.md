# Insurance CMS 🛡️

A modern, professional Insurance Claim Management System built with Flutter.

## 🚀 Overview

Insurance CMS is a specialized application designed for healthcare and insurance professionals to manage, track, and process insurance claims efficiently. Built with a clean architecture and a premium UI, it provides a seamless experience for handling financial data and claim lifecycles.

## ✨ Features

-   **Dashboard**: A high-level overview of claim statuses, financial metrics (Settled, In-Process, Rejected), and quick access to recent activities.
-   **Claim Entry**: Intuitive forms for submitting new insurance claims with detailed validation.
-   **Profile Management**: Detailed user profiles with role-based permissions and performance stats.
-   **Real-time Updates**: Powered by Riverpod for efficient state management.
-   **Responsive Design**: Modern UI that looks great on both mobile and desktop.

## 🛠️ Technology Stack

-   **Framework**: [Flutter](https://flutter.dev/)
-   **State Management**: [Riverpod](https://riverpod.dev/)
-   **Navigation**: [GoRouter](https://pub.dev/packages/go_router)
-   **Styling**: Custom modern design with glassmorphism and subtle animations.
-   **Data Consistency**: UUID for unique identifiers and structured domain models.

## 📦 Getting Started

### Prerequisites

-   Flutter SDK (^3.10.4)
-   Dart SDK

### Installation

1.  **Clone the repository**:
    ```bash
    git clone https://github.com/sachinyadav909707/insurance_cms.git
    ```
2.  **Navigate to the project directory**:
    ```bash
    cd insurance_cms
    ```
3.  **Install dependencies**:
    ```bash
    flutter pub get
    ```
4.  **Run the application**:
    ```bash
    flutter run
    ```

## 📂 Project Structure

-   `lib/domain`: Business logic and models (Claims, Financials).
-   `lib/data`: Data sources and repositories (Mock repositories for testing).
-   `lib/presentation`: UI components and Riverpod providers (Dashboard, Profile, Claim Entry).
-   `lib/core`: Application theme and core constants.

## 👤 Author

**Sachin Yadav**
- Email: [sachinyadav909707@gmail.com](mailto:sachinyadav909707@gmail.com)

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.
