enum Fulfilment { delivery, pickup }

extension FulfilmentX on Fulfilment {
  String get label {
    switch (this) {
      case Fulfilment.delivery:
        return 'Delivery';
      case Fulfilment.pickup:
        return 'Branch pickup';
    }
  }
}

const List<String> kPickupBranches = <String>[
  'Crocky Zamalek — 12 El Nil St',
  'Crocky New Cairo — 90th North St',
  'Crocky Mohandessin — 4 Gameat El Dowal',
  'Crocky Smouha — Victor Emanuel Sq',
];

const String kPaymentMethod = 'Cash on Delivery';
const String kDeliveryEstimate = '2 – 4 working days';
const String kPickupEstimate = 'Ready for pickup in 2 hours';
