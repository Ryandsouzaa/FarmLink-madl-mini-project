import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/farmer_support.dart';
import 'farmer_support_service.dart';
import 'firestore_schema.dart';
import 'firestore_service_utils.dart';

class FirestoreFarmerSupportService implements FarmerSupportService {
  FirestoreFarmerSupportService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<FarmerSupportData> fetchSupportData() async {
    final DocumentReference<Map<String, dynamic>> configRef = _firestore
        .collection(FirestoreSchema.farmerSupport)
        .doc('config');
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await configRef
        .get();

    if (!snapshot.exists || snapshot.data() == null) {
      // Return default data if config is missing in Firestore
      return const FarmerSupportData(
        heading: 'How can we help?',
        subheading: 'Find answers, connect with experts, and resolve your issues.',
        options: [
          FarmerHelpOption(
            type: FarmerHelpOptionType.faqsGuides,
            title: 'FAQs & Guides',
            description: 'Find answers to common questions',
            actionLabel: 'Browse',
          ),
          FarmerHelpOption(
            type: FarmerHelpOptionType.chatSupport,
            title: 'Chat with us',
            description: 'Talk to an expert (Average wait: 2 mins)',
            actionLabel: 'Start Chat',
          ),
        ],
        quickActions: [
          FarmerQuickAction(type: FarmerQuickActionType.contactSupport, label: 'Call'),
          FarmerQuickAction(type: FarmerQuickActionType.emailSupport, label: 'Email'),
        ],
      );
    }

    final Map<String, dynamic> data = snapshot.data()!;
    final List<FarmerHelpOption> options =
        (data['options'] is List
                ? data['options'] as List<dynamic>
                : <dynamic>[])
            .map((dynamic item) {
              final Map<String, dynamic> map = item is Map<String, dynamic>
                  ? item
                  : <String, dynamic>{};
              return FarmerHelpOption(
                type: FirestoreServiceUtils.enumByName(
                  FarmerHelpOptionType.values,
                  map['type'],
                  fallback: FarmerHelpOptionType.faqsGuides,
                ),
                title: FirestoreServiceUtils.asString(map['title']) ?? '',
                description:
                    FirestoreServiceUtils.asString(map['description']) ?? '',
                actionLabel:
                    FirestoreServiceUtils.asString(map['actionLabel']) ?? '',
              );
            })
            .toList(growable: false);

    final List<FarmerQuickAction> quickActions =
        (data['quickActions'] is List
                ? data['quickActions'] as List<dynamic>
                : <dynamic>[])
            .map((dynamic item) {
              final Map<String, dynamic> map = item is Map<String, dynamic>
                  ? item
                  : <String, dynamic>{};
              return FarmerQuickAction(
                type: FirestoreServiceUtils.enumByName(
                  FarmerQuickActionType.values,
                  map['type'],
                  fallback: FarmerQuickActionType.contactSupport,
                ),
                label: FirestoreServiceUtils.asString(map['label']) ?? '',
              );
            })
            .toList(growable: false);

    return FarmerSupportData(
      heading: FirestoreServiceUtils.asString(data['heading']) ?? '',
      subheading: FirestoreServiceUtils.asString(data['subheading']) ?? '',
      options: options,
      quickActions: quickActions,
    );
  }

  @override
  Future<String> triggerHelpOption(FarmerHelpOptionType type) async {
    final String uid = FirestoreServiceUtils.currentUid;
    await _firestore
        .collection(FirestoreSchema.farmerSupportActions)
        .add(<String, dynamic>{
          FirestoreFields.uid: uid,
          'kind': 'helpOption',
          'type': type.name,
          FirestoreFields.createdAt: FieldValue.serverTimestamp(),
        });

    return switch (type) {
      FarmerHelpOptionType.faqsGuides =>
        'Guides opened. You can now browse FAQs and tutorials.',
      FarmerHelpOptionType.chatSupport =>
        'Support chat request received. Team will connect shortly.',
      FarmerHelpOptionType.reportIssue =>
        'Issue report initiated. Please provide more details in the next step.',
    };
  }

  @override
  Future<String> triggerQuickAction(FarmerQuickActionType type) async {
    final String uid = FirestoreServiceUtils.currentUid;
    await _firestore
        .collection(FirestoreSchema.farmerSupportActions)
        .add(<String, dynamic>{
          FirestoreFields.uid: uid,
          'kind': 'quickAction',
          'type': type.name,
          FirestoreFields.createdAt: FieldValue.serverTimestamp(),
        });

    return switch (type) {
      FarmerQuickActionType.contactSupport =>
        'Support call request has been recorded.',
      FarmerQuickActionType.emailSupport =>
        'Support email request has been recorded.',
    };
  }
}
