/// Mock catalog for the UI-only build.
///
/// Nothing here is fetched: every product, price and stock flag is local.
enum Gender { men, women, kids }

extension GenderX on Gender {
  String get label {
    switch (this) {
      case Gender.men:
        return 'Men';
      case Gender.women:
        return 'Women';
      case Gender.kids:
        return 'Kids';
    }
  }

  String get key => name;

  static Gender fromKey(String? key) {
    for (final Gender gender in Gender.values) {
      if (gender.name == key) {
        return gender;
      }
    }
    return Gender.men;
  }
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.gender,
    required this.season,
    required this.category,
    required this.price,
    this.oldPrice,
    this.rating = 4.5,
    this.reviews = 0,
    this.sizes = const <String>['S', 'M', 'L', 'XL'],
    this.outOfStockSizes = const <String>[],
    this.badge,
    required this.description,
  });

  final String id;
  final String name;
  final Gender gender;
  final String season;
  final String category;
  final double price;
  final double? oldPrice;
  final double rating;
  final int reviews;
  final List<String> sizes;
  final List<String> outOfStockSizes;
  final String? badge;
  final String description;

  bool get onSale => oldPrice != null && oldPrice! > price;

  bool isAvailable(String size) => !outOfStockSizes.contains(size);
}

/// Summer/Winter sub-categories, identical for Men, Women and Kids.
const Map<String, List<String>> kSeasonCategories = <String, List<String>>{
  'Summer': <String>['T-Shirts', 'Shirts', 'Pants'],
  'Winter': <String>['Hoodies', 'Pants', 'Jackets', 'Sweatshirts'],
};

const List<String> kSeasons = <String>['Summer', 'Winter'];

const List<String> kSizes = <String>['S', 'M', 'L', 'XL'];

List<String> categoriesFor(String season) =>
    kSeasonCategories[season] ?? const <String>[];

const List<Product> kProducts = <Product>[
  Product(
    id: 'm-tee-01',
    name: 'Oversized Cotton Tee',
    gender: Gender.men,
    season: 'Summer',
    category: 'T-Shirts',
    price: 450,
    oldPrice: 550,
    rating: 4.6,
    reviews: 214,
    outOfStockSizes: <String>['S'],
    badge: '-18%',
    description:
        'Heavyweight combed cotton with a boxy drop-shoulder cut. Pre-shrunk and garment washed for an everyday soft hand feel.',
  ),
  Product(
    id: 'm-shirt-01',
    name: 'Linen Summer Shirt',
    gender: Gender.men,
    season: 'Summer',
    category: 'Shirts',
    price: 780,
    rating: 4.4,
    reviews: 96,
    outOfStockSizes: <String>['XL'],
    description:
        'Breathable linen blend with a relaxed camp collar. Cut for hot Cairo afternoons and easy layering at night.',
  ),
  Product(
    id: 'm-pants-01',
    name: 'Relaxed Chino Pants',
    gender: Gender.men,
    season: 'Summer',
    category: 'Pants',
    price: 920,
    rating: 4.3,
    reviews: 71,
    description:
        'Mid-rise chinos in stretch twill. Tapered leg, clean front pockets and a hidden coin pocket.',
  ),
  Product(
    id: 'm-hoodie-01',
    name: 'Heavy Fleece Hoodie',
    gender: Gender.men,
    season: 'Winter',
    category: 'Hoodies',
    price: 1250,
    oldPrice: 1450,
    rating: 4.8,
    reviews: 388,
    outOfStockSizes: <String>['S', 'XL'],
    badge: 'Best seller',
    description:
        '450 GSM brushed-back fleece with a double-layer hood. Ribbed cuffs keep the shape after repeat washes.',
  ),
  Product(
    id: 'm-pants-02',
    name: 'Cargo Utility Pants',
    gender: Gender.men,
    season: 'Winter',
    category: 'Pants',
    price: 1100,
    rating: 4.5,
    reviews: 142,
    description:
        'Six-pocket cargo in durable cotton ripstop. Adjustable ankle tabs and a reinforced seat.',
  ),
  Product(
    id: 'm-jacket-01',
    name: 'Puffer Bomber Jacket',
    gender: Gender.men,
    season: 'Winter',
    category: 'Jackets',
    price: 2350,
    oldPrice: 2600,
    rating: 4.7,
    reviews: 57,
    outOfStockSizes: <String>['S'],
    badge: 'New',
    description:
        'Lightweight puffer with a matte shell and recycled fill. Stand collar, ribbed hem and zip side pockets.',
  ),
  Product(
    id: 'm-sweat-01',
    name: 'Crewneck Sweatshirt',
    gender: Gender.men,
    season: 'Winter',
    category: 'Sweatshirts',
    price: 850,
    rating: 4.4,
    reviews: 119,
    description:
        'Classic loopback crewneck with a soft brushed interior and a slightly boxy body.',
  ),
  Product(
    id: 'w-top-01',
    name: 'Ribbed Summer Top',
    gender: Gender.women,
    season: 'Summer',
    category: 'T-Shirts',
    price: 380,
    rating: 4.3,
    reviews: 64,
    outOfStockSizes: <String>['L'],
    description:
        'Stretch rib knit with a square neckline. Designed to hold its shape all day.',
  ),
  Product(
    id: 'w-shirt-01',
    name: 'Poplin Oversized Shirt',
    gender: Gender.women,
    season: 'Summer',
    category: 'Shirts',
    price: 690,
    rating: 4.5,
    reviews: 88,
    badge: 'Trending',
    description:
        'Crisp cotton poplin in a relaxed, longline silhouette. Wear it open over a tank or buttoned up.',
  ),
  Product(
    id: 'w-pants-01',
    name: 'Wide-Leg Trousers',
    gender: Gender.women,
    season: 'Summer',
    category: 'Pants',
    price: 980,
    rating: 4.6,
    reviews: 103,
    description:
        'Fluid wide-leg trousers with a high waist and deep side pockets. Fully lined.',
  ),
  Product(
    id: 'w-hoodie-01',
    name: 'Cropped Zip Hoodie',
    gender: Gender.women,
    season: 'Winter',
    category: 'Hoodies',
    price: 1150,
    oldPrice: 1350,
    rating: 4.7,
    reviews: 176,
    badge: '-15%',
    description:
        'Cropped fleece hoodie with a two-way zip and a soft lined hood. Sits at the natural waist.',
  ),
  Product(
    id: 'w-pants-02',
    name: 'Fleece Jogger Pants',
    gender: Gender.women,
    season: 'Winter',
    category: 'Pants',
    price: 890,
    rating: 4.2,
    reviews: 45,
    outOfStockSizes: <String>['S', 'XL'],
    description:
        'Tapered joggers in brushed fleece with a drawcord waist and zip back pocket.',
  ),
  Product(
    id: 'w-jacket-01',
    name: 'Quilted Long Jacket',
    gender: Gender.women,
    season: 'Winter',
    category: 'Jackets',
    price: 2450,
    oldPrice: 2750,
    rating: 4.8,
    reviews: 39,
    outOfStockSizes: <String>['S'],
    description:
        'Longline quilted coat with a high collar and concealed snap placket. Warm without the bulk.',
  ),
  Product(
    id: 'w-sweat-01',
    name: 'Soft Knit Sweatshirt',
    gender: Gender.women,
    season: 'Winter',
    category: 'Sweatshirts',
    price: 790,
    rating: 4.3,
    reviews: 92,
    description:
        'Brushed knit sweatshirt with dropped shoulders and a stepped hem.',
  ),
  Product(
    id: 'k-tee-01',
    name: 'Graphic Cotton Tee',
    gender: Gender.kids,
    season: 'Summer',
    category: 'T-Shirts',
    price: 250,
    rating: 4.5,
    reviews: 121,
    badge: '2 for 399',
    description:
        'Soft cotton jersey with a water-based print that stays soft wash after wash.',
  ),
  Product(
    id: 'k-shirt-01',
    name: 'Denim Summer Shirt',
    gender: Gender.kids,
    season: 'Summer',
    category: 'Shirts',
    price: 420,
    rating: 4.1,
    reviews: 33,
    outOfStockSizes: <String>['M'],
    description:
        'Lightweight chambray shirt with snap buttons, easy for little hands.',
  ),
  Product(
    id: 'k-pants-01',
    name: 'Everyday Jogger Pants',
    gender: Gender.kids,
    season: 'Summer',
    category: 'Pants',
    price: 350,
    rating: 4.4,
    reviews: 58,
    description:
        'Stretch jersey joggers with an elastic waist and reinforced knees.',
  ),
  Product(
    id: 'k-hoodie-01',
    name: 'Mini Fleece Hoodie',
    gender: Gender.kids,
    season: 'Winter',
    category: 'Hoodies',
    price: 650,
    oldPrice: 750,
    rating: 4.6,
    reviews: 74,
    badge: '-13%',
    description:
        'Cosy fleece hoodie with a kangaroo pocket and a soft jersey-lined hood.',
  ),
  Product(
    id: 'k-pants-02',
    name: 'Warm Cargo Pants',
    gender: Gender.kids,
    season: 'Winter',
    category: 'Pants',
    price: 590,
    rating: 4.2,
    reviews: 28,
    description:
        'Brushed twill cargos with an adjustable waist and roomy pockets.',
  ),
  Product(
    id: 'k-jacket-01',
    name: 'Padded Winter Jacket',
    gender: Gender.kids,
    season: 'Winter',
    category: 'Jackets',
    price: 1350,
    rating: 4.7,
    reviews: 41,
    outOfStockSizes: <String>['L'],
    description:
        'Water-resistant padded jacket with a fleece-lined collar and reflective trim.',
  ),
  Product(
    id: 'k-sweat-01',
    name: 'Kids Sweatshirt',
    gender: Gender.kids,
    season: 'Winter',
    category: 'Sweatshirts',
    price: 480,
    rating: 4.4,
    reviews: 37,
    description:
        'Soft cotton sweatshirt with ribbed trims and a playful chest patch.',
  ),
];

Product? productById(String? id) {
  final String key = (id ?? '').trim();
  if (key.isEmpty) {
    return null;
  }
  for (final Product product in kProducts) {
    if (product.id == key) {
      return product;
    }
  }
  return null;
}

List<Product> productsFor({
  Gender? gender,
  String? season,
  String? category,
}) {
  return kProducts.where((Product product) {
    if (gender != null && product.gender != gender) {
      return false;
    }
    if (season != null && product.season != season) {
      return false;
    }
    if (category != null && product.category != category) {
      return false;
    }
    return true;
  }).toList();
}
