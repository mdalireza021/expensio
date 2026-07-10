import 'package:get/get.dart';
import '../../../expense/domain/usecases/get_expenses_usecase.dart';
import '../controllers/statistics_controller.dart';

class StatisticsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => StatisticsController(
        getExpensesUseCase: Get.find<GetExpensesUseCase>(),
      ),
    );
  }
}
