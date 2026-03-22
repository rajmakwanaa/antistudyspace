import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/firebase_service.dart';
import '../../../models/template_model.dart';
import '../repositories/template_repository.dart';

final templateRepositoryProvider = Provider<TemplateRepository>((ref) {
  return TemplateRepository();
});

final templatesProvider = StreamProvider<List<TemplateModel>>((ref) {
  final uid = FirebaseService.instance.currentUid;
  if (uid == null) return Stream.value([]);
  return ref.read(templateRepositoryProvider).templatesStream(uid);
});
