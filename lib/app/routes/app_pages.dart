import 'package:get/get.dart';

import '../modules/emi/bindings/emi_binding.dart';
import '../modules/emi/views/emi_calculator_view.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static const initial = AppRoutes.emi;

  static final routes = <GetPage<dynamic>>[
    GetPage(
      name: AppRoutes.emi,
      page: () => const EmiCalculatorView(),
      binding: EmiBinding(),
    ),
  ];
}
