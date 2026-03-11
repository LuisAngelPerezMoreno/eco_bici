import 'package:eco_bici/init.dart';
import 'package:eco_bici/src/domain/stations/entities/station_entity.dart';
import 'package:eco_bici/src/presentation/stations/bloc/list_stations_bloc.dart';
import 'package:eco_bici/src/presentation/stations/detail/station_detail_ui.dart';
import 'package:eco_bici/src/presentation/stations/widgets/station_card.dart';
import 'package:eco_bici/src/presentation/util/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ListStationsUI extends StatefulWidget {
  static const String id = "list_stations_ui";
  const ListStationsUI({super.key});

  @override
  State<ListStationsUI> createState() => _ListStationUIState();
}

class _ListStationUIState extends State<ListStationsUI> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    return BlocProvider(
      create:
          (_) => serviceLocator<ListStationsBloc>()..add(StationsRequested()),
      child: BlocListener<ListStationsBloc, ListStationsState>(
        listenWhen:
            (previous, current) =>
                previous.stationToOpen != current.stationToOpen &&
                current.stationToOpen != null,
        listener: (context, state) async {
          final stationToOpen = state.stationToOpen;
          if (stationToOpen == null) {
            return;
          }

          context.read<ListStationsBloc>().add(StationsNavigationHandled());
          await Navigator.of(
            context,
          ).pushNamed(StationDetailUI.id, arguments: stationToOpen);
        },
        child: Scaffold(
          backgroundColor: const Color(0xFFF2F2F2),
          body: Container(
            color: const Color(0xFF05A64B),
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      responsive.wp(7),
                      responsive.hp(2),
                      responsive.wp(7),
                      responsive.hp(1.4),
                    ),
                    child: _Header(searchController: _searchController),
                  ),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F2F2),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(responsive.dp(2.2)),
                        ),
                      ),
                      child: BlocBuilder<ListStationsBloc, ListStationsState>(
                        builder: (context, state) {
                          if (state.isLoading && state.allStations.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const CircularProgressIndicator(
                                    color: Color(0xFF05A64B),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Validando información...',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: const Color(0xFF708090),
                                      fontSize: responsive.dp(1.58),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          if (state.errorMessage != null) {
                            return _ErrorState(
                              message: state.errorMessage!,
                              onRetry:
                                  () => context.read<ListStationsBloc>().add(
                                    StationsRequested(),
                                  ),
                            );
                          }

                          final hasRecentStations =
                              state.recentSearchesStations.isNotEmpty;

                          if (state.visibleStations.isEmpty &&
                              !hasRecentStations) {
                            return const _EmptyState();
                          }

                          return RefreshIndicator(
                            color: const Color(0xFF05A64B),
                            onRefresh: () async {
                              context.read<ListStationsBloc>().add(
                                StationsRequested(),
                              );
                            },
                            child: ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.fromLTRB(
                                responsive.wp(5),
                                responsive.hp(2),
                                responsive.wp(5),
                                responsive.hp(3),
                              ),
                              children: [
                                if (hasRecentStations)
                                  _RecentStationsSection(
                                    stations: state.recentSearchesStations,
                                    onStationTap:
                                        (stationId) => context
                                            .read<ListStationsBloc>()
                                            .add(
                                              StationsNavigationRequested(
                                                stationId,
                                              ),
                                            ),
                                  ),
                                if (state.visibleStations.isEmpty)
                                  const _InlineEmptyState()
                                else
                                  ...List.generate(
                                    state.visibleStations.length,
                                    (index) {
                                      final station =
                                          state.visibleStations[index];
                                      return StationCard(
                                        station: station,
                                        index: index,
                                        onTap:
                                            () => context
                                                .read<ListStationsBloc>()
                                                .add(
                                                  StationsNavigationRequested(
                                                    station.id,
                                                  ),
                                                ),
                                      );
                                    },
                                  ),
                                if (state.visibleStations.isNotEmpty)
                                  _LoadMoreSection(
                                    canLoadMore: state.canLoadMore,
                                    onTap:
                                        () => context
                                            .read<ListStationsBloc>()
                                            .add(StationsLoadMoreRequested()),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final TextEditingController searchController;

  const _Header({required this.searchController});

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    return BlocBuilder<ListStationsBloc, ListStationsState>(
      buildWhen:
          (previous, current) =>
              previous.onlyAvailable != current.onlyAvailable ||
              previous.visibleStations.length !=
                  current.visibleStations.length ||
              previous.searchText != current.searchText,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estaciones',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: responsive.dp(3),
                letterSpacing: 0.1,
              ),
            ),
            SizedBox(height: responsive.hp(1.7)),
            TextField(
              controller: searchController,
              onChanged: (value) {
                context.read<ListStationsBloc>().add(
                  StationsSearchChanged(value),
                );
              },
              style: TextStyle(
                color: const Color(0xFF18304A),
                fontSize: responsive.dp(1.8),
              ),
              decoration: InputDecoration(
                hintText: 'Buscar estación por nombre',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF8EA5BE),
                ),
                suffixIcon:
                    searchController.text.isEmpty
                        ? null
                        : IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Color(0xFF8EA5BE),
                          ),
                          onPressed: () {
                            searchController.clear();
                            context.read<ListStationsBloc>().add(
                              StationsSearchChanged(''),
                            );
                          },
                        ),
                filled: true,
                fillColor: Colors.white,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: responsive.wp(4),
                  vertical: responsive.hp(1.6),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(responsive.dp(1.2)),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            SizedBox(height: responsive.hp(1.1)),
            Row(
              children: [
                _AvailabilityToggle(
                  value: state.onlyAvailable,
                  onChanged: (value) {
                    context.read<ListStationsBloc>().add(
                      StationsOnlyAvailableChanged(value),
                    );
                  },
                ),
                Expanded(
                  child: Text(
                    'Mostrar solo disponibles',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: responsive.dp(1.7),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _RecentStationsSection extends StatelessWidget {
  final List<StationEntity> stations;
  final ValueChanged<String> onStationTap;

  const _RecentStationsSection({
    required this.stations,
    required this.onStationTap,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: responsive.hp(2.2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: responsive.wp(1.2)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estaciones vistas recientemente',
                  style: TextStyle(
                    color: const Color(0xFF18304A),
                    fontSize: responsive.dp(1.95),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: responsive.hp(1.2)),
          SizedBox(
            height: responsive.hp(9),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: responsive.wp(1.2)),
              itemCount: stations.length,
              separatorBuilder: (_, __) => SizedBox(width: responsive.wp(3)),
              itemBuilder: (context, index) {
                final station = stations[index];
                return _RecentStationCard(
                  station: station,
                  width: responsive.wp(70),
                  onTap: () => onStationTap(station.id),
                );
              },
            ),
          ),
          SizedBox(height: responsive.hp(1)),
          Divider(),
        ],
      ),
    );
  }
}

class _RecentStationCard extends StatelessWidget {
  final StationEntity station;
  final double width;
  final VoidCallback onTap;

  const _RecentStationCard({
    required this.station,
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    return SizedBox(
      width: width,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(responsive.dp(1.3)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(responsive.dp(1.3)),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(responsive.dp(1.3)),
              border: Border.all(color: const Color(0xFFD7E7DE)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFFFFF), Color(0xFFF4FBF7)],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.wp(3.4),
                vertical: responsive.hp(1.35),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.wp(2.2),
                      vertical: responsive.hp(0.38),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F7ED),
                      borderRadius: BorderRadius.circular(responsive.dp(0.9)),
                    ),
                    child: Text(
                      'Reciente',
                      style: TextStyle(
                        color: const Color.fromARGB(255, 165, 183, 172),
                        fontSize: responsive.dp(1.2),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(height: responsive.hp(0.9)),
                  Expanded(
                    child: Text(
                      station.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFF18304A),
                        fontSize: responsive.dp(1.62),
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadMoreSection extends StatelessWidget {
  final bool canLoadMore;
  final VoidCallback onTap;

  const _LoadMoreSection({required this.canLoadMore, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    if (!canLoadMore) {
      return Padding(
        padding: EdgeInsets.only(top: responsive.hp(0.7)),
        child: Text(
          'No hay más estaciones para mostrar.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFF708090),
            fontSize: responsive.dp(1.58),
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(top: responsive.hp(0.7)),
      child: SizedBox(
        width: double.infinity,
        height: responsive.hp(7.4),
        child: ElevatedButton.icon(
          onPressed: onTap,
          icon: const Icon(Icons.expand_more_rounded),
          label: const Text(
            'Cargar 10 más',
            style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.1),
          ),
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: const Color(0xFF05A64B),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(responsive.dp(1.1)),
            ),
          ),
        ),
      ),
    );
  }
}

class _AvailabilityToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _AvailabilityToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);
    final trackWidth = responsive.wp(13);
    final trackHeight = responsive.hp(3.6);
    final thumbSize = trackHeight - 7;

    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: trackWidth,
        height: trackHeight,
        margin: EdgeInsets.only(right: responsive.wp(1.7)),
        padding: const EdgeInsets.symmetric(horizontal: 3.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(trackHeight),
          gradient:
              value
                  ? const LinearGradient(
                    colors: [Color(0xFFB8F0CE), Color(0xFF82DFA8)],
                  )
                  : const LinearGradient(
                    colors: [Color(0xFFF3F2F8), Color(0xFFE1DFE8)],
                  ),
          border: Border.all(
            color: value ? const Color(0xFF86D6A8) : const Color(0xFF9A98A5),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: thumbSize,
            height: thumbSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? const Color(0xFF05A64B) : const Color(0xFF8A8794),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              value ? Icons.check_rounded : Icons.close_rounded,
              size: thumbSize * 0.65,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: responsive.wp(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: responsive.dp(6),
              color: const Color(0xFFD64545),
            ),
            SizedBox(height: responsive.hp(1.2)),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF3D4A57),
                fontSize: responsive.dp(1.75),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: responsive.hp(1.7)),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: const Color(0xFF05A64B),
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Reintentar',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: responsive.wp(8)),
        child: Text(
          'No hay estaciones que coincidan con tu filtro.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFF516273),
            fontSize: responsive.dp(1.8),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _InlineEmptyState extends StatelessWidget {
  const _InlineEmptyState();

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    return Padding(
      padding: EdgeInsets.only(top: responsive.hp(1), bottom: responsive.hp(1)),
      child: Text(
        'No hay estaciones que coincidan con tu filtro.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: const Color(0xFF516273),
          fontSize: responsive.dp(1.7),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
