import 'package:flutter_test/flutter_test.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../lib/services/speech_recognition_service.dart';

/// A minimal fake implementation of [SpeechToText] for unit testing.
class FakeSpeechToText implements SpeechToText {
  bool _initialized = false;
  bool _hasPermission = false;
  bool _listenResult = false;

  void setInitResult(bool result) => _initialized = result;
  void setPermission(bool granted) => _hasPermission = granted;
  void setListenResult(bool result) => _listenResult = result;

  @override
    @override
  Future<bool> initialize({void Function(String status)? onStatus, void Function(SpeechRecognitionError error)? onError}) async {
    _available = _initialized;
    return _initialized;
  }({void Function(String status)? onStatus, void Function(SpeechRecognitionError error)? onError}) async {
    return _initialized;
  }

  @override
  bool get hasPermission => _hasPermission;

  @override
  Future<bool> listen({required void Function(SpeechRecognitionResult result) onResult, bool cancelOnError = false}) async {
    if (_listenResult) {
      onResult(SpeechRecognitionResult(
        recognizedWords: 'test speech',
        finalResult: true,
        recognizedWordsConfidences: [],
        alternates: [],
        error: null,
        status: null,
      ));
    }
    return _listenResult;
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {}

  // Unused members – provide simple stubs.
  @override
  Future<void> setRecognitionLanguage(String language) async {}

  @override
  Future<void> setForceLanguageCode(String language) async {}

  @override
  Future<bool> getSpeechAvailability() async => _initialized;

  @override
  Future<void> setCategory(String category) async {}

  @override
  void changePauseFor(Duration pauseFor) {}

  @override
  SpeechErrorListener? errorListener;

  @override
  SpeechStatusListener? statusListener;

  @override
  SpeechRecognitionError? get lastError => null;

  @override
  bool get hasError => false;

  @override
  bool get hasRecognized => false;

  @override
  String get lastRecognizedWords => '';

  @override
  double get lastSoundLevel => 0.0;

  @override
  String get lastStatus => '';

  @override
  SpeechPhraseAggregator? unexpectedPhraseAggregator;

  @override
  Future<LocaleName?> systemLocale() async => null;

  @override
  Future<List<LocaleName>> locales() async => [];

  @override
  bool get isAvailable => _initialized && _available;

  @override
  bool get isListening => false;

  @override
  bool get isNotListening => !isListening;

  // Internal flag for availability (mirrors service behavior).
  bool _available = false;

  // Constructor required by the package.
  FakeSpeechToText({Object? platform});
}

void main() {
  group('SpeechRecognitionService', () {
    test('returns false on unsupported platform', () async {
      final service = SpeechRecognitionService(
        speech: FakeSpeechToText(),
        platformCheck: () => false,
      );
      final result = await service.initialize();
      expect(result, isFalse);
      expect(service.isAvailable, isFalse);
    });

    test('initialises and reports permission correctly', () async {
      final fake = FakeSpeechToText();
      fake.setInitResult(true);
      fake.setPermission(true);
      final service = SpeechRecognitionService(
        speech: fake,
        platformCheck: () => true,
      );
      final init = await service.initialize();
      expect(init, isTrue);
      expect(service.isAvailable, isTrue);
      expect(service.hasPermission, isTrue);
    });

    test('startListening respects permission', () async {
      final fake = FakeSpeechToText();
      fake.setInitResult(true);
      fake.setPermission(false);
      final service = SpeechRecognitionService(
        speech: fake,
        platformCheck: () => true,
      );
      await service.initialize();
      final started = await service.startListening((_) {});
      expect(started, isFalse);
    });
  });
}

import 'package:speech_to_text/speech_to_text.dart';
import '../../lib/services/speech_recognition_service.dart';

/// A minimal fake implementation of [SpeechToText] for unit testing.
class FakeSpeechToText implements SpeechToText {
  bool _initialized = false;
  bool _hasPermission = false;
  bool _listenResult = false;

  void setInitResult(bool result) => _initialized = result;
  void setPermission(bool granted) => _hasPermission = granted;
  void setListenResult(bool result) => _listenResult = result;

  @override
    @override
  Future<bool> initialize({void Function(String status)? onStatus, void Function(SpeechRecognitionError error)? onError}) async {
    _available = _initialized;
    return _initialized;
  }({void Function(String status)? onStatus, void Function(SpeechRecognitionError error)? onError}) async {
    return _initialized;
  }

  @override
  bool get hasPermission => _hasPermission;

  @override
  Future<bool> listen({required void Function(SpeechRecognitionResult result) onResult}) async {
    // Simulate a single result if listening succeeds.
    if (_listenResult) {
      onResult(SpeechRecognitionResult(
        recognizedWords: 'test speech',
        finalResult: true,
        recognizedWordsConfidences: [],
        alternates: [],
        error: null,
        status: null,
      ));
    }
    return _listenResult;
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {}

  // The rest of the interface methods are not used in our tests.
  @override
  // ignore: avoid_unused_constructor_parameters
  SpeechToText({Object? platform}) {}

  @override
  Future<void> setRecognitionLanguage(String language) async {}

  @override
  Future<void> setForceLanguageCode(String language) async {}

  @override
  Future<bool> getSpeechAvailability() async => _initialized;

  @override
  Future<void> setCategory(String category) async {}
}

void main() {
  group('SpeechRecognitionService', () {
    test('returns false on unsupported platform', () async {
      final service = SpeechRecognitionService(
        speech: FakeSpeechToText(),
        platformCheck: () => false,
      );
      final result = await service.initialize();
      expect(result, isFalse);
      expect(service.isAvailable, isFalse);
    });

    test('initialises and reports permission correctly', () async {
      final fake = FakeSpeechToText();
      fake.setInitResult(true);
      fake.setPermission(true);
      final service = SpeechRecognitionService(
        speech: fake,
        platformCheck: () => true,
      );
      final init = await service.initialize();
      expect(init, isTrue);
      expect(service.isAvailable, isTrue);
      expect(service.hasPermission, isTrue);
    });

    test('startListening respects permission', () async {
      final fake = FakeSpeechToText();
      fake.setInitResult(true);
      fake.setPermission(false);
      final service = SpeechRecognitionService(
        speech: fake,
        platformCheck: () => true,
      );
      await service.initialize();
      final started = await service.startListening((_) {});
      expect(started, isFalse);
    });
  });
}
