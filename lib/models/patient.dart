class Patient {
  final String id;
  String name;
  DateTime birthDate;
  String? diagnosis;
  String? notes;
  List<String> therapeuticGoals; // motricidade fina, regulação sensorial, etc.
  String? familyAccessCode; // Código para família acessar
  DateTime createdAt;
  DateTime updatedAt;

  Patient({
    required this.id,
    required this.name,
    required this.birthDate,
    this.diagnosis,
    this.notes,
    List<String>? therapeuticGoals,
    this.familyAccessCode,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : therapeuticGoals = therapeuticGoals ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  int get ageInYears {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  int get ageInMonths {
    final now = DateTime.now();
    int months = (now.year - birthDate.year) * 12 + (now.month - birthDate.month);
    if (now.day < birthDate.day) {
      months--;
    }
    return months;
  }

  String get ageFormatted {
    final years = ageInYears;
    final totalMonths = ageInMonths;
    final months = totalMonths % 12;
    
    if (years < 1) {
      return '$totalMonths meses';
    } else if (years < 3) {
      return '$years ano${years > 1 ? 's' : ''} e $months meses';
    } else {
      return '$years anos';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'birthDate': birthDate.toIso8601String(),
      'diagnosis': diagnosis,
      'notes': notes,
      'therapeuticGoals': therapeuticGoals,
      'familyAccessCode': familyAccessCode,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'] as String,
      name: json['name'] as String,
      birthDate: DateTime.parse(json['birthDate'] as String),
      diagnosis: json['diagnosis'] as String?,
      notes: json['notes'] as String?,
      therapeuticGoals: (json['therapeuticGoals'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      familyAccessCode: json['familyAccessCode'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Patient copyWith({
    String? id,
    String? name,
    DateTime? birthDate,
    String? diagnosis,
    String? notes,
    List<String>? therapeuticGoals,
    String? familyAccessCode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Patient(
      id: id ?? this.id,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      diagnosis: diagnosis ?? this.diagnosis,
      notes: notes ?? this.notes,
      therapeuticGoals: therapeuticGoals ?? this.therapeuticGoals,
      familyAccessCode: familyAccessCode ?? this.familyAccessCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
