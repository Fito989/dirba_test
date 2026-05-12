import 'package:dirba_test/domain/services/initialization/initialization_service.dart';
import 'package:dirba_test/layout/detail_screen/controller/detail_controller.dart';
import 'package:dirba_test/layout/detail_screen/detail_screen.dart';
import 'package:dirba_test/layout/search_screen/controller/search_screen_controller.dart';
import 'package:dirba_test/layout/search_screen/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

void main() async {
  await dotenv.load();
  await InitializationService.preRunAppJobs();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dirba Test',
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider(create: (_) => SearchScreenController(), child: const SearchScreen()),
            );
          case '/detail':
            final String filmId = settings.arguments as String;
            return MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider(
                create: (_) => DetailController(filmId: filmId),
                child: const DetailScreen(),
              ),
            );
          default:
            return null;
        }
      },
    );
  }
}
