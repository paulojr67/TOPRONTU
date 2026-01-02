// GENERATED CODE - Hive Type Adapters for Sensory Assessment
// Manually created to avoid build_runner dependency

part of 'sensory_assessment.dart';

class SensoryItemMetadataAdapter extends TypeAdapter<SensoryItemMetadata> {
  @override
  final int typeId = 30;

  @override
  SensoryItemMetadata read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SensoryItemMetadata(
      systemIndex: fields[0] as int,
      quadrantIndex: fields[1] as int,
      category: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SensoryItemMetadata obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.systemIndex)
      ..writeByte(1)
      ..write(obj.quadrantIndex)
      ..writeByte(2)
      ..write(obj.category);
  }
}

class SensoryQuestionItemAdapter extends TypeAdapter<SensoryQuestionItem> {
  @override
  final int typeId = 31;

  @override
  SensoryQuestionItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SensoryQuestionItem(
      id: fields[0] as String,
      itemNumber: fields[1] as int,
      question: fields[2] as String,
      metadata: fields[3] as SensoryItemMetadata,
      responseValue: fields[4] as int?,
      contextIndex: fields[5] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SensoryQuestionItem obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.itemNumber)
      ..writeByte(2)
      ..write(obj.question)
      ..writeByte(3)
      ..write(obj.metadata)
      ..writeByte(4)
      ..write(obj.responseValue)
      ..writeByte(5)
      ..write(obj.contextIndex);
  }
}

class SensorySectionAdapter extends TypeAdapter<SensorySection> {
  @override
  final int typeId = 32;

  @override
  SensorySection read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SensorySection(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      items: (fields[3] as List).cast<SensoryQuestionItem>(),
    );
  }

  @override
  void write(BinaryWriter writer, SensorySection obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.items);
  }
}

class QuadrantResultAdapter extends TypeAdapter<QuadrantResult> {
  @override
  final int typeId = 33;

  @override
  QuadrantResult read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return QuadrantResult(
      quadrantIndex: fields[0] as int,
      rawScore: fields[1] as int,
      maxPossibleScore: fields[2] as int,
      typicalCutoff: fields[3] as int,
      probableCutoff: fields[4] as int,
    );
  }

  @override
  void write(BinaryWriter writer, QuadrantResult obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.quadrantIndex)
      ..writeByte(1)
      ..write(obj.rawScore)
      ..writeByte(2)
      ..write(obj.maxPossibleScore)
      ..writeByte(3)
      ..write(obj.typicalCutoff)
      ..writeByte(4)
      ..write(obj.probableCutoff);
  }
}

class SystemResultAdapter extends TypeAdapter<SystemResult> {
  @override
  final int typeId = 34;

  @override
  SystemResult read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SystemResult(
      systemIndex: fields[0] as int,
      rawScore: fields[1] as int,
      maxPossibleScore: fields[2] as int,
      typicalCutoff: fields[3] as int,
      probableCutoff: fields[4] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SystemResult obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.systemIndex)
      ..writeByte(1)
      ..write(obj.rawScore)
      ..writeByte(2)
      ..write(obj.maxPossibleScore)
      ..writeByte(3)
      ..write(obj.typicalCutoff)
      ..writeByte(4)
      ..write(obj.probableCutoff);
  }
}

class SensoryAssessmentAdapter extends TypeAdapter<SensoryAssessment> {
  @override
  final int typeId = 35;

  @override
  SensoryAssessment read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SensoryAssessment(
      id: fields[0] as String,
      patientId: fields[1] as String,
      assessmentDate: fields[2] as DateTime,
      evaluatorName: fields[3] as String,
      informantName: fields[4] as String,
      contextIndex: fields[5] as int,
      assessmentTypeIndex: fields[6] as int,
      sections: (fields[7] as List).cast<SensorySection>(),
      quadrantResults: (fields[8] as List?)?.cast<QuadrantResult>(),
      systemResults: (fields[9] as List?)?.cast<SystemResult>(),
      statusIndex: fields[10] as int,
      notes: fields[11] as String?,
      createdAt: fields[12] as DateTime,
      completedAt: fields[13] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, SensoryAssessment obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.patientId)
      ..writeByte(2)
      ..write(obj.assessmentDate)
      ..writeByte(3)
      ..write(obj.evaluatorName)
      ..writeByte(4)
      ..write(obj.informantName)
      ..writeByte(5)
      ..write(obj.contextIndex)
      ..writeByte(6)
      ..write(obj.assessmentTypeIndex)
      ..writeByte(7)
      ..write(obj.sections)
      ..writeByte(8)
      ..write(obj.quadrantResults)
      ..writeByte(9)
      ..write(obj.systemResults)
      ..writeByte(10)
      ..write(obj.statusIndex)
      ..writeByte(11)
      ..write(obj.notes)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.completedAt);
  }
}
