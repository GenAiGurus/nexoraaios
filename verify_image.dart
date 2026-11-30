// verify_image.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:nexora/lib/repositories/ai_repository.dart';
import 'package:nexora/lib/models/nexora_models.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final repo = AIRepositoryImpl();
  try {
    final url = await repo.generateImage('A futuristic robot', style: 'Cyberpunk Glass');
    print('Generated image URL: $url');
  } catch (e) {
    print('Image generation error: $e');
  }
}
