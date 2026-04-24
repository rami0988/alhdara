class FaqItem {
  final int id;
  final String question;
  final String answer;
  final bool isExpanded;

  FaqItem({
    required this.id,
    required this.question,
    required this.answer,
    this.isExpanded = false,
  });

  factory FaqItem.fromJson(Map<String, dynamic> json) {
    return FaqItem(
      id: json['id'], // Include the id
      question: json['question'],
      answer: json['answer'],
    );
  }

  FaqItem copyWith({bool? isExpanded}) {
    return FaqItem(
      id: id,
      question: question,
      answer: answer,
      isExpanded: isExpanded ?? this.isExpanded,
    );
  }
}
