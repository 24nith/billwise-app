import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

class RealtimeDbService {
  static Future<void> _ensureInitialized() async {
    if (Firebase.apps.isNotEmpty) {
      return;
    }

    await Firebase.initializeApp();
  }

  static Map<String, Object?> buildPayload({
    required String title,
    required double amount,
    required String customerName,
    String status = 'draft',
    DateTime? createdAt,
  }) {
    return {
      'title': title,
      'amount': amount,
      'customerName': customerName,
      'status': status,
      'createdAt': (createdAt ?? DateTime.now()).toUtc().toIso8601String(),
    };
  }

  static Future<String?> saveBill({
    required String title,
    required double amount,
    required String customerName,
    String status = 'draft',
    DateTime? createdAt,
  }) async {
    try {
      await _ensureInitialized();

      final ref = FirebaseDatabase.instance.ref('bills');
      final id = ref.push().key;
      if (id == null) {
        return null;
      }

      await ref.child(id).set(
        buildPayload(
          title: title,
          amount: amount,
          customerName: customerName,
          status: status,
          createdAt: createdAt,
        ),
      );
      return id;
    } catch (error) {
      debugPrint('Firebase save failed: $error');
      return null;
    }
  }
}
