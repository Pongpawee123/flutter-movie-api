class Movie {
  final String title;
  final String? image;
  final String? premiered;

  Movie({
    required this.title,
    this.image,
    this.premiered,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      title: json['name'] ?? 'No title',
      premiered: json['premiered'],
      image: json['image'] != null
          ? json['image']['medium']
          : null,
    );
  }
}
