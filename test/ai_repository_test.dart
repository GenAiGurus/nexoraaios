import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import '../lib/repositories/ai_repository.dart';
import '../lib/services/azure_ai_service.dart';

class FakeAzureAIService extends AzureAIService {
  @override
  Future<String> generateResponse({
    required List<Map<String, String>> history,
    required String prompt,
    required String persona,
    required String lifeModeContext,
  }) async => 'fake-reply';
}

void main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  group('AIRepositoryImpl auth checks', () {
    test('null current user throws unauthenticated', () async {
      final mockAuth = MockFirebaseAuth(signedIn: false);
      final repo = AIRepositoryImpl(auth: mockAuth);
      expect(
        () => repo.sendMessageToAI(
          message: 'hi',
          botPersona: 'Nova',
          activeLifeMode: 'test',
          history: [],
          userId: 'uid123',
          conversationId: 'conv1',
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('anonymous user throws unauthenticated', () async {
      final mockUser = MockUser(isAnonymous: true, uid: 'anon');
      final mockAuth = MockFirebaseAuth(signedIn: true, mockUser: mockUser);
      final repo = AIRepositoryImpl(auth: mockAuth);
      expect(
        () => repo.sendMessageToAI(
          message: 'hi',
          botPersona: 'Nova',
          activeLifeMode: 'test',
          history: [],
          userId: 'anon',
          conversationId: 'conv1',
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('mismatched userId throws unauthenticated', () async {
      final mockUser = MockUser(isAnonymous: false, uid: 'uid123');
      final mockAuth = MockFirebaseAuth(signedIn: true, mockUser: mockUser);
      final repo = AIRepositoryImpl(auth: mockAuth);
      expect(
        () => repo.sendMessageToAI(
          message: 'hi',
          botPersona: 'Nova',
          activeLifeMode: 'test',
          history: [],
          userId: 'differentUid',
          conversationId: 'conv1',
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('valid authenticated user proceeds', () async {
      final mockUser = MockUser(isAnonymous: false, uid: 'uid123');
      final mockAuth = MockFirebaseAuth(signedIn: true, mockUser: mockUser);
      final repo = AIRepositoryImpl(auth: mockAuth, azureService: FakeAzureAIService());
      final reply = await repo.sendMessageToAI(
        message: 'hi',
        botPersona: 'Nova',
        activeLifeMode: 'test',
        history: [],
        userId: 'uid123',
        conversationId: 'conv1',
      );
      expect(reply, 'fake-reply');
    });
  });
}
