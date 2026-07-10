import 'package:get/get.dart';
import '../../../../core/database/database_helper.dart';
import '../../data/datasource/expense_local_datasource.dart';
import '../../data/repositories/expense_repository_impl.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/usecases/add_expense_usecase.dart';
import '../../domain/usecases/delete_expense_usecase.dart';
import '../../domain/usecases/get_expenses_usecase.dart';
import '../../domain/usecases/get_payment_methods_usecase.dart';
import '../../domain/usecases/update_expense_usecase.dart';
import '../controllers/expense_controller.dart';

class ExpenseBinding extends Bindings {
  @override
  void dependencies() {
    final dbHelper = DatabaseHelper.instance;

    // Datasource
    Get.lazyPut<ExpenseLocalDataSource>(
      () => ExpenseLocalDataSourceImpl(dbHelper),
      fenix: true,
    );

    // Repository
    Get.lazyPut<ExpenseRepository>(
      () => ExpenseRepositoryImpl(Get.find()),
      fenix: true,
    );

    // UseCases
    Get.lazyPut(() => GetExpensesUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => AddExpenseUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => UpdateExpenseUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => DeleteExpenseUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => GetPaymentMethodsUseCase(Get.find()), fenix: true);

    // Controller
    Get.lazyPut(
      () => ExpenseController(
        getExpensesUseCase: Get.find(),
        addExpenseUseCase: Get.find(),
        updateExpenseUseCase: Get.find(),
        deleteExpenseUseCase: Get.find(),
        getPaymentMethodsUseCase: Get.find(),
      ),
    );
  }
}
