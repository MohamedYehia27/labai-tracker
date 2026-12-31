import 'package:flutter/material.dart';

import '../app/services.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../screens/cart_screen.dart';
import '../theme/app_colors.dart';

/// The basket icon with the number of devices in it (F10). Students only:
/// staff never book, so they never see it. Use on the teal header.
class CartButton extends StatelessWidget {
  const CartButton({super.key, required this.user, this.onDark = true});

  final AppUser user;

  /// True on the teal header, false on a light background.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    if (user.isStaff) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: Services.cart,
      builder: (context, _) {
        final count = Services.cart.count;
        return Material(
          color: onDark ? AppColors.tealDark : AppColors.tint,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => CartScreen(user: user))),
            child: Tooltip(
              message: context.l10n.cartTooltip(count),
              child: SizedBox.square(
                dimension: 48,
                child: Center(
                  child: Badge(
                    isLabelVisible: count > 0,
                    label: Text('$count', key: const Key('cart-count')),
                    child: Icon(Icons.shopping_basket_outlined,
                        color: onDark ? Colors.white : AppColors.ink),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
