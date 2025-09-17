// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:parent_app/presentations/auth_bloc/auth_bloc.dart';
import 'package:parent_app/presentations/parent/child_bloc/child_bloc.dart';
import 'package:parent_app/utils/constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/router/app_router.dart';

void main() async {
  //for async operations
  WidgetsFlutterBinding.ensureInitialized();

  ///to initialized hive local database and open it
  await Hive.initFlutter();
  await Hive.openBox('app');


  ///to connect our project with backend
  await Supabase.initialize(
    url: AppConst.db_url,
    anonKey: AppConst.anon_key,
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthBloc()),
        BlocProvider(create: (context) => ChildBloc())
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'School System',
        // theme: AppTheme.lightTheme,
        theme: ThemeData.light(),
        routerConfig: AppRouter.router,
      ),
    );
  }
}
