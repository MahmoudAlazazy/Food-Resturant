'use strict';

const config = require('../config');
const locations = require('./locations');

/** Resolves a governorate and center by name so the seed can never drift. */
function place(governorateName, centerName) {
  const governorate = locations.governorates.find((row) => row.nameAr === governorateName);
  if (!governorate) throw new Error(`Unknown governorate ${governorateName}`);
  const center = locations.centers.find(
    (row) => row.governorateId === governorate.id && row.nameAr === centerName,
  );
  if (!center) throw new Error(`Unknown center ${centerName} in ${governorateName}`);
  return { governorateId: governorate.id, centerId: center.id };
}

/**
 * Deterministic generated data. The same seed always produces the same rows,
 * so running the seed twice never duplicates anything.
 */

const categories = [
  { id: 'cat-burger', name: 'Burger', icon: 'burger' },
  { id: 'cat-pizza', name: 'Pizza', icon: 'pizza' },
  { id: 'cat-noodles', name: 'Noodles', icon: 'noodles' },
  { id: 'cat-salads', name: 'Salads', icon: 'salads' },
];

const cuisineOf = {
  'pizza-31': 'Pizza',
  'maison-grill': 'Grill',
  'kasbah-kitchen': 'Egyptian',
  'dar-pasta': 'Pasta',
  'le-patio': 'Burgers',
  'shawarma-house': 'Shawarma',
  'salad-bar': 'Salads',
  'noodle-corner': 'Pasta',
};

const restaurantSeed = [
  { id: 'pizza-31', name: 'Pizza 31', address: 'El Bahr Street, Mansoura', rating: 4.8, ratingCount: 2300, deliveryFeeEgp: 200, deliveryMinutes: 30, ...place('الدقهلية', 'المنصورة') },
  { id: 'maison-grill', name: 'Maison Grill', address: 'Road 9, Maadi, Cairo', rating: 4.7, ratingCount: 1600, deliveryFeeEgp: 250, deliveryMinutes: 35, ...place('القاهرة', 'قسم المعادي') },
  { id: 'kasbah-kitchen', name: 'Kasbah Kitchen', address: 'Borg El Arab Road, Alexandria', rating: 4.6, ratingCount: 980, deliveryFeeEgp: 180, deliveryMinutes: 40, ...place('الإسكندرية', 'برج العرب') },
  { id: 'dar-pasta', name: 'Dar Pasta', address: 'Gameat El Dewal Street, Zagazig', rating: 4.5, ratingCount: 720, deliveryFeeEgp: 300, deliveryMinutes: 45, ...place('الشرقية', 'الزقازيق') },
  { id: 'le-patio', name: 'Le Patio', address: 'Sheraton Road, Hurghada', rating: 4.9, ratingCount: 3100, deliveryFeeEgp: 350, deliveryMinutes: 50, ...place('البحر الأحمر', 'قسم أول الغردقة') },
  { id: 'shawarma-house', name: 'Shawarma House', address: 'El Walidia Street, Assiut', rating: 4.4, ratingCount: 540, deliveryFeeEgp: 150, deliveryMinutes: 25, ...place('أسيوط', 'أسيوط') },
  { id: 'salad-bar', name: 'Salad Bar', address: 'El Mahatta Street, Sohag', rating: 4.3, ratingCount: 410, deliveryFeeEgp: 200, deliveryMinutes: 30, ...place('سوهاج', 'سوهاج') },
  { id: 'noodle-corner', name: 'Noodle Corner', address: '15th Street, Sohag', rating: 4.2, ratingCount: 260, deliveryFeeEgp: 250, deliveryMinutes: 35, ...place('سوهاج', 'قسم أول سوهاج') },
];

const dishSeed = [
  { id: 'margherita', restaurantId: 'pizza-31', name: 'Margherita', categoryId: 'cat-pizza', priceEgp: 640, oldPriceEgp: 800, rating: 4.7, ratingCount: 1200 },
  { id: 'mushroom-pizza', restaurantId: 'pizza-31', name: 'Mushroom pizza', categoryId: 'cat-pizza', priceEgp: 850, oldPriceEgp: null, rating: 4.6, ratingCount: 640 },
  { id: 'pizza-31-special', restaurantId: 'pizza-31', name: 'Pizza 31 special', categoryId: 'cat-pizza', priceEgp: 990, oldPriceEgp: null, rating: 4.8, ratingCount: 2100 },
  { id: 'grilled-chicken', restaurantId: 'maison-grill', name: 'Grilled Chicken', categoryId: 'cat-burger', priceEgp: 1350, oldPriceEgp: null, rating: 4.7, ratingCount: 1600 },
  { id: 'mixed-grill', restaurantId: 'maison-grill', name: 'Mixed grill', categoryId: 'cat-burger', priceEgp: 1890, oldPriceEgp: 2100, rating: 4.8, ratingCount: 870 },
  { id: 'chicken-shawarma', restaurantId: 'shawarma-house', name: 'Chicken Shawarma', categoryId: 'cat-burger', priceEgp: 820, oldPriceEgp: null, rating: 4.8, ratingCount: 820 },
  { id: 'beef-shawarma', restaurantId: 'shawarma-house', name: 'Beef Shawarma', categoryId: 'cat-burger', priceEgp: 920, oldPriceEgp: null, rating: 4.6, ratingCount: 430 },
  { id: 'couscous', restaurantId: 'kasbah-kitchen', name: 'Couscous', categoryId: 'cat-noodles', priceEgp: 1100, oldPriceEgp: null, rating: 4.7, ratingCount: 690 },
  { id: 'chakhchoukha', restaurantId: 'kasbah-kitchen', name: 'Chakhchoukha', categoryId: 'cat-noodles', priceEgp: 980, oldPriceEgp: null, rating: 4.5, ratingCount: 320 },
  { id: 'carbonara', restaurantId: 'dar-pasta', name: 'Carbonara', categoryId: 'cat-noodles', priceEgp: 1250, oldPriceEgp: null, rating: 4.6, ratingCount: 540 },
  { id: 'arrabbiata', restaurantId: 'dar-pasta', name: 'Arrabbiata', categoryId: 'cat-noodles', priceEgp: 1050, oldPriceEgp: 1200, rating: 4.4, ratingCount: 380 },
  { id: 'caesar-salad', restaurantId: 'salad-bar', name: 'Caesar salad', categoryId: 'cat-salads', priceEgp: 720, oldPriceEgp: null, rating: 4.3, ratingCount: 260 },
  { id: 'greek-salad', restaurantId: 'salad-bar', name: 'Greek salad', categoryId: 'cat-salads', priceEgp: 680, oldPriceEgp: null, rating: 4.2, ratingCount: 180 },
  { id: 'patio-burger', restaurantId: 'le-patio', name: 'Patio burger', categoryId: 'cat-burger', priceEgp: 1450, oldPriceEgp: null, rating: 4.9, ratingCount: 1400 },
  { id: 'patio-pasta', restaurantId: 'le-patio', name: 'Patio pasta', categoryId: 'cat-noodles', priceEgp: 1320, oldPriceEgp: null, rating: 4.8, ratingCount: 910 },
  { id: 'noodles-bowl', restaurantId: 'noodle-corner', name: 'Noodles bowl', categoryId: 'cat-noodles', priceEgp: 890, oldPriceEgp: null, rating: 4.2, ratingCount: 150 },
  { id: 'garlic-bread', restaurantId: 'pizza-31', name: 'Garlic bread', categoryId: 'cat-pizza', priceEgp: 320, oldPriceEgp: null, rating: 4.5, ratingCount: 300 },
  { id: 'tikka-pizza', restaurantId: 'pizza-31', name: 'Tikka pizza', categoryId: 'cat-pizza', priceEgp: 1050, oldPriceEgp: null, rating: 4.6, ratingCount: 520 },
];

const dishes = dishSeed.map((dish) => ({
  ...dish,
  description: `${dish.name} from ${restaurantSeed.find((r) => r.id === dish.restaurantId).name}.`,
  image: `${config.publicBaseUrl}/images/dishes/${dish.id}.jpg`,
  sizes: [
    { label: 'Small', extraEgp: 0 },
    { label: 'Regular', extraEgp: 200 },
    { label: 'Large', extraEgp: 400 },
  ],
}));

const restaurants = restaurantSeed.map((restaurant) => ({
  ...restaurant,
  cuisine: cuisineOf[restaurant.id] ?? 'Egyptian',
  image: `${config.publicBaseUrl}/images/restaurants/${restaurant.id}.jpg`,
  isOpen: true,
  deliveryTimeLabel: `${restaurant.deliveryMinutes} min`,
  dishIds: dishes.filter((dish) => dish.restaurantId === restaurant.id).map((dish) => dish.id),
}));

const offers = [
  { id: 'offer-1', title: '20% off pizza', subtitle: 'On all pizzas this week', dishId: 'margherita', discountPercent: 20 },
  { id: 'offer-2', title: 'Free garlic bread', subtitle: 'On orders above 2000 EGP', dishId: 'garlic-bread', discountPercent: 0 },
  { id: 'offer-3', title: '15% off grills', subtitle: 'Every evening after 7pm', dishId: 'grilled-chicken', discountPercent: 15 },
  { id: 'offer-4', title: 'Combo for two', subtitle: 'Two mains, one dessert', dishId: 'patio-burger', discountPercent: 10 },
  { id: 'offer-5', title: 'Salad week', subtitle: 'Fresh bowls from 600 EGP', dishId: 'caesar-salad', discountPercent: 12 },
].map((offer) => ({ ...offer, image: `${config.publicBaseUrl}/images/offers/${offer.id}.jpg` }));

const profile = {
  id: 'user-1',
  name: 'Ahmed Mostafa',
  email: 'amine@madar.food',
  phone: '+20 100 123 4567',
  city: 'Cairo',
  avatar: `${config.publicBaseUrl}/images/users/amine.jpg`,
};

const addresses = [
  {
    id: 'home',
    userId: 'user-1',
    label: 'Home',
    line: '24 El Nil Street, Mohandessin',
    city: 'Cairo',
    details: 'Building 4, 3rd floor, apt 7',
    notes: '',
    lat: 30.0561,
    lng: 31.2007,
    isDefault: true,
  },
  {
    id: 'work',
    userId: 'user-1',
    label: 'Work',
    line: '5 Tahrir Square, Downtown',
    city: 'Cairo',
    details: '2nd floor, reception',
    notes: 'Call when you arrive',
    lat: 30.0444,
    lng: 31.2357,
    isDefault: false,
  },
];

const paymentMethods = [
  { id: 'card-1', userId: 'user-1', brand: 'Visa', last4: '4242', isDefault: true },
  { id: 'cash', userId: 'user-1', brand: 'Cash on delivery', last4: '', isDefault: false },
];

const orders = [
  {
    id: 'order-1832',
    userId: 'user-1',
    restaurantId: 'pizza-31',
    status: 'delivered',
    placedAt: '2026-12-14T19:24:00Z',
    items: [{ dishId: 'margherita', name: 'Margherita', size: 'Small', quantity: 1, unitPriceEgp: 640 }],
  },
  {
    id: 'order-1817',
    userId: 'user-1',
    restaurantId: 'maison-grill',
    status: 'delivered',
    placedAt: '2026-12-12T20:05:00Z',
    items: [{ dishId: 'grilled-chicken', name: 'Grilled Chicken', size: 'Regular', quantity: 1, unitPriceEgp: 1350 }],
  },
  {
    id: 'order-1802',
    userId: 'user-1',
    restaurantId: 'shawarma-house',
    status: 'delivered',
    placedAt: '2026-12-10T13:40:00Z',
    items: [{ dishId: 'chicken-shawarma', name: 'Chicken Shawarma', size: 'Classic', quantity: 1, unitPriceEgp: 820 }],
  },
];

// The cart the reference design shows. Only what the shopper picked is stored:
// names and prices always come from the catalog when the cart is read.
// One kitchen per basket: the demo cart holds three dishes from Pizza 31.
const cart = [
  { dishId: 'margherita', size: 'Small', variant: 'Classic', quantity: 1 },
  { dishId: 'mushroom-pizza', size: 'Small', variant: 'Classic', quantity: 1 },
  { dishId: 'garlic-bread', size: '', variant: 'Classic', quantity: 1 },
];

module.exports = {
  categories,
  restaurants,
  dishes,
  offers,
  profile,
  addresses,
  paymentMethods,
  orders,
  cart,
};
