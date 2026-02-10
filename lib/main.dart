import 'package:flutter/material.dart';
import 'model/movie.dart';
import 'service/movie_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MoviePage(),
    );
  }
}

class MoviePage extends StatefulWidget {
  const MoviePage({super.key});

  @override
  State<MoviePage> createState() => _MoviePageState();
}

class _MoviePageState extends State<MoviePage> {
  final MovieService service = MovieService();
  late Future<List<Movie>> movies;

  String selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    movies = service.fetchMovies('batman'); // ค่าเริ่มต้น
  }

  void search(String keyword) {
    setState(() {
      selectedCategory = 'Search';
      movies = service.fetchMovies(keyword);
    });
  }

  Widget categoryButton(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(title),
        selected: selectedCategory == title,
        onSelected: (_) {
          setState(() {
            selectedCategory = title;

            switch (title) {
              case 'Drama':
                movies = service.fetchMovies('drama');
                break;
              case 'Comedy':
                movies = service.fetchMovies('comedy');
                break;
              case 'Action':
                movies = service.fetchMovies('action');
                break;
              default:
                movies = service.fetchMovies('batman'); // All
            }
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Let's Go to the Movies 🎬",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔍 Search
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search movie...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onSubmitted: search,
            ),
          ),

          // 🔘 Category buttons
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                categoryButton('All'),
                categoryButton('Drama'),
                categoryButton('Comedy'),
                categoryButton('Action'),
              ],
            ),
          ),

          // 🎬 Movie list
          Expanded(
            child: FutureBuilder<List<Movie>>(
              future: movies,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                      child: Text(snapshot.error.toString()));
                }

                final data = snapshot.data!;

                if (data.isEmpty) {
                  return const Center(
                      child: Text('No movies found'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final movie = data[index];

                    return Card(
                      elevation: 4,
                      margin:
                          const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius:
                                const BorderRadius.only(
                              topLeft: Radius.circular(12),
                              bottomLeft: Radius.circular(12),
                            ),
                            child: movie.image != null
                                ? Image.network(
                                    movie.image!,
                                    width: 100,
                                    height: 140,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: 100,
                                    height: 140,
                                    color: Colors.grey[300],
                                    child: const Icon(
                                        Icons.movie,
                                        size: 40),
                                  ),
                          ),
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    movie.title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    movie.premiered ??
                                        'Unknown year',
                                    style: TextStyle(
                                        color:
                                            Colors.grey[700]),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
