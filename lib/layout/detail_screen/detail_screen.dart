import 'package:dirba_test/layout/detail_screen/controller/detail_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Movie Details'), centerTitle: true),
      body: Consumer<DetailController>(
        builder: (context, controller, child) {
          final String currentId = controller.filmId;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Hero(
                    tag: currentId,
                    child: ClipRRect(borderRadius: BorderRadius.circular(12), child: _buildPoster(controller)),
                  ),
                ),
                const SizedBox(height: 24),

                if (controller.status == DetailStatus.loading)
                  const Center(
                    child: Padding(padding: EdgeInsets.all(20.0), child: CircularProgressIndicator()),
                  )
                else if (controller.status == DetailStatus.error)
                  _ErrorView(controller: controller)
                else
                  _MovieDetails(film: controller.film!),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPoster(DetailController controller) {
    final imageUrl = controller.film?.imageUrl;

    if (imageUrl != null && imageUrl.isNotEmpty && imageUrl != 'N/A') {
      return Image.network(imageUrl, height: 400, fit: BoxFit.cover, errorBuilder: (_, _, _) => _placeholderPoster());
    }
    return _placeholderPoster();
  }

  Widget _placeholderPoster() {
    return Container(
      height: 400,
      width: 300,
      color: Colors.grey[300],
      child: const Icon(Icons.movie, size: 100, color: Colors.grey),
    );
  }
}

class _MovieDetails extends StatelessWidget {
  final dynamic film;

  const _MovieDetails({required this.film});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(film.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
        Text(film.year, style: const TextStyle(fontSize: 18, color: Colors.grey)),
        const Divider(height: 32),

        _InfoSection(label: 'Director', value: film.director ?? 'N/A'),
        _InfoSection(label: 'Genre', value: film.genre ?? 'N/A'),

        const SizedBox(height: 16),
        const Text('Synopsis', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(film.plot ?? 'No synopsis available.', style: const TextStyle(fontSize: 16, height: 1.5)),
        const SizedBox(height: 24),

        Chip(
          backgroundColor: Colors.amber,
          avatar: const Icon(Icons.star, size: 18),
          label: Text('IMDb Rating: ${film.imdbRating ?? 'N/A'}', style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

// Widget para errores
class _ErrorView extends StatelessWidget {
  final DetailController controller;
  const _ErrorView({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text(controller.errorMessage),
          TextButton(onPressed: () => controller.fetchFilmDetails(), child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String label;
  final String value;
  const _InfoSection({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}
