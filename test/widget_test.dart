import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lms_admin_instructor/core/di/service_locator.dart';
import 'package:lms_admin_instructor/core/localization/locale_cubit.dart';
import 'package:lms_admin_instructor/core/services/local/cache_helper.dart';
import 'package:lms_admin_instructor/core/theme/theme_cubit.dart';

void main() {
  late CacheHelper cacheHelper;

  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    cacheHelper = CacheHelper();
    await cacheHelper.init();
    sl.registerLazySingleton<CacheHelper>(() => cacheHelper);
  });

  tearDown(() async {
    await sl.reset();
  });

  test('LocaleCubit changes and persists the selected locale', () async {
    final cubit = LocaleCubit();

    expect(cubit.state, const Locale('en'));

    cubit.changeLocale('ar');

    expect(cubit.state, const Locale('ar'));
    expect(cacheHelper.getDataString(key: 'app_locale'), 'ar');

    await cubit.close();
  });

  test('ThemeCubit toggles and persists the selected theme', () async {
    final cubit = ThemeCubit();

    expect(cubit.state, ThemeMode.light);

    cubit.toggleTheme();

    expect(cubit.state, ThemeMode.dark);
    expect(cacheHelper.getData(key: 'app_theme_mode'), isTrue);

    await cubit.close();
  });
}
