import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dropdown Add & Send',
      routes: {
        '/': (context) => const SelectItemsPage(),
        '/result': (context) => const ResultPage(),
      },
    );
  }
}

/// الشاشة الأولى: Dropdown + زر Add داخل Row، و زر Send يبعث القيم للشاشة الثانية
class SelectItemsPage extends StatefulWidget {
  const SelectItemsPage({super.key});

  @override
  State<SelectItemsPage> createState() => _SelectItemsPageState();
}

class _SelectItemsPageState extends State<SelectItemsPage> {
  // عناصر القائمة المنسدلة
  final List<String> options = ['Flutter', 'Dart', 'Java', 'Node.js', 'MongoDB'];

  // القيمة الحالية المختارة من الـ dropdown
  String? currentValue;

  // العناصر التي تمت إضافتها بزر Add
  final List<String> selected = [];

  void addCurrent() {
    if (currentValue == null) return;
    if (!selected.contains(currentValue)) {
      setState(() => selected.add(currentValue!));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('هذا العنصر مضاف مسبقًا')),
      );
    }
  }

  void sendAll() {
    if (selected.isEmpty) return;
    Navigator.pushNamed(context, '/result', arguments: List<String>.from(selected));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select & Add')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Row فيه Dropdown و Button — كل واحد داخل Expanded
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'اختر عنصرًا',
                      border: OutlineInputBorder(),
                    ),
                    value: currentValue,
                    items: options
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => currentValue = v),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: addCurrent,
                    child: const Text('Add'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // عرض العناصر المُضافة كـ Chips
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: selected
                    .map((e) => Chip(
                          label: Text(e),
                          onDeleted: () => setState(() => selected.remove(e)),
                        ))
                    .toList(),
              ),
            ),
            const Spacer(),

            // زر إرسال القيم للشاشة الثانية
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: selected.isEmpty ? null : sendAll,
                icon: const Icon(Icons.send),
                label: const Text('Send to next screen'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// الشاشة الثانية: تستقبل القيم وتعرضها
class ResultPage extends StatelessWidget {
  const ResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments;
    final items = (args is List<String>) ? args : <String>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Result')),
      body: items.isEmpty
          ? const Center(child: Text('لا توجد بيانات مُرسلة'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) => ListTile(
                leading: const Icon(Icons.check_circle_outline),
                title: Text(items[i]),
              ),
            ),
    );
  }
}

