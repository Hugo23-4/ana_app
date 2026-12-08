import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/finance_entry.dart';
import '../notifiers/finances_notifier.dart';

class CreateOrEditFinanceEntryPage extends StatefulWidget {
  final FinanceEntry? existing;

  const CreateOrEditFinanceEntryPage({super.key, this.existing});

  @override
  State<CreateOrEditFinanceEntryPage> createState() =>
      _CreateOrEditFinanceEntryPageState();
}

class _CreateOrEditFinanceEntryPageState
    extends State<CreateOrEditFinanceEntryPage> {
  final _formKey = GlobalKey<FormState>();

  late String _type;
  String? _category;
  late double _amount;
  late String _description;
  late DateTime _date;
  bool _isRecurring = false;
  String? _recurrence;

  bool get isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final e = widget.existing!;
      _type = e.type;
      _category = e.category;
      _amount = e.amount;
      _description = e.description;
      _date = e.date;
      _isRecurring = e.isRecurring;
      _recurrence = e.recurrence;
    } else {
      _type = 'gasto';
      _category = null;
      _amount = 0.0;
      _description = '';
      _date = DateTime.now();
      _isRecurring = false;
      _recurrence = null;
    }
  }

  Future<void> _saveEntry() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final notifier = context.read<FinancesNotifier>();
    final entry = FinanceEntry(
      id: isEditing ? widget.existing!.id : '',
      userId: isEditing ? widget.existing!.userId : '',
      type: _type,
      category: _category!,
      amount: _amount,
      description: _description,
      date: _date,
      isRecurring: _isRecurring,
      recurrence: _isRecurring ? _recurrence : null,
      createdAt: isEditing ? widget.existing!.createdAt : DateTime.now(),
    );

    if (isEditing) {
      await notifier.updateEntry(entry);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✏️ Movimiento actualizado')),
      );
    } else {
      await notifier.addEntry(entry);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Movimiento creado')),
      );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  static const Map<String, String> _categoryEmojis = {
    'Alimentación': '🛒',
    'Comida': '🍽️',
    'Restauración': '☕',
    'Transporte': '🚗',
    'Electrónica': '💻',
    'Hogar': '🏠',
    'Suscripciones': '📺',
    'Salud': '🏥',
    'Ocio': '🎮',
    'Nómina': '💰',
    'Varios': '📦',
    'Otros': '📁',
  };

  @override
  Widget build(BuildContext context) {
    final availableCategories = {
      ..._categoryEmojis.keys,
      if (_category != null && _category!.isNotEmpty) _category!,
    }.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? '✏️ Editar movimiento' : '➕ Nuevo movimiento'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              SwitchListTile(
                title: const Text('¿Es un ingreso?'),
                value: _type == 'ingreso',
                onChanged: (val) {
                  setState(() => _type = val ? 'ingreso' : 'gasto');
                },
              ),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Categoría'),
                initialValue: _category,
                onChanged: (value) => setState(() => _category = value),
                items: availableCategories.map((cat) {
                  final emoji = _categoryEmojis[cat] ?? '🏷️';
                  return DropdownMenuItem(
                    value: cat,
                    child: Text('$emoji $cat'),
                  );
                }).toList(),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Selecciona una categoría' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Monto'),
                keyboardType: TextInputType.number,
                initialValue: isEditing ? _amount.toString() : '',
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Obligatorio' : null,
                onSaved: (value) =>
                    _amount = double.tryParse(value ?? '0') ?? 0.0,
              ),
              TextFormField(
                decoration:
                    const InputDecoration(labelText: 'Descripción (opcional)'),
                initialValue: isEditing ? _description : '',
                onSaved: (value) => _description = value ?? '',
              ),
              ListTile(
                title: const Text('Fecha'),
                subtitle: Text(DateFormat('dd/MM/yyyy').format(_date)),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
              SwitchListTile(
                title: const Text('¿Recurrente?'),
                value: _isRecurring,
                onChanged: (val) {
                  setState(() {
                    _isRecurring = val;
                    if (!val) _recurrence = null;
                  });
                },
              ),
              if (_isRecurring)
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Frecuencia'),
                  initialValue: _recurrence,
                  onChanged: (value) => setState(() => _recurrence = value),
                  items: const [
                    DropdownMenuItem(value: 'semanal', child: Text('Semanal')),
                    DropdownMenuItem(value: 'mensual', child: Text('Mensual')),
                    DropdownMenuItem(value: 'anual', child: Text('Anual')),
                  ],
                  validator: (value) =>
                      value == null ? 'Selecciona frecuencia' : null,
                ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _saveEntry,
                icon: Icon(isEditing ? Icons.edit : Icons.save),
                label: Text(isEditing ? 'Actualizar' : 'Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
