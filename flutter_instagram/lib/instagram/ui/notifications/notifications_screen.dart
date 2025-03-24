import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:instaflutter/constants.dart';
import 'package:instaflutter/core/model/notification_model.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/notifications/api/notifications_api_manager.dart';
import 'package:instaflutter/instagram/ui/notifications/api/notifications_data_factory.dart';
import 'package:instaflutter/instagram/ui/notifications/notifications_bloc.dart';

class NotificationsWrapperWidget extends StatelessWidget {
  final InstagramUser currentUser;

  const NotificationsWrapperWidget({super.key, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NotificationsBloc(
        notificationsRepository: notificationsApiManager,
        userID: currentUser.userID,
      ),
      child: const NotificationsScreen(),
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final PagingController<int, NotificationModel> _notificationsController;

  // Completers map so fetchPage can await the BLoC response.
  final Map<int, Completer<List<NotificationModel>>> _pendingFetchCompleters =
      {};

  NotificationsDataFactory notificationsDataFactory =
      NotificationsDataFactory();
  int pageSize = pageSizeLimit;

  @override
  void initState() {
    super.initState();

    // We want the very first pageKey to be -1 (to preserve old behavior).
    // getNextPageKey computes the next page key from current state's keys.
    _notificationsController = PagingController<int, NotificationModel>(
      getNextPageKey: (PagingState<int, NotificationModel> state) {
        // If no keys yet, return -1 as the first page key.
        // Otherwise append +1 to the last key.
        final last = state.keys?.last ?? -2; // -2 + 1 => -1 first
        return last + 1;
      },
      fetchPage: (int pageKey) {
        // Create a completer that will be completed when the BLoC emits the page.
        final completer = Completer<List<NotificationModel>>();
        _pendingFetchCompleters[pageKey] = completer;

        // Dispatch the BLoC event. The BLoC should eventually emit
        // NewNotificationsPageState with oldPageKey equal to this pageKey.
        context.read<NotificationsBloc>().add(
          FetchNotificationsPageEvent(page: pageKey, size: pageSize),
        );

        // Return the future so the controller can append the page when the
        // completer completes (or show error if it completes with error).
        return completer.future;
      },
    );
  }

  @override
  void dispose() {
    // Dispose controller and clear any leftover completers with errors
    for (final c in _pendingFetchCompleters.values) {
      if (!c.isCompleted) {
        c.completeError(StateError('Disposed before completion'));
      }
    }
    _pendingFetchCompleters.clear();
    _notificationsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications').tr()),
      body: BlocConsumer<NotificationsBloc, NotificationsState>(
        listener: (context, state) {
          // Handle bloc-driven events and complete pending fetches
          if (state is NewNotificationsPageState) {
            // If the bloc returns a page, complete the corresponding completer.
            // The controller will automatically add the page when the future resolves.
            final completer = _pendingFetchCompleters.remove(state.oldPageKey);
            if (completer != null && !completer.isCompleted) {
              completer.complete(state.newPage);
            } else {
              // no matching completer — that can happen if we updated state
              // outside of the fetchPage flow; in that case update the controller manually.
              final isLastPage = state.newPage.length < pageSize;
              _notificationsController.value = _notificationsController.value
                  .copyWith(
                    pages: [...?_notificationsController.pages, state.newPage],
                    keys: [...?_notificationsController.keys, state.oldPageKey],
                    hasNextPage: !isLastPage,
                    error: null,
                    isLoading: false,
                  );
            }

            // Keep a historical copy if your factory needs it.
            notificationsDataFactory.appendHistoricalNotifications(
              state.newPage,
            );
          } else if (state is NotificationsPageErrorState) {
            // If an error occurs, complete any pending completers with error so fetchPage futures end.
            if (_pendingFetchCompleters.isNotEmpty) {
              for (final c in _pendingFetchCompleters.values) {
                if (!c.isCompleted) {
                  c.completeError(state.error ?? Exception('Unknown error'));
                }
              }
              _pendingFetchCompleters.clear();
            }

            // Also update the controller's error (so the UI shows the error).
            _notificationsController.value = _notificationsController.value
                .copyWith(error: state.error, isLoading: false);
          } else if (state is UpdateLiveNotificationsState) {
            // Your old code replaced the flattened itemList with getAllNotifications().
            // Now we replace pages with a single page containing the flattened list.
            notificationsDataFactory.newLiveNotifications =
                state.liveNotifications;
            final all = notificationsDataFactory.getAllNotifications();

            _notificationsController
                .value = _notificationsController.value.copyWith(
              pages: [all],
              // keep previous keys if you want; here we reset keys (you can change it).
              keys: null,
              hasNextPage: _notificationsController.hasNextPage,
              error: null,
              isLoading: false,
            );
          } else if (state is UpdatedNotificationState) {
            // Mark a single notification as seen. Use controller.mapItems for convenience.
            _notificationsController.mapItems((notification) {
              if (notification.id == state.notificationID) {
                notification.seen = true;
              }
              return notification;
            });
          }
        },
        builder: (context, blocState) {
          // The Paged widgets now expect a PagingState + fetchNextPage.
          // Wrap the PagedListView with PagingListener which listens to our controller.
          return PagingListener<int, NotificationModel>(
            controller: _notificationsController,
            builder: (context, pagingState, fetchNextPage) {
              return RefreshIndicator(
                onRefresh: () async {
                  // refresh restarts pagination (cancels ongoing operation + restarts)
                  _notificationsController.refresh();
                  return;
                },
                child: PagedListView<int, NotificationModel>.separated(
                  // use the paging state provided by the listener
                  state: pagingState,
                  fetchNextPage: fetchNextPage,
                  separatorBuilder: (context, index) => const Divider(),
                  builderDelegate: PagedChildBuilderDelegate<NotificationModel>(
                    invisibleItemsThreshold: 5, // moved here from controller
                    noItemsFoundIndicatorBuilder: (_) => Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Center(
                        child: showEmptyState(
                          'No Notifications Found'.tr(),
                          'You can find all your important notifications here.'
                              .tr(),
                        ),
                      ),
                    ),
                    firstPageProgressIndicatorBuilder: (_) => const Center(
                      child: CircularProgressIndicator.adaptive(),
                    ),
                    itemBuilder: (context, notification, index) =>
                        NotificationTile(notification: notification),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class NotificationTile extends StatelessWidget {
  final NotificationModel notification;

  const NotificationTile({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    Map? notificationMetaData = notification.initNotification();
    return Container(
      color: !notification.seen
          ? Colors.lightBlueAccent.shade100.withOpacity(0.2)
          : null,
      child: ListTile(
        enabled: !notification.seen,
        onTap: notification.seen
            ? null
            : () => context.read<NotificationsBloc>().add(
                UpdateNotificationEvent(notificationID: notification.id),
              ),
        leading: notificationMetaData != null
            ? notification.type != 'chat_message'
                  ? displayCircleImage(
                      notificationMetaData['profilePictureURL'] ?? '',
                      40,
                      true,
                    )
                  : const Icon(
                      CupertinoIcons.chat_bubble_fill,
                      size: 35,
                      color: Color(colorPrimary),
                    )
            : const Icon(
                CupertinoIcons.bell_solid,
                size: 35,
                color: Color(colorPrimary),
              ),
        title: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: notification.title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDarkMode(context)
                      ? Colors.grey.shade300
                      : Colors.black,
                  fontSize: 17,
                ),
              ),
              TextSpan(
                text: '  ${notification.notificationBody}',
                style: TextStyle(
                  color: isDarkMode(context)
                      ? Colors.grey.shade200
                      : Colors.grey.shade800,
                  fontSize: 17,
                ),
              ),
            ],
          ),
        ),
        subtitle: Text(formatTimestamp(notification.createdAt)),
      ),
    );
  }
}
