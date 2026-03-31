import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'data/repositories/product_repository.dart';
import 'data/sources/local/product_local_data_source.dart';
import 'data/sources/remote/product_remote_data_source.dart';
import 'presentation/controllers/cart_controller.dart';
import 'presentation/controllers/product_controller.dart';
import 'presentation/controllers/product_detail_controller.dart';
import 'presentation/views/cart_view.dart';
import 'presentation/views/product_list_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<CartController>(
          create: (_) => CartController(),
        ),
        Provider<ProductRemoteDataSource>(
          create: (_) => ProductRemoteDataSourceImpl(),
        ),
        Provider<ProductLocalDataSource>(
          create: (_) => ProductLocalDataSourceImpl(),
        ),
        ProxyProvider2<ProductRemoteDataSource, ProductLocalDataSource,
            ProductRepository>(
          update: (_, remoteDataSource, localDataSource, __) =>
              ProductRepositoryImpl(
            remoteDataSource: remoteDataSource,
            localDataSource: localDataSource,
          ),
        ),
        ChangeNotifierProxyProvider2<ProductRepository, CartController,
            ProductController>(
          create: (context) => ProductController(
            repository: context.read<ProductRepository>(),
          ),
          update: (_, repository, __, controller) =>
              controller ?? ProductController(repository: repository),
        ),
        ProxyProvider<CartController, ProductDetailController>(
          update: (_, cartController, __) =>
              ProductDetailController(cartController: cartController),
        ),
      ],
      child: MaterialApp(
        title: 'Reciprocal Solutions',
        debugShowCheckedModeBanner: false,
        home: const ProductListView(),
        routes: {
          CartView.routeName: (_) => const CartView(),
        },
      ),
    );
  }
}
