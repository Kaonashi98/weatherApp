import 'package:flutter/widgets.dart';

import '../l10n/app_strings.dart';
import '../models/weather_models.dart';

/// The browser owns the viewport. The weather screen continues to own the
/// query, requests, saved locations and all navigation.
class BrowserHome {
  const BrowserHome({
    required this.strings,
    required this.query,
    required this.searching,
    required this.suggestions,
    required this.recent,
    required this.favorites,
    required this.error,
    required this.expanded,
    required this.loading,
    required this.onChange,
    required this.onSearch,
    required this.onSelect,
    required this.onSaved,
    required this.onCity,
    required this.onExpand,
    required this.onLocation,
    required this.onManage,
    required this.onClear,
    required this.onCompare,
    required this.onReorder,
    required this.onPrivacy,
  });

  final AppStrings strings;
  final String query, error;
  final bool searching, expanded, loading;
  final List<CitySuggestion> suggestions;
  final List<SavedLocation> recent, favorites;
  final ValueChanged<String> onChange, onCity;
  final ValueChanged<CitySuggestion> onSelect;
  final ValueChanged<SavedLocation> onSaved;
  final ValueChanged<bool> onExpand;
  final VoidCallback onSearch,
      onLocation,
      onManage,
      onClear,
      onCompare,
      onReorder,
      onPrivacy;
}
