import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/models/transport_item.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/transport_api_service.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class TransportScreen extends StatefulWidget {
  const TransportScreen({
    super.key,
    required this.token,
  });

  final String token;

  @override
  State<TransportScreen> createState() => _TransportScreenState();
}

class _TransportScreenState extends State<TransportScreen> {
  final TransportApiService _apiService = TransportApiService(apiClient: ApiClient());

  bool _isLoading = true;
  String? _errorMessage;
  List<TransportItem> _items = const <TransportItem>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await _apiService.fetchTransport(token: widget.token);
      if (!mounted) {
        return;
      }
      setState(() {
        _items = items;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = AppLocalizations.of(context).transportLoadError;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.transportTitle)),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading) {
      return AppStateView(
        icon: Icons.directions_bus_filled_outlined,
        title: l10n.transportTitle,
        message: l10n.transportLoadingMessage,
      );
    }

    if (_errorMessage != null) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: l10n.transportTitle,
        message: _errorMessage!,
        actionLabel: l10n.retry,
        onAction: _load,
      );
    }

    if (_items.isEmpty) {
      return AppStateView(
        icon: Icons.no_transfer_outlined,
        title: l10n.transportTitle,
        message: l10n.transportEmptyMessage,
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (BuildContext context, int index) {
          final item = _items[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              item.studentName.isNotEmpty ? item.studentName : item.routeName,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (item.classroomName.isNotEmpty)
                              Text(item.classroomName, style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      _Chip(
                        label: item.assignmentActive ? l10n.transportActiveLabel : l10n.transportInactiveLabel,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(label: l10n.transportRouteLabel, value: item.routeName),
                  _InfoRow(
                    label: l10n.transportScheduleLabel,
                    value: '${item.pickupTime.isEmpty ? '-' : item.pickupTime} / ${item.dropTime.isEmpty ? '-' : item.dropTime}',
                  ),
                  _InfoRow(
                    label: l10n.transportVehicleLabel,
                    value: item.vehicleName.isNotEmpty ? item.vehicleName : item.registrationNumber,
                  ),
                  if (item.driverName.isNotEmpty)
                    _InfoRow(
                      label: l10n.transportDriverLabel,
                      value: item.driverPhone.isNotEmpty ? '${item.driverName} • ${item.driverPhone}' : item.driverName,
                    ),
                  if (item.pickupPoint.isNotEmpty)
                    _InfoRow(label: l10n.transportPickupPointLabel, value: item.pickupPoint),
                  if (item.stops.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: item.stops
                          .map((TransportStop stop) => _Chip(
                                label: stop.scheduledTime.isNotEmpty ? '${stop.name} (${stop.scheduledTime})' : stop.name,
                              ))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(width: 92, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value.isNotEmpty ? value : '-', style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}
