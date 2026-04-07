import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import 'database_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseService _databaseService = DatabaseService();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Register with email and password
  Future<UserModel?> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      // Create user in Firebase Auth
      final UserCredential userCredential = 
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = userCredential.user;
      if (user == null) return null;

      // Update display name
      await user.updateDisplayName(name);

      // Create user model
      final userModel = UserModel(
        userId: user.uid,
        name: name,
        email: email,
        createdAt: DateTime.now(),
      );

      // Save user to Database
      await _databaseService.saveUser(userModel);

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An error occurred during registration. Please try again.';
    }
  }

  // Sign in with email and password
  Future<UserModel?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential userCredential = 
          await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = userCredential.user;
      if (user == null) return null;

      // Get user data from Database
      final userModel = await _databaseService.getUserById(user.uid);

      if (userModel == null) {
        // If user data doesn't exist, create it
        final newUserModel = UserModel(
          userId: user.uid,
          name: user.displayName ?? 'User',
          email: user.email ?? email,
          createdAt: DateTime.now(),
        );
        await _databaseService.saveUser(newUserModel);
        return newUserModel;
      }

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An error occurred during sign in. Please try again.';
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw 'An error occurred during sign out. Please try again.';
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An error occurred. Please try again.';
    }
  }

  // Get user data from Database
  Future<UserModel?> getUserData(String userId) async {
    try {
      return await _databaseService.getUserById(userId);
    } catch (e) {
      throw 'Failed to get user data';
    }
  }

  // Update user profile
  Future<void> updateUserProfile({
    required String userId,
    required String name,
  }) async {
    try {
      await _databaseService.updateUser(userId, {
        'name': name,
      });

      await _auth.currentUser?.updateDisplayName(name);
    } catch (e) {
      throw 'Failed to update profile';
    }
  }

  // Delete account
  Future<void> deleteAccount() async {
    try {
      final userId = currentUserId;
      if (userId == null) return;

      // Delete user document from Database
      await _databaseService.deleteUser(userId);

      // Delete user from Firebase Auth
      await _auth.currentUser?.delete();
    } catch (e) {
      throw 'Failed to delete account. Please try again.';
    }
  }

  // Check if email is already registered
  Future<bool> isEmailRegistered(String email) async {
    try {
      // Try to create a user with a random password to check if email exists
      // This will throw an error if email is already in use
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: 'temporary_password_${DateTime.now().millisecondsSinceEpoch}',
      );
      // If we get here, email was not registered, delete the temp user
      await _auth.currentUser?.delete();
      return false;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This operation is not allowed.';
      case 'invalid-credential':
        return 'Invalid credentials. Please check your email and password.';
      default:
        return 'An error occurred. Please try again.';
    }
  }
}
