import 'package:flutter/material.dart';
import 'converter_state.dart';

void main() => runApp(const ConverterApp());

class ConverterApp extends StatelessWidget {
  const ConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Конвертер валют',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const ConverterScreen(),
    );
  }
}

const _currencies = [
  'EUR', 'USD', 'RUB', 'GBP', 'JPY', 'CNY', 'KZT', 'UAH', 'BYN', 'CHF',
  'CAD', 'AUD', 'SEK', 'NOK', 'PLN', 'TRY', 'INR', 'BRL', 'ZAR', 'KRW',
];

const _names = {
  'EUR': 'Евро',
  'USD': 'Доллар США',
  'RUB': 'Российский рубль',
  'GBP': 'Фунт стерлингов',
  'JPY': 'Японская иена',
  'CNY': 'Юань',
  'KZT': 'Тенге',
  'UAH': 'Гривна',
  'BYN': 'Белорусский рубль',
  'CHF': 'Швейцарский франк',
  'CAD': 'Канадский доллар',
  'AUD': 'Австралийский доллар',
  'SEK': 'Шведская крона',
  'NOK': 'Норвежская крона',
  'PLN': 'Польский злотый',
  'TRY': 'Турецкая лира',
  'INR': 'Индийская рупия',
  'BRL': 'Бразильский реал',
  'ZAR': 'Южноафриканский ранд',
  'KRW': 'Южнокорейская вона',
};

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final _state = ConverterState();
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _state.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Конвертер валют')),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _state,
          builder: (context, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Сумма', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: '100',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Из', style: TextStyle(fontWeight: FontWeight.w600)),
                  _currencyDropdown(_state.from, _state.setFrom),
                  const SizedBox(height: 12),
                  const Text('В', style: TextStyle(fontWeight: FontWeight.w600)),
                  _currencyDropdown(_state.to, _state.setTo),
                  const SizedBox(height: 8),
                  Center(
                    child: IconButton(
                      onPressed: _state.swap,
                      icon: const Icon(Icons.swap_vert),
                      tooltip: 'Поменять валюты',
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _state.status == ConvertStatus.loading
                        ? null
                        : () => _state.convert(_amountController.text),
                    child: const Text('Конвертировать'),
                  ),
                  const SizedBox(height: 16),
                  _buildResult(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _currencyDropdown(String value, ValueChanged<String> onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: const InputDecoration(border: OutlineInputBorder()),
      isExpanded: true,
      items: _currencies
          .map((c) => DropdownMenuItem(
                value: c,
                child: Text('$c — ${_names[c] ?? ''}'),
              ))
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }

  Widget _buildResult() {
    if (_state.status == ConvertStatus.loading) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(16),
        child: CircularProgressIndicator(),
      ));
    }
    if (_state.status == ConvertStatus.error) {
      return Card(
        color: Colors.red.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(width: 8),
              Expanded(child: Text(_state.error ?? 'Ошибка')),
            ],
          ),
        ),
      );
    }
    if (_state.status == ConvertStatus.success && _state.result != null) {
      final rate = _state.currentRate;
      final updated = _state.rates?.updated;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Результат', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 6),
              Text(
                '${_state.result!.toStringAsFixed(2)} ${_state.to}',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                '1 ${_state.from} = ${rate.toStringAsFixed(4)} ${_state.to}',
                style: const TextStyle(color: Colors.grey),
              ),
              if (updated != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Курс актуален на ${updated.toLocal().toString().substring(0, 16)}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}