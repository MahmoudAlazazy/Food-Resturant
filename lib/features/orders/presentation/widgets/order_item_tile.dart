import 'package:material_ui/material_ui.dart';

import '../../../../core/formatting/price_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../catalog/data/datasources/catalog_image_map.dart';
import '../../domain/entities/order.dart';

/// One dish of an order: photo, name, size, quantity and what it cost.
class OrderItemTile extends StatelessWidget {
  const OrderItemTile({required this.item, super.key});

  final OrderItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.card,
      ),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: AppRadii.tile,
            child: Image.asset(
              CatalogImageMap.dish(item.dishId),
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle.copyWith(fontSize: 15),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  <String>[
                    if (item.size.isNotEmpty) item.size,
                    if (item.variant.isNotEmpty) item.variant,
                    '${formatEgp(item.unitPriceEgp)} each',
                  ].join(' \u2022 '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                '\u00d7${item.quantity}',
                style: AppTypography.captionStrong,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                formatEgp(item.unitPriceEgp * item.quantity),
                style: AppTypography.price.copyWith(color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
