import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// OpenStreetMap under a pin that always sits in the middle of the frame: the
/// shopper drags the map, never the pin.
class AddressMap extends StatelessWidget {
  const AddressMap({
    required this.center,
    required this.controller,
    required this.onMoved,
    required this.onMyLocation,
    this.height = 300,
    super.key,
  });

  final LatLng center;
  final MapController controller;
  final ValueChanged<LatLng> onMoved;
  final VoidCallback onMyLocation;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadii.card,
      child: SizedBox(
        height: height,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            FlutterMap(
              mapController: controller,
              options: MapOptions(
                initialCenter: center,
                initialZoom: 16,
                minZoom: 4,
                maxZoom: 19,
                backgroundColor: AppColors.surface,
                onPositionChanged: (MapCamera camera, bool hasGesture) {
                  if (hasGesture) {
                    onMoved(camera.center);
                  }
                },
              ),
              children: <Widget>[
                // OpenStreetMap's data in the dark style the rest of the app
                // is drawn in; this raster style is served without a key.
                TileLayer(
                  urlTemplate:
                      'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  retinaMode: true,
                  userAgentPackageName: 'com.madar.food',
                ),
              ],
            ),
            const IgnorePointer(child: _CenterPin()),
            Positioned(
              right: AppSpacing.md,
              bottom: AppSpacing.md,
              child: _MyLocationButton(onTap: onMyLocation),
            ),
            // The map's licence asks for this to stay visible.
            const Positioned(
              left: AppSpacing.sm,
              bottom: 2,
              child: Text(
                AppStrings.mapAttribution,
                style: TextStyle(fontSize: 8, color: AppColors.textTertiary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterPin extends StatelessWidget {
  const _CenterPin();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.45),
            blurRadius: 18,
            spreadRadius: 6,
          ),
        ],
      ),
      child: const Icon(Icons.location_on, size: 22, color: AppColors.black),
    );
  }
}

class _MyLocationButton extends StatelessWidget {
  const _MyLocationButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(
          Icons.my_location,
          size: 20,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
