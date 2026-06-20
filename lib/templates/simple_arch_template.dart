import '../engine/state_management_type.dart';
import 'shared_files.dart';

List<(String, String)> simpleArchFiles(StateManagementType sm) => [
      ...sharedCoreFiles,
      ..._routeFiles(sm),
      ..._featureFiles('home', sm),
      ..._featureFiles('auth', sm),
      ('main.dart', _mainDart(sm)),
      ('app.dart', _appDart(sm)),
    ];

// ── routes ────────────────────────────────────────────────────────────────────

List<(String, String)> _routeFiles(StateManagementType sm) =>
    sm == StateManagementType.getx
        ? [('app/core/routes/app_pages.dart', _getxPages)]
        : [('app/core/routes/app_router.dart', _goRouter(sm))];

const _getxPages = '''import 'package:get/get.dart';
import '../../features/auth/binding/auth_binding.dart';
import '../../features/auth/view/auth_view.dart';
import '../../features/home/binding/home_binding.dart';
import '../../features/home/view/home_view.dart';
import 'app_routes.dart';

abstract class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.home,
      page: HomeView.new,
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.auth,
      page: AuthView.new,
      binding: AuthBinding(),
    ),
  ];
}
''';

String _goRouter(StateManagementType sm) {
  final riverpod = sm == StateManagementType.riverpod;

  final homeImport =
      "import '../../features/home/presentation/home_page.dart';";
  final authImport =
      "import '../../features/auth/presentation/auth_page.dart';";
  final extra = riverpod
      ? "import 'package:flutter_riverpod/flutter_riverpod.dart';\n"
      : '';
  final providerDecl = riverpod
      ? 'final appRouterProvider = Provider<GoRouter>((ref) => _router);\n\n'
      : '';

  return '''import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
$extra$homeImport
$authImport
import 'app_routes.dart';

${providerDecl}final appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: AppRoutes.auth,
      builder: (context, state) => const AuthPage(),
    ),
  ],
);
''';
}

// ── features ──────────────────────────────────────────────────────────────────

List<(String, String)> _featureFiles(String feature, StateManagementType sm) =>
    switch (sm) {
      StateManagementType.getx => _getxFeature(feature),
      StateManagementType.riverpod => _riverpodFeature(feature),
      StateManagementType.mobx => _mobxFeature(feature),
      StateManagementType.provider => _providerFeature(feature),
    };

// GetX ─────────────────────────────────────────────────────────────────────────

List<(String, String)> _getxFeature(String f) => [
      ('app/features/$f/controller/${f}_controller.dart', _getxController(f)),
      ('app/features/$f/binding/${f}_binding.dart', _getxBinding(f)),
      ('app/features/$f/view/${f}_view.dart', _getxView(f)),
    ];

String _getxController(String f) {
  final cls = _pascal(f);
  return '''import 'package:get/get.dart';

class ${cls}Controller extends GetxController {
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 300));
    isLoading.value = false;
  }
}
''';
}

String _getxBinding(String f) {
  final cls = _pascal(f);
  return '''import 'package:get/get.dart';
import '../controller/${f}_controller.dart';

class ${cls}Binding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<${cls}Controller>(${cls}Controller.new);
  }
}
''';
}

String _getxView(String f) {
  final cls = _pascal(f);
  return '''import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/${f}_controller.dart';

class ${cls}View extends GetView<${cls}Controller> {
  const ${cls}View({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$cls')),
      body: Obx(
        () => controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : const Center(child: Text('$cls')),
      ),
    );
  }
}
''';
}

// Riverpod ─────────────────────────────────────────────────────────────────────

List<(String, String)> _riverpodFeature(String f) => [
      ('app/features/$f/providers/${f}_provider.dart', _riverpodProvider(f)),
      (
        'app/features/$f/presentation/${f}_page.dart',
        _riverpodPage(f),
      ),
    ];

String _riverpodProvider(String f) {
  final cls = _pascal(f);
  return '''import 'package:flutter_riverpod/flutter_riverpod.dart';

class ${cls}State {
  const ${cls}State({this.isLoading = false});
  final bool isLoading;
  ${cls}State copyWith({bool? isLoading}) =>
      ${cls}State(isLoading: isLoading ?? this.isLoading);
}

class ${cls}Notifier extends StateNotifier<${cls}State> {
  ${cls}Notifier() : super(const ${cls}State()) {
    _load();
  }

  Future<void> _load() async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 300));
    state = state.copyWith(isLoading: false);
  }
}

final ${f}Provider =
    StateNotifierProvider<${cls}Notifier, ${cls}State>(
  (ref) => ${cls}Notifier(),
);
''';
}

String _riverpodPage(String f) {
  final cls = _pascal(f);
  return '''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/${f}_provider.dart';

class ${cls}Page extends ConsumerWidget {
  const ${cls}Page({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(${f}Provider);
    return Scaffold(
      appBar: AppBar(title: Text('$cls')),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : const Center(child: Text('$cls')),
    );
  }
}
''';
}

// MobX ─────────────────────────────────────────────────────────────────────────

List<(String, String)> _mobxFeature(String f) => [
      ('app/features/$f/store/${f}_store.dart', _mobxStore(f)),
      ('app/features/$f/presentation/${f}_page.dart', _mobxPage(f)),
    ];

String _mobxStore(String f) {
  final cls = _pascal(f);
  return '''import 'package:mobx/mobx.dart';

part '${f}_store.g.dart';

class ${cls}Store = _${cls}StoreBase with _\$${cls}Store;

abstract class _${cls}StoreBase with Store {
  @observable
  bool isLoading = false;

  @action
  Future<void> load() async {
    isLoading = true;
    await Future.delayed(const Duration(milliseconds: 300));
    isLoading = false;
  }
}
''';
}

String _mobxPage(String f) {
  final cls = _pascal(f);
  return '''import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import '../store/${f}_store.dart';

class ${cls}Page extends StatefulWidget {
  const ${cls}Page({super.key});

  @override
  State<${cls}Page> createState() => _${cls}PageState();
}

class _${cls}PageState extends State<${cls}Page> {
  final _store = ${cls}Store();

  @override
  void initState() {
    super.initState();
    _store.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$cls')),
      body: Observer(
        builder: (_) => _store.isLoading
            ? const Center(child: CircularProgressIndicator())
            : const Center(child: Text('$cls')),
      ),
    );
  }
}
''';
}

// Provider ─────────────────────────────────────────────────────────────────────

List<(String, String)> _providerFeature(String f) => [
      (
        'app/features/$f/notifiers/${f}_notifier.dart',
        _providerNotifier(f),
      ),
      (
        'app/features/$f/presentation/${f}_page.dart',
        _providerPage(f),
      ),
    ];

String _providerNotifier(String f) {
  final cls = _pascal(f);
  return '''import 'package:flutter/foundation.dart';

class ${cls}Notifier extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  ${cls}Notifier() {
    _load();
  }

  Future<void> _load() async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 300));
    _isLoading = false;
    notifyListeners();
  }
}
''';
}

String _providerPage(String f) {
  final cls = _pascal(f);
  return '''import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../notifiers/${f}_notifier.dart';

class ${cls}Page extends StatelessWidget {
  const ${cls}Page({super.key});

  @override
  Widget build(BuildContext context) {
    final n = context.watch<${cls}Notifier>();
    return Scaffold(
      appBar: AppBar(title: Text('$cls')),
      body: n.isLoading
          ? const Center(child: CircularProgressIndicator())
          : const Center(child: Text('$cls')),
    );
  }
}
''';
}

// ── main.dart & app.dart ──────────────────────────────────────────────────────

String _mainDart(StateManagementType sm) => switch (sm) {
      StateManagementType.riverpod => '''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

void main() => runApp(const ProviderScope(child: App()));
''',
      StateManagementType.provider => '''import 'package:flutter/material.dart';
import 'app.dart';

void main() => runApp(const App());
''',
      _ => '''import 'package:flutter/material.dart';
import 'app.dart';

void main() => runApp(const App());
''',
    };

String _appDart(StateManagementType sm) => switch (sm) {
      StateManagementType.getx => '''import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/core/routes/app_pages.dart';
import 'app/core/routes/app_routes.dart';
import 'app/core/theme/app_theme.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'My App',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.home,
      getPages: AppPages.pages,
      debugShowCheckedModeBanner: false,
    );
  }
}
''',
      StateManagementType.riverpod => '''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/core/routes/app_router.dart';
import 'app/core/theme/app_theme.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'My App',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: ref.watch(appRouterProvider),
      debugShowCheckedModeBanner: false,
    );
  }
}
''',
      StateManagementType.mobx => '''import 'package:flutter/material.dart';
import 'app/core/routes/app_router.dart';
import 'app/core/theme/app_theme.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'My App',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
''',
      StateManagementType.provider => '''import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app/core/routes/app_router.dart';
import 'app/core/theme/app_theme.dart';
import 'app/features/auth/notifiers/auth_notifier.dart';
import 'app/features/home/notifiers/home_notifier.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeNotifier()),
        ChangeNotifierProvider(create: (_) => AuthNotifier()),
      ],
      child: MaterialApp.router(
        title: 'My App',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: appRouter,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
''',
    };

// ── helpers ───────────────────────────────────────────────────────────────────

String _pascal(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
