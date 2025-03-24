import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:instaflutter/core/ui/theme/theme_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:instaflutter/core/model/channel_data_model.dart';
import 'package:instaflutter/core/ui/chat/chat/chat_screen.dart';
import 'package:instaflutter/core/ui/loading/loading_cubit.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/ui/auth/api/auth_api_manager.dart';
import 'package:instaflutter/instagram/ui/auth/authentication_bloc.dart';
import 'package:instaflutter/instagram/ui/auth/launcher/launcher_screen.dart';
import 'package:instaflutter/instagram/ui/profile/api/profile_api_manager.dart';

runInstagram() {
  return EasyLocalization(
    supportedLocales: const [Locale('en'), Locale('ar')],
    path: 'assets/translations',
    fallbackLocale: const Locale('en'),
    useOnlyLangCode: true,
    child: MultiRepositoryProvider(
      providers: [
        RepositoryProvider(
          create: (_) =>
              AuthenticationBloc(authenticationRepository: authApiManager),
        ),
        RepositoryProvider(create: (_) => LoadingCubit()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: MyApp(),
        builder: EasyLoading.init(),
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  MyAppState createState() => MyAppState();
}

class MyAppState extends State<MyApp> with WidgetsBindingObserver {
  /// this key is used to navigate to the appropriate screen when the
  /// notification is clicked from the system tray
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey(
    debugLabel: 'Main Navigator',
  );

  /// a stream to listen for firebase messaging token changes
  StreamSubscription? tokenStream;

  /// true when firebase has been initialized
  bool _initialized = false;

  /// true if firebase had an error during initialization
  bool _error = false;

  /// we attempt to initialize firebase app
  void initializeFlutterFire() async {
    try {
      /// configure the firebase messaging , required for notifications handling
      RemoteMessage? initialMessage = await FirebaseMessaging.instance
          .getInitialMessage();
      if (initialMessage != null) {
        if (!mounted) return;
        _handleNotification(initialMessage.data, navigatorKey, context);
      }
      FirebaseMessaging.onMessageOpenedApp.listen((
        RemoteMessage? remoteMessage,
      ) {
        if (remoteMessage != null) {
          if (!mounted) return;
          _handleNotification(remoteMessage.data, navigatorKey, context);
        }
      });
      if (!Platform.isIOS) {
        FirebaseMessaging.onBackgroundMessage(backgroundMessageHandler);
      }

      /// listen to firebase token changes and update the user object in the
      /// database with it's new token
      tokenStream = FirebaseMessaging.instance.onTokenRefresh.listen((event) {
        if (!mounted) return;
        if (BlocProvider.of<AuthenticationBloc>(context).user != null) {
          debugPrint('token $event');
          BlocProvider.of<AuthenticationBloc>(context).user!.pushToken = event;
          profileApiManager.updateCurrentUser(
            BlocProvider.of<AuthenticationBloc>(context).user!,
          );
        }
      });
      setState(() {
        _initialized = true;
      });
    } catch (e) {
      /// Set `_error` state to true if Firebase initialization fails
      setState(() {
        _error = true;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    initializeFlutterFire();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  Widget build(BuildContext context) {
    /// Show error message if initialization failed
    if (_error) {
      return MaterialApp(
        home: Container(
          color: Colors.white,
          child: const Center(
            child: Column(
              children: [
                Icon(Icons.error_outline, color: Colors.red, size: 25),
                SizedBox(height: 16),
                Text(
                  'Failed to initialise firebase!',
                  style: TextStyle(color: Colors.red, fontSize: 25),
                ),
              ],
            ),
          ),
        ),
      );
    }

    /// Show a loader until FlutterFire is initialized
    if (!_initialized) {
      return Container(
        color: Colors.white,
        child: const Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    /// our main app
    return BlocProvider(
      create: (context) => ThemeCubit(),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            themeMode: themeMode,
            title: appName.tr(),
            theme: ThemeData(
              scaffoldBackgroundColor: Colors.white,
              brightness: Brightness.light,
              hintColor: Colors.grey.shade700,
              iconTheme: const IconThemeData(color: Colors.black),
              snackBarTheme: const SnackBarThemeData(
                contentTextStyle: TextStyle(color: Colors.white),
              ),
              bottomSheetTheme: BottomSheetThemeData(
                backgroundColor: Colors.white.withOpacity(.9),
              ),
              appBarTheme: const AppBarTheme(
                foregroundColor: Colors.white,
                centerTitle: true,
                // color: Colors.white,
                elevation: 0,
                actionsIconTheme: IconThemeData(color: Color(colorPrimary)),
                iconTheme: IconThemeData(color: Color(colorPrimary)),
                titleTextStyle: TextStyle(
                  color: Colors.black,
                  fontSize: 17.0,
                  letterSpacing: 0,
                  fontWeight: FontWeight.w700,
                ),
                systemOverlayStyle: SystemUiOverlayStyle.dark,
              ),
              colorScheme: ColorScheme.fromSwatch().copyWith(
                secondary: const Color(colorAccent),
                primary: const Color(colorPrimary),
                surface: Colors.white,
                onSurface: Colors.black87,
                secondaryContainer: const Color(colorPrimary),
                surfaceContainerHighest: Colors.white,
                brightness: Brightness.light,
              ),
            ),
            darkTheme: ThemeData(
              scaffoldBackgroundColor: const Color(0xFF303030),
              brightness: Brightness.dark,
              hintColor: Colors.grey.shade400,
              bottomNavigationBarTheme: const BottomNavigationBarThemeData(
                backgroundColor: Colors.red, // Dark theme background color
              ),
              iconTheme: const IconThemeData(color: Colors.white),
              popupMenuTheme: const PopupMenuThemeData(
                color: Color(0xFF424242),
                textStyle: TextStyle(color: Colors.white, fontSize: 16),
              ),
              snackBarTheme: const SnackBarThemeData(
                contentTextStyle: TextStyle(color: Colors.white),
              ),
              listTileTheme: ListTileThemeData(
                tileColor: const Color(0xFF303030),
                selectedTileColor: Colors.grey.shade800,
                selectedColor: const Color(colorPrimary),
                iconColor: Colors.white,
                textColor: Colors.white,
              ),
              appBarTheme: AppBarTheme(
                systemOverlayStyle: SystemUiOverlayStyle.light,
                titleTextStyle: TextStyle(
                  color: Colors.grey.shade200,
                  fontSize: 17.0,
                  letterSpacing: 0,
                  fontWeight: FontWeight.w700,
                ),
                iconTheme: IconThemeData(color: Colors.grey.shade200),
                actionsIconTheme: IconThemeData(color: Colors.grey.shade200),
                backgroundColor: const Color(0xFF424242),
                centerTitle: true,
              ),
              drawerTheme: const DrawerThemeData(
                backgroundColor: Color(0xFF303030),
              ),
              cardTheme: const CardThemeData(color: Color(0xFF424242)),
              bottomSheetTheme: const BottomSheetThemeData(
                backgroundColor: Color(0xFF424242),
              ),
              dialogTheme: const DialogThemeData(
                backgroundColor: Color(0xFF424242),
              ),
              colorScheme: ColorScheme.fromSwatch().copyWith(
                secondary: const Color(colorAccent),
                primary: const Color(colorPrimary),
                surface: Colors.grey.shade300,
                onSurface: Colors.white70,
                secondaryContainer: const Color(0xFF424242),
                surfaceContainerHighest: const Color(0xFF303030),
                brightness: Brightness.dark,
              ),
            ),
            debugShowCheckedModeBanner: false,
            color: const Color(colorPrimary),
            home: const LauncherScreen(),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    /// cancel the stream to avoid memory leaks
    tokenStream?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    /// if we are logged in, we attempt to update the user online status and
    /// lastSeenTimestamp based on AppLifecycleState state
    if (auth.FirebaseAuth.instance.currentUser != null &&
        BlocProvider.of<AuthenticationBloc>(context).user != null) {
      if (state == AppLifecycleState.paused) {
        /// user is offline
        /// pause token stream
        tokenStream?.pause();

        /// set active flag to false
        BlocProvider.of<AuthenticationBloc>(context).user!.active = false;

        /// update lastOnlineTimestamp field
        BlocProvider.of<AuthenticationBloc>(context).user!.lastOnlineTimestamp =
            Timestamp.now().seconds;

        /// update user object in the firestore database to persist changes
        profileApiManager.updateCurrentUser(
          BlocProvider.of<AuthenticationBloc>(context).user!,
        );
      } else if (state == AppLifecycleState.resumed) {
        /// user is online
        /// resume token stream
        tokenStream?.resume();

        /// set active flag to true
        BlocProvider.of<AuthenticationBloc>(context).user!.active = true;

        /// update user object in the firestore database to persist changes
        profileApiManager.updateCurrentUser(
          BlocProvider.of<AuthenticationBloc>(context).user!,
        );
      }
    }
  }
}

/// this faction is called when the notification is clicked from system tray
/// when the app is in the background or completely killed
void _handleNotification(
  Map<String, dynamic> message,
  GlobalKey<NavigatorState> navigatorKey,
  BuildContext context,
) {
  /// right now we only handle click actions on chat messages only
  try {
    if (message.containsKey('channelDataModel')) {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => ChatWrapperWidget(
            channelDataModel: ChannelDataModel.fromJson(
              jsonDecode(message['channelDataModel']),
              navigatorKey.currentContext
                      ?.read<AuthenticationBloc>()
                      .user!
                      .userID ??
                  '',
            ),
            currentUser: context.read<AuthenticationBloc>().user!,
            colorAccent: const Color(colorAccent),
            colorPrimary: const Color(colorPrimary),
          ),
        ),
      );
    }
  } catch (e, s) {
    debugPrint('MyAppState._handleNotification $e $s');
  }
}

/// this faction is called when the user receives a notification while the
/// app is in the background or completely killed
Future<dynamic> backgroundMessageHandler(RemoteMessage remoteMessage) async {
  await Firebase.initializeApp();
  Map<dynamic, dynamic> message = remoteMessage.data;

  if (message.containsKey('notification')) {
    // Handle notification message
    // final dynamic notification = message['notification'];
    debugPrint('backgroundMessageHandler message.containsKey(notification)');
  }

  // Or do other work.
}
