import 'package:get/get.dart';
import '../../../../core/database/database_helper.dart';
import '../../data/datasource/budget_local_datasource.dart';
import '../../data/repositories/budget_repository_impl.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../domain/usecases/get_budgets_usecase.dart';
import '../../domain/usecases/set_budget_usecase.dart';
import '../../domain/usecases/delete_budget_usecase.dart';
import '../../../expense/domain/usecases/get_expenses_usecase.dart';
import '../controllers/budget_controller.dart';

class BudgetBinding extends Bindings {
  @override
  void dependencies() {
    final dbHelper = DatabaseHelper.instance;

    // Datasource
    Get.lazyPut<BudgetLocalDataSource>(
      () => BudgetLocalDataSourceImpl(dbHelper),
      fenix: true,
    );

    // Repository
    Get.lazyPut<BudgetRepository>(
      () => BudgetRepositoryImpl(Get.find()),
      fenix: true,
    );

    // UseCases
    Get.lazyPut(() => GetBudgetsUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => SetBudgetUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => DeleteBudgetUseCase(Get.find()), fenix: true);

    // Controller
    Get.lazyPut(
      () => BudgetController(
        getBudgetsUseCase: Get.find(),
        setBudgetUseCase: Get.find(),
        deleteBudgetUseCase: Get.find(),
        getExpensesUseCase: Get.find(),
      ),
    );
  }
}
