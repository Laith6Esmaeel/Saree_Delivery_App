import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/network/captain_reverb_service.dart';
import 'core/network/dio_client.dart';
import 'core/theme/app_theme.dart';
import 'logic/auth/captain_auth_bloc.dart';
import 'logic/duty/captain_duty_bloc.dart';
import 'logic/order/captain_order_bloc.dart';
import 'presentation/screens/auth/captain_login_screen.dart';
import 'presentation/screens/captain_main_shell.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final dioClient = DioClient(prefs);

  runApp(SareeCaptainApp(prefs: prefs, dioClient: dioClient));
}

class SareeCaptainApp extends StatelessWidget {
  final SharedPreferences prefs;
  final DioClient dioClient;

  const SareeCaptainApp({super.key, required this.prefs, required this.dioClient});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<DioClient>.value(value: dioClient),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => CaptainAuthBloc(client: dioClient, prefs: prefs)..add(CheckCaptainSessionEvent()),
          ),
          BlocProvider(create: (_) => CaptainDutyBloc(dioClient)),
          BlocProvider(
            create: (_) => CaptainOrderBloc(
              client: dioClient,
              reverbService: CaptainReverbService(dioClient.dio),
            ),
          ),
        ],
        child: MaterialApp(
          title: 'سريع كابتن - سريع ما بضيع',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          locale: const Locale('ar', 'SY'),
          supportedLocales: const [Locale('ar', 'SY')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: BlocBuilder<CaptainAuthBloc, CaptainAuthState>(
            builder: (context, state) {
              if (state is CaptainAuthInitial) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator(color: AppTheme.primaryRed)),
                );
              }
              if (state is CaptainAuthenticated) {
                return CaptainMainShell(user: state.user);
              }
              return const CaptainLoginScreen();
            },
          ),
        ),
      ),
    );
  }
}