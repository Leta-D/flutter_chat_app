part of 'filters_bloc.dart';

abstract class FiltersEvent {}

class FilterSelectedEvent extends FiltersEvent {
  ColorFilter filter;
  int imageIndex;
  GlobalKey boundaryKey;

  FilterSelectedEvent({
    required this.filter,
    required this.imageIndex,
    required this.boundaryKey,
  });
}

class ApplyFiltersEvent extends FiltersEvent {}

class ImageChangedEvent extends FiltersEvent {
  int index;

  ImageChangedEvent({required this.index});
}
