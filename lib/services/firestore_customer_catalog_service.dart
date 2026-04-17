import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/customer_cart.dart';
import '../models/customer_catalog.dart';
import 'customer_catalog_service.dart';
import 'firestore_schema.dart';
import 'firestore_service_utils.dart';

class FirestoreCustomerCatalogService implements CustomerCatalogService {
  FirestoreCustomerCatalogService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _productsCollection =>
      _firestore.collection(FirestoreSchema.farmerListings);

  @override
  Future<List<CustomerCatalogCategory>> fetchCategories() async {
    final List<CustomerProduct> products = await fetchProducts();
    final Set<CustomerCatalogCategory> present = <CustomerCatalogCategory>{
      CustomerCatalogCategory.allItems,
      ...products.map((CustomerProduct item) => item.category),
    };

    return CustomerCatalogCategory.values
        .where((CustomerCatalogCategory item) => present.contains(item))
        .toList(growable: false);
  }

  @override
  Future<List<CustomerProduct>> fetchProducts() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
        await _productsCollection.get();

    return snapshot.docs
        .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
          final Map<String, dynamic> data = doc.data();
          final bool isAvailable =
              FirestoreServiceUtils.asBool(data['isAvailable']) ?? true;
          if (!isAvailable) {
            return null;
          }
          return _productFromMap(<String, dynamic>{'id': doc.id, ...data});
        })
        .whereType<CustomerProduct>()
        .toList(growable: false);
  }

  @override
  Future<void> addToCart(String productId) async {
    final String uid = FirestoreServiceUtils.currentUid;

    final Map<String, dynamic> productData = await _loadProductMap(productId);
    final CustomerProduct product = _productFromMap(productData);
    final DocumentReference<Map<String, dynamic>> cartRef = _firestore
      .collection(FirestoreSchema.carts)
        .doc(uid);
    final DocumentReference<Map<String, dynamic>> itemRef = cartRef
      .collection(FirestoreSubcollections.items)
        .doc(product.id);

    await _firestore.runTransaction((Transaction transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> itemSnapshot =
          await transaction.get(itemRef);
      final int currentQuantity = itemSnapshot.exists
          ? FirestoreServiceUtils.asInt(itemSnapshot.data()?['quantity']) ?? 0
          : 0;

      transaction.set(itemRef, <String, dynamic>{
        'id': product.id,
        'name': product.name,
        'seller': FirestoreServiceUtils.asString(productData['ownerUid']) ?? 
                  FirestoreServiceUtils.asString(productData['seller']) ?? '',
        'location':
            FirestoreServiceUtils.asString(productData['location']) ?? '',
        'imageUrl': product.imageUrl,
        'unitPrice': product.pricePerUnit,
        'quantity': currentQuantity + 1,
        'unitLabel': product.unitLabel,
        FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      transaction.set(cartRef, <String, dynamic>{
        FirestoreFields.deliveryMethod: DeliveryMethod.homeDelivery.name,
        FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  Future<Map<String, dynamic>> _loadProductMap(String productId) async {
    final DocumentSnapshot<Map<String, dynamic>> direct =
        await _productsCollection.doc(productId).get();
    if (direct.exists && direct.data() != null) {
      return <String, dynamic>{
        'id': direct.id,
        ...direct.data()!,
      };
    }

    final QuerySnapshot<Map<String, dynamic>> byField =
        await _productsCollection
            .where('id', isEqualTo: productId)
            .limit(1)
            .get();
    if (byField.docs.isNotEmpty) {
      final QueryDocumentSnapshot<Map<String, dynamic>> doc =
          byField.docs.first;
      return <String, dynamic>{'id': doc.id, ...doc.data()};
    }

    throw StateError('Product not found.');
  }

  CustomerProduct _productFromMap(Map<String, dynamic> map) {
    final String name = FirestoreServiceUtils.asString(map['cropName']) ?? 
                          FirestoreServiceUtils.asString(map['name']) ?? '';
    final CustomerCatalogCategory category = FirestoreServiceUtils.enumByName(
      CustomerCatalogCategory.values,
      map['category'],
      fallback: CustomerCatalogCategory.allItems,
    );

    return CustomerProduct(
      id:
          FirestoreServiceUtils.asString(map['id']) ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      subtitle:
          FirestoreServiceUtils.asString(map['description']) ??
          FirestoreServiceUtils.asString(map['subtitle']) ??
          '',
      pricePerUnit:
          FirestoreServiceUtils.asDouble(map['pricePerKg']) ??
          FirestoreServiceUtils.asDouble(map['pricePerUnit']) ??
          0,
      unitLabel:
          FirestoreServiceUtils.asString(map['unit']) ?? 'kg',
      imageUrl: FirestoreServiceUtils.asString(map['imageUrl']) ?? '',
      category: category,
      badge: FirestoreServiceUtils.asString(map['badge']),
    );
  }
}
