class Quote {
  final int id;
  final String text;
  final String author;
  const Quote({required this.id, required this.text, required this.author});

  factory Quote.fromJson(Map<String, dynamic> j) => Quote(
        id: j['id'] as int,
        text: j['quote'] as String,
        author: j['author'] as String,
      );

  Map<String, dynamic> toJson() => {'id': id, 'quote': text, 'author': author};
}
