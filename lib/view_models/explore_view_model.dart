import 'package:flutter/foundation.dart';

import '../models/sorta_models.dart';

class ExploreViewModel extends ChangeNotifier {
  static const filters = ['All', 'PET', 'HDPE', 'PP', 'Other'];

  String _filter = 'All';
  String _query = '';

  String get filter => _filter;
  String get query => _query;

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  void setQuery(String query) {
    _query = query;
    notifyListeners();
  }

  bool matchesPost(WastePost post) {
    final matchesMaterial = _filter == 'All' || post.material == _filter;
    final searchableText = '${post.name} ${post.material} ${post.location}';
    return matchesMaterial &&
        searchableText.toLowerCase().contains(_query.toLowerCase());
  }

  bool matchesAgency(String searchableText) =>
      searchableText.toLowerCase().contains(_query.toLowerCase());
}
