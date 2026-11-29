
# Printish

## App Description

Printish is a printer shopping application developed using Flutter. It allows customers to browse available printers, view printer details, filter printers by category, add items to their cart, and place orders. The application also includes an administrator side where admins can add, edit, and remove printer listings, manage user accounts, and review customer orders. Firebase is used to handle user authentication and application data storage. The application provides separate experiences for customers and administrators based on their assigned account roles.

## Screenshots

### Customer Home Screen

![Customer Home Screen](readme_screenshots/customer_home.png)

### Admin Dashboard

![Admin Dashboard](readme_screenshots/admin_dashboard.png)

## Setup and Run Instructions

### Requirements

Before running Printish, make sure you have the following installed:

- Flutter SDK
- Dart SDK (included with Flutter)
- Android Studio
- Android emulator or a physical Android device
- Git

### 1. Clone the Repository

Open a terminal and clone the project from GitHub:

    git clone https://github.com/CamrynnA/PrintishApp.git

Navigate into the project directory:

    cd PrintishApp

### 2. Install Dependencies

Run the following command to download the required Flutter packages:

    flutter pub get

### 3. Firebase Configuration

Printish uses Firebase for user authentication and application data storage.

The Android Firebase configuration file (`google-services.json`) is already included in the repository under `android/app/`. 


### 4. Start an Emulator or Connect a Device

Open Android Studio and start an Android emulator, or connect a compatible Android device with USB debugging enabled. During testing, a Google Pixel 8 was used.

To check that Flutter recognizes your device, run:

    flutter devices

### 5. Run the Application

From the main Printish project directory, run:

    flutter run

Flutter will build and launch the application on the selected device.

## Known Issues / Future Work

### Known Issues

- Customers cannot currently search for specific printers using a dedicated search bar.
- Administrators cannot currently upload pictures directly to printer listings.
- Payment information is not currently saved for future purchases.

### Future Work

- **Federated Login:** Add additional login options through providers such as Google.
- **Two-Step Verification:** Introduce an additional verification step to improve account security.
- **Persistent Login:** Improve the login experience so users can remain signed in when closing and reopening the application.
- **Printer Search:** Add a search bar that allows customers to find printers by name, manufacturer, category, or other details.
- **Printer Images:** Allow administrators to upload pictures when creating or editing printer listings.
- **Saved Payment Information:** Allow customers to securely save payment methods for future purchases.
