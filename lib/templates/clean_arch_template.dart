import '../engine/state_management_type.dart';
import 'shared_files.dart';
import 'simple_arch_template.dart' show simpleArchFiles;

// Clean Architecture reutiliza todos os arquivos de shared (tema, fontes,
// componentes) e acrescenta a separação domain / data / presentation por feature.
List<(String, String)> cleanArchFiles(StateManagementType sm) => [
      ...sharedCoreFiles,
      ..._coreErrorFiles,
      ..._routeFiles(sm),
      ..._authFeature(sm),
      ..._homeFeature(sm),
      ('main.dart', _mainDart(sm)),
      ('app.dart', _appDart(sm)),
    ];

// ── core/errors ───────────────────────────────────────────────────────────────

const _coreErrorFiles = <(String, String)>[
  (
    'app/core/errors/app_exception.dart',
    r'''class AppException implements Exception {
  const AppException(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => 'AppException(code: $code, message: $message)';
}

class NetworkException extends AppException {
  const NetworkException(super.message, {super.code});
}

class ServerException extends AppException {
  const ServerException(super.message, {super.code});
}

class CacheException extends AppException {
  const CacheException(super.message, {super.code});
}
''',
  ),
  (
    'app/core/errors/failure.dart',
    r'''abstract class Failure {
  const Failure(this.message);
  final String message;

  @override
  String toString() => '$runtimeType($message)';
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}
''',
  ),
];

// ── routes ────────────────────────────────────────────────────────────────────

List<(String, String)> _routeFiles(StateManagementType sm) =>
    sm == StateManagementType.getx
        ? [('app/core/routes/app_pages.dart', _getxPages)]
        : [('app/core/routes/app_router.dart', _goRouter(sm))];

const _getxPages = '''import 'package:get/get.dart';
import '../../features/auth/presentation/binding/auth_binding.dart';
import '../../features/auth/presentation/view/auth_view.dart';
import '../../features/home/presentation/binding/home_binding.dart';
import '../../features/home/presentation/view/home_view.dart';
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
  final extra = riverpod
      ? "import 'package:flutter_riverpod/flutter_riverpod.dart';\n"
      : '';
  final providerDecl = riverpod
      ? 'final appRouterProvider = Provider<GoRouter>((ref) => appRouter);\n\n'
      : '';
  return '''import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
${extra}import '../../features/auth/presentation/pages/auth_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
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

// ── auth feature ──────────────────────────────────────────────────────────────

List<(String, String)> _authFeature(StateManagementType sm) => [
      ..._domainFiles('auth', 'User'),
      ..._authDataFiles(),
      ..._presentationFiles('auth', sm),
    ];

// ── home feature ──────────────────────────────────────────────────────────────

List<(String, String)> _homeFeature(StateManagementType sm) => [
      ..._domainFiles('home', 'Home'),
      ..._homeDataFiles(),
      ..._presentationFiles('home', sm),
    ];

// ── domain layer (shared pattern) ─────────────────────────────────────────────

List<(String, String)> _domainFiles(String feature, String entity) => [
      (
        'app/features/$feature/domain/entities/${entity.toLowerCase()}_entity.dart',
        _entityContent(entity),
      ),
      (
        'app/features/$feature/domain/repositories/${feature}_repository.dart',
        _repositoryContent(feature, entity),
      ),
      (
        'app/features/$feature/domain/usecases/get_${feature}_usecase.dart',
        _usecaseContent(feature, entity),
      ),
    ];

String _entityContent(String entity) => '''class ${entity}Entity {
  const ${entity}Entity({required this.id, required this.name});
  final String id;
  final String name;
}
''';

String _repositoryContent(String feature, String entity) =>
    '''import '../entities/${entity.toLowerCase()}_entity.dart';

abstract interface class ${_pascal(feature)}Repository {
  Future<List<${entity}Entity>> getAll();
  Future<${entity}Entity> getById(String id);
}
''';

String _usecaseContent(String feature, String entity) =>
    '''import '../entities/${entity.toLowerCase()}_entity.dart';
import '../repositories/${feature}_repository.dart';

class Get${_pascal(feature)}Usecase {
  const Get${_pascal(feature)}Usecase(this._repository);
  final ${_pascal(feature)}Repository _repository;

  Future<List<${entity}Entity>> call() => _repository.getAll();
}
''';

// ── auth data layer ───────────────────────────────────────────────────────────

List<(String, String)> _authDataFiles() => [
      (
        'app/features/auth/data/models/user_model.dart',
        '''import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({required super.id, required super.name});

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      UserModel(id: json['id'] as String, name: json['name'] as String);

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}
''',
      ),
      (
        'app/features/auth/data/datasources/auth_remote_datasource.dart',
        '''import '../models/user_model.dart';

abstract interface class AuthRemoteDatasource {
  Future<UserModel> signIn({required String email, required String password});
  Future<void> signOut();
}
''',
      ),
      (
        'app/features/auth/data/repositories/auth_repository_impl.dart',
        '''import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);
  final AuthRemoteDatasource _remote;

  @override
  Future<List<UserEntity>> getAll() async => [];

  @override
  Future<UserEntity> getById(String id) =>
      _remote.signIn(email: id, password: '');
}
''',
      ),
    ];

// ── home data layer ───────────────────────────────────────────────────────────

List<(String, String)> _homeDataFiles() => [
      (
        'app/features/home/data/models/home_model.dart',
        '''import '../../domain/entities/home_entity.dart';

class HomeModel extends HomeEntity {
  const HomeModel({required super.id, required super.name});

  factory HomeModel.fromJson(Map<String, dynamic> json) =>
      HomeModel(id: json['id'] as String, name: json['name'] as String);

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}
''',
      ),
      (
        'app/features/home/data/datasources/home_remote_datasource.dart',
        '''import '../models/home_model.dart';

abstract interface class HomeRemoteDatasource {
  Future<List<HomeModel>> getAll();
}
''',
      ),
      (
        'app/features/home/data/repositories/home_repository_impl.dart',
        '''import '../../domain/entities/home_entity.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_remote_datasource.dart';

class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._remote);
  final HomeRemoteDatasource _remote;

  @override
  Future<List<HomeEntity>> getAll() => _remote.getAll();

  @override
  Future<HomeEntity> getById(String id) async =>
      (await _remote.getAll()).firstWhere((e) => e.id == id);
}
''',
      ),
    ];

// ── presentation layer (SM-specific) ─────────────────────────────────────────

List<(String, String)> _presentationFiles(
  String feature,
  StateManagementType sm,
) =>
    switch (sm) {
      StateManagementType.getx => _getxPresentation(feature),
      StateManagementType.riverpod => _riverpodPresentation(feature),
      StateManagementType.mobx => _mobxPresentation(feature),
      StateManagementType.provider => _providerPresentation(feature),
    };

// GetX presentation ────────────────────────────────────────────────────────────

List<(String, String)> _getxPresentation(String f) => [
      (
        'app/features/$f/presentation/controller/${f}_controller.dart',
        _getxController(f),
      ),
      (
        'app/features/$f/presentation/binding/${f}_binding.dart',
        _getxBinding(f),
      ),
      (
        'app/features/$f/presentation/view/${f}_view.dart',
        _getxView(f),
      ),
    ];

String _getxController(String f) {
  final cls = _pascal(f);
  return '''import 'package:get/get.dart';
import '../../domain/usecases/get_${f}_usecase.dart';

class ${cls}Controller extends GetxController {
  ${cls}Controller(this._usecase);
  final Get${cls}Usecase _usecase;
  final isLoading = false.obs;
  final items = [].obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    items.value = await _usecase();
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
    Get.lazyPut<${cls}Controller>(
      () => ${cls}Controller(Get.find()),
    );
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

// Riverpod presentation ────────────────────────────────────────────────────────

List<(String, String)> _riverpodPresentation(String f) => [
      (
        'app/features/$f/presentation/providers/${f}_provider.dart',
        _riverpodProvider(f),
      ),
      (
        'app/features/$f/presentation/pages/${f}_page.dart',
        _riverpodPage(f),
      ),
    ];

String _riverpodProvider(String f) {
  final cls = _pascal(f);
  return '''import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/${f}_entity.dart';
import '../../domain/usecases/get_${f}_usecase.dart';

class ${cls}State {
  const ${cls}State({this.isLoading = false, this.items = const []});
  final bool isLoading;
  final List<${cls}Entity> items;
  ${cls}State copyWith({bool? isLoading, List<${cls}Entity>? items}) =>
      ${cls}State(
        isLoading: isLoading ?? this.isLoading,
        items: items ?? this.items,
      );
}

class ${cls}Notifier extends StateNotifier<${cls}State> {
  ${cls}Notifier(this._usecase) : super(const ${cls}State()) {
    load();
  }
  final Get${cls}Usecase _usecase;

  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    final result = await _usecase();
    state = state.copyWith(isLoading: false, items: result);
  }
}

final ${f}Provider =
    StateNotifierProvider<${cls}Notifier, ${cls}State>(
  (ref) => ${cls}Notifier(ref.watch(get${cls}UsecaseProvider)),
);

final get${cls}UsecaseProvider = Provider(
  (ref) => Get${cls}Usecase(ref.watch(${f}RepositoryProvider)),
);

final ${f}RepositoryProvider = Provider<dynamic>((ref) => throw UnimplementedError());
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

// MobX presentation ────────────────────────────────────────────────────────────

List<(String, String)> _mobxPresentation(String f) => [
      (
        'app/features/$f/presentation/store/${f}_store.dart',
        _mobxStore(f),
      ),
      (
        'app/features/$f/presentation/pages/${f}_page.dart',
        _mobxPage(f),
      ),
    ];

String _mobxStore(String f) {
  final cls = _pascal(f);
  return '''import 'package:mobx/mobx.dart';
import '../../domain/usecases/get_${f}_usecase.dart';

part '${f}_store.g.dart';

class ${cls}Store = _${cls}StoreBase with _\$${cls}Store;

abstract class _${cls}StoreBase with Store {
  _${cls}StoreBase(this._usecase);
  final Get${cls}Usecase _usecase;

  @observable
  bool isLoading = false;

  @observable
  List<dynamic> items = [];

  @action
  Future<void> load() async {
    isLoading = true;
    items = await _usecase();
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
  late final ${cls}Store _store;

  @override
  void initState() {
    super.initState();
    _store = ${cls}Store(/* inject usecase */);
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

// Provider presentation ────────────────────────────────────────────────────────

List<(String, String)> _providerPresentation(String f) => [
      (
        'app/features/$f/presentation/notifiers/${f}_notifier.dart',
        _providerNotifier(f),
      ),
      (
        'app/features/$f/presentation/pages/${f}_page.dart',
        _providerPage(f),
      ),
    ];

String _providerNotifier(String f) {
  final cls = _pascal(f);
  return '''import 'package:flutter/foundation.dart';
import '../../domain/entities/${f}_entity.dart';
import '../../domain/usecases/get_${f}_usecase.dart';

class ${cls}Notifier extends ChangeNotifier {
  ${cls}Notifier(this._usecase) {
    load();
  }
  final Get${cls}Usecase _usecase;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<${cls}Entity> _items = [];
  List<${cls}Entity> get items => _items;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _items = await _usecase();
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

// ── main.dart & app.dart — reuse from simple (same entry point pattern) ───────

String _mainDart(StateManagementType sm) =>
    simpleArchFiles(sm).firstWhere((e) => e.$1 == 'main.dart').$2;

String _appDart(StateManagementType sm) =>
    simpleArchFiles(sm).firstWhere((e) => e.$1 == 'app.dart').$2;

// ── helpers ───────────────────────────────────────────────────────────────────

String _pascal(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
