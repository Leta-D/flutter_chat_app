part of 'container_bloc.dart';

abstract class ContainerEvent {}

class AddMediaToStoryEvent extends ContainerEvent {
  bool isGallerySource;
  bool isImage;

  AddMediaToStoryEvent({
    required this.isGallerySource,
    required this.isImage,
  });
}

class TabSelectedEvent extends ContainerEvent {
  int currentTabIndex;
  Widget currentWidget;
  DrawerSelection drawerSelection;
  String appBarTitle;

  TabSelectedEvent({
    required this.currentTabIndex,
    required this.currentWidget,
    required this.drawerSelection,
    required this.appBarTitle,
  });
}
