import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_forecast/core/l10n/strings.dart';
import 'package:weather_forecast/core/models/city.dart';
import 'package:weather_forecast/core/ui_kit/app_theme.dart';
import 'package:weather_forecast/core/ui_kit/request_status.dart';
import 'package:weather_forecast/core/ui_kit/skeleton.dart';

import 'package:weather_forecast/features/city_search/data/city_repository.dart';
import 'package:weather_forecast/features/city_search/domain/state/search_bloc.dart';
import 'package:weather_forecast/features/city_search/domain/state/search_event.dart';
import 'package:weather_forecast/features/city_search/domain/state/search_state.dart';

class CitySearch extends StatefulWidget {
  const CitySearch({required this.onSelected, super.key});
  final ValueChanged<City> onSelected;

  @override
  State<CitySearch> createState() => _CitySearchState();
}

class _CitySearchState extends State<CitySearch> {
  final _focus = FocusNode();
  final _controller = TextEditingController();
  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.strings;
    return BlocProvider(
      create: (context) => SearchBloc(context.read<CityRepository>(), t.code),
      child: BlocBuilder<SearchBloc, SearchState>(
        builder: (context, state) {
          final bloc = context.read<SearchBloc>();
          void submit() => bloc.add(SearchSubmitted());
          final cities = state is SearchLoaded ? state.cities : null;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                focusNode: _focus,
                controller: _controller,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                onChanged: (value) => bloc.add(QueryChanged(value)),
                onSubmitted: (_) => submit(),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: t.hint,
                  filled: true,
                  fillColor: context.colors.onSurface.withValues(alpha: .055),
                  enabledBorder: const OutlineInputBorder(
                    borderRadius: AppTheme.radius,
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppTheme.radius,
                    borderSide: BorderSide(
                      color: context.colors.primary.withValues(alpha: .5),
                    ),
                  ),
                  prefixIcon: IconButton(
                    tooltip: t.search,
                    onPressed: state.canSearch ? submit : null,
                    icon: Icon(Icons.search, color: context.colors.primary),
                  ),
                  suffixIcon: IconButton(
                    tooltip: state.query.isEmpty
                        ? MaterialLocalizations.of(context).closeButtonTooltip
                        : t.clear,
                    onPressed: () {
                      if (state.query.isEmpty) {
                        Navigator.pop(context);
                        return;
                      }
                      _controller.clear();
                      bloc.add(QueryChanged(''));
                      _focus.requestFocus();
                    },
                    icon: const Icon(Icons.close, size: 19),
                  ),
                ),
              ),
              if (state is! SearchInput) const SizedBox(height: 10),
              if (state is SearchLoading)
                Skeleton(
                  label: t.searching,
                  child: Column(
                    children: [
                      for (final width in [154.0, 112.0])
                        ListTile(
                          leading: const SkeletonBox(28, 28),
                          title: Align(
                            alignment: Alignment.centerLeft,
                            child: SkeletonBox(width, 14),
                          ),
                          subtitle: const Align(
                            alignment: Alignment.centerLeft,
                            child: SkeletonBox(86, 10),
                          ),
                        ),
                    ],
                  ),
                )
              else if (state is SearchFailed)
                RequestStatus(t.failed, compact: true, retry: submit)
              else if (cities != null)
                if (cities.isEmpty)
                  RequestStatus(t.empty, compact: true, empty: true)
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 230),
                    child: Material(
                      type: MaterialType.transparency,
                      borderRadius: AppTheme.radius,
                      clipBehavior: Clip.antiAlias,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: cities.length,
                        itemBuilder: (_, i) => ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          leading: Icon(
                            Icons.location_on_outlined,
                            color: context.colors.primary,
                            size: 21,
                          ),
                          title: Text(
                            cities[i].name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: cities[i].details.isEmpty
                              ? null
                              : Text(
                                  cities[i].details,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: context.colors.onSurfaceVariant,
                                    fontSize: 13,
                                  ),
                                ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            size: 17,
                          ),
                          onTap: () {
                            FocusScope.of(context).unfocus();
                            bloc.add(QueryChanged(''));
                            _controller.clear();
                            widget.onSelected(cities[i]);
                          },
                        ),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}
