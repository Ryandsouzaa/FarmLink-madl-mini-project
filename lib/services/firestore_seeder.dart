import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'firestore_schema.dart';

class FirestoreSeeder {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<void> checkAndSeedData() async {
    // Check if we already have categories, if not, seed data
    final snapshot = await _db.collection(FirestoreSchema.products).limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      return; // Already seeded
    }

    debugPrint('Seeding Firestore Database...');
    await _seedFarmersAndProducts();
    debugPrint('Seeding Complete.');
  }

  static Future<void> _seedFarmersAndProducts() async {
    final products = [
      {
        'id': 'prod-1',
        'name': 'Fresh Tomatoes',
        'subtitle': 'Freshly harvested',
        'pricePerUnit': 280,
        'unitLabel': 'kg',
        'imageUrl': 'https://plus.unsplash.com/premium_photo-1664527306283-df768faba3fa?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NXx8dG9tYXRvZXMlMjBmcmVzaHxlbnwwfHwwfHx8MA%3D%3D',
        'category': 'vegetables',
        'badge': 'Organic',
        'isAvailable': true,
      },
      {
        'id': 'prod-2',
        'name': 'Organic Carrots',
        'subtitle': 'Direct from farms',
        'pricePerUnit': 350,
        'unitLabel': 'kg',
        'imageUrl': 'https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8Q2Fycm90c3xlbnwwfHwwfHx8MA%3D%3D',
        'category': 'vegetables',
        'badge': 'Fresh',
        'isAvailable': true,
      },
      {
         'id': 'prod-3',
         'name': 'Red Apples',
         'subtitle': 'Sweet and crunchy',
         'pricePerUnit': 800,
         'unitLabel': 'kg',
         'imageUrl': 'https://images.unsplash.com/photo-1560806887-1e4cd0b6faa6?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8OHx8YXBwbGVzfGVufDB8fDB8fHww',
         'category': 'fruits',
         'badge': 'Top Seller',
         'isAvailable': true,
      }
    ];

    final batch = _db.batch();

    for (final prod in products) {
      final ref = _db.collection(FirestoreSchema.products).doc(prod['id'] as String);
      batch.set(ref, prod);
    }

    await batch.commit();
  }
}
