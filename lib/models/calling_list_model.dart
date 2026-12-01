enum CallStatus { pending, done, scheduled }

class CallContactModel {
  final String id;
  final String name;
  final String phoneNumber;
  final CallStatus status;
  final String? scheduledTime;
  final String? notes;

  const CallContactModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.status,
    this.scheduledTime,
    this.notes,
  });

  factory CallContactModel.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status'] ?? 'pending').toString().toLowerCase();
    CallStatus parsedStatus = CallStatus.pending;
    if (rawStatus == 'done' || rawStatus == 'completed' || rawStatus == 'called') {
      parsedStatus = CallStatus.done;
    } else if (rawStatus == 'schedule' || rawStatus == 'scheduled' || rawStatus == 'rescheduled') {
      parsedStatus = CallStatus.scheduled;
    }

    final firstName = (json['FirstName'] ?? '').toString().trim();
    final lastName = (json['LastName'] ?? '').toString().trim();
    final fullName = [firstName, lastName].where((s) => s.isNotEmpty).join(' ');
    final resolvedName = fullName.isNotEmpty
        ? fullName
        : (json['name'] ?? 'Unknown').toString();

    return CallContactModel(
      id: (json['_id'] ?? json['id'] ?? json['Phone'] ?? '').toString(),
      name: resolvedName,
      phoneNumber: (json['phone'] ?? json['Phone'] ?? json['mobile'] ?? '').toString(),
      status: parsedStatus,
      scheduledTime: (json['scheduledAt'] ?? json['rescheduledAt'])?.toString(),
      notes: (json['Notes'] ?? json['notes'] ?? json['feedback'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'status': status.name,
      if (scheduledTime != null) 'scheduledAt': scheduledTime,
      if (notes != null) 'notes': notes,
    };
  }

  CallContactModel copyWith({
    CallStatus? status,
    String? scheduledTime,
    String? notes,
  }) {
    return CallContactModel(
      id: id,
      name: name,
      phoneNumber: phoneNumber,
      status: status ?? this.status,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      notes: notes ?? this.notes,
    );
  }
}

class CallingListModel {
  final String id;
  final String name;
  final int totalCalls;
  final int pendingCount;
  final int doneCount;
  final int scheduleCount;
  final List<CallContactModel> contacts;

  const CallingListModel({
    required this.id,
    required this.name,
    required this.totalCalls,
    required this.pendingCount,
    required this.doneCount,
    required this.scheduleCount,
    this.contacts = const [],
  });

  factory CallingListModel.fromJson(Map<String, dynamic> json) {
    final rawContacts = json['contacts'] ?? json['calls'] ?? json['data'];
    final List<CallContactModel> parsedContacts = rawContacts is List
        ? rawContacts
            .whereType<Map<String, dynamic>>()
            .map(CallContactModel.fromJson)
            .toList()
        : const [];

    final pending = _parseInt(json['pending'] ?? json['pendingCount']);
    final done = _parseInt(json['done'] ?? json['called'] ?? json['doneCount']);
    final schedule = _parseInt(json['schedule'] ?? json['rescheduled'] ?? json['scheduleCount']);
    final total = _parseInt(json['total'] ?? json['totalCalls']);

    return CallingListModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? json['listName'] ?? 'Calling List').toString(),
      totalCalls: total > 0 ? total : (pending + done + schedule),
      pendingCount: pending,
      doneCount: done,
      scheduleCount: schedule,
      contacts: parsedContacts,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'totalCalls': totalCalls,
      'pendingCount': pendingCount,
      'doneCount': doneCount,
      'scheduleCount': scheduleCount,
      'contacts': contacts.map((c) => c.toJson()).toList(),
    };
  }

  CallingListModel copyWith({
    String? name,
    int? totalCalls,
    int? pendingCount,
    int? doneCount,
    int? scheduleCount,
    List<CallContactModel>? contacts,
  }) {
    return CallingListModel(
      id: id,
      name: name ?? this.name,
      totalCalls: totalCalls ?? this.totalCalls,
      pendingCount: pendingCount ?? this.pendingCount,
      doneCount: doneCount ?? this.doneCount,
      scheduleCount: scheduleCount ?? this.scheduleCount,
      contacts: contacts ?? this.contacts,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
