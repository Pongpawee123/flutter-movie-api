import 'dart:convert';
import 'package:http/http.dart' as http;
import '/model/movie.dart';

class MovieService {
  Future<List<Movie>> fetchMovies(String keyword) async {
    final url =
        'https://api.tvmaze.com/search/shows?q=$keyword';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);

      return data
          .map((e) => Movie.fromJson(e['show']))
          .toList();
    } else {
      throw Exception('Failed to load movies');
    }
  }
}
