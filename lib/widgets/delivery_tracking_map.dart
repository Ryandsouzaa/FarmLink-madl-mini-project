import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/customer_delivery.dart';
import '../theme/app_theme.dart';

class DeliveryTrackingMap extends StatelessWidget {
  const DeliveryTrackingMap({super.key, required this.tracking});

  final CustomerDeliveryTracking tracking;

  @override
  Widget build(BuildContext context) {
    final double? trackingLat = tracking.trackingLat;
    final double? trackingLng = tracking.trackingLng;

    if (trackingLat == null || trackingLng == null) {
      return _MapUnavailableCard(
        address: tracking.destinationAddress,
        estimated: tracking.estimatedDeliveryLabel,
      );
    }

    final LatLng current = LatLng(trackingLat, trackingLng);
    final double? destinationLat = tracking.destinationLat;
    final double? destinationLng = tracking.destinationLng;
    final LatLng? destination = destinationLat != null && destinationLng != null
        ? LatLng(destinationLat, destinationLng)
        : null;

    final List<Marker> markers = <Marker>[
      Marker(
        point: current,
        width: 52,
        height: 52,
        child: const _MapPin(
          icon: Icons.local_shipping,
          color: Color(0xFF2563EB),
          background: Color(0xFFDBEAFE),
        ),
      ),
      if (destination != null)
        Marker(
          point: destination,
          width: 52,
          height: 52,
          child: const _MapPin(
            icon: Icons.location_on,
            color: Color(0xFFDC2626),
            background: Color(0xFFFEE2E2),
          ),
        ),
    ];

    final List<Polyline> polylines = destination == null
        ? <Polyline>[]
        : <Polyline>[
            Polyline(
              points: <LatLng>[current, destination],
              strokeWidth: 4,
              color: const Color(0xFF2563EB),
            ),
          ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        height: 220,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: current,
            initialZoom: 13,
            interactionOptions: const InteractionOptions(
              flags:
                  InteractiveFlag.drag |
                  InteractiveFlag.pinchZoom |
                  InteractiveFlag.doubleTapZoom,
            ),
          ),
          children: <Widget>[
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.mad_mini_project',
            ),
            if (polylines.isNotEmpty) PolylineLayer(polylines: polylines),
            MarkerLayer(markers: markers),
            Align(
              alignment: Alignment.topRight,
              child: Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: Text(
                  tracking.statusLabel.isEmpty
                      ? 'Tracking'
                      : tracking.statusLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapUnavailableCard extends StatelessWidget {
  const _MapUnavailableCard({required this.address, required this.estimated});

  final String? address;
  final String estimated;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.inputBorder),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Row(
            children: <Widget>[
              Icon(Icons.map_outlined, color: AppColors.textGrey),
              SizedBox(width: 8),
              Text(
                'Live map unavailable',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            address?.trim().isNotEmpty == true
                ? address!
                : 'Destination address not available yet.',
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          const SizedBox(height: 6),
          Text(
            estimated.trim().isNotEmpty
                ? 'Estimated: $estimated'
                : 'Estimated arrival not available.',
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({
    required this.icon,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: background,
        border: Border.all(color: AppColors.white, width: 2),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
