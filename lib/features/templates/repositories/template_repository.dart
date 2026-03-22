import 'package:uuid/uuid.dart';
import '../../../core/services/firebase_service.dart';
import '../../../models/template_model.dart';

class TemplateRepository {
  final FirebaseService _firebase = FirebaseService.instance;
  final Uuid _uuid = const Uuid();

  Future<TemplateModel> createTemplate({
    required String uid,
    required String name,
    required int focusDuration,
    required int shortBreakDuration,
    required int longBreakDuration,
    required bool strictMode,
    required String sound,
  }) async {
    final templateId = _uuid.v4();
    final now = DateTime.now();
    final template = TemplateModel(
      templateId: templateId,
      name: name,
      focusDuration: focusDuration,
      shortBreakDuration: shortBreakDuration,
      longBreakDuration: longBreakDuration,
      strictMode: strictMode,
      sound: sound,
      createdAt: now,
      updatedAt: now,
    );
    await _firebase
        .templatesCollection(uid)
        .doc(templateId)
        .set(template.toMap());
    return template;
  }

  Future<void> updateTemplate({
    required String uid,
    required String templateId,
    required Map<String, dynamic> data,
  }) async {
    await _firebase.templatesCollection(uid).doc(templateId).update(data);
  }

  Future<void> deleteTemplate({
    required String uid,
    required String templateId,
  }) async {
    await _firebase.templatesCollection(uid).doc(templateId).delete();
  }

  Stream<List<TemplateModel>> templatesStream(String uid) {
    return _firebase
        .templatesCollection(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TemplateModel.fromMap(doc.data()))
            .toList());
  }

  Future<List<TemplateModel>> getTemplates(String uid) async {
    final snapshot = await _firebase
        .templatesCollection(uid)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => TemplateModel.fromMap(doc.data()))
        .toList();
  }
}
