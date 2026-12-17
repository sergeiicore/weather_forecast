sealed class SearchEvent {}

final class QueryChanged extends SearchEvent {
  QueryChanged(this.text);
  final String text;
}

final class SearchSubmitted extends SearchEvent {}
