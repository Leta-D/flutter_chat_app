import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:instaflutter/core/ui/theme/theme_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/core/ui/loading/loading_cubit.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/auth/authentication_bloc.dart';
import 'package:instaflutter/instagram/ui/profile/api/profile_api_manager.dart';
import 'package:instaflutter/instagram/ui/profile/settings/settings_bloc.dart';

class SettingsScreen extends StatefulWidget {
  final InstagramUser user;

  const SettingsScreen({super.key, required this.user});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late InstagramUser user;
  late bool _allowPushNotifications;

  @override
  void initState() {
    super.initState();
    user = widget.user;
    _allowPushNotifications = user.settings.allowPushNotifications;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SettingsBloc(profileRepository: profileApiManager),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: isDarkMode(context)
                  ? null
                  : const Color(colorPrimary),
              iconTheme: IconThemeData(
                color: isDarkMode(context)
                    ? Colors.grey.shade200
                    : Colors.white,
              ),
              title: Text(
                'Settings',
                style: TextStyle(
                  color: isDarkMode(context)
                      ? Colors.grey.shade200
                      : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ).tr(),
              centerTitle: true,
              actions: [
                IconButton(
                  icon: Icon(
                    isDarkMode(context) ? Icons.light_mode : Icons.dark_mode,
                  ),
                  onPressed: () {
                    context.read<ThemeCubit>().toggleTheme();
                  },
                  color: isDarkMode(context)
                      ? Colors.grey.shade200
                      : Colors.white,
                  tooltip: 'Toggle Theme'.tr(),
                ),
              ],
            ),
            body: BlocConsumer<SettingsBloc, SettingsState>(
              listener: (context, state) {
                if (state is SettingsSavedState) {
                  context.read<LoadingCubit>().hideLoading();
                  BlocProvider.of<AuthenticationBloc>(context).user = user;
                  showSnackBar(context, 'Settings saved successfully'.tr());
                }
              },
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Material(
                      elevation: 2,
                      color: Theme.of(context).scaffoldBackgroundColor,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(
                              right: 16.0,
                              left: 16,
                              top: 16,
                            ),
                            child: Text(
                              'General',
                              style: TextStyle(
                                color: isDarkMode(context)
                                    ? Colors.white54
                                    : Colors.black54,
                                fontSize: 18,
                              ),
                            ).tr(),
                          ),
                          SwitchListTile.adaptive(
                            activeThumbColor: const Color(colorAccent),
                            activeTrackColor: const Color(colorAccent),
                            // activeColor: const Color(colorAccent),
                            title: Text(
                              'Allow Push Notifications',
                              style: TextStyle(
                                fontSize: 17,
                                color: isDarkMode(context)
                                    ? Colors.white
                                    : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ).tr(),
                            value: _allowPushNotifications,
                            onChanged: (bool newValue) {
                              _allowPushNotifications = newValue;
                              context.read<SettingsBloc>().add(
                                SettingsChangedEvent(),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 32.0, bottom: 16),
                      child: Material(
                        elevation: 2,
                        color: Theme.of(context).scaffoldBackgroundColor,
                        child: CupertinoButton(
                          padding: const EdgeInsets.all(12.0),
                          onPressed: () {
                            user.settings.allowPushNotifications =
                                _allowPushNotifications;
                            context.read<LoadingCubit>().showLoading(
                              context,
                              'Saving changes...'.tr(),
                              false,
                              const Color(colorPrimary),
                            );
                            context.read<SettingsBloc>().add(
                              SaveSettingsEvent(currentUser: user),
                            );
                          },
                          color: Theme.of(
                            context,
                          ).colorScheme.secondaryContainer,
                          child: Text(
                            'Save',
                            style: TextStyle(
                              fontSize: 18,
                              color: isDarkMode(context)
                                  ? const Color(colorPrimary)
                                  : Colors.white,
                            ),
                          ).tr(),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
