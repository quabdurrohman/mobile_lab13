import 'package:flutter/material.dart';

/// T14: a shopping list built on AnimatedList (or AnimatedGrid, two columns).
class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _Item {
  const _Item(this.name, this.note);
  final String name;
  final String note;
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  static const _duration = Duration(milliseconds: 300);

  final _listKey = GlobalKey<AnimatedListState>();
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _text = TextEditingController();
  final _items = <_Item>[
    const _Item('Milk', '2 litres'),
    const _Item('Bread', 'whole wheat'),
    const _Item('Rice', '1 kg'),
  ];
  bool _grid = false;
  bool _clearing = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  // AnimatedList and AnimatedGrid have the same insertItem / removeItem API,
  // but their states have no shared public type, so we pick one here.
  void _insert(int index) => _grid
      ? _gridKey.currentState!.insertItem(index, duration: _duration)
      : _listKey.currentState!.insertItem(index, duration: _duration);

  void _removeAt(int index) {
    final removed = _items.removeAt(index);
    Widget builder(BuildContext context, Animation<double> animation) =>
        _buildRemoved(removed, animation);
    _grid
        ? _gridKey.currentState!.removeItem(index, builder, duration: _duration)
        : _listKey.currentState!.removeItem(
            index,
            builder,
            duration: _duration,
          );
    setState(() {}); // update the item count
  }

  void _add() {
    final name = _text.text.trim();
    if (name.isEmpty) return;
    _items.insert(0, _Item(name, 'just added'));
    _insert(0);
    _text.clear();
    setState(() {});
  }

  // Remove the rows one by one, about 80 ms apart.
  Future<void> _clearAll() async {
    if (_clearing) return;
    _clearing = true;
    while (_items.isNotEmpty && mounted) {
      _removeAt(0);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    _clearing = false;
  }

  // New item: slides in from the right.
  Widget _buildAdded(_Item item, Animation<double> animation) {
    return SlideTransition(
      position: animation.drive(
        Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOut)),
      ),
      child: _tile(item),
    );
  }

  // Removed item: fades and shrinks, still showing its own name.
  Widget _buildRemoved(_Item item, Animation<double> animation) {
    final tile = _tile(item, removing: true);
    return FadeTransition(
      opacity: animation,
      child: _grid
          ? ScaleTransition(scale: animation, child: tile)
          : SizeTransition(sizeFactor: animation, child: tile),
    );
  }

  Widget _tile(_Item item, {bool removing = false}) {
    return Card(
      child: ListTile(
        leading: Icon(
          Icons.circle_outlined,
          color: removing ? Colors.grey : null,
        ),
        title: Text(
          item.name,
          style: removing ? const TextStyle(color: Colors.grey) : null,
        ),
        subtitle: Text(removing ? 'removing…' : item.note),
        trailing: removing
            ? null
            : IconButton(
                tooltip: 'Remove ${item.name}',
                icon: const Icon(Icons.close),
                onPressed: () => _removeAt(_items.indexOf(item)),
              ),
      ),
    );
  }

  Widget _itemBuilder(BuildContext context, int index, Animation<double> a) =>
      _buildAdded(_items[index], a);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          IconButton(
            tooltip: _grid ? 'Show as list' : 'Show as grid',
            icon: Icon(_grid ? Icons.view_list : Icons.grid_view),
            onPressed: () => setState(() => _grid = !_grid),
          ),
          TextButton(onPressed: _clearAll, child: const Text('Clear all')),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      decoration: const InputDecoration(
                        hintText: 'Add an item…',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _add(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: _add, child: const Text('Add')),
                ],
              ),
            ),
            Expanded(
              child: _grid
                  ? AnimatedGrid(
                      key: _gridKey,
                      padding: const EdgeInsets.all(12),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 2.2,
                          ),
                      initialItemCount: _items.length,
                      itemBuilder: _itemBuilder,
                    )
                  : AnimatedList(
                      key: _listKey,
                      padding: const EdgeInsets.all(12),
                      initialItemCount: _items.length,
                      itemBuilder: _itemBuilder,
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _items.isEmpty
                      ? 'Your list is empty — add something above'
                      : '${_items.length} '
                            '${_items.length == 1 ? 'item' : 'items'}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
