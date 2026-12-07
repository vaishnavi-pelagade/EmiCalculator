import 'package:get/get.dart';

import '../../../data/services/emi_calculator_service.dart';
import '../controllers/emi_controller.dart';

class EmiBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EmiCalculatorService>(() => const EmiCalculatorService());
    Get.lazyPut<EmiController>(
      () => EmiController(service: Get.find<EmiCalculatorService>()),
    );
  }
}
