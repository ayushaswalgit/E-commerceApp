import 'package:ecommerce_app/cubit/bottom_bar_cubit.dart';
import 'package:ecommerce_app/cubit/cart_cubit.dart';
import 'package:ecommerce_app/cubit/order__cubit.dart';
import 'package:ecommerce_app/cubit/product_cubit.dart';
import 'package:ecommerce_app/firebase_options.dart';
import 'package:ecommerce_app/models/user_model.dart';
import 'package:ecommerce_app/ui/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'constants/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(UserModelAdapter());

  await Hive.openBox<UserModel>('userBox');
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await Supabase.initialize(
    url: 'https://ipnkjbmpstmdudzaznjb.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImlwbmtqYm1wc3RtZHVkemF6bmpiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTA3NDYzMDQsImV4cCI6MjA2NjMyMjMwNH0.3NIw19hFnBszsSWTA6gT29KeY5UFv5pcdgOhVDr1XrU',
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ProductCubit()),
        BlocProvider(create: (context) => OrderCubit()),

        BlocProvider(create: (context) => CartCubit()),
        BlocProvider(create: (context) => BottomBarCubit()),
      ],
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: AppTheme.lightTheme,
        home: SplashScreen(),
      ),
    );
  }
}
