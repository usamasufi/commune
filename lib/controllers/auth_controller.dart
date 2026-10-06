import 'package:commune/controllers/presence_controller.dart';
import 'package:commune/routes/app_routes.dart';
import 'package:commune/utils/phone_utils.dart';
import 'package:commune/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:commune/api/firebase_api.dart';
import 'package:commune/controllers/chat_controller.dart';

class _PhoneTakenException implements Exception {
  const _PhoneTakenException();
}

class AuthController extends GetxController {
  TextEditingController numberController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController nameController = TextEditingController();

  RxString numberError = "".obs;
  RxString emailError = "".obs;
  RxString passwordError = "".obs;
  RxString nameError = "".obs;
  final _emailRegex = RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w]{2,4}$');
  final _passwordRegex = RegExp(r'^(?=.*[A-Za-z])(?=.*\d).{8,}$');

  void clearFields() {
    nameController.clear();
    numberController.clear();
    // emailController.clear();
    passwordController.clear();
  }

  RxBool obsure = true.obs;
  void toggleObscure() {
    obsure.value = !obsure.value;
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final RxBool isLoading = false.obs;

  @override
  void onClose() {
    nameController.dispose();
    numberController.dispose();
    emailController.dispose();
    passwordController.dispose();
    loginEmailController.dispose();
    loginPassController.dispose();
    super.onClose();
  }

  bool validateFields() {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    nameError.value = name.isEmpty ? 'Name is required' : '';
    numberError.value = numberController.text.isEmpty
        ? 'Phone number is required'
        : PhoneUtils.normalize(numberController.text).isEmpty
        ? 'Enter a valid number, e.g. 0302 0888268'
        : '';
    emailError.value = email.isEmpty
        ? 'Email is required'
        : _emailRegex.hasMatch(email)
        ? ''
        : 'Enter a valid email';
    passwordError.value = password.isEmpty
        ? 'Password is required'
        : _passwordRegex.hasMatch(password)
        ? ''
        : 'At least 8 characters, with letters and numbers';

    return [
      nameError,
      numberError,
      emailError,
      passwordError,
    ].every((e) => e.value.isEmpty);
  }

  @override
  void onInit() {
    super.onInit();

    nameController.addListener(() {
      if (nameController.text.trim().isNotEmpty) nameError.value = '';
    });

    numberController.addListener(() {
      if (numberController.text.length == 13) {
        numberError.value = "";
      }
    });

    emailController.addListener(() {
      if (RegExp(
        r"^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$",
      ).hasMatch(emailController.text)) {
        emailError.value = "";
      }
    });

    passwordController.addListener(() {
      if (RegExp(
        r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d!@#$%^&*()_+=-]{8,}$',
      ).hasMatch(passwordController.text)) {
        passwordError.value = "";
      }
    });

    /// For Login
    // ✅ Realtime error clearing
    loginEmailController.addListener(() {
      final email = loginEmailController.text.trim();
      if (email.isEmpty) {
        loginEmailError.value = "Email is required";
      } else if (!RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$").hasMatch(email)) {
        loginEmailError.value = "Enter a valid email";
      } else {
        loginEmailError.value = "";
      }
    });
    loginPassController.addListener(() {
      final pass = loginPassController.text.trim();
      if (pass.isEmpty) {
        loginPassError.value = "Password is required";
      } else if (pass.length < 8) {
        loginPassError.value = "Password must be at least 8 characters";
      } else {
        loginPassError.value = "";
      }
    });
  }

  // Register user with email and password
  Future<void> registerUser(BuildContext context) async {
    if (isLoading.value || !validateFields()) return;

    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final phoneInput = numberController.text.trim();
    final phone = PhoneUtils.normalize(phoneInput);

    isLoading.value = true;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = cred.user!;

      try {
        await _firestore.runTransaction((tx) async {
          final phoneRef = _firestore.collection('phoneNumbers').doc(phone);
          if ((await tx.get(phoneRef)).exists) {
            throw const _PhoneTakenException();
          }
          tx.set(phoneRef, {'uid': user.uid});
          tx.set(_firestore.collection('users').doc(user.uid), {
            'name': name,
            'email': email,
            'phone': phoneInput,
            'phoneNumber': phone, // normalized, used everywhere else
            'createdAt': FieldValue.serverTimestamp(),
            'isEmailVerified': false,
          });
        });
      } catch (_) {
        // Roll back the auth account so the person can simply retry.
        try {
          await user.delete();
        } catch (_) {}
        rethrow;
      }

      try {
        await user.sendEmailVerification();
      } catch (e) {
        debugPrint('sendEmailVerification failed: $e'); // resend is available
      }

      clearFields();
      emailController.clear();
      if (!context.mounted) return;
      context.showSnackBar('✔️ Verification email sent');
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.varification,
        (route) => false,
        arguments: email,
      );
    } on _PhoneTakenException {
      if (context.mounted) {
        context.showSnackBar('❌ This phone number is already registered.');
      }
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      final message = switch (e.code) {
        'email-already-in-use' =>
          'Email already exists. Please use another email.',
        'invalid-email' => 'Invalid email.',
        'weak-password' => 'Use a stronger password.',
        _ => e.message ?? 'Something went wrong',
      };
      context.showSnackBar('❌ $message');
    } catch (e) {
      debugPrint('registerUser error: $e');
      if (context.mounted) context.showSnackBar('❌ Something went wrong');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendVerificationEmail(BuildContext context) async {
    final user = _auth.currentUser;
    if (user == null) {
      context.showSnackBar('Session expired. Please log in again.');
      return;
    }
    try {
      await user.sendEmailVerification();
      if (context.mounted) {
        context.showSnackBar('✔️ Verification email sent again');
      }
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      context.showSnackBar(
        e.code == 'too-many-requests'
            ? 'Please wait a bit before trying again.'
            : '❌ ${e.message ?? 'Something went wrong'}',
      );
    }
  }

  Future<void> _markVerified(User user) async {
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'isEmailVerified': true,
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('_markVerified failed: $e');
    }
  }

  /// "I've verified" button on the verification screen.
  Future<void> checkVerification(BuildContext context) async {
    final user = _auth.currentUser;
    if (user == null) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
      return;
    }
    isLoading.value = true;
    try {
      await user.reload();
      final fresh = _auth.currentUser;
      if (fresh == null || !fresh.emailVerified) {
        if (context.mounted) {
          context.showSnackBar('Email not verified yet. Open the link first.');
        }
        return;
      }
      await fresh.getIdToken(true); // refresh the email_verified claim
      await _markVerified(fresh);
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.home,
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (context.mounted) {
        context.showSnackBar('❌ ${e.message ?? 'Something went wrong'}');
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout(BuildContext context) async {
    // Mark me offline while still signed in. It depends on ChatController, so
    // it is dropped first; the next account then starts fresh.
    if (Get.isRegistered<PresenceController>()) {
      await Get.find<PresenceController>().stop();
      await Get.delete<PresenceController>(force: true);
    }
    await FirebaseApi().clearToken(); // needs auth, so before signOut
    await _auth.signOut();
    // Otherwise the next account would inherit the old number/stream.
    if (Get.isRegistered<ChatController>()) {
      await Get.delete<ChatController>(force: true);
    }
    clearFields();
    clearLoginFields();
    emailController.clear();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  /// ========================    Login    ========================

  TextEditingController loginEmailController = TextEditingController();
  TextEditingController loginPassController = TextEditingController();

  RxString loginEmailError = "".obs;
  RxString loginPassError = "".obs;

  void clearLoginFields() {
    loginEmailController.clear();
    loginPassController.clear();
    // clear() fires the live-validation listeners, which flag empty fields
    // as errors; the form was reset on purpose, so start without errors.
    loginEmailError.value = '';
    loginPassError.value = '';
  }

  RxBool loginObsure = true.obs;
  void toggleLoginObscure() {
    loginObsure.value = !loginObsure.value;
  }

  bool loginValidations() {
    final email = loginEmailController.text.trim();
    final pass = loginPassController.text;

    loginEmailError.value = email.isEmpty
        ? 'Email is required'
        : _emailRegex.hasMatch(email)
        ? ''
        : 'Enter a valid email address';
    loginPassError.value = pass.isEmpty ? 'Password is required' : '';

    return loginEmailError.value.isEmpty && loginPassError.value.isEmpty;
  }

  Future<UserCredential?> loginUserWithEmailPassword(
    BuildContext context,
  ) async {
    if (isLoading.value) return null;
    isLoading.value = true;

    try {
      final userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: loginEmailController.text.trim(),
            password: loginPassController.text.trim(),
          );

      // ✅ Check email verification
      final user = userCredential.user;
      if (user != null && !user.emailVerified && context.mounted) {
        context.showSnackBar("Please verify your email before logging in.");
        await FirebaseAuth.instance.signOut();
        return null;
      }
      if (user != null) await _markVerified(user);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      // ✅ Professional Firebase error handling
      String errorMessage;
      switch (e.code) {
        case 'invalid-email':
          errorMessage = "The email address is not valid.";
          break;
        case 'user-disabled':
          errorMessage = "This account has been disabled.";
          break;
        case 'user-not-found':
          errorMessage = "No user found with this email.";
          break;
        case 'wrong-password':
          errorMessage = "Incorrect password.";
          break;
        case 'too-many-requests':
          errorMessage = "Too many attempts. Try again later.";
          break;
        case 'invalid-credential':
          errorMessage = 'Incorrect email or password.';
          break;
        default:
          errorMessage = "Login failed. Please try again.";
      }

      if (context.mounted) {
        context.showSnackBar("❌ $errorMessage");
      }
      return null;
    } catch (e) {
      if (context.mounted) {
        context.showSnackBar("❌ Unexpected error: ${e.toString()}");
      }
      return null;
    } finally {
      isLoading.value = false;
    }
  }
}
