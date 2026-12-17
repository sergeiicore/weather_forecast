import 'package:weather_forecast/core/models/city.dart';

sealed class SearchState {
  const SearchState(this.query);
  final String query;
  bool get canSearch => query.length >= 2;
}

final class SearchInput extends SearchState {
  const SearchInput(super.query);
}

final class SearchLoading extends SearchState {
  const SearchLoading(super.query);
}

final class SearchLoaded extends SearchState {
  const SearchLoaded(super.query, this.cities);
  final List<City> cities;
}

final class SearchFailed extends SearchState {
  const SearchFailed(super.query);
}
