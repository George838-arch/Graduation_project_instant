import '../../catalog/data/mock_data.dart';

/// In-memory cart used by the UI-only build.
class CartLine {
  CartLine({
    required this.product,
    required this.size,
    this.quantity = 1,
    this.colorway = 'Washed Onyx',
    this.stockNote = 'In stock · Zamalek flagship',
  });

  final Product product;
  final String size;
  final String colorway;
  final String stockNote;
  int quantity;

  double get total => product.price * quantity;
}

const double kDeliveryFee = 60;
const double kFreeDeliveryThreshold = 2000;
const int kMaxQuantityPerLine = 9;
const double kEstimatedVatRate = 0.14;
const String kReservationWindow = '15:00';

class CartCoupon {
  const CartCoupon({
    required this.code,
    required this.label,
    required this.percent,
  });

  final String code;
  final String label;
  final int percent;
}

const CartCoupon kCartCoupon = CartCoupon(
  code: 'CROCKY15',
  label: 'VIP curator privilege',
  percent: 15,
);

enum CartFulfilment { express, boutique }

extension CartFulfilmentX on CartFulfilment {
  String get label {
    switch (this) {
      case CartFulfilment.express:
        return 'Express courier';
      case CartFulfilment.boutique:
        return 'Flagship boutique';
    }
  }

  String get detail {
    switch (this) {
      case CartFulfilment.express:
        return 'Cairo doorstep · 24h';
      case CartFulfilment.boutique:
        return 'Zamalek · ready in 2h';
    }
  }

  String get priceLabel {
    switch (this) {
      case CartFulfilment.express:
        return 'FREE';
      case CartFulfilment.boutique:
        return 'Pickup';
    }
  }
}

Product _product(String id) => productById(id) ?? kProducts.first;

/// Fresh copy so each screen owns its own editable cart state.
List<CartLine> mockCartLines() => <CartLine>[
      CartLine(
        product: _product('m-hoodie-01'),
        size: 'M',
        colorway: 'Washed Onyx',
      ),
      CartLine(
        product: _product('w-jacket-01'),
        size: 'L',
        colorway: 'Atelier Noir',
        stockNote: 'Only 2 left in atelier vault',
      ),
    ];

double cartSubtotal(List<CartLine> lines) {
  return lines.fold<double>(0, (double sum, CartLine line) => sum + line.total);
}

double cartDiscount(List<CartLine> lines, {bool couponApplied = false}) {
  if (!couponApplied) {
    return 0;
  }
  return cartSubtotal(lines) * kCartCoupon.percent / 100;
}

double deliveryFeeFor(double subtotal) {
  if (subtotal <= 0 || subtotal >= kFreeDeliveryThreshold) {
    return 0;
  }
  return kDeliveryFee;
}

int cartItemCount(List<CartLine> lines) {
  return lines.fold<int>(0, (int sum, CartLine line) => sum + line.quantity);
}
