import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/ember_button.dart';
import '../../../../core/widgets/squircle.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../cubit/checkout_cubit.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CheckoutCubit(),
      child: const _CheckoutView(),
    );
  }
}

class _CheckoutView extends StatelessWidget {
  const _CheckoutView();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: p.bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: BlocBuilder<CheckoutCubit, CheckoutState>(
        builder: (context, state) {
          return Column(
            children: [
              _StepIndicator(step: state.step),
              Expanded(
                child: PageTransitionSwitcher(
                  transitionBuilder: (child, anim, secondary) => SharedAxisTransition(
                    animation: anim,
                    secondaryAnimation: secondary,
                    transitionType: SharedAxisTransitionType.horizontal,
                    fillColor: Colors.transparent,
                    child: child,
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(state.step),
                    child: switch (state.step) {
                      CheckoutStep.address => _AddressStep(),
                      CheckoutStep.slot => _SlotStep(),
                      CheckoutStep.payment => _PaymentStep(),
                      CheckoutStep.review => _ReviewStep(),
                    },
                  ),
                ),
              ),
              _Footer(state: state),
            ],
          );
        },
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step});
  final CheckoutStep step;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const labels = ['Address', 'Slot', 'Pay', 'Review'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = i <= step.index;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                children: [
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: active ? p.evergreen : p.surfaceAlt,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(labels[i],
                      style: TextStyle(
                          color: active ? p.evergreen : p.inkMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _AddressStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Delivery address', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Squircle(
          radius: AppDimensions.radiusCard,
          color: p.surface,
          border: Border.all(color: p.evergreen, width: 1.5),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.home_rounded, color: p.evergreen, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Home',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, color: p.ink)),
                      const SizedBox(height: 2),
                      Text('12 Race Course Road, Coimbatore — 641018',
                          style: TextStyle(color: p.inkSoft, fontSize: 13)),
                    ],
                  ),
                ),
                Icon(Icons.check_circle_rounded, color: p.evergreen),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () {},
          style: OutlinedButton.styleFrom(
            foregroundColor: p.evergreen,
            side: BorderSide(color: p.border),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add new address'),
        ),
      ],
    );
  }
}

class _SlotStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const slots = [
      ('Today', '6:00 PM – 7:00 PM', '🌅', true),
      ('Tomorrow', '8:00 AM – 9:00 AM', '🌄', false),
      ('Tomorrow', '4:00 PM – 5:00 PM', '☀️', false),
    ];
    return BlocBuilder<CheckoutCubit, CheckoutState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Pick a delivery slot',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...List.generate(slots.length, (i) {
              final (day, time, emoji, recommended) = slots[i];
              final selected = state.slotIndex == i;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: () => context.read<CheckoutCubit>().setSlot(i),
                  child: Squircle(
                    radius: AppDimensions.radiusCard,
                    color: p.surface,
                    border: Border.all(
                      color: selected ? p.evergreen : p.border,
                      width: selected ? 1.5 : 1,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Text(emoji, style: const TextStyle(fontSize: 28)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(day,
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: p.ink)),
                                    if (recommended) ...[
                                      const SizedBox(width: 6),
                                      Squircle(
                                        radius: AppDimensions.radiusPill,
                                        color: p.freshGreen,
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 2),
                                          child: Text('Recommended',
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w700)),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Text(time,
                                    style:
                                        TextStyle(color: p.inkSoft, fontSize: 13)),
                              ],
                            ),
                          ),
                          if (selected) Icon(Icons.check_circle_rounded, color: p.evergreen),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _PaymentStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const methods = [
      (PaymentMethod.upi, 'UPI', 'Pay with any UPI app', Icons.qr_code_rounded),
      (PaymentMethod.card, 'Card', 'Debit / credit card', Icons.credit_card_rounded),
      (PaymentMethod.cod, 'Cash on Delivery', 'Pay rider on arrival', Icons.payments_rounded),
    ];
    return BlocBuilder<CheckoutCubit, CheckoutState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Payment method',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...methods.map((m) {
              final selected = state.payment == m.$1;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onTap: () => context.read<CheckoutCubit>().setPayment(m.$1),
                  child: Squircle(
                    radius: AppDimensions.radiusCard,
                    color: p.surface,
                    border: Border.all(
                      color: selected ? p.evergreen : p.border,
                      width: selected ? 1.5 : 1,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: p.surfaceAlt,
                            child: Icon(m.$4, color: p.evergreen),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.$2,
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700, color: p.ink)),
                                Text(m.$3,
                                    style:
                                        TextStyle(color: p.inkSoft, fontSize: 12)),
                              ],
                            ),
                          ),
                          Icon(
                            selected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: selected ? p.evergreen : p.inkMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _ReviewStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, cart) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Review your order',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Squircle(
              radius: AppDimensions.radiusCard,
              color: p.surface,
              border: Border.all(color: p.border),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    ...cart.items.take(4).map((i) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Text(i.product.emoji,
                                  style: const TextStyle(fontSize: 22)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text('${i.product.name} × ${i.quantity}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: p.ink, fontSize: 13)),
                              ),
                              Text(inr(i.lineTotal),
                                  style: TextStyle(
                                      color: p.terracotta,
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        )),
                    if (cart.items.length > 4)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('+ ${cart.items.length - 4} more',
                            style: TextStyle(color: p.inkSoft, fontSize: 12)),
                      ),
                    Divider(color: p.border, height: 24),
                    Row(
                      children: [
                        Text('Total',
                            style: TextStyle(
                                color: p.ink, fontWeight: FontWeight.w700)),
                        const Spacer(),
                        Text(inr(cart.total),
                            style: AppTypography.price(p.terracotta, size: 20)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.state});
  final CheckoutState state;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isLast = state.step == CheckoutStep.review;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.border, width: 0.6)),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, MediaQuery.paddingOf(context).bottom + 12),
      child: Row(
        children: [
          if (state.step != CheckoutStep.address)
            Expanded(
              child: EmberButton(
                label: 'Back',
                variant: EmberButtonVariant.ghost,
                onPressed: () => context.read<CheckoutCubit>().setStep(
                      CheckoutStep.values[state.step.index - 1],
                    ),
              ),
            ),
          if (state.step != CheckoutStep.address) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: EmberButton(
              label: isLast ? 'Place Order' : 'Continue',
              loading: state.processing,
              onPressed: state.processing
                  ? null
                  : () async {
                      if (isLast) {
                        await context.read<CheckoutCubit>().placeOrder();
                        if (!context.mounted) return;
                        context.read<CartCubit>().empty();
                        context.go('/tracking');
                      } else {
                        context.read<CheckoutCubit>().setStep(
                              CheckoutStep.values[state.step.index + 1],
                            );
                      }
                    },
            ),
          ),
        ],
      ),
    );
  }
}
