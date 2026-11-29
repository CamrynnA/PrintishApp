
# Printish

## App Description

Printish is a printer shopping application built with Flutter that allows customers to browse available printers, view printer details, filter printers by category, add items to their cart, and place orders. The application also includes an administrator side where admins can manage printer listings, manage user accounts, and review customer orders. Firebase is used to handle authentication and data storage, with separate experiences for customers and administrators based on their account roles.

## Screenshots

### Customer Home Screen

![Customer Home Screen](readme_screenshots/customer_home.png)

### Admin Dashboard

![Admin Dashboard](readme_screenshots/admin_dashboard.png)

## Setup and Run Instructions

### Requirements

- Flutter SDK
- Android Studio
- Android emulator or physical Android device
- Firebase project configuration

### Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/CamrynnA/PrintishApp.git
   ```

2. Navigate into the project folder:

   ```bash
   cd PrintishApp
   ```

3. Install the project dependencies:

   ```bash
   flutter pub get
   ```

4. Make sure the Firebase configuration files are set up for the project.

5. Start an Android emulator or connect an Android device.

6. Run the application:

   ```bash
   flutter run
   ```

## Known Issues / Future Work

### Known Issues

- The application does not currently support searching for specific printers.
- Printer listings do not currently support administrator-uploaded product images.
- Payment information is not currently saved for future purchases.

### Future Work

- **Federated Login:** Add login options through providers such as Google.
- **Two-Step Verification:** Add an additional verification step to improve account security.
- **Persistent Login:** Keep users signed in when they close and reopen the application.
- **Printer Search:** Add a search bar that allows customers to find specific printers by name, manufacturer, or other details.
- **Printer Images:** Allow administrators to upload pictures when creating or editing printer listings.
- **Saved Payment Information:** Allow customers to securely save payment methods for future purchases.
