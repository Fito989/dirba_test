class Film {
  final String id;
  final String title;
  final String year;
  final String imageUrl;
  final String? director;
  final String? genre;
  final String? plot;
  final String? imdbRating;

  Film({required this.id, required this.title, required this.year, required this.imageUrl, this.director, this.genre, this.plot, this.imdbRating});

  factory Film.fromJson(Map<String, dynamic> json) {
    return Film(
      id: json['imdbID'] ?? '',
      title: json['Title'] ?? '',
      year: json['Year'] ?? '',
      imageUrl: json['Poster'] ?? '',
      director: json['Director'],
      genre: json['Genre'],
      plot: json['Plot'],
      imdbRating: json['imdbRating'],
    );
  }
}
