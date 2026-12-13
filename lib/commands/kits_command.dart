import 'madara_command_runner.dart';

class KitsCommand extends MadaraCommand {
  KitsCommand(super.ctx);

  @override
  String get name => 'kits';

  @override
  String get description =>
      'Lista os kits: o que geram, dependências, pacotes e se estão liberados.';

  @override
  String get arguments => '';

  @override
  Future<int> run() async {
    final repo = await ctx.repo();
    final c = ctx.console;
    c.out('Kits do madara ${repo.version}:');
    c.out();
    final width = repo.kits.keys.fold(0, (w, n) => n.length > w ? n.length : w);
    final kits = repo.kits.values.toList()
      ..sort((a, b) {
        final byPhase = (a.phase ?? 99).compareTo(b.phase ?? 99);
        return byPhase != 0 ? byPhase : a.name.compareTo(b.name);
      });
    for (final k in kits) {
      final mark = k.isReleased ? '✔' : '·';
      final phase = k.isReleased || k.phase == null ? '' : ' (fase ${k.phase})';
      c.out('  $mark ${k.name.padRight(width)}  ${k.status.label}$phase');
      c.out('    ${''.padRight(width)}  ${k.description}');
      if (k.requires.isNotEmpty) {
        c.out('    ${''.padRight(width)}  requer: ${k.requires.join(', ')}');
      }
      final pkgs = [
        ...k.packageSet.packages.keys,
        ...k.packageSet.devPackages.keys
      ];
      if (pkgs.isNotEmpty) {
        c.out('    ${''.padRight(width)}  pacotes: ${pkgs.join(', ')}'
            '${k.packagesByState.isNotEmpty ? ' + conforme --state' : ''}');
      } else if (k.packagesByState.isNotEmpty) {
        c.out('    ${''.padRight(width)}  pacotes: conforme --state');
      }
    }
    if (repo.aliases.isNotEmpty) {
      c.out();
      c.out('Atalhos:');
      for (final e in repo.aliases.entries) {
        c.out('  ${e.key} = ${e.value.join(', ')}');
      }
    }
    return 0;
  }
}
