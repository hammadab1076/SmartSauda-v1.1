// dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRemoteDataSource(this._auth, this._firestore);

  Future<UserModel> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final doc = await _firestore.collection('users').doc(cred.user!.uid).get();

      if (!doc.exists) {
        throw Exception('User profile not found in Firestore');
      }

      return UserModel.fromMap(doc.data()!, cred.user!.uid);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } on FirebaseException catch (e) {
      throw Exception(e.message ?? 'Firebase Error: ${e.code}');
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  Future<UserModel> signup(String name, String email, String password, String role) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = UserModel(
        id: cred.user!.uid,
        name: name,
        email: email,
        role: role,
      );

      await _firestore.collection('users').doc(user.id).set(user.toMap());

      return user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } on FirebaseException catch (e) {
      throw Exception(e.message ?? 'Firebase Error: ${e.code}');
    } catch (e) {
      throw Exception('Signup failed: ${e.toString()}');
    }
  }

  Future<void> updateProfile(String name, String phone) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) throw Exception('No user logged in');

      await _firestore.collection('users').doc(currentUser.uid).update({
        'name': name,
        'phone': phone, // Assuming 'phone' field exists or will be created
      });
    } on FirebaseException catch (e) {
      throw Exception(e.message ?? 'Update failed');
    } catch (e) {
      throw Exception('Update failed: ${e.toString()}');
    }
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('No user logged in');

      final email = user.email!;
      final credential = EmailAuthProvider.credential(email: email, password: currentPassword);

      // Re-authenticate user
      await user.reauthenticateWithCredential(credential);

      // Update password
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Password change failed: ${e.toString()}');
    }
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return null;

      final doc = await _firestore.collection('users').doc(currentUser.uid).get();
      if (!doc.exists) return null;

      return UserModel.fromMap(doc.data()!, currentUser.uid);
    } catch (e) {
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Exception _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return Exception('user-not-found');
      case 'wrong-password':
        return Exception('wrong-password');
      case 'email-already-in-use':
        return Exception('email-already-in-use');
      case 'weak-password':
        return Exception('weak-password');
      case 'invalid-email':
        return Exception('invalid-email');
      case 'network-request-failed':
        return Exception('network');
      default:
        return Exception(e.message ?? 'Unknown error occurred');
    }
  }
}
