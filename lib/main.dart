import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cache/product_local_cache.dart';
import 'cache/product_memory_cache.dart';
import 'pages/home_page.dart';
import 'repositories/product_repository.dart';
import 'services/product_api.dart';
import 'state/demo_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final api = ProductApi();
  final memoryCache = ProductMemoryCache();
  final localCache = ProductLocalCache(prefs);
  final repository = ProductRepository(
    api: api,
    memoryCache: memoryCache,
    localCache: localCache,
  );

  runApp(MyApp(repository: repository));
}

class MyApp extends StatelessWidget {
  final ProductRepository repository;

  const MyApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DemoController(repository),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Cache Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}
