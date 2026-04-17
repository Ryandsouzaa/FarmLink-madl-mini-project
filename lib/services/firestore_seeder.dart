import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'firestore_schema.dart';
import 'firestore_service_utils.dart';

class FirestoreSeeder {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<void> checkAndSeedData() async {
    // Check if we already have categories, if not, seed data
    final snapshot = await _db.collection(FirestoreSchema.products).limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      // Products seeded. Now check if the current farmer needs seeded data.
      final uid = FirestoreServiceUtils.currentUid;
      if (uid != 'guest-user') {
        await _seedCurrentFarmerData(uid);
      }
      return;
    }

    debugPrint('Seeding Firestore Database...');
    await _seedFarmersAndProducts();
    final uid = FirestoreServiceUtils.currentUid;
    if (uid != 'guest-user') {
      await _seedCurrentFarmerData(uid);
    }
    debugPrint('Seeding Complete.');
  }

  static Future<void> _seedCurrentFarmerData(String uid) async {
    final listingsSnap = await _db.collection(FirestoreSchema.farmerListings)
        .where(FirestoreFields.ownerUid, isEqualTo: uid)
        .limit(1)
        .get();

    if (listingsSnap.docs.isNotEmpty) {
      return; // Already populated for this user
    }

    debugPrint('Populating dummy data for current farmer $uid');
    final batch = _db.batch();

    // 1. Seed farmer wallet
    final walletRef = _db.collection(FirestoreSchema.farmerWallet).doc(uid);
    batch.set(walletRef, {
      'totalEarnings': 15500.0,
      'availableBalance': 8200.0,
      'pendingClearance': 7300.0,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // 2. Seed farmer orders
    final order1Ref = _db.collection(FirestoreSchema.farmerOrders).doc(uid).collection('orders').doc('ORD-1001');
    batch.set(order1Ref, {
      'orderNumber': 'ORD-1001',
      'customerName': 'Alice Smith',
      'totalAmount': 1200.0,
      FirestoreFields.status: 'pending',
      'paymentStatus': 'paid',
      FirestoreFields.createdAt: FieldValue.serverTimestamp(),
    });

    final order2Ref = _db.collection(FirestoreSchema.farmerOrders).doc(uid).collection('orders').doc('ORD-1002');
    batch.set(order2Ref, {
      'orderNumber': 'ORD-1002',
      'customerName': 'Bob Johnson',
      'totalAmount': 3400.0,
      FirestoreFields.status: 'shipped',
      'paymentStatus': 'paid',
      FirestoreFields.createdAt: FieldValue.serverTimestamp(),
    });

    // 3. Seed some dummy listings
    final list1Id = 'list-1-$uid';
    final listing1Ref = _db.collection(FirestoreSchema.farmerListings).doc(list1Id);
    batch.set(listing1Ref, {
      FirestoreFields.ownerUid: uid,
      'cropName': 'Organic Potatoes',
      'category': 'vegetables',
      'description': 'Freshly harvested large potatoes.',
      'location': 'Farm A',
      'quantityKg': 100,
      'pricePerKg': 40.0,
      'imageUrl': 'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=500&auto=format&fit=crop&q=60',
      'isAvailable': true,
      FirestoreFields.createdAt: FieldValue.serverTimestamp(),
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    });

    final list2Id = 'list-2-$uid';
    final listing2Ref = _db.collection(FirestoreSchema.farmerListings).doc(list2Id);
    batch.set(listing2Ref, {
      FirestoreFields.ownerUid: uid,
      'cropName': 'Sweet Mangoes',
      'category': 'fruits',
      'description': 'Juicy and ripe red mangoes.',
      'location': 'Farm B',
      'quantityKg': 50,
      'pricePerKg': 120.0,
      'imageUrl': 'https://images.unsplash.com/photo-1553279768-865429fd00a8?w=500&auto=format&fit=crop&q=60',
      'isAvailable': true,
      FirestoreFields.createdAt: FieldValue.serverTimestamp(),
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    });

    await batch.commit();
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
