class ImtRecord {
  final int? id;
  final String weightText;
  final String heightText;
  final bool agreement;
  final double bmi;
  final String category;
  final DateTime createdAt;

  const ImtRecord({
    this.id,
    required this.weightText,
    required this.heightText,
    required this.agreement,
    required this.bmi,
    required this.category,
    required this.createdAt,
  });

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'weight_text': weightText,
    'height_text': heightText,
    'agreement': agreement ? 1 : 0,
    'bmi': bmi,
    'category': category,
    'created_at': createdAt.millisecondsSinceEpoch,
  };

  factory ImtRecord.fromMap(Map<String, Object?> map) {
    return ImtRecord(
      id: map['id'] as int?,
      weightText: map['weight_text'] as String,
      heightText: map['height_text'] as String,
      agreement: map['agreement'] == 1,
      bmi: (map['bmi'] as num).toDouble(),
      category: map['category'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['created_at'] as int,
      ),
    );
  }
}