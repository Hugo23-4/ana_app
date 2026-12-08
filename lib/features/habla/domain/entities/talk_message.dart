class TalkMessage {
  final String id;
  final String sender; // 'user' o 'ana'
  final String text;
  final DateTime timestamp;
  final bool isEmergencyAlert;

  const TalkMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.isEmergencyAlert = false,
  });

  bool get isUser => sender == 'user';

  TalkMessage copyWith({
    String? id,
    String? sender,
    String? text,
    DateTime? timestamp,
    bool? isEmergencyAlert,
  }) {
    return TalkMessage(
      id: id ?? this.id,
      sender: sender ?? this.sender,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      isEmergencyAlert: isEmergencyAlert ?? this.isEmergencyAlert,
    );
  }
}
