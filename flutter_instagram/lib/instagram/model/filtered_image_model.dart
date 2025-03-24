import 'dart:io';

import 'package:flutter/material.dart';

class FilteredImageModel {
  File imageFile;
  ColorFilter colorFilter;

  FilteredImageModel({
    required this.imageFile,
    required this.colorFilter,
  });
}
