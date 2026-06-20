enum StateManagementType {
  riverpod,
  getx,
  mobx,
  provider;

  int get number => index + 1;

  String get label => switch (this) {
        riverpod => 'Riverpod',
        getx => 'GetX',
        mobx => 'MobX',
        provider => 'Provider',
      };
}
