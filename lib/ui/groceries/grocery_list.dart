import 'package:flutter/material.dart';
import '../../models/grocery.dart';
import '../../data/mock_grocery_repository.dart';
import 'grocery_form.dart';

class GroceryList extends StatefulWidget {
  const GroceryList({super.key});

  @override
  State<GroceryList> createState() => _GroceryListState();
}

class _GroceryListState extends State<GroceryList> {
  final List<Grocery> _items = List.of(dummyGroceryItems);

  void onCreate() async {
    final newItem = await Navigator.of(context).push<Grocery>(
      MaterialPageRoute(builder: (context) => const NewItem()),
    );

    if (newItem == null) {
      return;
    }

    setState(() {
      _items.add(newItem);
    });
  }

  void _removeGrocery(Grocery grocery) {
    final removedIndex = _items.indexOf(grocery);

    setState(() {
      _items.removeAt(removedIndex);
    });

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed ${grocery.name}'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () {
              setState(() {
                _items.insert(removedIndex, grocery);
              });
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    Widget content = const Center(child: Text('No items added yet.'));

    if (_items.isNotEmpty) {
      content = ListView.builder(
        itemCount: _items.length,
        itemBuilder: (ctx, index) {
          final grocery = _items[index];
          return Dismissible(
            key: ValueKey(grocery.id),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => _removeGrocery(grocery),
            background: const SizedBox(),
            secondaryBackground: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            child: GroceryTile(grocery: grocery),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Groceries'),
        actions: [
          IconButton(onPressed: onCreate, icon: const Icon(Icons.add)),
        ],
      ),
      body: content,
    );
  }
}

class GroceryTile extends StatelessWidget {
  const GroceryTile({
    super.key,
    required this.grocery,
  });

  final Grocery grocery;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 15,
        height: 15,
        decoration: BoxDecoration(
          color: grocery.category.color,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      title: Text(grocery.name),
      subtitle: Text(grocery.category.label),
      trailing: Text(grocery.quantity.toString()),
    );
  }
}
