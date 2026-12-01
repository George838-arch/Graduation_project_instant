import 'package:flutter/material.dart';

enum OrderStatus { pending, confirmed, shipped, delivered, cancelled }

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.pending:
        return const Color(0xFFFBBF24);
      case OrderStatus.confirmed:
        return const Color(0xFF60A5FA);
      case OrderStatus.shipped:
        return const Color(0xFFFFA94D);
      case OrderStatus.delivered:
        return const Color(0xFF4ADE80);
      case OrderStatus.cancelled:
        return const Color(0xFFFF6B6B);
    }
  }

  /// 0..3 for the delivery timeline; -1 when cancelled.
  int get timelineStep {
    switch (this) {
      case OrderStatus.pending:
        return 0;
      case OrderStatus.confirmed:
        return 1;
      case OrderStatus.shipped:
        return 2;
      case OrderStatus.delivered:
        return 3;
      case OrderStatus.cancelled:
        return -1;
    }
  }
}

class OrderLine {
  const OrderLine({
    required this.name,
    required this.size,
    required this.quantity,
    required this.price,
  });

  final String name;
  final String size;
  final int quantity;
  final double price;

  double get total => price * quantity;
}

class Order {
  const Order({
    required this.id,
    required this.placedOn,
    required this.status,
    required this.lines,
    required this.delivery,
    required this.address,
    required this.payment,
    this.fulfilment = 'Delivery',
    this.branch,
  });

  final String id;
  final String placedOn;
  final OrderStatus status;
  final List<OrderLine> lines;
  final double delivery;
  final String address;
  final String payment;
  final String fulfilment;
  final String? branch;

  double get subtotal =>
      lines.fold<double>(0, (double sum, OrderLine line) => sum + line.total);

  double get total => subtotal + delivery;

  int get itemCount =>
      lines.fold<int>(0, (int sum, OrderLine line) => sum + line.quantity);
}

const List<Order> kOrders = <Order>[
  Order(
    id: 'CRK-1042',
    placedOn: '24 Nov 2026',
    status: OrderStatus.pending,
    delivery: 60,
    address: '12 El Nil St, Zamalek, Cairo',
    payment: 'Cash on Delivery',
    lines: <OrderLine>[
      OrderLine(name: 'Heavy Fleece Hoodie', size: 'M', quantity: 1, price: 1250),
      OrderLine(name: 'Crewneck Sweatshirt', size: 'L', quantity: 1, price: 850),
    ],
  ),
  Order(
    id: 'CRK-1039',
    placedOn: '21 Nov 2026',
    status: OrderStatus.confirmed,
    delivery: 0,
    address: '12 El Nil St, Zamalek, Cairo',
    payment: 'Cash on Delivery',
    lines: <OrderLine>[
      OrderLine(name: 'Puffer Bomber Jacket', size: 'L', quantity: 1, price: 2350),
    ],
  ),
  Order(
    id: 'CRK-1034',
    placedOn: '17 Nov 2026',
    status: OrderStatus.shipped,
    delivery: 60,
    address: '8 Road 218, Degla, Maadi, Cairo',
    payment: 'Cash on Delivery',
    lines: <OrderLine>[
      OrderLine(name: 'Wide-Leg Trousers', size: 'M', quantity: 1, price: 980),
      OrderLine(name: 'Ribbed Summer Top', size: 'S', quantity: 2, price: 380),
    ],
  ),
  Order(
    id: 'CRK-1028',
    placedOn: '09 Nov 2026',
    status: OrderStatus.delivered,
    delivery: 0,
    address: '12 El Nil St, Zamalek, Cairo',
    payment: 'Cash on Delivery',
    lines: <OrderLine>[
      OrderLine(name: 'Linen Summer Shirt', size: 'M', quantity: 1, price: 780),
      OrderLine(name: 'Relaxed Chino Pants', size: 'L', quantity: 1, price: 920),
    ],
  ),
  Order(
    id: 'CRK-1021',
    placedOn: '02 Nov 2026',
    status: OrderStatus.cancelled,
    delivery: 60,
    address: '8 Road 218, Degla, Maadi, Cairo',
    payment: 'Cash on Delivery',
    lines: <OrderLine>[
      OrderLine(name: 'Mini Fleece Hoodie', size: 'M', quantity: 1, price: 650),
    ],
  ),
];

Order? orderById(String? id) {
  final String key = (id ?? '').trim();
  if (key.isEmpty) {
    return null;
  }
  for (final Order order in kOrders) {
    if (order.id == key) {
      return order;
    }
  }
  return null;
}
