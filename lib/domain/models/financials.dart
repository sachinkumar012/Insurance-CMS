import 'package:uuid/uuid.dart';

class Bill {
  final String id;
  final String description;
  final DateTime date;
  final double amount;

  Bill({
    required this.id,
    required this.description,
    required this.date,
    required this.amount,
  });

  factory Bill.create({
    required String description,
    required DateTime date,
    required double amount,
  }) {
    return Bill(
      id: const Uuid().v4(),
      description: description,
      date: date,
      amount: amount,
    );
  }

  Bill copyWith({String? description, DateTime? date, double? amount}) {
    return Bill(
      id: id, // ID shouldn't change
      description: description ?? this.description,
      date: date ?? this.date,
      amount: amount ?? this.amount,
    );
  }
}

enum PaymentType { advance, settlement }

class Payment {
  final String id;
  final PaymentType type;
  final DateTime date;
  final double amount;
  final String? notes;

  Payment({
    required this.id,
    required this.type,
    required this.date,
    required this.amount,
    this.notes,
  });

  factory Payment.create({
    required PaymentType type,
    required DateTime date,
    required double amount,
    String? notes,
  }) {
    return Payment(
      id: const Uuid().v4(),
      type: type,
      date: date,
      amount: amount,
      notes: notes,
    );
  }
}
