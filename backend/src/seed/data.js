'use strict';

const config = require('../config');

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

const restaurantSeed = [
  { id: 'pizza-31', name: 'Pizza 31', address: 'Place Audin, Algiers', rating: 4.8, ratingCount: 2300, deliveryFeeDzd: 200, deliveryMinutes: 30 },
  { id: 'maison-grill', name: 'Maison Grill', address: 'Rue Didouche, Algiers', rating: 4.7, ratingCount: 1600, deliveryFeeDzd: 250, deliveryMinutes: 35 },
  { id: 'kasbah-kitchen', name: 'Kasbah Kitchen', address: 'Casbah, Algiers', rating: 4.6, ratingCount: 980, deliveryFeeDzd: 180, deliveryMinutes: 40 },
  { id: 'dar-pasta', name: 'Dar Pasta', address: 'Hydra, Algiers', rating: 4.5, ratingCount: 720, deliveryFeeDzd: 300, deliveryMinutes: 45 },
  { id: 'le-patio', name: 'Le Patio', address: 'El Biar, Algiers', rating: 4.9, ratingCount: 3100, deliveryFeeDzd: 350, deliveryMinutes: 50 },
  { id: 'shawarma-house', name: 'Shawarma House', address: 'Bab Ezzouar, Algiers', rating: 4.4, ratingCount: 540, deliveryFeeDzd: 150, deliveryMinutes: 25 },
  { id: 'salad-bar', name: 'Salad Bar', address: 'Kouba, Algiers', rating: 4.3, ratingCount: 410, deliveryFeeDzd: 200, deliveryMinutes: 30 },
  { id: 'noodle-corner', name: 'Noodle Corner Algiers', address: 'Gardeel, Algiers', rating: 4.2, ratingCount: 260, deliveryFeeDzd: 250, deliveryMinutes: 35 },
];

const dishSeed = [
  { id: 'margherita', restaurantId: 'pizza-31', name: 'Margherita', categoryId: 'cat-pizza', priceDzd: 640, oldPriceDzd: 800, rating: 4.7, ratingCount: 1200 },
  { id: 'mushroom-pizza', restaurantId: 'pizza-31', name: 'Mushroom pizza', categoryId: 'cat-pizza', priceDzd: 850, oldPriceDzd: null, rating: 4.6, ratingCount: 640 },
  { id: 'pizza-31-special', restaurantId: 'pizza-31', name: 'Pizza 31 special', categoryId: 'cat-pizza', priceDzd: 990, oldPriceDzd: null, rating: 4.8, ratingCount: 2100 },
  { id: 'grilled-chicken', restaurantId: 'maison-grill', name: 'Grilled Chicken', categoryId: 'cat-burger', priceDzd: 1350, oldPriceDzd: null, rating: 4.7, ratingCount: 1600 },
  { id: 'mixed-grill', restaurantId: 'maison-grill', name: 'Mixed grill', categoryId: 'cat-burger', priceDzd: 1890, oldPriceDzd: 2100, rating: 4.8, ratingCount: 870 },
  { id: 'chicken-shawarma', restaurantId: 'shawarma-house', name: 'Chicken Shawarma', categoryId: 'cat-burger', priceDzd: 820, oldPriceDzd: null, rating: 4.8, ratingCount: 820 },
  { id: 'beef-shawarma', restaurantId: 'shawarma-house', name: 'Beef Shawarma', categoryId: 'cat-burger', priceDzd: 920, oldPriceDzd: null, rating: 4.6, ratingCount: 430 },
  { id: 'couscous', restaurantId: 'kasbah-kitchen', name: 'Couscous', categoryId: 'cat-noodles', priceDzd: 1100, oldPriceDzd: null, rating: 4.7, ratingCount: 690 },
  { id: 'chakhchoukha', restaurantId: 'kasbah-kitchen', name: 'Chakhchoukha', categoryId: 'cat-noodles', priceDzd: 980, oldPriceDzd: null, rating: 4.5, ratingCount: 320 },
  { id: 'carbonara', restaurantId: 'dar-pasta', name: 'Carbonara', categoryId: 'cat-noodles', priceDzd: 1250, oldPriceDzd: null, rating: 4.6, ratingCount: 540 },
  { id: 'arrabbiata', restaurantId: 'dar-pasta', name: 'Arrabbiata', categoryId: 'cat-noodles', priceDzd: 1050, oldPriceDzd: 1200, rating: 4.4, ratingCount: 380 },
  { id: 'caesar-salad', restaurantId: 'salad-bar', name: 'Caesar salad', categoryId: 'cat-salads', priceDzd: 720, oldPriceDzd: null, rating: 4.3, ratingCount: 260 },
  { id: 'greek-salad', restaurantId: 'salad-bar', name: 'Greek salad', categoryId: 'cat-salads', priceDzd: 680, oldPriceDzd: null, rating: 4.2, ratingCount: 180 },
  { id: 'patio-burger', restaurantId: 'le-patio', name: 'Patio burger', categoryId: 'cat-burger', priceDzd: 1450, oldPriceDzd: null, rating: 4.9, ratingCount: 1400 },
  { id: 'patio-pasta', restaurantId: 'le-patio', name: 'Patio pasta', categoryId: 'cat-noodles', priceDzd: 1320, oldPriceDzd: null, rating: 4.8, ratingCount: 910 },
  { id: 'noodles-bowl', restaurantId: 'noodle-corner', name: 'Noodles bowl', categoryId: 'cat-noodles', priceDzd: 890, oldPriceDzd: null, rating: 4.2, ratingCount: 150 },
  { id: 'garlic-bread', restaurantId: 'pizza-31', name: 'Garlic bread', categoryId: 'cat-pizza', priceDzd: 320, oldPriceDzd: null, rating: 4.5, ratingCount: 300 },
  { id: 'tikka-pizza', restaurantId: 'pizza-31', name: 'Tikka pizza', categoryId: 'cat-pizza', priceDzd: 1050, oldPriceDzd: null, rating: 4.6, ratingCount: 520 },
];

const dishes = dishSeed.map((dish) => ({
  ...dish,
  description: `${dish.name} from ${restaurantSeed.find((r) => r.id === dish.restaurantId).name}.`,
  image: `${config.publicBaseUrl}/images/dishes/${dish.id}.jpg`,
  sizes: [
    { label: 'Small', extraDzd: 0 },
    { label: 'Regular', extraDzd: 200 },
    { label: 'Large', extraDzd: 400 },
  ],
}));

const restaurants = restaurantSeed.map((restaurant) => ({
  ...restaurant,
  image: `${config.publicBaseUrl}/images/restaurants/${restaurant.id}.jpg`,
  isOpen: true,
  deliveryTimeLabel: `${restaurant.deliveryMinutes} min`,
  dishIds: dishes.filter((dish) => dish.restaurantId === restaurant.id).map((dish) => dish.id),
}));

const offers = [
  { id: 'offer-1', title: '20% off pizza', subtitle: 'On all pizzas this week', dishId: 'margherita', discountPercent: 20 },
  { id: 'offer-2', title: 'Free garlic bread', subtitle: 'On orders above 2000 DZD', dishId: 'garlic-bread', discountPercent: 0 },
  { id: 'offer-3', title: '15% off grills', subtitle: 'Every evening after 7pm', dishId: 'grilled-chicken', discountPercent: 15 },
  { id: 'offer-4', title: 'Combo for two', subtitle: 'Two mains, one dessert', dishId: 'patio-burger', discountPercent: 10 },
  { id: 'offer-5', title: 'Salad week', subtitle: 'Fresh bowls from 600 DZD', dishId: 'caesar-salad', discountPercent: 12 },
].map((offer) => ({ ...offer, image: `${config.publicBaseUrl}/images/offers/${offer.id}.jpg` }));

const profile = {
  id: 'user-1',
  name: 'Amine',
  email: 'amine@madar.food',
  phone: '+213 550 12 34 56',
  city: 'Algiers',
  avatar: `${config.publicBaseUrl}/images/users/amine.jpg`,
};

const addresses = [
  { id: 'home', userId: 'user-1', label: 'Home', line: '12 Rue Didouche Mourad', city: 'Algiers', isDefault: true },
  { id: 'work', userId: 'user-1', label: 'Work', line: '4 Boulevard Mohamed V', city: 'Algiers', isDefault: false },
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
    items: [{ dishId: 'margherita', name: 'Margherita', size: 'Small', quantity: 1, unitPriceDzd: 640 }],
  },
  {
    id: 'order-1817',
    userId: 'user-1',
    restaurantId: 'maison-grill',
    status: 'delivered',
    placedAt: '2026-12-12T20:05:00Z',
    items: [{ dishId: 'grilled-chicken', name: 'Grilled Chicken', size: 'Regular', quantity: 1, unitPriceDzd: 1350 }],
  },
  {
    id: 'order-1802',
    userId: 'user-1',
    restaurantId: 'shawarma-house',
    status: 'delivered',
    placedAt: '2026-12-10T13:40:00Z',
    items: [{ dishId: 'chicken-shawarma', name: 'Chicken Shawarma', size: 'Classic', quantity: 1, unitPriceDzd: 820 }],
  },
];

// The cart the reference design shows. Only what the shopper picked is stored:
// names and prices always come from the catalog when the cart is read.
const cart = [
  { dishId: 'margherita', size: 'Small', variant: 'Classic', quantity: 1 },
  { dishId: 'grilled-chicken', size: 'Regular', variant: 'Spicy', quantity: 1 },
  { dishId: 'chicken-shawarma', size: '', variant: 'Classic', quantity: 1 },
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
