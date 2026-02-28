

import 'package:delivery_person_app/logic/cubits/home_screen_cubit.dart';
import 'package:delivery_person_app/screens/auth/splace_screen.dart';
import 'package:delivery_person_app/screens/home/popup/popup_screen.dart';
import 'package:delivery_person_app/screens/auth/sign_in.dart';
import 'package:delivery_person_app/screens/auth/signin_phone.dart';
import 'package:delivery_person_app/utils/preference_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'logic/cubits/delivery_person_cubit.dart';
import 'logic/repository.dart';


// void main() {
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return RepositoryProvider<DeliveryPersonRepository>(
//       create: (_) => DeliveryPersonRepository(),
//       child: BlocProvider<DeliveryPersonCubit>(
//         create: (context) =>
//             DeliveryPersonCubit(context.read<DeliveryPersonRepository>()),
//         child: MaterialApp(
//           debugShowCheckedModeBanner: false,
//           title: 'Delivery App',
//           home: SignIn(),
//         ),
//       ),
//     );
//   }
// }


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PreferenceManager.init();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown
  ]);
  runApp(MyApp());
}

class MyApp extends StatefulWidget {

  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

    DeliveryPersonRepository repository = DeliveryPersonRepository();


  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DeliveryPersonCubit>(
          create: (_) => DeliveryPersonCubit(repository),
        ),
        BlocProvider<HomeScreenCubit>(
          create: (_) => HomeScreenCubit(repository),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: "delivery_person_app",
        home: const SplashScreen(),
      ),
    );
  }
}




