import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../domain/entities/action_proposal.dart';
import '../../domain/usecases/parse_assistant_input_usecase.dart';
import '../../domain/usecases/execute_action_proposal_usecase.dart';

class AssistantNotifier extends ChangeNotifier {
  final ParseAssistantInputUseCase parseAssistantInputUseCase;
  final ExecuteActionProposalUseCase executeActionProposalUseCase;
  final FlutterTts _tts;

  List<ActionProposal> _proposals = [];
  bool _isProcessing = false;
  bool _isListening = false;
  String? _statusMessage;
  String _lastInput = '';

  AssistantNotifier({
    required this.parseAssistantInputUseCase,
    required this.executeActionProposalUseCase,
    FlutterTts? tts,
  }) : _tts = tts ?? FlutterTts() {
    _initTts();
  }

  List<ActionProposal> get proposals => List.unmodifiable(_proposals);
  bool get isProcessing => _isProcessing;
  bool get isListening => _isListening;
  String? get statusMessage => _statusMessage;
  String get lastInput => _lastInput;

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage("es-ES");
      await _tts.setSpeechRate(0.9);
      await _tts.setVolume(1.0);
    } catch (e) {
      debugPrint('Error configurando TTS: $e');
    }
  }

  Future<void> speak(String text) async {
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (e) {
      debugPrint('Error reproduciendo TTS: $e');
    }
  }

  void setListening(bool listening) {
    _isListening = listening;
    notifyListeners();
  }

  Future<void> processInput(String input) async {
    final clean = input.trim();
    if (clean.isEmpty) return;

    _lastInput = clean;
    _isProcessing = true;
    _statusMessage = 'Ana está interpretando tu petición...';
    notifyListeners();

    try {
      final parsed = await parseAssistantInputUseCase(clean);
      _proposals = parsed;
      _isProcessing = false;
      _statusMessage = null;
      notifyListeners();

      if (_proposals.isEmpty) {
        speak('No he podido detectar ninguna acción concreta. ¿Puedes decírmelo de otra forma?');
      } else if (_proposals.length == 1) {
        final p = _proposals.first;
        speak('He preparado una propuesta de ${p.typeLabel}: ${p.title}. ¿Confirmas guardarla?');
      } else {
        speak('He detectado ${_proposals.length} acciones. Puedes revisarlas y pulsar Añadir.');
      }
    } catch (e) {
      _isProcessing = false;
      _statusMessage = 'Error al procesar: $e';
      notifyListeners();
    }
  }

  void toggleProposalSelection(String proposalId) {
    _proposals = _proposals.map((p) {
      if (p.id == proposalId) {
        return p.copyWith(isSelected: !p.isSelected);
      }
      return p;
    }).toList();
    notifyListeners();
  }

  Future<bool> confirmProposal(ActionProposal proposal) async {
    _isProcessing = true;
    notifyListeners();

    try {
      final success = await executeActionProposalUseCase(proposal);
      if (success) {
        _proposals.removeWhere((p) => p.id == proposal.id);
        _statusMessage = '${proposal.typeLabel} guardada con éxito.';
        speak('${proposal.typeLabel} añadida.');
      }
      _isProcessing = false;
      notifyListeners();
      return success;
    } catch (e) {
      _isProcessing = false;
      _statusMessage = 'Error al guardar ${proposal.typeLabel}: $e';
      notifyListeners();
      return false;
    }
  }

  Future<int> confirmAllSelected() async {
    final selected = _proposals.where((p) => p.isSelected).toList();
    if (selected.isEmpty) return 0;

    _isProcessing = true;
    notifyListeners();

    int count = 0;
    for (final proposal in selected) {
      try {
        final success = await executeActionProposalUseCase(proposal);
        if (success) {
          _proposals.removeWhere((p) => p.id == proposal.id);
          count++;
        }
      } catch (e) {
        debugPrint('Error confirmando propuesta ${proposal.id}: $e');
      }
    }

    _isProcessing = false;
    _statusMessage = '$count acciones añadidas correctamente.';
    notifyListeners();

    if (count > 0) {
      speak('$count acciones guardadas con éxito.');
    }

    return count;
  }

  void dismissProposal(ActionProposal proposal) {
    _proposals.removeWhere((p) => p.id == proposal.id);
    notifyListeners();
  }

  void clearProposals() {
    _proposals.clear();
    _statusMessage = null;
    notifyListeners();
  }
}
