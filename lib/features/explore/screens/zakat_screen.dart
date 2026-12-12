import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/theme/quran_theme.dart';
import '../../../data/repositories/quran_repository.dart';
import 'explore_common.dart';

/// Zakat calculator (live gold/silver nisab) and agriculture (Ushr).
class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  final _fields = <String, TextEditingController>{
    for (final k in const [
      'cash',
      'gold_grams',
      'silver_grams',
      'stocks',
      'business_goods',
      'other_investments',
      'liabilities',
    ])
      k: TextEditingController(),
  };
  final _ushr = TextEditingController();
  String _currency = 'USD';
  String _standard = 'silver';
  String _water = 'rain';
  Json? _result;
  Json? _ushrResult;
  Json? _nisab;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadNisab();
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    _ushr.dispose();
    super.dispose();
  }

  QuranRepository get _repo => context.read<QuranRepository>();

  Future<void> _loadNisab() async {
    try {
      final d = await _repo.getJson(
        ApiEndpoints.zakatNisab,
        query: {'currency': _currency},
      );
      if (mounted) setState(() => _nisab = d);
    } catch (_) {}
  }

  Future<void> _calculate() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final body = <String, dynamic>{
        'currency': _currency,
        'nisab_standard': _standard,
        for (final e in _fields.entries)
          if (e.value.text.trim().isNotEmpty)
            e.key: double.tryParse(e.value.text.trim()) ?? 0,
      };
      final r = await _repo.postJson(ApiEndpoints.zakatCalculate, body);
      if (mounted) setState(() => _result = r);
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not calculate: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _calcUshr() async {
    try {
      final r = await _repo.postJson(ApiEndpoints.zakatAgriculture, {
        'value': double.tryParse(_ushr.text.trim()) ?? 0,
        'water_source': _water,
      });
      if (mounted) setState(() => _ushrResult = r);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Widget _field(String key, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: _fields[key],
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final r = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('Zakat Calculator')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          if (_nisab != null)
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nisab today ($_currency)',
                    style: QuranAppTextStyles.headingSmall(context),
                  ),
                  Text(
                    'Gold (85 g): ${(_nisab!['gold'] as Map)['monetary_value']}\n'
                    'Silver (595 g): ${(_nisab!['silver'] as Map)['monetary_value']}',
                    style: QuranAppTextStyles.body(context),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _currency,
                  decoration: const InputDecoration(labelText: 'Currency'),
                  items: [
                    for (final c in const [
                      'USD',
                      'EUR',
                      'GBP',
                      'BDT',
                      'SAR',
                      'INR',
                      'PKR',
                      'AED',
                    ])
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) {
                    setState(() => _currency = v ?? 'USD');
                    _loadNisab();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _standard,
                  decoration: const InputDecoration(
                    labelText: 'Nisab standard',
                  ),
                  items: const [
                    DropdownMenuItem(value: 'silver', child: Text('Silver')),
                    DropdownMenuItem(value: 'gold', child: Text('Gold')),
                  ],
                  onChanged: (v) => setState(() => _standard = v ?? 'silver'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _field('cash', 'Cash & savings'),
          _field('gold_grams', 'Gold (grams)'),
          _field('silver_grams', 'Silver (grams)'),
          _field('stocks', 'Stocks'),
          _field('business_goods', 'Business goods'),
          _field('other_investments', 'Other investments'),
          _field('liabilities', 'Liabilities / debts'),
          FilledButton(
            onPressed: _busy ? null : _calculate,
            child: Text(_busy ? 'Calculating…' : 'Calculate Zakat'),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          if (r != null)
            ToolCard(
              margin: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r['above_nisab'] == true
                        ? 'Zakat due: ${r['zakat_due_formatted']} $_currency'
                        : 'Below nisab — no Zakat due',
                    style: QuranAppTextStyles.headingMedium(context),
                  ),
                  const SizedBox(height: 4),
                  Text('${r['note']}', style: QuranAppTextStyles.body(context)),
                ],
              ),
            ),
          sectionTitle(context, 'Agricultural Zakat (Ushr)'),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ushr,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Harvest value'),
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: _water,
                items: const [
                  DropdownMenuItem(value: 'rain', child: Text('Rain (10%)')),
                  DropdownMenuItem(
                    value: 'irrigation',
                    child: Text('Irrigation (5%)'),
                  ),
                ],
                onChanged: (v) => setState(() => _water = v ?? 'rain'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _calcUshr,
            child: const Text('Calculate Ushr'),
          ),
          if (_ushrResult != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Due: ${_ushrResult!['zakat_due']} (${_ushrResult!['rate']})',
                style: QuranAppTextStyles.headingSmall(context),
              ),
            ),
        ],
      ),
    );
  }
}
