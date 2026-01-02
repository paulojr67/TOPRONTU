// GENERATED CODE - Hive Type Adapters for PEDI Assessment
// Manually created to avoid build_runner dependency

part of 'pedi_assessment.dart';

class FunctionalSkillItemAdapter extends TypeAdapter<FunctionalSkillItem> {
  @override
  final int typeId = 20;

  @override
  FunctionalSkillItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FunctionalSkillItem(
      id: fields[0] as String,
      description: fields[1] as String,
      domainIndex: fields[2] as int,
      itemNumber: fields[3] as int,
      isCapable: fields[4] as bool?,
    );
  }

  @override
  void write(BinaryWriter writer, FunctionalSkillItem obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.description)
      ..writeByte(2)
      ..write(obj.domainIndex)
      ..writeByte(3)
      ..write(obj.itemNumber)
      ..writeByte(4)
      ..write(obj.isCapable);
  }
}

class FunctionalSkillsDomainAdapter extends TypeAdapter<FunctionalSkillsDomain> {
  @override
  final int typeId = 21;

  @override
  FunctionalSkillsDomain read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FunctionalSkillsDomain(
      domainIndex: fields[0] as int,
      items: (fields[1] as List).cast<FunctionalSkillItem>(),
    );
  }

  @override
  void write(BinaryWriter writer, FunctionalSkillsDomain obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.domainIndex)
      ..writeByte(1)
      ..write(obj.items);
  }
}

class CaregiverAssistanceItemAdapter extends TypeAdapter<CaregiverAssistanceItem> {
  @override
  final int typeId = 22;

  @override
  CaregiverAssistanceItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CaregiverAssistanceItem(
      id: fields[0] as String,
      activityDescription: fields[1] as String,
      domainIndex: fields[2] as int,
      itemNumber: fields[3] as int,
      assistanceLevel: fields[4] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, CaregiverAssistanceItem obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.activityDescription)
      ..writeByte(2)
      ..write(obj.domainIndex)
      ..writeByte(3)
      ..write(obj.itemNumber)
      ..writeByte(4)
      ..write(obj.assistanceLevel);
  }
}

class CaregiverAssistanceDomainAdapter extends TypeAdapter<CaregiverAssistanceDomain> {
  @override
  final int typeId = 23;

  @override
  CaregiverAssistanceDomain read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CaregiverAssistanceDomain(
      domainIndex: fields[0] as int,
      items: (fields[1] as List).cast<CaregiverAssistanceItem>(),
    );
  }

  @override
  void write(BinaryWriter writer, CaregiverAssistanceDomain obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.domainIndex)
      ..writeByte(1)
      ..write(obj.items);
  }
}

class EnvironmentModificationItemAdapter extends TypeAdapter<EnvironmentModificationItem> {
  @override
  final int typeId = 24;

  @override
  EnvironmentModificationItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EnvironmentModificationItem(
      id: fields[0] as String,
      areaDescription: fields[1] as String,
      domainIndex: fields[2] as int,
      modificationIndex: fields[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, EnvironmentModificationItem obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.areaDescription)
      ..writeByte(2)
      ..write(obj.domainIndex)
      ..writeByte(3)
      ..write(obj.modificationIndex);
  }
}

class PediAssessmentAdapter extends TypeAdapter<PediAssessment> {
  @override
  final int typeId = 25;

  @override
  PediAssessment read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PediAssessment(
      id: fields[0] as String,
      patientId: fields[1] as String,
      assessmentDate: fields[2] as DateTime,
      evaluatorName: fields[3] as String,
      informantName: fields[4] as String,
      functionalSkills: (fields[5] as List).cast<FunctionalSkillsDomain>(),
      caregiverAssistance: (fields[6] as List).cast<CaregiverAssistanceDomain>(),
      environmentModifications: (fields[7] as List).cast<EnvironmentModificationItem>(),
      statusIndex: fields[8] as int,
      notes: fields[9] as String?,
      createdAt: fields[10] as DateTime,
      completedAt: fields[11] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, PediAssessment obj) {
    writer
      ..writeByte(12)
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
      ..write(obj.functionalSkills)
      ..writeByte(6)
      ..write(obj.caregiverAssistance)
      ..writeByte(7)
      ..write(obj.environmentModifications)
      ..writeByte(8)
      ..write(obj.statusIndex)
      ..writeByte(9)
      ..write(obj.notes)
      ..writeByte(10)
      ..write(obj.createdAt)
      ..writeByte(11)
      ..write(obj.completedAt);
  }
}
