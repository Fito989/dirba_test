import 'package:dirba_test/data/services/api/api_service.dart';
import 'package:dirba_test/domain/models/film.dart';
import 'package:flutter/material.dart';

enum DetailStatus { loading, success, error }

class DetailController extends ChangeNotifier {
  final String filmId;

  Film? _film;
  DetailStatus _status = DetailStatus.loading;
  String _errorMessage = '';

  Film? get film => _film;
  DetailStatus get status => _status;
  String get errorMessage => _errorMessage;

  DetailController({required this.filmId}) {
    fetchFilmDetails();
  }

  Future<void> fetchFilmDetails() async {
    _status = DetailStatus.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      final result = await ApiService.getFilmDetails(filmId);

      _film = result;
      _status = DetailStatus.success;
    } catch (e) {
      _status = DetailStatus.error;
      _errorMessage = 'Failed to load movie details. Please try again.';
    }

    notifyListeners();
  }
}
