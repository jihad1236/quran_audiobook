import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../domain/entities/zakat_entities.dart';
import '../bloc/zakat/zakat_cubit.dart';
import '../bloc/zakat/zakat_state.dart';
import 'explore_common.dart';

const _fieldKeys = [
  'cash',
  'gold_grams',
  'silver_grams',
  'stocks',
  'business_goods',
  'other_investments',
  'liabilities',
];

const _currencies = ['USD', 'EUR', 'GBP', 'BDT', 'SAR', 'INR', 'PKR', 'AED'];

InputDecoration _plain(String? label) => InputDecoration(
  labelText: label,
  filled: false,
  border: InputBorder.none,
  enabledBorder: InputBorder.none,
  focusedBorder: InputBorder.none,
  isDense: true,
  contentPadding: const EdgeInsets.symmetric(vertical: 6),
);

const _valueStyle = TextStyle(fontSize: 20, fontWeight: FontWeight.w700);

/// Zakat calculator (live gold/silver nisab) and agriculture (Ushr). Needs a
/// [ZakatCubit] above it.
class ZakatPage extends StatefulWidget {
  const ZakatPage({super.key});

  @override
  State<ZakatPage> createState() => _ZakatPageState();
}

class _ZakatPageState extends State<ZakatPage> {
  // Created once; typing never rebuilds the form.
  final _fields = <String, TextEditingController>{
    for (final k in _fieldKeys) k: TextEditingController(),
  };
  final _ushr = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ZakatCubit>().loadNisab();
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    _ushr.dispose();
    super.dispose();
  }

  Widget _field(String key, String label, {bool debt = false}) => ToolCard(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
    child: TextField(
      controller: _fields[key],
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: _valueStyle.copyWith(color: debt ? const Color(0xFFEF4444) : null),
      decoration: _plain(label),
    ),
  );

  void _calculate() => context.read<ZakatCubit>().calculate({
    for (final e in _fields.entries) e.key: e.value.text,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ZakatCubit>();
    final dark = isDarkCtx(context);
    return ToolScaffold(
      title: 'Zakat calculator',
      body: ResponsiveCenter(
        maxWidth: AppDimensions.readingMaxWidth,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
          children: [
            const _NisabBanner(),
            Row(
              children: [
                Expanded(
                  child: _DropCard(
                    child: DropdownButtonFormField<String>(
                      initialValue: cubit.state.currency,
                      decoration: _plain('Currency'),
                      items: [
                        for (final c in _currencies)
                          DropdownMenuItem(value: c, child: Text(c)),
                      ],
                      onChanged: (v) => cubit.setCurrency(v ?? 'USD'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DropCard(
                    child: DropdownButtonFormField<String>(
                      initialValue: cubit.state.nisabStandard,
                      decoration: _plain('Nisab standard'),
                      items: const [
                        DropdownMenuItem(
                          value: 'silver',
                          child: Text('Silver'),
                        ),
                        DropdownMenuItem(value: 'gold', child: Text('Gold')),
                      ],
                      onChanged: (v) => cubit.setNisabStandard(v ?? 'silver'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _field('cash', 'Cash & savings'),
            Row(
              children: [
                Expanded(child: _field('gold_grams', 'Gold (grams)')),
                const SizedBox(width: 12),
                Expanded(child: _field('silver_grams', 'Silver (grams)')),
              ],
            ),
            _field('stocks', 'Stocks'),
            _field('business_goods', 'Business assets & stock'),
            _field('other_investments', 'Investments'),
            _field('liabilities', 'Debts due now', debt: true),
            const SizedBox(height: 4),
            _ResultHero(onCalculate: _calculate),
            const _ErrorText(),
            sectionTitle(context, 'Agricultural Zakat (Ushr)'),
            Row(
              children: [
                Expanded(
                  child: ToolCard(
                    margin: EdgeInsets.zero,
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    child: TextField(
                      controller: _ushr,
                      style: _valueStyle,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _plain('Harvest value'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ToolCard(
                  margin: EdgeInsets.zero,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: BlocSelector<ZakatCubit, ZakatState, String>(
                    selector: (s) => s.waterSource,
                    builder: (context, water) => DropdownButton<String>(
                      value: water,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(
                          value: 'rain',
                          child: Text('Rain (10%)'),
                        ),
                        DropdownMenuItem(
                          value: 'irrigation',
                          child: Text('Irrigation (5%)'),
                        ),
                      ],
                      onChanged: (v) => cubit.setWaterSource(v ?? 'rain'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: dark ? Colors.white : AppColors.primary,
                  side: const BorderSide(color: AppColors.green),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () => cubit.calculateUshr(_ushr.text),
                child: const Text('Calculate Ushr'),
              ),
            ),
            const _UshrResultText(),
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Text(
                'Estimate only. Consult a qualified scholar for personal rulings.',
                textAlign: TextAlign.center,
                style: AppTextStyles.caption(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DropCard extends StatelessWidget {
  const _DropCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ToolCard(
    margin: EdgeInsets.zero,
    padding: const EdgeInsets.fromLTRB(20, 6, 12, 6),
    child: child,
  );
}

class _NisabBanner extends StatelessWidget {
  const _NisabBanner();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ZakatCubit, ZakatState>(
      buildWhen: (a, b) => a.nisab != b.nisab || a.currency != b.currency,
      builder: (context, state) {
        final n = state.nisab;
        if (n == null) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.savings_rounded, color: AppColors.gold),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nisab today (${state.currency})',
                      style: AppTextStyles.headingSmall(context),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Gold (85 g): ${n.goldValue}\n'
                      'Silver (595 g): ${n.silverValue}',
                      style: AppTextStyles.body(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ResultHero extends StatelessWidget {
  const _ResultHero({required this.onCalculate});
  final VoidCallback onCalculate;

  @override
  Widget build(BuildContext context) {
    return HeroCard(
      circleAlignment: Alignment.bottomRight,
      padding: const EdgeInsets.all(22),
      child: SizedBox(
        width: double.infinity,
        child: BlocBuilder<ZakatCubit, ZakatState>(
          buildWhen: (a, b) =>
              a.result != b.result ||
              a.calculating != b.calculating ||
              a.currency != b.currency,
          builder: (context, state) {
            final r = state.result;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (r != null) _ResultText(result: r, currency: state.currency),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primaryDark,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    onPressed: state.calculating ? null : onCalculate,
                    child: Text(
                      state.calculating ? 'Calculating…' : 'Calculate Zakat',
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ResultText extends StatelessWidget {
  const _ResultText({required this.result, required this.currency});
  final ZakatResult result;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ZAKAT DUE',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 13,
            letterSpacing: 1.6,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          result.aboveNisab
              ? '${result.zakatDueFormatted} $currency'
              : 'Below nisab',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 34,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          result.aboveNisab ? result.note : 'No Zakat due. ${result.note}',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ZakatCubit, ZakatState, String?>(
      selector: (s) => s.errorMessage,
      builder: (context, error) => error == null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(error, style: const TextStyle(color: Colors.red)),
            ),
    );
  }
}

class _UshrResultText extends StatelessWidget {
  const _UshrResultText();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ZakatCubit, ZakatState, UshrResult?>(
      selector: (s) => s.ushrResult,
      builder: (context, r) => r == null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'Due: ${r.zakatDue} (${r.rate})',
                style: AppTextStyles.headingSmall(context),
              ),
            ),
    );
  }
}
