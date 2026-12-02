import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:demo_sccess_refresh_token_app/core/theme/app_colors.dart';

class ThemeController extends GetxController {
  static const _storageKey = "APP_THEME";
  final _storage = GetStorage();

  var currentTheme = AppThemeType.navy.obs;

  AppPalette get palette => AppColors.palettes[currentTheme.value]!;

  @override
  void onInit() {
    super.onInit();
    final saved = _storage.read(_storageKey);
    if (saved != null) {
      currentTheme.value = AppThemeType.values.firstWhere(
        (t) => t.name == saved,
        orElse: () => AppThemeType.navy,
      );
    }
  }

  void setTheme(AppThemeType type) {
    currentTheme.value = type;
    _storage.write(_storageKey, type.name);
  }
}
