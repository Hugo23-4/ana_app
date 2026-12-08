import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/core/services/voice_recognition_service.dart';
import 'package:ana_app/core/services/speech_text_sanitizer.dart';
import 'package:ana_app/core/widgets/voice_wave_widget.dart';

void main() {
  group('VoiceRecognitionService', () {
    test('initial state has safe defaults and reactive notifiers', () {
      final service = VoiceRecognitionService();
      expect(service.isInitialized, isFalse);
      expect(service.isAvailable, isFalse);
      expect(service.isListening, isFalse);
      expect(service.selectedLocaleId, 'es_ES');
      expect(service.state, VoiceRecognitionState.idle);
      expect(service.soundLevel, 0.0);
      expect(service.transcript, '');
    });

    test('initialize handles unavailable environment gracefully without crashing', () async {
      final service = VoiceRecognitionService();
      String? reportedError;
      final ready = await service.initialize(
        onError: (err) => reportedError = err,
      );

      expect(service.isInitialized, isTrue);
      expect(ready, isFalse);
      expect(service.isAvailable, isFalse);
      expect(service.isListening, isFalse);
      if (reportedError != null) {
        expect(reportedError, isNotEmpty);
      }
    });

    test('startListening returns false when not available', () async {
      final service = VoiceRecognitionService();
      final started = await service.startListening(
        mode: VoiceRecognitionMode.command,
        onResult: (words, isFinal) {},
      );

      expect(started, isFalse);
      expect(service.isListening, isFalse);
    });

    test('stopListening and cancelListening are safe when idle', () async {
      final service = VoiceRecognitionService();
      await expectLater(service.stopListening(), completes);
      await expectLater(service.cancelListening(), completes);
    });
  });

  group('SpeechTextSanitizer Tests', () {
    test('sanitizeCommand strips wake words and prefixes', () {
      expect(
        SpeechTextSanitizer.sanitizeCommand('Ana, recuérdame llamar al médico'),
        'Recuérdame llamar al médico',
      );
      expect(
        SpeechTextSanitizer.sanitizeCommand('Oye Ana comprar dos cartones de leche'),
        'Comprar dos cartones de leche',
      );
      expect(
        SpeechTextSanitizer.sanitizeCommand('Hola Ana por favor organiza mi semana'),
        'Organiza mi semana',
      );
      expect(
        SpeechTextSanitizer.sanitizeCommand('eh... mmm... comprar pan'),
        'Comprar pan',
      );
      expect(
        SpeechTextSanitizer.sanitizeCommand(''),
        '',
      );
    });

    test('sanitizeDictation expands spoken punctuation and fixes spacing', () {
      final input = 'hoy me siento tranquilo coma aunque algo cansado punto y seguido mañana descansaré punto';
      final output = SpeechTextSanitizer.sanitizeDictation(input);
      expect(output.contains(','), isTrue);
      expect(output.contains('.'), isTrue);
      expect(output, startsWith('Hoy'));

      final multiLine = 'primer párrafo punto y aparte segundo párrafo';
      final multiOutput = SpeechTextSanitizer.sanitizeDictation(multiLine);
      expect(multiOutput.contains('\n\n'), isTrue);
    });

    test('isAffirmative detects user agreement correctly', () {
      expect(SpeechTextSanitizer.isAffirmative('sí'), isTrue);
      expect(SpeechTextSanitizer.isAffirmative('si'), isTrue);
      expect(SpeechTextSanitizer.isAffirmative('confirmo'), isTrue);
      expect(SpeechTextSanitizer.isAffirmative('guardar'), isTrue);
      expect(SpeechTextSanitizer.isAffirmative('añadir'), isTrue);
      expect(SpeechTextSanitizer.isAffirmative('vale'), isTrue);
      expect(SpeechTextSanitizer.isAffirmative('adelante'), isTrue);
      expect(SpeechTextSanitizer.isAffirmative('ok'), isTrue);
      expect(SpeechTextSanitizer.isAffirmative('no'), isFalse);
      expect(SpeechTextSanitizer.isAffirmative('otra cosa'), isFalse);
    });

    test('isNegative detects user cancellation correctly', () {
      expect(SpeechTextSanitizer.isNegative('no'), isTrue);
      expect(SpeechTextSanitizer.isNegative('cancela'), isTrue);
      expect(SpeechTextSanitizer.isNegative('cancelar'), isTrue);
      expect(SpeechTextSanitizer.isNegative('descartar'), isTrue);
      expect(SpeechTextSanitizer.isNegative('olvídalo'), isTrue);
      expect(SpeechTextSanitizer.isNegative('sí'), isFalse);
    });
  });

  group('VoiceWaveWidget UI Tests', () {
    testWidgets('VoiceWaveBars renders 5 bars with reactive sound level', (tester) async {
      final levelNotifier = ValueNotifier<double>(0.5);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceWaveBars(
              soundLevel: levelNotifier,
              color: Colors.indigo,
            ),
          ),
        ),
      );

      expect(find.byType(VoiceWaveBars), findsOneWidget);
      expect(find.byType(AnimatedContainer), findsNWidgets(5));

      levelNotifier.value = 1.0;
      await tester.pumpAndSettle();
    });

    testWidgets('VoiceWaveRipples renders child and ripple circles when active', (tester) async {
      final levelNotifier = ValueNotifier<double>(0.7);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VoiceWaveRipples(
              soundLevel: levelNotifier,
              isListening: true,
              rippleColor: Colors.redAccent,
              child: const Icon(Icons.mic),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.mic), findsOneWidget);
      expect(find.byType(AnimatedContainer), findsNWidgets(2));
    });
  });
}
