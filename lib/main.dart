import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import './debug/bloc_observer.dart';
import './data/repositories/auth_repository.dart';
import './logic/bloc/auth/auth_bloc.dart';
import './logic/bloc/auth/auth_event.dart';
import './logic/bloc/auth/auth_state.dart';

// CEK BAIK-BAIK LOKASI FILE LOGIN KAMU:
// Kalau ada di dalam folder "pages", pakai ini:
import './ui/pages/login_page.dart';
import './ui/pages/dashboard_page.dart';
// TAPI, kalau file-nya langsung di dalam folder "ui" (tanpa folder pages), 
// ganti 2 baris di atas menjadi:
// import 'ui/login_page.dart';
// import 'ui/dashboard_page.dart';

void main() {
  Bloc.observer = AppBlocObserver();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (context) => AuthRepository(),
      child: BlocProvider(
        create: (context) => AuthBloc(
          repository: context.read<AuthRepository>(),
        )..add(AppStarted()), 
        child: MaterialApp(
          title: 'Peternakan App',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8b5cf6)),
            useMaterial3: true,
          ),
          home: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is Authenticated) {
                return const DashboardPage();
              }
              return const LoginPage();
            },
          ),
        ),
      ),
    );
  }
}