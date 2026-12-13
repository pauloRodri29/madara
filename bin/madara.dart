import 'dart:io';

import 'package:madara/commands/madara_command_runner.dart';

Future<void> main(List<String> args) async {
  final code = await MadaraCommandRunner(MadaraContext.system()).execute(args);
  await Future.wait([stdout.flush(), stderr.flush()]);
  exit(code);
}
