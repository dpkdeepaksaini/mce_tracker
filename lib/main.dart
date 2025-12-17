import 'core/utils/common_imports.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await Hive.initFlutter();
  Hive.registerAdapter(ExpenseModelAdapter());
  Hive.registerAdapter(SyncActionAdapter());
  final expenseBox = await Hive.openBox<ExpenseModel>('expenses');
  final syncBox = await Hive.openBox<SyncAction>('sync_queue');
  // final Dio dio = DioClient.create();
  final currencyApi = CurrencyApi();
  final firestore = FirestoreService();
  final expenseRepository = ExpenseRepository(
    currencyApi,
    expenseBox,
    syncBox,
    firestore,
  );

  runApp(MyApp(expenseRepository));
}

class MyApp extends StatelessWidget {
  final ExpenseRepository repository;

  const MyApp(this.repository, {super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ExpenseCubit(repository)..loadExpenses(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Multi Currency Expense Tracker',
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
        home: ExpenseListPage(),
      ),
    );
  }
}
