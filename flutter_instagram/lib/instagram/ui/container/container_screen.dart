import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/core/ui/chat/conversation/conversations_screen.dart';
import 'package:instaflutter/core/ui/chat/create_group/create_group_screen.dart';

import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/core/utils/user_report/api/api_manager.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/contacts/contacts/contacts_screen.dart';
import 'package:instaflutter/instagram/ui/container/container_bloc.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/feed_api_manager.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/post_composer/post_composer.dart';
import 'package:instaflutter/instagram/ui/instagram_module/discover/discover_screen.dart';
import 'package:instaflutter/instagram/ui/instagram_module/home_feed/home_feed_bloc.dart';
import 'package:instaflutter/instagram/ui/instagram_module/home_feed/home_feed_screen.dart';
import 'package:instaflutter/instagram/ui/instagram_module/post_story/post_story_screen.dart';
import 'package:instaflutter/instagram/ui/notifications/notifications_screen.dart';
import 'package:instaflutter/instagram/ui/profile/profile/profile_screen.dart';

enum DrawerSelection { feed, discover, conversations, friends, profile }

class ContainerWrapperWidget extends StatelessWidget {
  final InstagramUser currentUser;

  const ContainerWrapperWidget({super.key, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => HomeFeedBloc(
            currentUser: currentUser,
            feedRepository: feedApiManager,
            userReportRepository: userReportingApiManager,
          ),
        ),
        BlocProvider(create: (context) => ContainerBloc()),
      ],
      child: ContainerScreen(user: currentUser),
    );
  }
}

class ContainerScreen extends StatefulWidget {
  final InstagramUser user;

  const ContainerScreen({super.key, required this.user});

  @override
  State<ContainerScreen> createState() {
    return _ContainerScreen();
  }
}

class _ContainerScreen extends State<ContainerScreen> {
  late InstagramUser currentUser;
  String _appBarTitle = 'Feed'.tr();

  int _selectedTapIndex = 0;

  late Widget _currentWidget;
  DrawerSelection _drawerSelection = DrawerSelection.feed;

  @override
  void initState() {
    super.initState();
    currentUser = widget.user;
    _currentWidget = HomeFeedScreen(currentUser: currentUser);

    /// On iOS, we request notification permissions, Does nothing and returns null on Android
    FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ContainerBloc, ContainerState>(
      listener: (context, state) {
        if (state is MediaSelectedState) {
          push(
            context,
            PostStoryWrapperWidget(
              currentUser: currentUser,
              storyFile: state.mediaFile,
              storyType: state.mediaType,
            ),
          );
        } else if (state is TabSelectedState) {
          _currentWidget = state.currentWidget;
          _selectedTapIndex = state.currentTabIndex;
          _appBarTitle = state.appBarTitle;
          _drawerSelection = state.drawerSelection;
        }
      },
      builder: (context, state) => Scaffold(
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedTapIndex,
          onTap: (index) {
            switch (index) {
              case 0:
                context.read<ContainerBloc>().add(
                  TabSelectedEvent(
                    appBarTitle: 'Instagram'.tr(),
                    currentTabIndex: 0,
                    drawerSelection: DrawerSelection.feed,
                    currentWidget: HomeFeedScreen(currentUser: currentUser),
                  ),
                );
                break;
              case 1:
                context.read<ContainerBloc>().add(
                  TabSelectedEvent(
                    appBarTitle: 'Explore'.tr(),
                    currentTabIndex: 1,
                    drawerSelection: DrawerSelection.discover,
                    currentWidget: DiscoverFeedWrapperWidget(
                      currentUser: currentUser,
                    ),
                  ),
                );
                break;
              case 2:
                context.read<ContainerBloc>().add(
                  TabSelectedEvent(
                    appBarTitle: 'Messages'.tr(),
                    currentTabIndex: 2,
                    drawerSelection: DrawerSelection.conversations,
                    currentWidget: ConversationsWrapperWidget(
                      user: currentUser,
                    ),
                  ),
                );
                break;
              case 3:
                context.read<ContainerBloc>().add(
                  TabSelectedEvent(
                    appBarTitle: 'People'.tr(),
                    currentTabIndex: 3,
                    drawerSelection: DrawerSelection.friends,
                    currentWidget: ContactsScreenWrapper(user: currentUser),
                  ),
                );
                break;
              case 4:
                context.read<ContainerBloc>().add(
                  TabSelectedEvent(
                    appBarTitle: 'Profile'.tr(),
                    currentTabIndex: 4,
                    drawerSelection: DrawerSelection.profile,
                    currentWidget: ProfileWrapperWidget(
                      profileID: currentUser.userID,
                      fromContainer: true,
                      currentUser: currentUser,
                    ),
                  ),
                );
                break;
            }
          },
          unselectedItemColor: Colors.grey,
          selectedItemColor: const Color(colorPrimary),
          items: [
            BottomNavigationBarItem(
              backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
              icon: const Icon(CupertinoIcons.home),
              label: 'Instagram'.tr(),
            ),
            BottomNavigationBarItem(
              backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
              icon: const Icon(CupertinoIcons.search),
              label: 'Explore'.tr(),
            ),
            BottomNavigationBarItem(
              backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
              icon: const Icon(CupertinoIcons.conversation_bubble),
              label: 'Messages'.tr(),
            ),
            BottomNavigationBarItem(
              backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
              icon: const Icon(CupertinoIcons.person_2),
              label: 'People'.tr(),
            ),
            BottomNavigationBarItem(
              backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
              icon: const Icon(CupertinoIcons.person),
              label: 'Profile'.tr(),
            ),
          ],
        ),
        appBar: AppBar(
          title: Text(_appBarTitle),
          leading: _drawerSelection == DrawerSelection.feed
              ? IconButton(
                  tooltip: 'Add story'.tr(),
                  icon: Icon(
                    CupertinoIcons.camera,
                    color: isDarkMode(context)
                        ? Colors.grey.shade200
                        : Colors.black,
                  ),
                  onPressed: () => _showStoryMenu(),
                )
              : null,
          actions: [
            if (_drawerSelection == DrawerSelection.feed)
              IconButton(
                tooltip: 'Create new post'.tr(),
                icon: Image.asset(
                  'assets/images/create_post_img.png',
                  width: 24,
                  height: 24,
                  color: isDarkMode(context)
                      ? Colors.grey.shade200
                      : Colors.black,
                ),
                onPressed: () =>
                    push(context, PostComposer(currentUser: currentUser)),
              ),
            if (_drawerSelection == DrawerSelection.conversations)
              IconButton(
                tooltip: 'Create group chat'.tr(),
                icon: Image.asset(
                  'assets/images/create_post_img.png',
                  width: 24,
                  height: 24,
                  color: isDarkMode(context)
                      ? Colors.grey.shade200
                      : Colors.black,
                ),
                onPressed: () => push(
                  context,
                  CreateGroupWrapperWidget(
                    colorPrimary: const Color(colorPrimary),
                    colorAccent: const Color(colorAccent),
                    currentUser: currentUser,
                  ),
                ),
              ),
            if (_drawerSelection == DrawerSelection.profile)
              IconButton(
                tooltip: 'Notifications'.tr(),
                icon: const Icon(
                  CupertinoIcons.bell_solid,
                  color: Color(colorPrimary),
                ),
                onPressed: () => push(
                  context,
                  NotificationsWrapperWidget(currentUser: currentUser),
                ),
              ),
          ],
        ),
        body: _currentWidget,
      ),
    );
  }

  _showStoryMenu() {
    showCupertinoModalPopup(
      context: context,
      builder: (builderContext) => CupertinoActionSheet(
        message: const Text(
          'Add To Your Story',
          style: TextStyle(fontSize: 15.0),
        ).tr(),
        actions: [
          CupertinoActionSheetAction(
            isDefaultAction: false,
            onPressed: () {
              Navigator.pop(builderContext);
              context.read<ContainerBloc>().add(
                AddMediaToStoryEvent(isGallerySource: true, isImage: true),
              );
            },
            child: const Text('Choose image from gallery').tr(),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: false,
            onPressed: () {
              Navigator.pop(builderContext);
              context.read<ContainerBloc>().add(
                AddMediaToStoryEvent(isGallerySource: false, isImage: true),
              );
            },
            child: const Text('Take a picture').tr(),
          ),
          CupertinoActionSheetAction(
            isDefaultAction: false,
            onPressed: () {
              Navigator.pop(builderContext);
              context.read<ContainerBloc>().add(
                AddMediaToStoryEvent(isGallerySource: true, isImage: false),
              );
            },
            child: const Text('Choose video from gallery').tr(),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: false,
            onPressed: () {
              Navigator.pop(builderContext);
              context.read<ContainerBloc>().add(
                AddMediaToStoryEvent(isGallerySource: false, isImage: false),
              );
            },
            child: const Text('Record video').tr(),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancel').tr(),
          onPressed: () {
            Navigator.pop(builderContext);
          },
        ),
      ),
    );
  }
}
