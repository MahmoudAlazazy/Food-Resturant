import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../data/local_image_picker.dart';
import '../data/menu_import_api.dart';
import '../domain/catalog.dart';
import '../domain/catalog_actions.dart';
import '../domain/menu_import.dart';
import 'catalog_model.dart';
import 'pos_style.dart';
import 'products_page.dart' show PageHeading;

/// Photograph a paper menu, read it, correct the table, import it.
///
/// Nothing is written to the catalogue until the merchant taps Import: the
/// reading is a draft, every row is editable, and a dish the menu printed no
/// picture for says so instead of borrowing one.
class MenuImportPage extends StatefulWidget {
  const MenuImportPage(
    this.model, {
    super.key,
    required this.done,
    required this.back,
  });
  final CatalogModel model;
  final VoidCallback done, back;
  @override
  State<MenuImportPage> createState() => _MenuImportPageState();
}

class _MenuImportPageState extends State<MenuImportPage> {
  final List<LocalImage> picked = [];
  MenuDraft? draft;
  MenuImportResult? result;
  String? error;
  bool reading = false;
  bool importing = false;
  bool sample = false;
  int selectedPage = 0;
  int step = 1;

  CatalogActions get actions => widget.model.actions;

  List<MenuDishDraft> get dishes => draft?.dishes.toList() ?? const [];

  bool get ready {
    if (dishes.isEmpty) return false;
    return dishes.every(
      (dish) => dish.name.trim().isNotEmpty && dish.price != null && dish.image != null,
    );
  }

  Future<void> addPages() async {
    final images = await pickLocalImages();
    if (images.isEmpty) return;
    setState(() {
      for (final image in images) {
        if (picked.length < 6) picked.add(image);
      }
      error = null;
    });
  }

  Future<void> readMenu() async {
    if (picked.isEmpty || reading) return;
    setState(() {
      reading = true;
      error = null;
    });
    try {
      final reading = await actions.extractMenu(picked);
      if (!mounted) return;
      setState(() {
        draft = reading;
        sample = false;
        step = 2;
        selectedPage = 0;
      });
    } on CatalogFailure catch (failure) {
      if (!mounted) return;
      setState(() => error = failure.message);
    } finally {
      if (mounted) setState(() => reading = false);
    }
  }

  void useSample() => setState(() {
    draft = _sampleDraft();
    sample = true;
    step = 2;
    selectedPage = 0;
    error = null;
  });

  Future<void> uploadFor(MenuDishDraft dish) async {
    final image = await pickLocalImage();
    if (image == null) return;
    setState(() => dish.uploading = true);
    try {
      final url = await actions.uploadImage(image.bytes, image.name, image.mimeType);
      if (!mounted) return;
      setState(() {
        dish.image = url;
        dish.photoIssue = null;
        dish.uploading = false;
      });
    } on CatalogFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        dish.uploading = false;
        error = failure.message;
      });
    }
  }

  Future<void> editSizes(MenuDishDraft dish) async {
    final base = dish.price ?? 0;
    final changed = await showDialog<bool>(
      context: context,
      builder: (context) => _SizesDialog(dish: dish, basePrice: base),
    );
    if (changed == true) setState(() {});
  }

  Future<void> runImport() async {
    final current = draft;
    if (current == null || !ready || importing) return;
    setState(() {
      importing = true;
      error = null;
    });
    try {
      final categories = current.categories
          .where((category) => category.dishes.isNotEmpty)
          .toList();
      final outcome = await actions.importMenu(categories);
      await widget.model.load();
      if (!mounted) return;
      setState(() {
        result = outcome;
        importing = false;
        step = 3;
      });
    } on CatalogFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        importing = false;
        error = failure.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Back to categories',
                onPressed: widget.back,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              Expanded(
                child: PageHeading(
                  'Import from menu photos',
                  sample
                      ? 'Sample rows, so you can see the screen'
                      : 'Read a paper menu into your catalogue',
                  Icons.document_scanner_outlined,
                ),
              ),
              _Steps(step: step),
            ],
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _Notice(
                text: error!,
                action: error!.toLowerCase().contains('not available') ? 'Show sample rows' : null,
                onAction: error!.toLowerCase().contains('not available') ? useSample : null,
              ),
            ),
          if (sample)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: _Notice(
                text: 'These rows are a sample. The menu reader is not available on this server yet, '
                    'so nothing here was read from a photo and Import is disabled.',
                tone: _Tone.warn,
              ),
            ),
          if (step == 1)
            _UploadStep(
              picked: picked,
              reading: reading,
              onAdd: addPages,
              onRemove: (index) => setState(() => picked.removeAt(index)),
              onRead: readMenu,
              onSample: useSample,
            )
          else if (step == 2)
            _ReviewStep(
              draft: draft!,
              sample: sample,
              selectedPage: selectedPage,
              onSelectPage: (index) => setState(() => selectedPage = index),
              onUploadPhoto: uploadFor,
              onEditSizes: editSizes,
              onChanged: () => setState(() {}),
              wide: size.maxWidth >= 980,
              footer: _Footer(
                dishes: dishes,
                ready: ready,
                importing: importing,
                canImport: !sample,
                onImport: runImport,
                onBack: () => setState(() => step = 1),
              ),
            )
          else
            _DoneStep(
              result: result!,
              onCategories: widget.done,
            ),
        ],
      ),
    ),
  );
}

enum _Tone { info, warn }

class _Steps extends StatelessWidget {
  const _Steps({required this.step});
  final int step;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final entry in const [(1, 'Upload photos'), (2, 'Review'), (3, 'Import')])
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: _StepPill(
            index: entry.$1,
            label: entry.$2,
            done: step > entry.$1,
            current: step == entry.$1,
          ),
        ),
    ],
  );
}

class _StepPill extends StatelessWidget {
  const _StepPill({
    required this.index,
    required this.label,
    required this.done,
    required this.current,
  });
  final int index;
  final String label;
  final bool done, current;
  @override
  Widget build(BuildContext context) {
    final Color background = current
        ? green
        : done
        ? mint
        : Colors.white;
    final Color foreground = current
        ? Colors.white
        : done
        ? green
        : muted;
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 6, 12, 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: current ? green : line),
      ),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: current ? Colors.white24 : (done ? green : pale),
            ),
            child: Text(
              done ? '✓' : '$index',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: done && !current ? Colors.white : foreground,
              ),
            ),
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: foreground),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, this.action, this.onAction, this.tone = _Tone.info});
  final String text;
  final String? action;
  final VoidCallback? onAction;
  final _Tone tone;
  @override
  Widget build(BuildContext context) {
    final bool warn = tone == _Tone.warn;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: warn ? const Color(0xFFFFF4DE) : const Color(0xFFFDECEA),
        border: Border.all(color: warn ? const Color(0xFFF3D9A6) : const Color(0xFFF2CFC9)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: warn ? const Color(0xFF8A5A08) : const Color(0xFF8E2F23),
              ),
            ),
          ),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}

class _UploadStep extends StatelessWidget {
  const _UploadStep({
    required this.picked,
    required this.reading,
    required this.onAdd,
    required this.onRemove,
    required this.onRead,
    required this.onSample,
  });
  final List<LocalImage> picked;
  final bool reading;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final VoidCallback onRead;

  /// Fills the screen with sample rows while the reader is not available, so
  /// the table can be reviewed. Labelled as a sample on the next screen.
  final VoidCallback onSample;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: surface(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Add your menu photos',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'One photo per page. A phone photo is fine: the page does not need to be flat or evenly lit.',
          style: TextStyle(fontSize: 12.5, color: muted),
        ),
        const SizedBox(height: 14),
        if (picked.isNotEmpty)
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var index = 0; index < picked.length; index += 1)
                _PickedTile(
                  image: picked[index],
                  index: index,
                  onRemove: () => onRemove(index),
                ),
              _AddTile(onTap: onAdd),
            ],
          )
        else
          InkWell(
            onTap: onAdd,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 44),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFD8E0EA), width: 1.4),
                color: pale,
              ),
              child: const Column(
                children: [
                  Icon(Icons.add_photo_alternate_outlined, size: 38, color: green),
                  SizedBox(height: 10),
                  Text(
                    'Add menu photos',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'JPG, PNG or WEBP · up to 6 pages · 8MB each',
                    style: TextStyle(fontSize: 11.5, color: muted),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            GreenButton(
              reading ? 'Reading the pages…' : 'Read the menu',
              Icons.auto_awesome,
              picked.isEmpty || reading ? () {} : onRead,
            ),
            const SizedBox(width: 12),
            if (picked.isNotEmpty)
              Text(
                '${picked.length} page${picked.length == 1 ? '' : 's'} ready',
                style: const TextStyle(fontSize: 12.5, color: muted),
              ),
            const Spacer(),
            TextButton(
              onPressed: onSample,
              child: const Text(
                'Show a sample table',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: muted),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _PickedTile extends StatelessWidget {
  const _PickedTile({required this.image, required this.index, required this.onRemove});
  final LocalImage image;
  final int index;
  final VoidCallback onRemove;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 104,
    height: 140,
    child: Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(Uint8List.fromList(image.bytes), fit: BoxFit.cover),
          ),
        ),
        Positioned(
          top: 6,
          left: 6,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: .6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Page ${index + 1}',
              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: InkWell(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.close_rounded, size: 14),
            ),
          ),
        ),
      ],
    ),
  );
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      width: 104,
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD8E0EA)),
        color: pale,
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_rounded, color: green),
          SizedBox(height: 6),
          Text('Add page', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
        ],
      ),
    ),
  );
}

class _ReviewStep extends StatelessWidget {
  const _ReviewStep({
    required this.draft,
    required this.sample,
    required this.selectedPage,
    required this.onSelectPage,
    required this.onUploadPhoto,
    required this.onEditSizes,
    required this.onChanged,
    required this.wide,
    required this.footer,
  });
  final MenuDraft draft;
  final bool sample;
  final int selectedPage;
  final ValueChanged<int> onSelectPage;
  final ValueChanged<MenuDishDraft> onUploadPhoto;
  final ValueChanged<MenuDishDraft> onEditSizes;
  final VoidCallback onChanged;
  final bool wide;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final viewer = _PageViewer(
      draft: draft,
      sample: sample,
      selected: selectedPage,
      onSelect: onSelectPage,
    );
    final table = _ReviewTable(
      draft: draft,
      onUploadPhoto: onUploadPhoto,
      onEditSizes: onEditSizes,
      onChanged: onChanged,
      footer: footer,
    );
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [viewer, const SizedBox(height: 12), table],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 420, child: viewer),
        const SizedBox(width: 14),
        Expanded(child: table),
      ],
    );
  }
}

class _PageViewer extends StatelessWidget {
  const _PageViewer({
    required this.draft,
    required this.sample,
    required this.selected,
    required this.onSelect,
  });
  final MenuDraft draft;
  final bool sample;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final page = draft.pages.isEmpty
        ? null
        : draft.pages[selected.clamp(0, draft.pages.length - 1)];
    final boxes = draft.dishes.where((dish) => dish.page == selected + 1).toList();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: surface(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text('Menu pages', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
              const SizedBox(width: 8),
              Text(
                '${draft.counts.pages} photo${draft.counts.pages == 1 ? '' : 's'} · ${draft.counts.read} read',
                style: const TextStyle(fontSize: 11.5, color: muted, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: draft.pages.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final report = draft.pages[index];
                return InkWell(
                  onTap: () => onSelect(index),
                  child: Container(
                    width: 70,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: index == selected
                            ? green
                            : (report.readable ? line : const Color(0xFFE4B4AE)),
                        width: index == selected ? 2 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (sample)
                          Image.asset('assets/pos/menu-sample.png', fit: BoxFit.cover)
                        else
                          Image.network(report.url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const ColoredBox(color: pale)),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            color: report.readable
                                ? Colors.black.withValues(alpha: .62)
                                : const Color(0xFFC0392B),
                            child: Text(
                              report.readable ? '${report.itemsFound} items' : 'unreadable',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // A fixed height keeps the page inside its card, so the legend below it
          // sits on the card and never over the menu. The boxes are placed inside
          // the same aspect-locked child, so they stay on the region they name.
          SizedBox(
            height: 372,
            child: Center(
              child: AspectRatio(
                aspectRatio: 900 / 1273,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (sample)
                        Image.asset('assets/pos/menu-sample.png', fit: BoxFit.fill)
                      else if (page != null)
                        Image.network(page.url, fit: BoxFit.fill, errorBuilder: (_, __, ___) => const ColoredBox(color: pale)),
                      for (final dish in boxes)
                        if (dish.photoBox != null)
                          FractionallyPositionedBox(
                            box: dish.photoBox!,
                            filled: dish.image != null,
                        flagged: dish.uncertain.contains('price'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: const [
              _Legend(color: Color(0xFF1FA75B), text: 'Photo cropped from the menu'),
              _Legend(color: Color(0xFFD08A12), text: 'Needs a look'),
            ],
          ),
          if (page != null && !page.readable)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: _Notice(
                text: 'Page ${page.index} could not be read: ${page.reason}. Nothing from it was imported.',
                tone: _Tone.warn,
              ),
            ),
        ],
      ),
    );
  }
}

/// Places a detected region over the page image, in page fractions.
class FractionallyPositionedBox extends StatelessWidget {
  const FractionallyPositionedBox({
    super.key,
    required this.box,
    required this.filled,
    required this.flagged,
  });
  final Map<String, double> box;
  final bool filled;
  final bool flagged;
  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: LayoutBuilder(
      builder: (context, size) {
        final double left = box['x']! * size.maxWidth;
        final double top = box['y']! * size.maxHeight;
        final double width = box['width']! * size.maxWidth;
        final double height = box['height']! * size.maxHeight;
        final Color color = flagged
            ? const Color(0xFFD08A12)
            : filled
            ? const Color(0xFF1FA75B)
            : const Color(0xFFD08A12);
        return Stack(
          children: [
            Positioned(
              left: left,
              top: top,
              width: width,
              height: height,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: color, width: 1.6),
                    borderRadius: BorderRadius.circular(4),
                    color: color.withValues(alpha: .1),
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

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});
  final Color color;
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
      ),
      const SizedBox(width: 6),
      Text(text, style: const TextStyle(fontSize: 10.5, color: muted, fontWeight: FontWeight.w600)),
    ],
  );
}

class _ReviewTable extends StatelessWidget {
  const _ReviewTable({
    required this.draft,
    required this.onUploadPhoto,
    required this.onEditSizes,
    required this.onChanged,
    required this.footer,
  });
  final MenuDraft draft;
  final ValueChanged<MenuDishDraft> onUploadPhoto;
  final ValueChanged<MenuDishDraft> onEditSizes;
  final VoidCallback onChanged;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (final category in draft.categories) {
      rows.add(_CategoryRow(name: category.name, count: category.dishes.length));
      for (final dish in category.dishes) {
        rows.add(
          _DishRow(
            dish: dish,
            onUploadPhoto: () => onUploadPhoto(dish),
            onEditSizes: () => onEditSizes(dish),
            onChanged: onChanged,
          ),
        );
      }
    }
    return Container(
      decoration: surface(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                const Text('Extracted items', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                const SizedBox(width: 10),
                _Stat(text: '${draft.counts.dishes} dishes', tone: _Tone.info),
                const SizedBox(width: 6),
                _Stat(text: '${draft.categories.length} categories', tone: _Tone.info),
                const SizedBox(width: 6),
                _Stat(text: '${draft.withPhoto} with menu photo', tone: _Tone.info, highlight: true),
                const SizedBox(width: 6),
                if (draft.withoutPhoto > 0)
                  _Stat(text: '${draft.withoutPhoto} need a photo', tone: _Tone.warn),
              ],
            ),
          ),
          const Divider(height: 1, color: line),
          Flexible(
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows),
            ),
          ),
          const Divider(height: 1, color: line),
          Padding(padding: const EdgeInsets.all(12), child: footer),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.text, required this.tone, this.highlight = false});
  final String text;
  final _Tone tone;
  final bool highlight;
  @override
  Widget build(BuildContext context) {
    final bool warn = tone == _Tone.warn;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: warn
            ? const Color(0xFFFFF4DE)
            : highlight
            ? mint
            : pale,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: warn
              ? const Color(0xFF8A5A08)
              : highlight
              ? green
              : muted,
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.name, required this.count});
  final String name;
  final int count;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
    color: const Color(0xFFFBFCFE),
    child: Row(
      children: [
        Text(
          name,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: 8),
        Text('· $count dishes', style: const TextStyle(fontSize: 11, color: muted, fontWeight: FontWeight.w600)),
      ],
    ),
  );
}

class _DishRow extends StatelessWidget {
  const _DishRow({
    required this.dish,
    required this.onUploadPhoto,
    required this.onEditSizes,
    required this.onChanged,
  });
  final MenuDishDraft dish;
  final VoidCallback onUploadPhoto, onEditSizes, onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Color(0xFFF4F6FA))),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DishPhoto(dish: dish, onUpload: onUploadPhoto),
        const SizedBox(width: 12),
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                initialValue: dish.name,
                textDirection: TextDirection.rtl,
                onChanged: (value) {
                  dish.name = value;
                  onChanged();
                },
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                decoration: _field('Dish name'),
              ),
              if (dish.uncertain.contains('name'))
                const _Flag('The name was hard to read, check it'),
            ],
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 132,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                initialValue: dish.price?.toString() ?? '',
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final parsed = int.tryParse(value.trim());
                  dish.price = parsed != null && parsed > 0 ? parsed : null;
                  onChanged();
                },
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: dish.price == null ? const Color(0xFFB4720A) : ink,
                ),
                decoration: _field('Base price').copyWith(suffixText: 'EGP'),
              ),
              if (dish.sizes.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 3),
                  child: Text(
                    'Base price. Each portion is this plus its own difference.',
                    style: TextStyle(fontSize: 9.5, height: 1.25, color: muted, fontWeight: FontWeight.w600),
                  ),
                ),
              if (dish.uncertain.contains('price') || dish.price == null)
                const _Flag('Price was not read, type it'),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (dish.sizes.isEmpty)
                Text(
                  'Single price',
                  style: TextStyle(fontSize: 11.5, color: dish.price == null ? muted : ink),
                )
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final size in dish.sizes)
                      _SizeChip(size: size, basePrice: dish.price ?? 0),
                  ],
                ),
              const SizedBox(height: 4),
              Row(
                children: [
                  TextButton(
                    onPressed: onEditSizes,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: const Size(0, 26),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      dish.sizes.isEmpty ? 'Add sizes' : 'Edit sizes',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: green),
                    ),
                  ),
                  if (dish.uncertain.contains('sizes'))
                    const _Flag('Sizes were unclear'),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SizeChip extends StatelessWidget {
  const _SizeChip({required this.size, required this.basePrice});
  final MenuSizeDraft size;
  final int basePrice;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: pale, borderRadius: BorderRadius.circular(8)),
    child: Text(
      '${size.label} ${size.priceOn(basePrice)}',
      textDirection: TextDirection.rtl,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
    ),
  );
}

class _Flag extends StatelessWidget {
  const _Flag(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 3),
    child: Row(
      children: [
        const Icon(Icons.error_outline_rounded, size: 12, color: Color(0xFFB4720A)),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF8A5A08)),
          ),
        ),
      ],
    ),
  );
}

class _DishPhoto extends StatelessWidget {
  const _DishPhoto({required this.dish, required this.onUpload});
  final MenuDishDraft dish;
  final VoidCallback onUpload;
  @override
  Widget build(BuildContext context) {
    if (dish.image == null) {
      return SizedBox(
        width: 74,
        child: Column(
          children: [
            Container(
              width: 62,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4DE),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2B871), style: BorderStyle.solid),
              ),
              child: const Text(
                'NO\nPHOTO',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 8.5, height: 1.15, fontWeight: FontWeight.w800, color: Color(0xFF8A5A08)),
              ),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: dish.uploading ? null : onUpload,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 22),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                dish.uploading ? 'Uploading…' : 'Upload',
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: green),
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 62,
            height: 46,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(dish.image!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const ColoredBox(color: pale)),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    color: const Color(0xFF0D8548).withValues(alpha: .92),
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    child: const Text(
                      'FROM MENU',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 7.5, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: onUpload,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 22),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Replace',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: muted),
          ),
        ),
      ],
    );
  }
}

InputDecoration _field(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF9AA4B2)),
  isDense: true,
  filled: true,
  fillColor: const Color(0xFFFAFBFD),
  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(9),
    borderSide: const BorderSide(color: Color(0xFFE3E8EF)),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(9),
    borderSide: const BorderSide(color: Color(0xFFE3E8EF)),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(9),
    borderSide: const BorderSide(color: green),
  ),
);

class _Footer extends StatelessWidget {
  const _Footer({
    required this.dishes,
    required this.ready,
    required this.importing,
    required this.canImport,
    required this.onImport,
    required this.onBack,
  });
  final List<MenuDishDraft> dishes;
  final bool ready, importing, canImport;
  final VoidCallback onImport, onBack;
  @override
  Widget build(BuildContext context) {
    final int total = dishes.length;
    final int incomplete = dishes
        .where((dish) => dish.name.trim().isEmpty || dish.price == null || dish.image == null)
        .length;
    final int complete = total - incomplete;
    final bool blocked = incomplete > 0 || !canImport;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                complete == total
                    ? 'All $total rows are ready'
                    : '$complete of $total rows ready to import',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
              ),
              if (incomplete > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    incomplete == 1
                        ? '1 row still needs a name, a price or a photo'
                        : '$incomplete rows still need a name, a price or a photo',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF8A5A08)),
                  ),
                ),
              if (incomplete == 0 && !canImport)
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Text(
                    'Sample rows cannot be imported',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF8A5A08)),
                  ),
                ),
            ],
          ),
        ),
        TextButton(onPressed: onBack, child: const Text('Back to photos')),
        const SizedBox(width: 6),
        // A disabled import looks disabled: no gradient, no shadow, no hover.
        if (blocked || importing)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            decoration: BoxDecoration(
              color: const Color(0xFFE9EDF2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFDCE2EA)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline_rounded, size: 17, color: Color(0xFF9AA4B2)),
                const SizedBox(width: 8),
                Text(
                  importing ? 'Importing…' : 'Import $total dishes',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF9AA4B2)),
                ),
              ],
            ),
          )
        else
          GreenButton(
            'Import $total dishes',
            Icons.check_circle_outline,
            onImport,
          ),
      ],
    );
  }
}

class _DoneStep extends StatelessWidget {
  const _DoneStep({required this.result, required this.onCategories});
  final MenuImportResult result;
  final VoidCallback onCategories;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: surface(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Imported', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(
          '${result.dishesCreated} dishes and ${result.categoriesCreated} categories were added to your menu.',
          style: const TextStyle(fontSize: 13),
        ),
        if (result.dishesSkipped > 0 || result.categoriesSkipped > 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '${result.dishesSkipped} dishes and ${result.categoriesSkipped} categories were already there and were left as they were.',
              style: const TextStyle(fontSize: 12.5, color: muted),
            ),
          ),
        const SizedBox(height: 16),
        GreenButton('Back to categories', Icons.arrow_back_rounded, onCategories),
      ],
    ),
  );
}

/// Edits one dish's portions: a label and what it adds to the dish price, so
/// the printed price of every portion is what the app shows.
class _SizesDialog extends StatefulWidget {
  const _SizesDialog({required this.dish, required this.basePrice});
  final MenuDishDraft dish;
  final int basePrice;
  @override
  State<_SizesDialog> createState() => _SizesDialogState();
}

class _SizesDialogState extends State<_SizesDialog> {
  late List<MenuSizeDraft> sizes = widget.dish.sizes
      .map((size) => MenuSizeDraft(label: size.label, extraEgp: size.extraEgp))
      .toList();
  final label = TextEditingController();
  final price = TextEditingController();
  String? error;

  @override
  void dispose() {
    label.dispose();
    price.dispose();
    super.dispose();
  }

  void add() {
    final name = label.text.trim();
    final printed = int.tryParse(price.text.trim());
    if (name.isEmpty || printed == null || printed <= 0) {
      setState(() => error = 'A size needs a name and the price printed for it');
      return;
    }
    final extra = printed - widget.basePrice;
    if (extra < 0) {
      setState(() => error = 'A portion cannot cost less than the dish price');
      return;
    }
    setState(() {
      sizes.add(MenuSizeDraft(label: name, extraEgp: extra));
      label.clear();
      price.clear();
      error = null;
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Sizes and prices'),
    content: SizedBox(
      width: 460,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'The dish price is ${widget.basePrice} EGP. Type the price printed for each portion.',
            style: const TextStyle(fontSize: 12, color: muted),
          ),
          const SizedBox(height: 12),
          for (final size in sizes)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      size.label,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '${size.priceOn(widget.basePrice)} EGP',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  IconButton(
                    onPressed: () => setState(() => sizes.remove(size)),
                    icon: const Icon(Icons.close_rounded, size: 16),
                  ),
                ],
              ),
            ),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: label,
                  decoration: _field('Size name'),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 110,
                child: TextField(
                  controller: price,
                  keyboardType: TextInputType.number,
                  decoration: _field('Price'),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(onPressed: add, child: const Text('Add')),
            ],
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(error!, style: const TextStyle(fontSize: 11.5, color: Color(0xFF8E2F23))),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
      FilledButton(
        onPressed: () {
          widget.dish.sizes = sizes;
          Navigator.of(context).pop(true);
        },
        child: const Text('Save'),
      ),
    ],
  );
}

/// The sample the screen falls back to while the reader is unavailable, so the
/// layout can be seen and reviewed. It is labelled on screen and cannot import.
MenuDraft _sampleDraft() {
  MenuDishDraft dish(
    String key,
    String name,
    int? price,
    List<MenuSizeDraft> sizes, {
    String? image,
    int page = 1,
    List<String> uncertain = const [],
    Map<String, double>? box,
  }) => MenuDishDraft(
    key: key,
    page: page,
    name: name,
    description: '',
    price: price,
    priceText: '',
    sizes: sizes,
    image: image,
    photoIssue: image == null ? 'not_on_menu' : null,
    uncertain: uncertain,
    photoBox: box,
  );

  const base = 'https://madar-food-api.onrender.com/images/pool';
  return MenuDraft(
    pages: const [
      MenuPageReport(index: 1, url: '', status: 'read', reason: '', itemsFound: 5),
      MenuPageReport(index: 2, url: '', status: 'read', reason: '', itemsFound: 3),
      MenuPageReport(
        index: 3,
        url: '',
        status: 'unreadable',
        reason: 'glare across the page',
        itemsFound: 0,
      ),
    ],
    categories: [
      MenuCategoryDraft(
        name: 'المشويات',
        dishes: [
          dish(
            's1',
            'كفتة مشوية',
            180,
            [
              MenuSizeDraft(label: 'صغير', extraEgp: 0),
              MenuSizeDraft(label: 'وسط', extraEgp: 60),
              MenuSizeDraft(label: 'كبير', extraEgp: 120),
            ],
            image: '$base/grill/commons-1.jpg',
            box: const {'x': .62, 'y': .34, 'width': .33, 'height': .08},
          ),
          dish(
            's2',
            'فراخ مشوية',
            250,
            [
              MenuSizeDraft(label: 'نص', extraEgp: 0),
              MenuSizeDraft(label: 'كامل', extraEgp: 200),
            ],
            image: '$base/grill/commons-2.jpg',
            box: const {'x': .66, 'y': .41, 'width': .30, 'height': .07},
          ),
        ],
      ),
      MenuCategoryDraft(
        name: 'المقبلات',
        dishes: [
          dish('s3', 'طعمية', 45, const [], box: const {'x': .75, 'y': .22, 'width': .21, 'height': .03}),
          dish('s4', 'بابا غنوج', 75, const []),
        ],
      ),
      MenuCategoryDraft(
        name: 'الأسماك',
        dishes: [
          dish('s5', 'سمك بلطي', 220, const [], page: 2, uncertain: const ['price']),
        ],
      ),
    ],
    counts: const MenuCounts(pages: 3, read: 2, dishes: 5, withPhoto: 2),
    reader: 'sample',
  );
}
