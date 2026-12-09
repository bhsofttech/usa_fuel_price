import 'package:get/get.dart';
import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/payment_method_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class SettingsController extends GetxController {
  final VehicleRepository _vehicleRepository = VehicleRepository();
  final CategoryRepository _categoryRepository = CategoryRepository();
  final PaymentMethodRepository _paymentMethodRepository = PaymentMethodRepository();

  final RxInt vehiclesCount = 0.obs;
  final RxInt categoriesCount = 0.obs;
  final RxInt paymentMethodsCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadStats();
  }

  Future<void> loadStats() async {
    final vCount = await _vehicleRepository.getTotalVehiclesCount();
    final cats = await _categoryRepository.getAllCategories();
    final pms = await _paymentMethodRepository.getAllPaymentMethods();

    vehiclesCount.value = vCount;
    categoriesCount.value = cats.length;
    paymentMethodsCount.value = pms.length;
  }
}
