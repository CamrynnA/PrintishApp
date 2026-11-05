import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'create_account_screen.dart';
import '../customer/home_screen.dart';
import '../admin/admin_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  bool isGoogleLoading = false;

  Future<void>? googleInitialization;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Checks whether the email address has a basic valid format.
  bool isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  // Directs users to the correct screen based on their account role.
  Future<void> navigateBasedOnRole(
    User user, {
    bool createCustomerProfile = false,
  }) async {
    String userID = user.uid;

    DocumentReference<Map<String, dynamic>> userReference = FirebaseFirestore
        .instance
        .collection('users')
        .doc(userID);

    DocumentSnapshot<Map<String, dynamic>> userDocument = await userReference
        .get();

    // Creates a customer profile if the user signed in with Google
    // and does not already have a Firestore profile.
    if (!userDocument.exists && createCustomerProfile) {
      await userReference.set({
        'fullName': user.displayName ?? 'Printish Customer',
        'emailAddress': user.email ?? '',
        'role': 'customer',
      });

      userDocument = await userReference.get();
    }

    if (!mounted) return;

    if (!userDocument.exists) {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User profile not found. Please contact support.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    String? role = userDocument.data()?['role'];

    if (role == 'customer') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else if (role == 'admin') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AdminScreen()),
      );
    } else {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid account role. Please contact support.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Checks login information and directs the user based on their role.
  Future<void> validateLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      UserCredential credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text,
          );

      await navigateBasedOnRole(credential.user!);
    } on FirebaseAuthException catch (e) {
      String message = 'Login failed. Please try again.';

      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        message = 'No account found with those login details.';
      } else if (e.code == 'wrong-password') {
        message = 'Incorrect password.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address.';
      } else if (e.code == 'too-many-requests') {
        message = 'Too many attempts. Please try again later.';
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong while logging in.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Checks whether the current Google account already has a password.
  bool hasPasswordProvider(User user) {
    return user.providerData.any(
      (provider) => provider.providerId == 'password',
    );
  }

  // Offers users the option to add a password to their Google account.
  Future<void> setupPasswordForGoogleUser(User user) async {
    if (hasPasswordProvider(user)) {
      return;
    }

    final TextEditingController newPasswordController = TextEditingController();
    final TextEditingController confirmPasswordController =
        TextEditingController();

    final passwordFormKey = GlobalKey<FormState>();

    bool shouldSetPassword = false;

    try {
      shouldSetPassword =
          await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (dialogContext) {
              return AlertDialog(
                title: const Text('Create a Password'),
                content: Form(
                  key: passwordFormKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'You can also log in to Printish using your email '
                        'and password. Create a password now?',
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: newPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'New Password',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a password.';
                          }

                          if (value.length < 6) {
                            return 'Password must be at least 6 characters.';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: confirmPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Confirm Password',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password.';
                          }

                          if (value != newPasswordController.text) {
                            return 'Passwords do not match.';
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext, false);
                    },
                    child: const Text('Not Now'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF5C542),
                      foregroundColor: const Color(0xFF242424),
                    ),
                    onPressed: () {
                      if (passwordFormKey.currentState!.validate()) {
                        Navigator.pop(dialogContext, true);
                      }
                    },
                    child: const Text('Set Password'),
                  ),
                ],
              );
            },
          ) ??
          false;

      if (shouldSetPassword) {
        try {
          // Links email/password to the existing Google Firebase account.
          final credential = EmailAuthProvider.credential(
            email: user.email!,
            password: newPasswordController.text,
          );

          await user.linkWithCredential(credential);

          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Password created successfully. You can now use either login method.',
              ),
              backgroundColor: Colors.green,
            ),
          );
        } on FirebaseAuthException catch (e) {
          String message = 'Unable to create your password. Please try again.';

          if (e.code == 'provider-already-linked') {
            message = 'This account already has a password linked.';
          } else if (e.code == 'email-already-in-use' ||
              e.code == 'credential-already-in-use') {
            message = 'This email or password credential is already linked to another account.';
          } else if (e.code == 'requires-recent-login') {
            message = 'Please sign in with Google again and try once more.';
          }

          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message), backgroundColor: Colors.red),
          );
        }
      }
    } finally {
      newPasswordController.dispose();
      confirmPasswordController.dispose();
    }
  }

  // Signs in using a Google account and Firebase Authentication.
  Future<void> signInWithGoogle() async {
    setState(() {
      isGoogleLoading = true;
    });

    try {
      // Initializes Google Sign-In only once.
      googleInitialization ??= GoogleSignIn.instance.initialize();
      await googleInitialization;

      // Opens the Google account selection screen.
      final GoogleSignInAccount googleUser = await GoogleSignIn.instance
          .authenticate();

      // Gets the Google authentication token.
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      if (googleAuth.idToken == null) {
        throw Exception('Google did not return an authentication token.');
      }

      // Creates a Firebase credential using the Google ID token.
      final OAuthCredential googleCredential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // Signs the user into Firebase.
      UserCredential credential = await FirebaseAuth.instance
          .signInWithCredential(googleCredential);

      User user = credential.user!;

      // Offers password setup if this account does not have a password.
      await setupPasswordForGoogleUser(user);

      // Creates a customer profile if needed and routes the user.
      if (!mounted) return;

      await navigateBasedOnRole(user, createCustomerProfile: true);
    } on FirebaseAuthException catch (e) {
      String message = 'Google sign-in failed. Please try again.';

      if (e.code == 'account-exists-with-different-credential') {
        message =
            'An account already exists with this email. '
            'Please use your original login method.';
      } else if (e.code == 'network-request-failed') {
        message = 'Please check your internet connection.';
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to sign in with Google. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isGoogleLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Welcome Back!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF242424),
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Log in to your Printish account.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.grey),
                  ),

                  const SizedBox(height: 36),

                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email address.';
                      }

                      if (!isValidEmail(value.trim())) {
                        return 'Please enter a valid email address.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 24),

                  ElevatedButton(
                    onPressed: validateLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF5C542),
                      foregroundColor: const Color(0xFF242424),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Log In',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('OR', style: TextStyle(color: Colors.grey)),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),

                  const SizedBox(height: 20),

                  OutlinedButton(
                    onPressed: isGoogleLoading ? null : signInWithGoogle,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF242424),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      side: const BorderSide(color: Color(0xFFCCCCCC)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: isGoogleLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF242424),
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'G',
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF4285F4),
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Continue with Google',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),

                  const SizedBox(height: 16),

                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CreateAccountScreen(),
                        ),
                      );
                    },
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF242424),
                        ),
                        children: [
                          TextSpan(text: "Don't have an account? "),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Create Account',
                                  style: TextStyle(
                                    color: Color(0xFFB58A00),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 3),
                                SizedBox(
                                  width: 94,
                                  child: Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: Color(0xFFB58A00),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
