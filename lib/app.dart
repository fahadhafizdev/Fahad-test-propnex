import 'package:flutter/material.dart';

import 'core/theme/theme.dart';
import 'features/splash/splash_page.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonizerConfig(
      data: AppTheme.skeletonConfig,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Product Catalog',
        theme: AppTheme.light,
        home: const SplashPage(),
      ),
    );
  }
}
