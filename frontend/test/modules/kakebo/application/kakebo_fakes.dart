import 'package:frontend/modules/kakebo/application/account/bank_account_read_service.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_write_service.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_service.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_write_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_write_service.dart';
import 'package:mocktail/mocktail.dart';

class MockBankAccountReadService extends Mock
    implements BankAccountReadService {}

class MockBankAccountWriteService extends Mock
    implements BankAccountWriteService {}

class MockMovementCategoryReadService extends Mock
    implements MovementCategoryReadService {}

class MockMovementCategoryWriteService extends Mock
    implements MovementCategoryWriteService {}

class MockMovementReadService extends Mock implements MovementReadService {}

class MockMovementWriteService extends Mock implements MovementWriteService {}
