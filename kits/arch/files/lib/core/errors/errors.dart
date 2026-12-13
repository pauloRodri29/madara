// Só o que o app usa do dartz: importar o pacote inteiro conflita com o
// Flutter (ex.: `State`).
export 'package:dartz/dartz.dart' show Either, Left, Right, Unit, unit;

export 'app_exception.dart';
export 'failure.dart';
export 'guard.dart';
