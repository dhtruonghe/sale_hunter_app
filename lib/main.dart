import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sale_hunter_app/views/main_screen.dart';
import 'data/implementations/repositories/sqlite_item_repository_impl.dart';
import 'viewmodels/shopping_list_viewmodel.dart';

void main() {
  final repo = SqliteItemRepositoryImpl();

  final shoppingViewModel = ShoppingListViewModel(repo: repo);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ShoppingListViewModel>.value(
          value: shoppingViewModel,
        ),
      ],
      child: const SaleHunterApp(),
    ),
  );
}

class SaleHunterApp extends StatelessWidget {
  const SaleHunterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mua Sắm Tết',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}