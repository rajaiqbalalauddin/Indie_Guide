import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/repositories/knowledge_repository.dart';
import 'data/services/knowledge_service.dart';
import 'ui/core/app_theme.dart';
import 'ui/features/selection/view_models/selection_view_model.dart';
import 'router.dart';

void main() {
  runApp(const IndieGuideApp());
}

class IndieGuideApp extends StatelessWidget {
  const IndieGuideApp({super.key});

  static final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);

  @override
  Widget build(BuildContext context) {
    final knowledgeService = KnowledgeService();
    final knowledgeRepository =
        KnowledgeRepository(service: knowledgeService);

    return MultiProvider(
      providers: [
        Provider<KnowledgeRepository>.value(value: knowledgeRepository),
        ChangeNotifierProvider(
          create: (_) => SelectionViewModel(repository: knowledgeRepository),
        ),
      ],
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeNotifier,
        builder: (context, themeMode, _) {
          return MaterialApp.router(
            title: 'IndieGuide',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
