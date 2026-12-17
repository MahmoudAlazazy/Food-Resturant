import 'package:material_ui/material_ui.dart';

import '../domain/orders.dart';
import 'catalog_model.dart';
import 'pos_style.dart';
import 'products_page.dart' show PageHeading;

/// Reports, built only from what /restaurant/stats actually answers: the order
/// totals, the revenue in EGP, the split by status and the dishes that sold
/// most. The endpoint covers every order the shop has ever taken, so the page
/// says "All time" and shows no trend it cannot support.
class ReportsPage extends StatefulWidget {
  const ReportsPage(this.model, {super.key});
  final CatalogModel model;
  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  @override
  void initState() {
    super.initState();
    widget.model.refreshCounts();
  }

  Widget stat(String label, String value, {String? unit}) => Container(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
    decoration: surface(radius: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 3),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.6,
                ),
              ),
            ),
            if (unit != null) ...[
              const SizedBox(width: 5),
              Text(
                unit,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: muted,
                ),
              ),
            ],
          ],
        ),
      ],
    ),
  );

  Widget statusSplit(PosOrderCounts counts) {
    final rows = [
      ('Preparing', counts.preparing, const Color(0xFFD9910F)),
      ('On the way', counts.onTheWay, const Color(0xFF2563EB)),
      ('Delivered', counts.delivered, green),
    ];
    final total = rows.fold<int>(0, (sum, row) => sum + row.$2);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: surface(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Orders by status',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          const Text(
            'Every order this shop has taken',
            style: TextStyle(fontSize: 12, color: muted),
          ),
          const SizedBox(height: 14),
          for (final row in rows) ...[
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: row.$3,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    row.$1,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${row.$2}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : row.$2 / total,
                minHeight: 7,
                backgroundColor: pale,
                valueColor: AlwaysStoppedAnimation<Color>(row.$3),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget topDishes(List<TopDish> dishes) => Container(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
    decoration: surface(radius: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Top dishes',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        const Text(
          'By quantity sold, across all orders',
          style: TextStyle(fontSize: 12, color: muted),
        ),
        const SizedBox(height: 10),
        if (dishes.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Text(
              'No dishes have sold yet.',
              style: TextStyle(fontSize: 13, color: muted),
            ),
          )
        else
          for (final (index, dish) in dishes.indexed)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: index == dishes.length - 1 ? Colors.transparent : line,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: pale,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: muted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      dish.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${dish.quantity} sold',
                    style: const TextStyle(fontSize: 12, color: muted),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 96,
                    child: Text(
                      '${dish.revenueEgp} EGP',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.model,
    builder: (context, _) {
      final counts = widget.model.counts;
      return LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          final cards = <Widget>[
            stat('Orders', '${counts.all}'),
            stat('Revenue', '${counts.revenueEgp}', unit: 'EGP'),
            stat('Delivered', '${counts.delivered}'),
            stat('Waiting', '${counts.preparing + counts.onTheWay}'),
          ];
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PageHeading(
                  'Reports',
                  'All time · your orders, revenue and best sellers',
                  Icons.bar_chart_outlined,
                ),
                if (wide)
                  Row(
                    children: [
                      for (final (index, card) in cards.indexed) ...[
                        Expanded(child: card),
                        if (index < cards.length - 1) const SizedBox(width: 10),
                      ],
                    ],
                  )
                else
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    primary: false,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.9,
                    children: cards,
                  ),
                const SizedBox(height: 12),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: topDishes(counts.topDishes)),
                      const SizedBox(width: 10),
                      Expanded(child: statusSplit(counts)),
                    ],
                  )
                else ...[
                  topDishes(counts.topDishes),
                  const SizedBox(height: 12),
                  statusSplit(counts),
                ],
                const SizedBox(height: 22),
              ],
            ),
          );
        },
      );
    },
  );
}
