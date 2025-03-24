part of 'filters_bloc.dart';

abstract class FiltersState {}

class FiltersInitial extends FiltersState {}

class FilterSelectedState extends FiltersState {
  ColorFilter filter;
  int imageIndex;

  FilterSelectedState({required this.filter, required this.imageIndex});
}

class AppliedFilterState extends FiltersState {
  List<File> finalImageList;

  AppliedFilterState({required this.finalImageList});
}

class ImageChangedState extends FiltersState {
  int index;

  ImageChangedState({required this.index});
}
