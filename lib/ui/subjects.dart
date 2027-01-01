import 'package:flutter/material.dart';
import '../data/library.dart';
import '../library_controller.dart';
import 'design.dart';

Future<void> editSubject(
  BuildContext context,
  LibraryController model, [
  Subject? subject,
]) => showModalBottomSheet<void>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _SubjectForm(model, subject),
);

class _SubjectForm extends StatefulWidget {
  const _SubjectForm(this.model, this.subject);
  final LibraryController model;
  final Subject? subject;
  @override
  State<_SubjectForm> createState() => _SubjectFormState();
}

class _SubjectFormState extends State<_SubjectForm> {
  late final name = TextEditingController(text: widget.subject?.name);
  late int color =
      widget.subject?.color ?? widget.model.subjects.length % swatches.length;
  bool busy = false;
  String? error;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await widget.model.saveSubject(name.text, color, id: widget.subject?.id);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e is FormatException
              ? e.message
              : 'Could not save this subject. Please retry.';
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      MediaQuery.viewInsetsOf(context).bottom + 28,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.subject == null ? 'New subject' : 'Edit subject',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 20),
        TextField(
          controller: name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          maxLength: 60,
          onSubmitted: (_) => save(),
          decoration: InputDecoration(
            labelText: 'Subject name',
            errorMaxLines: 4,
            errorText: error,
          ),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            for (final (i, shade) in swatches.indexed)
              Semantics(
                selected: color == i,
                child: IconButton(
                  tooltip: const [
                    'Lavender',
                    'Mint',
                    'Peach',
                    'Gold',
                    'Blue',
                    'Rose',
                  ][i],
                  onPressed: () => setState(() => color = i),
                  icon: CircleAvatar(
                    backgroundColor: shade,
                    radius: 16,
                    child: i == color
                        ? const Icon(Icons.check_rounded, color: ink)
                        : null,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 22),
        FilledButton(
          onPressed: busy ? null : save,
          child: Text(widget.subject == null ? 'Add subject' : 'Save changes'),
        ),
      ],
    ),
  );
}

class SubjectCard extends StatelessWidget {
  const SubjectCard({super.key, required this.model, required this.subject});
  final LibraryController model;
  final Subject subject;
  @override
  Widget build(BuildContext context) => Material(
    color: swatches[subject.color],
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => _Detail(model, subject.id)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(Icons.folder_rounded, size: 34, color: ink),
                Icon(Icons.north_east_rounded, size: 19, color: ink),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              subject.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleMedium!.copyWith(color: ink),
            ),
            const SizedBox(height: 3),
            const Text('0 documents', style: TextStyle(color: ink)),
          ],
        ),
      ),
    ),
  );
}

class Subjects extends StatefulWidget {
  const Subjects({super.key, required this.model});
  final LibraryController model;
  @override
  State<Subjects> createState() => _SubjectsState();
}

class _SubjectsState extends State<Subjects> {
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  String get query => search.text;
  @override
  Widget build(BuildContext context) {
    final results = widget.model.subjects
        .where((s) => s.name.toLowerCase().contains(query.trim().toLowerCase()))
        .toList();
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Subjects',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                    ),
                    IconButton.filled(
                      tooltip: 'New subject',
                      onPressed: () => editSubject(context, widget.model),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(search.clear),
                          ),
                    hintText: 'Search subjects',
                  ),
                ),
              ],
            ),
          ),
        ),
        if (results.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                query.trim().isEmpty
                    ? 'Add your first subject with the + button.'
                    : 'No matching subjects.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          sliver: SliverLayoutBuilder(
            builder: (context, constraints) {
              final columns =
                  (constraints.crossAxisExtent /
                          (155 * MediaQuery.textScalerOf(context).scale(1)))
                      .floor()
                      .clamp(1, 4);
              return SliverList.builder(
                itemCount: (results.length / columns).ceil(),
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int j = 0; j < columns; j++) ...[
                          if (j > 0) const SizedBox(width: 12),
                          Expanded(
                            child: i * columns + j < results.length
                                ? SubjectCard(
                                    model: widget.model,
                                    subject: results[i * columns + j],
                                  )
                                : const SizedBox(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.model, this.id);
  final LibraryController model;
  final int id;
  Future<void> remove(BuildContext context, Subject subject) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete subject?'),
        scrollable: true,
        content: Text('Remove “${subject.name}” from this library?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    try {
      await model.deleteSubject(id);
      if (context.mounted) Navigator.pop(context);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete subject.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final subject = model.subjects.where((s) => s.id == id).firstOrNull;
      if (subject == null) return const SizedBox.shrink();
      return Scaffold(
        appBar: AppBar(
          actions: [
            IconButton(
              tooltip: 'Edit subject',
              onPressed: () => editSubject(context, model, subject),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete subject',
              onPressed: () => remove(context, subject),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: CircleAvatar(
                backgroundColor: swatches[subject.color],
                radius: 32,
                child: const Icon(Icons.folder_rounded, color: ink, size: 34),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              subject.name,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 12),
            const Text('No documents in this subject yet.'),
          ],
        ),
      );
    },
  );
}
