import 'package:dirba_test/layout/search_screen/controller/search_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('OMDb Movie Search'), centerTitle: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: const InputDecoration(hintText: 'Type a movie title...', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
              onChanged: (value) => context.read<SearchScreenController>().onSearchChanged(value),
            ),
          ),

          Expanded(
            child: Consumer<SearchScreenController>(
              builder: (context, controller, child) {
                switch (controller.status) {
                  case SearchStatus.initial:
                    return const _StatusMessage(icon: Icons.movie_outlined, message: 'Welcome! Start by typing a movie name.');

                  case SearchStatus.loading:
                    return const Center(child: CircularProgressIndicator());

                  case SearchStatus.empty:
                    return const _StatusMessage(icon: Icons.find_in_page_outlined, message: 'No movies found for that query.');

                  case SearchStatus.error:
                    return _StatusMessage(icon: Icons.error_outline, message: controller.errorMessage, iconColor: Colors.red);

                  case SearchStatus.results:
                    return RefreshIndicator(
                      onRefresh: () => controller.refreshSearch(),
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (ScrollNotification scrollInfo) {
                          if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent * 0.9) {
                            controller.loadNextPage();
                          }
                          return false;
                        },
                        child: ListView.builder(
                          itemCount: controller.filmResults.length + (controller.isFetchingMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == controller.filmResults.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                              );
                            }

                            final film = controller.filmResults[index];
                            return ListTile(
                              leading: SizedBox(
                                width: 50,
                                child: Hero(
                                  tag: film.id,
                                  child: film.imageUrl.isNotEmpty && film.imageUrl != 'N/A'
                                      ? Image.network(
                                          film.imageUrl,
                                          width: 50,
                                          height: 75,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              color: Colors.grey[300],
                                              child: const Icon(Icons.broken_image, color: Colors.grey),
                                            );
                                          },
                                          loadingBuilder: (context, child, loadingProgress) {
                                            if (loadingProgress == null) return child;
                                            return Center(
                                              child: CircularProgressIndicator(
                                                value: loadingProgress.expectedTotalBytes != null
                                                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                                    : null,
                                                strokeWidth: 2,
                                              ),
                                            );
                                          },
                                        )
                                      : const Icon(Icons.image_not_supported),
                                ),
                              ),
                              title: Text(film.title),
                              subtitle: Text(film.year),
                              onTap: () {
                                Navigator.pushNamed(context, '/detail', arguments: film.id);
                              },
                            );
                          },
                        ),
                      ),
                    );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusMessage extends StatelessWidget {
  final IconData icon;
  final String message;
  final Color? iconColor;

  const _StatusMessage({required this.icon, required this.message, this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: iconColor ?? Colors.grey[400]),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
