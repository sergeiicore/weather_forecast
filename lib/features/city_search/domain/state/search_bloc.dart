import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_forecast/features/city_search/data/city_repository.dart';
import 'package:weather_forecast/features/city_search/domain/state/search_event.dart';
import 'package:weather_forecast/features/city_search/domain/state/search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._repository, this._language) : super(const SearchInput('')) {
    on<QueryChanged>(_onChanged);
    on<SearchSubmitted>(_onSubmitted);
  }
  static const delay = Duration(milliseconds: 350);
  final CityRepository _repository;
  final String _language;
  Timer? _timer;

  void _onChanged(QueryChanged event, Emitter<SearchState> emit) {
    final query = event.text.trim();
    if (query == state.query) return;
    _timer?.cancel();
    emit(SearchInput(query));
    if (state.canSearch) {
      _timer = Timer(delay, () {
        if (!isClosed) add(SearchSubmitted());
      });
    }
  }

  Future<void> _onSubmitted(
    SearchSubmitted event,
    Emitter<SearchState> emit,
  ) async {
    _timer?.cancel();
    if (!state.canSearch || state is SearchLoading || state is SearchLoaded) {
      return;
    }
    final request = SearchLoading(state.query);
    emit(request);
    try {
      final cities = await _repository.searchCities(
        request.query,
        language: _language,
      );
      if (!emit.isDone && identical(state, request)) {
        emit(SearchLoaded(request.query, cities));
      }
    } catch (error) {
      debugPrint('City search unavailable: ${error.runtimeType}');
      if (!emit.isDone && identical(state, request)) {
        emit(SearchFailed(request.query));
      }
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
