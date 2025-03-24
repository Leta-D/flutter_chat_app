import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/core/ui/loading/loading_cubit.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/auth/authentication_bloc.dart';
import 'package:instaflutter/instagram/ui/auth/reauth_user/reauth_user_screen.dart';
import 'package:instaflutter/instagram/ui/auth/welcome/welcome_screen.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/feed_api_manager.dart';
import 'package:instaflutter/instagram/ui/profile/account_details/account_details_screen.dart';
import 'package:instaflutter/instagram/ui/profile/api/profile_api_manager.dart';
import 'package:instaflutter/instagram/ui/profile/contact_us/contact_us_screen.dart';
import 'package:instaflutter/instagram/ui/profile/profile/profile_bloc.dart';
import 'package:instaflutter/instagram/ui/profile/settings/settings_screen.dart';

class ProfileSettingsWrapperWidget extends StatelessWidget {
  final InstagramUser currentUser;

  const ProfileSettingsWrapperWidget({super.key, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProfileBloc(
        currentUser: currentUser,
        profileRepository: profileApiManager,
        feedRepository: feedApiManager,
      ),
      child: ProfileSettingsScreen(currentUser: currentUser),
    );
  }
}

class ProfileSettingsScreen extends StatefulWidget {
  final InstagramUser currentUser;

  const ProfileSettingsScreen({super.key, required this.currentUser});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  late InstagramUser currentUser;

  @override
  void initState() {
    super.initState();
    currentUser = widget.currentUser;
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthenticationBloc, AuthenticationState>(
          listener: (context, state) {
            context.read<LoadingCubit>().hideLoading();
            if (state.authState == AuthState.unauthenticated) {
              pushAndRemoveUntil(context, const WelcomeScreen(), false);
            }
          },
        ),
        BlocListener<ProfileBloc, ProfileState>(
          listener: (context, state) async {
            if (state is ReauthRequiredState) {
              bool? result = await showDialog(
                context: context,
                builder: (context) => ReAuthUserScreen(
                  provider: state.authProvider,
                  currentEmail: auth.FirebaseAuth.instance.currentUser!.email,
                  phoneNumber:
                      auth.FirebaseAuth.instance.currentUser!.phoneNumber,
                  isDeleteUser: true,
                ),
              );
              if (result != null && result) {
                if (!mounted) return;
                context.read<AuthenticationBloc>().add(UserDeletedEvent());
              }
            } else if (state is DeleteUserConfirmationState) {
              bool? result;
              String title = 'Account Deletion'.tr();
              String content =
                  'Are you sure you want to delete your account? This can not be undone.'
                      .tr();
              if (Platform.isIOS) {
                await showCupertinoDialog(
                    context: context,
                    builder: (context) => CupertinoAlertDialog(
                          title: Text(title),
                          content: Text(content),
                          actions: [
                            TextButton(
                              onPressed: () {
                                result = true;
                                Navigator.pop(context);
                              },
                              child: const Text('Yes').tr(),
                            ),
                            TextButton(
                              onPressed: () {
                                result = false;
                                Navigator.pop(context);
                              },
                              child: const Text('No').tr(),
                            ),
                          ],
                        ));
              } else {
                await showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(title),
                    content: Text(content),
                    actions: [
                      TextButton(
                        onPressed: () {
                          result = true;
                          Navigator.pop(context);
                        },
                        child: const Text('Yes').tr(),
                      ),
                      TextButton(
                        onPressed: () {
                          result = false;
                          Navigator.pop(context);
                        },
                        child: const Text('No').tr(),
                      ),
                    ],
                  ),
                );
              }
              if (result != null && result!) {
                if (!mounted) return;
                context.read<LoadingCubit>().showLoading(
                      context,
                      'Deleting account...'.tr(),
                      false,
                      const Color(colorPrimary),
                    );
                context.read<ProfileBloc>().add(DeleteUserConfirmedEvent());
              }
            } else if (state is UserDeletedState) {
              context.read<LoadingCubit>().hideLoading();
              context.read<AuthenticationBloc>().add(UserDeletedEvent());
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Profile Settings',
          ).tr(),
        ),
        body: SingleChildScrollView(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'General',
                style: TextStyle(
                    color:
                        isDarkMode(context) ? Colors.white54 : Colors.black54,
                    fontSize: 17),
              ).tr(),
            ),
            CupertinoButton(
              borderRadius: BorderRadius.circular(0),
              color: isDarkMode(context) ? Colors.black38 : Colors.white,
              onPressed: () async {
                await push(context,
                    AccountDetailsWrapperWidget(user: widget.currentUser));
                if (!mounted) return;
                currentUser = context.read<AuthenticationBloc>().user!;
                context.read<ProfileBloc>().add(
                    InvalidateUserObjectEvent(newUser: widget.currentUser));
              },
              child: Text(
                'Account Details'.tr(),
                style:
                    const TextStyle(fontSize: 16, color: Color(colorPrimary)),
              ),
            ),
            const Divider(
              height: 0,
            ),
            CupertinoButton(
              borderRadius: BorderRadius.circular(0),
              onPressed: () {
                push(context, SettingsScreen(user: widget.currentUser));
              },
              color: isDarkMode(context) ? Colors.black38 : Colors.white,
              child: const Text(
                'Settings',
                style: TextStyle(fontSize: 16, color: Color(colorPrimary)),
              ).tr(),
            ),
            const Divider(
              height: 0,
            ),
            CupertinoButton(
              borderRadius: BorderRadius.circular(0),
              color: isDarkMode(context) ? Colors.black38 : Colors.white,
              onPressed: () =>
                  context.read<ProfileBloc>().add(TryToDeleteUserEvent()),
              child: Text(
                'Delete Account'.tr(),
                style:
                    const TextStyle(fontSize: 16, color: Color(colorPrimary)),
              ),
            ),
            const Divider(
              height: 0,
            ),
            CupertinoButton(
              borderRadius: BorderRadius.circular(0),
              onPressed: () {
                push(context, const ContactUsScreen());
              },
              color: isDarkMode(context) ? Colors.black38 : Colors.white,
              child: const Text(
                'Contact Us',
                style: TextStyle(fontSize: 16, color: Color(colorPrimary)),
              ).tr(),
            ),
            const Divider(
              height: 0,
            ),
            CupertinoButton(
              borderRadius: BorderRadius.circular(0),
              color: isDarkMode(context) ? Colors.black38 : Colors.white,
              onPressed: () {
                context.read<LoadingCubit>().showLoading(
                      context,
                      'Logging out...'.tr(),
                      false,
                      const Color(colorPrimary),
                    );
                context
                    .read<AuthenticationBloc>()
                    .add(LogoutEvent(widget.currentUser));
              },
              padding: const EdgeInsets.only(top: 12, bottom: 12),
              child: const Text(
                'Logout',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ).tr(),
            ),
          ],
        )),
      ),
    );
  }
}
