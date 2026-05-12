import 'dart:async';

import 'package:dirba_test/data/services/api/api_service.dart';
import 'package:dirba_test/domain/models/film.dart';
import 'package:flutter/material.dart';

enum SearchStatus { initial, loading, results, empty, error }

class SearchScreenController extends ChangeNotifier {
  List<Film> _filmResults = [];
  SearchStatus _status = SearchStatus.initial;
  String _errorMessage = '';
  Timer? _debounce;
  String _lastQuery = '';

  int _currentPage = 1;
  bool _isFetchingMore = false;

  List<Film> get filmResults => _filmResults;
  SearchStatus get status => _status;
  String get errorMessage => _errorMessage;
  String get lastQuery => _lastQuery;
  bool get isFetchingMore => _isFetchingMore;

  void onSearchChanged(String query) {
    _lastQuery = query;
    _currentPage = 1;

    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (query.trim().isNotEmpty) {
        _searchFilms(query);
      } else {
        _resetSearch();
      }
    });
  }

  Future<void> loadNextPage() async {
    if (_isFetchingMore || _status != SearchStatus.results || _lastQuery.isEmpty) return;

    _isFetchingMore = true;
    notifyListeners();

    try {
      _currentPage++;
      final newResults = await ApiService.getFilms(_lastQuery, page: _currentPage);

      if (newResults.isNotEmpty) {
        _filmResults.addAll(newResults);
      }
    } catch (e) {
      debugPrint('Error loading next page: $e');
      _currentPage--;
    } finally {
      _isFetchingMore = false;
      notifyListeners();
    }
  }

  Future<void> refreshSearch() async {
    if (_lastQuery.isNotEmpty) {
      _currentPage = 1;
      await _searchFilms(_lastQuery);
    }
  }

  Future<void> _searchFilms(String query) async {
    _status = SearchStatus.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      final results = await ApiService.getFilms(query, page: 1);

      _filmResults = results;

      if (_filmResults.isEmpty) {
        _status = SearchStatus.empty;
      } else {
        _status = SearchStatus.results;
      }
    } catch (e) {
      _status = SearchStatus.error;
      _errorMessage = 'Network error or movie not found. Please try again.';
    }

    notifyListeners();
  }

  void _resetSearch() {
    _filmResults = [];
    _status = SearchStatus.initial;
    _errorMessage = '';
    _currentPage = 1;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
