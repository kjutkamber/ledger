class Borrow {
  final String borrower;
  final String due;
  final String lentOn;

  Borrow({required this.borrower, required this.due, required this.lentOn});

  Map<String, dynamic> toJson() => {
    'borrower': borrower,
    'due': due,
    'lentOn': lentOn,
  };

  factory Borrow.fromJson(Map<String, dynamic> json) => Borrow(
    borrower: json['borrower'],
    due: json['due'],
    lentOn: json['lentOn'],
  );
}

class BorrowedFrom {
  final String owner;
  final String? dueBack;

  BorrowedFrom({required this.owner, this.dueBack});

  Map<String, dynamic> toJson() => {
    'owner': owner,
    'dueBack': dueBack,
  };

  factory BorrowedFrom.fromJson(Map<String, dynamic> json) => BorrowedFrom(
    owner: json['owner'],
    dueBack: json['dueBack'],
  );
}
