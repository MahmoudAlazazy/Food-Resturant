import 'package:material_ui/material_ui.dart';

import '../domain/catalog.dart';
import '../domain/orders.dart';
import 'catalog_model.dart';
import 'pos_style.dart';
import 'products_page.dart' show PageHeading;

/// Orders as the restaurant sees them: filters by status, search by number,
/// one page at a time, with the details dialog the owner opens from View.
class OrdersPage extends StatefulWidget {
  const OrdersPage(this.model, {super.key});
  final CatalogModel model;
  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final search = TextEditingController();
  PosOrderPage page = PosOrderPage.empty;
  PosOrderCounts counts = PosOrderCounts.empty;
  String? status;
  int current = 1;
  bool loading = true;
  String? error;

  CatalogRepository get repo => widget.model.actions.repo;

  @override
  void initState() {
    super.initState();
    search.addListener(() => setState(() {}));
    load();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final results = await Future.wait([
        repo.loadOrders(status: status, page: current, pageSize: 8),
        repo.loadOrderCounts(),
      ]);
      if (!mounted) return;
      setState(() {
        page = results[0] as PosOrderPage;
        counts = results[1] as PosOrderCounts;
        loading = false;
      });
    } on CatalogFailure catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.message;
        loading = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        error = 'The orders could not be loaded. Try again.';
        loading = false;
      });
    }
  }

  void pick(String? next) {
    setState(() {
      status = next;
      current = 1;
    });
    load();
  }

  void goTo(int next) {
    setState(() => current = next);
    load();
  }

  List<PosOrder> get visible {
    final query = search.text.trim().toLowerCase();
    if (query.isEmpty) return page.items;
    return page.items
        .where(
          (order) =>
              order.orderNumber.toLowerCase().contains(query) ||
              order.customerName.toLowerCase().contains(query),
        )
        .toList();
  }

  Future<void> openDetails(PosOrder order) async {
    // The list carries the summary; the dialog needs the item lines too.
    var detail = order;
    try {
      detail = await repo.loadOrder(order.id);
    } on CatalogFailure {
      /* Fall back to the summary rather than blocking the dialog. */
    }
    if (!mounted) return;
    final updated = await showDialog<PosOrder>(
      context: context,
      barrierColor: const Color(0x6113192A),
      builder: (_) => OrderDetailsDialog(order: detail, repo: repo),
    );
    if (updated != null) load();
  }

  Future<void> advance(PosOrder order) async {
    final next = nextOrderStatus(order.status);
    if (next == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await repo.setOrderStatus(order.id, next);
      messenger.showSnackBar(
        SnackBar(content: Text('Order ${order.orderNumber} is ${orderStatusLabel(next).toLowerCase()}.')),
      );
      await load();
    } on CatalogFailure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading(
          'Orders',
          'Track and update incoming orders',
          Icons.shopping_bag_outlined,
        ),
        Container(
          decoration: surface(color: const Color(0xFFFCFDFE)),
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: 8,
                spacing: 8,
                children: [
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.receipt_long_outlined, color: green),
                      SizedBox(width: 8),
                      Text(
                        'Orders List',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  searchField(),
                ],
              ),
              const SizedBox(height: 10),
              filters(),
              const SizedBox(height: 10),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(child: Text(error!)),
                      TextButton(onPressed: load, child: const Text('Retry')),
                    ],
                  ),
                )
              else if (loading)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (visible.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(26),
                  child: Text('No orders match this view.'),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) => constraints.maxWidth >= 780
                      ? wideTable()
                      : narrowList(),
                ),
              if (!loading && error == null) pager(),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    ),
  );

  Widget searchField() => SizedBox(
    width: 260,
    child: TextField(
      controller: search,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        isDense: true,
        hintText: 'Search order number',
        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9AA4B2)),
        prefixIcon: const Icon(Icons.search, size: 17, color: Color(0xFF9AA4B2)),
        prefixIconConstraints: const BoxConstraints(minWidth: 38),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(21),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(21),
          borderSide: const BorderSide(color: line),
        ),
      ),
    ),
  );

  Widget filters() => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      tab('All orders', counts.all, status == null, () => pick(null)),
      tab('Preparing', counts.preparing, status == 'preparing', () => pick('preparing')),
      tab('On the way', counts.onTheWay, status == 'on_the_way', () => pick('on_the_way')),
      tab('Delivered', counts.delivered, status == 'delivered', () => pick('delivered')),
    ],
  );

  Widget tab(String label, int count, bool on, VoidCallback tap) => InkWell(
    onTap: tap,
    borderRadius: BorderRadius.circular(21),
    child: Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: on ? green : Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: on ? green : line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: on ? Colors.white : ink,
            ),
          ),
          const SizedBox(width: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
            decoration: BoxDecoration(
              color: on ? const Color(0x38FFFFFF) : pale,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: on ? Colors.white : muted,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget wideTable() => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: line),
    ),
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: const BoxDecoration(
            color: Color(0xFFFBFCFE),
            borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
          ),
          child: Row(
            children: [
              Expanded(flex: 9, child: cell('ORDER')),
              Expanded(flex: 17, child: cell('CUSTOMER')),
              Expanded(flex: 7, child: cell('ITEMS')),
              Expanded(flex: 8, child: cell('TOTAL')),
              Expanded(flex: 6, child: cell('TIME')),
              Expanded(flex: 10, child: cell('STATUS')),
              Expanded(flex: 22, child: Align(alignment: Alignment.centerRight, child: cell('ACTIONS'))),
            ],
          ),
        ),
        for (var i = 0; i < visible.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(
              border: i == visible.length - 1
                  ? null
                  : const Border(bottom: BorderSide(color: Color(0xFFF4F6FA))),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 9,
                  child: Text(
                    '#${visible[i].orderNumber}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                ),
                Expanded(flex: 17, child: customerCell(visible[i])),
                Expanded(
                  flex: 7,
                  child: Text(
                    '${visible[i].itemCount} items',
                    style: const TextStyle(fontSize: 13, color: muted),
                  ),
                ),
                Expanded(
                  flex: 8,
                  child: Text(
                    '${visible[i].totalEgp} EGP',
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Text(
                    timeOf(visible[i]),
                    style: const TextStyle(fontSize: 13, color: muted),
                  ),
                ),
                Expanded(flex: 10, child: StatusPill(visible[i].status)),
                Expanded(
                  flex: 22,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlineButton(
                        'View',
                        Icons.visibility_outlined,
                        () => openDetails(visible[i]),
                      ),
                      if (nextOrderStatus(visible[i].status) != null) ...[
                        const SizedBox(width: 8),
                        TintButton(
                          'Change status',
                          Icons.arrow_forward,
                          () => advance(visible[i]),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );

  Widget narrowList() => Column(
    children: [
      for (final order in visible)
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    '#${order.orderNumber}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                  ),
                  const Spacer(),
                  StatusPill(order.status),
                ],
              ),
              const SizedBox(height: 9),
              customerCell(order),
              const SizedBox(height: 9),
              Row(
                children: [
                  Text(
                    '${order.itemCount} items',
                    style: const TextStyle(fontSize: 12.5, color: muted),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${order.totalEgp} EGP',
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    timeOf(order),
                    style: const TextStyle(fontSize: 12.5, color: muted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlineButton(
                      'View',
                      Icons.visibility_outlined,
                      () => openDetails(order),
                    ),
                  ),
                  if (nextOrderStatus(order.status) != null) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: TintButton(
                        'Change status',
                        Icons.arrow_forward,
                        () => advance(order),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
    ],
  );

  Widget customerCell(PosOrder order) {
    final name = order.customerName.isEmpty ? 'Customer' : order.customerName;
    final initials = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(color: mint, shape: BoxShape.circle),
          child: Center(
            child: Text(
              initials.isEmpty ? '?' : initials,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: green,
              ),
            ),
          ),
        ),
        const SizedBox(width: 9),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
              Text(
                order.customerPhone,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5, color: muted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget cell(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 11,
      letterSpacing: .4,
      fontWeight: FontWeight.w700,
      color: Color(0xFF8B95A5),
    ),
  );

  Widget pager() => Padding(
    padding: const EdgeInsets.only(top: 11),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 8,
      children: [
        Text(
          page.total == 0
              ? 'No orders'
              : 'Showing ${(page.page - 1) * page.pageSize + 1} – '
                    '${(page.page - 1) * page.pageSize + page.items.length} '
                    'of ${page.total} orders',
          style: const TextStyle(fontSize: 12),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Previous orders page',
              onPressed: page.page <= 1 ? null : () => goTo(page.page - 1),
              icon: const Icon(Icons.chevron_left),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: green,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                '${page.page}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: 'Next orders page',
              onPressed: page.page >= page.totalPages
                  ? null
                  : () => goTo(page.page + 1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    ),
  );

  String timeOf(PosOrder order) {
    final at = order.placedAt?.toLocal();
    if (at == null) return '';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hour = at.hour.toString().padLeft(2, '0');
    final minute = at.minute.toString().padLeft(2, '0');
    return '${at.day} ${months[at.month - 1]} · $hour:$minute';
  }
}

/// The status pill the orders list and the dialog share.
class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});
  final String status;
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      'preparing' => (const Color(0xFFFFF4E2), const Color(0xFF9A6209)),
      'on_the_way' => (const Color(0xFFE9F1FF), const Color(0xFF1D4ED8)),
      'delivered' => (mint, green),
      _ => (const Color(0xFFF4F5F8), const Color(0xFF6B7280)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(24)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            orderStatusLabel(status),
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
          ),
        ],
      ),
    );
  }
}

class OutlineButton extends StatelessWidget {
  const OutlineButton(this.label, this.icon, this.tap, {super.key});
  final String label;
  final IconData icon;
  final VoidCallback tap;
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: tap,
    icon: Icon(icon, size: 15),
    label: Text(label),
    style: OutlinedButton.styleFrom(
      foregroundColor: ink,
      side: const BorderSide(color: line),
      minimumSize: const Size(0, 34),
      padding: const EdgeInsets.symmetric(horizontal: 11),
      textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

class TintButton extends StatelessWidget {
  const TintButton(this.label, this.icon, this.tap, {super.key});
  final String label;
  final IconData icon;
  final VoidCallback tap;
  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: tap,
    icon: Icon(icon, size: 15),
    label: Text(label),
    style: FilledButton.styleFrom(
      backgroundColor: mint,
      foregroundColor: green,
      minimumSize: const Size(0, 34),
      padding: const EdgeInsets.symmetric(horizontal: 11),
      textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

/// The order details the restaurant needs, and the status moves it can make.
class OrderDetailsDialog extends StatefulWidget {
  const OrderDetailsDialog({super.key, required this.order, required this.repo});
  final PosOrder order;
  final CatalogRepository repo;
  @override
  State<OrderDetailsDialog> createState() => _OrderDetailsDialogState();
}

class _OrderDetailsDialogState extends State<OrderDetailsDialog> {
  late PosOrder order = widget.order;
  bool busy = false;
  String? error;

  Future<void> move(String status) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final updated = await widget.repo.setOrderStatus(order.id, status);
      if (!mounted) return;
      setState(() {
        order = updated;
        busy = false;
      });
    } on CatalogFailure catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.message;
        busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.white,
    insetPadding: const EdgeInsets.all(20),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${order.orderNumber}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -.4,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          placedLabel(order),
                          style: const TextStyle(fontSize: 12.5, color: muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  StatusPill(order.status),
                  const SizedBox(width: 10),
                  IconButton(
                    tooltip: 'Close order details',
                    onPressed: () => Navigator.of(context).pop(order),
                    style: IconButton.styleFrom(
                      backgroundColor: pale,
                      minimumSize: const Size(32, 32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.close, size: 16),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: line),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  block('Customer', [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(color: mint, shape: BoxShape.circle),
                          child: Center(
                            child: Text(
                              initialsOf(order.customerName),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: green,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.customerName.isEmpty ? 'Customer' : order.customerName,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                              ),
                              if (order.customerPhone.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    order.customerPhone,
                                    style: const TextStyle(fontSize: 12.5, color: muted),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (order.deliveryAddress.isNotEmpty)
                      detailLine('Delivery address', order.deliveryAddress),
                    if (order.paymentMethodLabel.isNotEmpty)
                      detailLine('Payment', order.paymentMethodLabel),
                  ]),
                  const SizedBox(height: 11),
                  block('Items', [
                    for (var i = 0; i < order.lines.length; i++)
                      Padding(
                        padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
                        child: LayoutBuilder(
                          builder: (context, constraints) =>
                              constraints.maxWidth >= 380
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: lineName(order.lines[i])),
                                    SizedBox(
                                      width: 40,
                                      child: Text(
                                        '${order.lines[i].quantity}',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 96,
                                      child: Text(
                                        '${order.lines[i].unitPriceEgp} EGP',
                                        textAlign: TextAlign.right,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: muted,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 100,
                                      child: Text(
                                        '${order.lines[i].lineTotalEgp} EGP',
                                        textAlign: TextAlign.right,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    lineName(order.lines[i]),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          '${order.lines[i].quantity} × '
                                          '${order.lines[i].unitPriceEgp} EGP',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: muted,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          '${order.lines[i].lineTotalEgp} EGP',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Divider(height: 1, color: Color(0xFFE4E9F1)),
                    ),
                    totalLine('Subtotal', order.subtotalEgp),
                    totalLine('Delivery fee', order.deliveryFeeEgp),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Total',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                            ),
                          ),
                          Text(
                            '${order.totalEgp} EGP',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ]),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        error!,
                        style: const TextStyle(fontSize: 12.5, color: Color(0xFFB3261E)),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              decoration: const BoxDecoration(
                color: Color(0xFFFBFCFE),
                border: Border(top: BorderSide(color: line)),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 420;
                  final gap = compact ? 6.0 : 9.0;
                  final height = compact ? 38.0 : 40.0;
                  final fontSize = compact ? 11.5 : 13.5;
                  Widget label(String text) => FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      text,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                  final next = nextOrderStatus(order.status);
                  return Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: busy
                              ? null
                              : () => Navigator.of(context).pop(order),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: ink,
                            side: const BorderSide(color: line),
                            minimumSize: Size(0, height),
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 6 : 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: label('Close'),
                        ),
                      ),
                      if (next != null) ...[
                        SizedBox(width: gap),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: busy ? null : () => move(next),
                            icon: Icon(Icons.arrow_forward, size: compact ? 13 : 16),
                            label: label(
                              'Mark as ${orderStatusLabel(next).toLowerCase()}',
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: mint,
                              foregroundColor: green,
                              side: const BorderSide(color: mint),
                              minimumSize: Size(0, height),
                              padding: EdgeInsets.symmetric(
                                horizontal: compact ? 6 : 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (order.status != 'delivered') ...[
                        SizedBox(width: gap),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: busy ? null : () => move('delivered'),
                            icon: Icon(Icons.check, size: compact ? 13 : 16),
                            label: label('Mark as delivered'),
                            style: FilledButton.styleFrom(
                              backgroundColor: green,
                              foregroundColor: Colors.white,
                              minimumSize: Size(0, height),
                              padding: EdgeInsets.symmetric(
                                horizontal: compact ? 6 : 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget block(String title, List<Widget> children) => Container(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: .4,
            fontWeight: FontWeight.w700,
            color: Color(0xFF8B95A5),
          ),
        ),
        const SizedBox(height: 10),
        ...children,
      ],
    ),
  );

  Widget lineName(OrderLine line) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        line.name,
        softWrap: true,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
      ),
      if (line.size.isNotEmpty)
        Text(line.size, style: const TextStyle(fontSize: 11.5, color: muted)),
    ],
  );

  Widget detailLine(String label, String value) => Padding(
    padding: const EdgeInsets.only(top: 9),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 132,
          child: Text(label, style: const TextStyle(fontSize: 13.5, color: muted)),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );

  Widget totalLine(String label, int amount) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(fontSize: 13.5, color: muted)),
        ),
        Text(
          '$amount EGP',
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );

  String initialsOf(String name) {
    final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).take(2);
    final text = parts.map((p) => p[0].toUpperCase()).join();
    return text.isEmpty ? '?' : text;
  }

  String placedLabel(PosOrder order) {
    final at = order.placedAt?.toLocal();
    if (at == null) return '${order.itemCount} items';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hh = at.hour.toString().padLeft(2, '0');
    final mm = at.minute.toString().padLeft(2, '0');
    return 'Placed ${at.day} ${months[at.month - 1]} ${at.year} · $hh:$mm · '
        '${order.itemCount} items';
  }
}
