import 'package:flutter/material.dart';

import '../domain/format.dart';
import '../domain/pricing_rules.dart';
import '../l10n/l10n.dart';
import '../app/services.dart';
import '../models/app_user.dart';
import '../models/catalog.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../domain/cart_rules.dart';
import '../widgets/cart_button.dart';
import '../widgets/favorite_button.dart';
import '../widgets/catalog_builder.dart';
import '../widgets/category_visuals.dart';
import '../widgets/equipment_card.dart';
import '../widgets/messages.dart';
import '../widgets/primary_cta_button.dart';
import '../widgets/skeleton.dart';
import '../widgets/status_badge.dart';
import 'reserve_screen.dart';

/// Equipment details: hero, configuration choice, pickup branches, box
/// contents checked by the AI on return, similar models and the borrow CTA.
class ModelDetailsScreen extends StatefulWidget {
  const ModelDetailsScreen(
      {super.key, required this.user, required this.modelId});

  final AppUser user;
  final String modelId;

  @override
  State<ModelDetailsScreen> createState() => _ModelDetailsScreenState();
}

class _ModelDetailsScreenState extends State<ModelDetailsScreen> {
  int _config = 0;

  Future<void> _addToCart(EquipmentModel model, String? configName) async {
    final l = context.l10n;
    final ok = await Services.cart
        .add(CartItem(modelId: model.id, configName: configName));
    if (!mounted) return;
    if (ok) {
      showMessage(context, l.cartAdded);
    } else {
      showMessage(context, l.cartFullNote(CartRules.maxItems), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CatalogBuilder(
        loading: ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            SizedBox(height: 40),
            SkeletonBox(height: 220, radius: 32),
            SizedBox(height: 20),
            SkeletonList(count: 3, itemHeight: 90),
          ],
        ),
        builder: (context, catalog) {
          final model = catalog.model(widget.modelId);
          if (model == null) {
            return EmptyState(
                icon: Icons.search_off_rounded,
                message: context.l10n.modelNotFound);
          }
          return _content(context, catalog, model);
        },
      ),
    );
  }

  Widget _content(BuildContext context, Catalog catalog, EquipmentModel model) {
    final category = catalog.category(model.categoryId);
    final color = category.color;
    final configs = model.configurations.isEmpty
        ? [
            ModelConfiguration(
                name: context.l10n.defaultConfigName, specs: model.specs)
          ]
        : model.configurations;
    final selected = configs[_config.clamp(0, configs.length - 1)];
    final configFilter = model.configurations.isEmpty ? null : selected.name;
    final free = catalog.free(model.id);
    final total = catalog.total(model.id);
    final l = context.l10n;
    final lang = context.lang;

    final branchRows = [
      for (final b in catalog.branches)
        if (catalog.total(model.id, configName: configFilter, branchId: b.id) >
            0)
          (
            branch: b,
            free: catalog.free(model.id,
                configName: configFilter, branchId: b.id),
            total: catalog.total(model.id,
                configName: configFilter, branchId: b.id),
          ),
    ];
    final similar = catalog
        .modelsOf(model.categoryId)
        .where((m) => m.id != model.id)
        .toList()
      ..sort((a, b) {
        int score(EquipmentModel m) =>
            m.tags.where(model.tags.contains).length * 2 +
            (m.os == model.os && m.os.isNotEmpty ? 1 : 0);
        return score(b).compareTo(score(a));
      });

    const chipColors = [
      AppColors.tint,
      AppColors.sand,
      Color(0xFFD8E8EE),
      Color(0xFFF0DDD9),
      Color(0xFFF4E7C8),
      Color(0xFFD5E7DF),
    ];

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsetsDirectional.only(bottom: 170),
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(
                  20, MediaQuery.paddingOf(context).top + 12, 20, 28),
              decoration: const BoxDecoration(
                color: AppColors.teal,
                borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(AppTheme.headerRadius)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Material(
                        color: AppColors.tealDark,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.of(context).maybePop(),
                          child: Tooltip(
                            message: l.back,
                            child: const SizedBox.square(
                              dimension: 48,
                              child: Icon(Icons.arrow_back_rounded,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      FavoriteButton(
                          modelId: model.id, available: free > 0, onDark: true),
                      const SizedBox(width: 8),
                      CartButton(user: widget.user),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 190,
                      height: 150,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      alignment: Alignment.center,
                      child: EquipmentIllustration(
                        iconKey: category?.iconKey ?? 'board',
                        color: color,
                        size: 118,
                        imageUrl: model.imageUrl,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text((category?.name.of(lang) ?? '').toUpperCase(),
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(model.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          height: 1.15,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(model.specs,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusBadge(
                          label: l.freeOf(free, total),
                          color: AppColors.sand,
                          filled: true),
                      for (final t in model.tags)
                        StatusBadge(
                            label: t.of(lang),
                            color: Colors.white,
                            foreground: Colors.white),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Title(l.chooseConfig),
                  const SizedBox(height: 12),
                  LayoutBuilder(builder: (context, c) {
                    final w = configs.length == 1
                        ? c.maxWidth
                        : (c.maxWidth - 10) / 2;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (var i = 0; i < configs.length; i++)
                          _ConfigCard(
                            width: w,
                            config: configs[i],
                            selected: configs[i].name == selected.name,
                            free: catalog.free(model.id,
                                configName: model.configurations.isEmpty
                                    ? null
                                    : configs[i].name),
                            total: catalog.total(model.id,
                                configName: model.configurations.isEmpty
                                    ? null
                                    : configs[i].name),
                            onTap: () => setState(() => _config = i),
                          ),
                      ],
                    );
                  }),
                  const SizedBox(height: 28),
                  _Title(l.pickupTitle),
                  const SizedBox(height: 12),
                  if (branchRows.isEmpty)
                    Text(l.noUnitsConfig,
                        style: const TextStyle(color: AppColors.muted)),
                  for (final r in branchRows)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.tint,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.place_outlined,
                                    color: AppColors.onTint),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(r.branch.name.of(lang),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800)),
                                    Text(
                                        [
                                          r.branch.hours.of(lang),
                                          r.branch.location.of(lang)
                                        ]
                                            .where((s) => s.isNotEmpty)
                                            .join(' · '),
                                        style: const TextStyle(
                                            color: AppColors.muted,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(l.branchFree(r.free),
                                  style: TextStyle(
                                      color: freeColor(r.free, r.total),
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 18),
                  _Title(l.inTheBox),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < model.boxContents.length; i++)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 9),
                          decoration: BoxDecoration(
                            color: chipColors[i % chipColors.length],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(model.boxContents[i].of(lang),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 13)),
                        ),
                    ],
                  ),
                  if (similar.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    _Title(l.similarModels),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final m in similar.take(5))
                          ActionChip(
                            label: Text(m.name),
                            backgroundColor: AppColors.surface,
                            side: const BorderSide(color: AppColors.outline),
                            labelStyle: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13),
                            materialTapTargetSize: MaterialTapTargetSize.padded,
                            onPressed: () => Navigator.of(context)
                                .pushReplacement(MaterialPageRoute(
                              builder: (_) => ModelDetailsScreen(
                                  user: widget.user, modelId: m.id),
                            )),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 0,
          child: Container(
            padding: EdgeInsets.fromLTRB(
                20, 14, 20, MediaQuery.paddingOf(context).bottom + 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: 0.10),
                  blurRadius: 24,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (free == 0 && !widget.user.isStaff)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: NotifySwitch(modelId: model.id),
                  ),
                Row(
                  children: [
                    const Icon(Icons.payments_outlined,
                        size: 18, color: AppColors.muted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                          model.hasPrice
                              ? l.pricePerDayDeposit(
                                  formatMoney(model.dailyPrice!),
                                  formatMoney(
                                      PricingRules.deposit(model.deviceValue!)))
                              : l.errNoPrice,
                          style: const TextStyle(
                              color: AppColors.muted,
                              fontWeight: FontWeight.w700,
                              fontSize: 13)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                PrimaryCtaButton(
                  label: l.reserveAction,
                  icon: Icons.event_available_rounded,
                  onPressed: widget.user.isStaff
                      ? null
                      : () => Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => ReserveScreen(
                                user: widget.user,
                                modelId: model.id,
                                configName: configFilter),
                          )),
                ),
                if (!widget.user.isStaff)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: OutlinedButton.icon(
                      key: const Key('add-to-cart'),
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48)),
                      onPressed: () => _addToCart(model, configFilter),
                      icon: const Icon(Icons.add_shopping_cart_rounded),
                      label: Text(l.cartAddAction),
                    ),
                  ),
                if (widget.user.isStaff)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(l.reserveStudentsOnly,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w700,
                            fontSize: 13)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800));
}

class _ConfigCard extends StatelessWidget {
  const _ConfigCard({
    required this.width,
    required this.config,
    required this.selected,
    required this.free,
    required this.total,
    required this.onTap,
  });

  final double width;
  final ModelConfiguration config;
  final bool selected;
  final int free;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        selected: selected,
        label:
            '${config.name}, ${config.specs}, ${context.l10n.freeOf(free, total)}',
        child: Material(
          color: selected ? AppColors.tint : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? AppColors.teal : AppColors.outline,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(config.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(config.specs,
                      style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          height: 1.3)),
                  const SizedBox(height: 8),
                  FreeLabel(free: free, total: total),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
