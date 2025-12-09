class DiningTable {
  final int id;
  final int number;

  DiningTable({
    required this.id,
    required this.number,
  });

  factory DiningTable.fromJson(Map<String, dynamic> json) {
    return DiningTable(
      id: json['id'] as int,
      number: json['number'] as int,
    );
  }
}

