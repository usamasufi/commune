// ignore_for_file: use_build_context_synchronously

import 'package:commune/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthController extends GetxController {
  TextEditingController numberController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController nameController = TextEditingController();

  RxString numberError = "".obs;
  RxString emailError = "".obs;
  RxString passwordError = "".obs;
  RxString nameError = "".obs;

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

  void validateFields() {
    // Name Validation
    if (nameController.text.isEmpty) {
      nameError.value = "Name is required";
    } else {
      nameError.value = "";
    }

    // Phone number validation
    if (numberController.text.isEmpty) {
      numberError.value = "Phone number is required";
    } else if (numberController.text.length < 11) {
      numberError.value = "Phone number must be 11 digits";
    } else {
      numberError.value = "";
    }

    // Email validation
    if (emailController.text.isEmpty) {
      emailError.value = "Email is required";
    } else if (!RegExp(
      r"^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$",
    ).hasMatch(emailController.text)) {
      emailError.value = "Enter a valid email";
    } else {
      emailError.value = "";
    }

    // Password validation
    if (passwordController.text.isEmpty) {
      passwordError.value = "Password is required";
    } else if (!RegExp(
      r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d!@#$%^&*()_+=-]{8,}$',
    ).hasMatch(passwordController.text)) {
      passwordError.value = "Password must contain letters and numbers";
    } else {
      passwordError.value = "";
    }
  }

  @override
  void onInit() {
    super.onInit();

    nameController.addListener(() {
      if (nameController.text.length >= 4) {
        nameError.value == "";
      }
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
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final phone = numberController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty || phone.isEmpty) {
      context.showSnackBar("All fields are required");
      return;
    }

    try {
      // 🔍 1️⃣ Check if phone already exists in Firestore
      final existingUser = await _firestore
          .collection("users")
          .where("phone", isEqualTo: phone)
          .get();

      if (existingUser.docs.isNotEmpty) {
        context.showSnackBar(
          "❌ This phone number is already registered. Use a different number.",
        );
        return;
      }
      // Create Firebase user
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      final uid = userCredential.user!.uid;
      final user = userCredential.user;
      if (user != null) {
        // Send email verification
        await user.sendEmailVerification();
        // Save extra info in Firestore
        await _firestore.collection("users").doc(uid).set({
          "name": name,
          "email": email,
          "phone": phone,
          "createdAt": FieldValue.serverTimestamp(),
          "isEmailVerified": false,
        }, SetOptions(merge: true));
      }
      Navigator.pushNamedAndRemoveUntil(
        context,
        "/varification",
        (route) => false,
      );
      clearFields();

      context.showSnackBar("✔️ Varification Email sent");
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Something went wrong';
      if (e.code == "email-already-in-use") {
        errorMessage = 'Email already exists. Please use another email.';
      } else if (e.code == "invalid-email") {
        errorMessage = 'Invalid email.';
      } else if (e.code == "weak-password") {
        errorMessage = "Use a strong password";
      } else {
        errorMessage = e.message ?? errorMessage;
      }
      context.showSnackBar("❌ $errorMessage");
    } catch (e) {
      context.showSnackBar("Error ${e.toString()}");
    }
  }

  /// ========================    Login    ========================

  TextEditingController loginEmailController = TextEditingController();
  TextEditingController loginPassController = TextEditingController();

  RxString loginEmailError = "".obs;
  RxString loginPassError = "".obs;

  void clearLoginFields() {
    loginEmailController.clear();
    loginPassController.clear();
  }

  RxBool loginObsure = true.obs;
  void toggleLoginObscure() {
    loginObsure.value = !loginObsure.value;
  }

  void loginValidations() {
    if (loginEmailController.text.isEmpty) {
      loginEmailError.value = "Email is required";
    }
    if (loginEmailController.text == '@' ||
        loginEmailController.text == '@gmail.com') {
      loginEmailError.value = "Enter a valid email address";
    } else {
      loginEmailError.value = "";
    }

    if (loginPassController.text.isEmpty) {
      loginPassError.value = "Password is required";
    } else {
      loginPassError.value = "";
    }
  }

  Future<UserCredential?> loginUserWithEmailPassword(
    BuildContext context,
  ) async {
    try {
      final userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: loginEmailController.text.trim(),
            password: loginPassController.text.trim(),
          );

      // ✅ Check email verification
      final user = userCredential.user;
      if (user != null && !user.emailVerified) {
        context.showSnackBar("Please verify your email before logging in.");
        await FirebaseAuth.instance.signOut();
        return null;
      }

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
        default:
          errorMessage = "Login failed. Please try again.";
      }

      context.showSnackBar("❌ $errorMessage");
      return null;
    } catch (e) {
      context.showSnackBar("❌ Unexpected error: ${e.toString()}");
      return null;
    }
  }
}
