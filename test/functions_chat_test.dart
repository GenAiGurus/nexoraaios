import 'dart:io';
import 'package:test/test.dart';

void main() {
  test('functions chat rejects anonymous token', () async {
    // Node code to invoke the function with anonymous auth
    const nodeCode = r'''
      const { chat } = require('../functions/index.js');
      (async () => {
        try {
          await chat({ auth: { token: { firebase: { sign_in_provider: "anonymous" } } }, data: { messages: [{role: 'user', content: 'hi'}], persona: 'Nova', lifeModeContext: 'test' } });
          console.log('unexpected success');
          process.exit(1);
        } catch (e) {
          // Expected HttpsError
          console.log('caught error');
          process.exit(0);
        }
      })();
    ''';
    final result = await Process.run('node', ['-e', nodeCode]);
    expect(result.exitCode, equals(0), reason: 'Function should reject anonymous token');
  });
}
