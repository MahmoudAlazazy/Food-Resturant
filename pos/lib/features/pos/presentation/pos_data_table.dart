import 'package:material_ui/material_ui.dart';

import 'pos_style.dart';

/// Shell for later tabular pages. The caller owns columns, rows and any sort rules.
class PosDataTable extends StatelessWidget {
  const PosDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.sortColumnIndex,
    this.sortAscending = true,
  });
  final List<DataColumn> columns;
  final List<DataRow> rows;
  final int? sortColumnIndex;
  final bool sortAscending;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) => Container(
      decoration: surface(),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: size.maxWidth),
          child: DataTable(
            columns: columns,
            rows: rows,
            sortColumnIndex: sortColumnIndex,
            sortAscending: sortAscending,
            headingTextStyle: const TextStyle(
              fontWeight: FontWeight.w800,
              color: ink,
            ),
            dividerThickness: 1,
          ),
        ),
      ),
    ),
  );
}
