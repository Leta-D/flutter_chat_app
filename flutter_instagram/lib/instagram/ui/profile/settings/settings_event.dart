part of 'settings_bloc.dart';

abstract class SettingsEvent {}

class SettingsChangedEvent extends SettingsEvent {}

class SaveSettingsEvent extends SettingsEvent {
  InstagramUser currentUser;

  SaveSettingsEvent({required this.currentUser});
}
