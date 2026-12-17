'use strict';

/**
 * The demo marketplace: four merchants, each with its own account, restaurant,
 * categories and menu. Both the boot seed and the manual re-seed read this
 * file, so the two can never drift apart.
 *
 * Every category carries a food type, and a dish draws its picture from that
 * type alone (see DISH_IMAGES in merchantSeed.service). A dish never borrows
 * another kind's photo: a juice cannot end up with a pizza on its card.
 */
const MERCHANTS = [
  {
    key: 'napoli',
    address: 'شارع الجمهورية، المنصورة',
    governorateName: 'الدقهلية',
    centerName: 'المنصورة',
    cuisine: 'Italian',
    name: 'Trattoria Napoli',
    email: 'trattoria@madar.test',
    cover: 'le-patio.jpg',
    categories: [
      {
        name: 'Pizza',
        type: 'pizza',
        image: 'margherita.jpg',
        dishes: [
          { name: 'Margherita', price: 140, image: 'margherita.jpg', description: 'Tomato sauce, mozzarella and fresh basil.' },
          { name: 'Pepperoni', price: 185, image: 'tikka-pizza.jpg', description: 'Beef pepperoni, mozzarella and oregano.' },
          { name: 'Quattro Formaggi', price: 175, image: 'mushroom-pizza.jpg', description: 'Mozzarella, cheddar, roumy and blue cheese.' },
          { name: 'Chicken Ranch', price: 195, image: 'pizza-31-special.jpg', description: 'Grilled chicken, ranch sauce and sweetcorn.' },
          { name: 'Seafood Linguine', price: 215, image: 'carbonara.jpg', description: 'Linguine with shrimp and white wine sauce.' },
          { name: 'Garlic Bread', price: 65, image: 'garlic-bread.jpg', description: 'Baked bread with garlic butter and parsley.' },
        ],
      },
      {
        name: 'Pasta',
        type: 'pasta',
        image: 'carbonara.jpg',
        dishes: [
          { name: 'Penne Arrabbiata', price: 130, image: 'arrabbiata.jpg', description: 'Penne in spicy tomato sauce with garlic.' },
          { name: 'Fettuccine Alfredo', price: 160, image: 'carbonara.jpg', description: 'Creamy parmesan sauce with butter.' },
          { name: 'Lasagna Bolognese', price: 190, image: 'patio-pasta.jpg', description: 'Layered pasta with beef ragu and bechamel.' },
          { name: 'Ravioli Ricotta', price: 180, image: 'patio-pasta.jpg', description: 'Ravioli stuffed with ricotta in sage butter.' },
        ],
      },
      {
        name: 'Salads',
        type: 'salad',
        image: 'caesar-salad.jpg',
        dishes: [
          { name: 'Caesar Salad', price: 130, image: 'caesar-salad.jpg', description: 'Romaine, parmesan, croutons and caesar dressing.' },
          { name: 'Greek Salad', price: 120, image: 'greek-salad.jpg', description: 'Tomato, cucumber, olives and feta cheese.' },
          { name: 'Tuna Salad', price: 140, image: 'greek-salad.jpg', description: 'Mixed greens, tuna, sweetcorn and lemon.' },
        ],
      },
      {
        name: 'Desserts',
        type: 'dessert',
        image: 'patio-pasta.jpg',
        dishes: [
          { name: 'Tiramisu', price: 115, image: 'patio-pasta.jpg', description: 'Coffee soaked sponge with mascarpone.' },
          { name: 'Panna Cotta', price: 95, image: 'garlic-bread.jpg', description: 'Vanilla cream with berry sauce.' },
          { name: 'Gelato Cup', price: 80, image: 'patio-pasta.jpg', description: 'Two scoops of pistachio gelato.' },
        ],
      },
    ],
  },
  {
    key: 'grillhouse',
    address: 'شارع ٢٣ يوليو، المهندسين',
    governorateName: 'الجيزة',
    centerName: 'قسم الدقي',
    cuisine: 'Grill',
    name: 'Shawarma & Grill House',
    email: 'grill@madar.test',
    cover: 'maison-grill.jpg',
    categories: [
      {
        name: 'Grill',
        type: 'grill',
        image: 'mixed-grill.jpg',
        dishes: [
          { name: 'Mixed Grill', price: 380, image: 'mixed-grill.jpg', description: 'Kofta, shish tawook and lamb chops with rice.' },
          { name: 'Grilled Chicken Half', price: 190, image: 'grilled-chicken.jpg', description: 'Half charcoal grilled chicken with garlic sauce.' },
          { name: 'Chakhchoukha', price: 220, image: 'chakhchoukha.jpg', description: 'Slow cooked lamb with torn flatbread and sauce.' },
          { name: 'Couscous Royale', price: 240, image: 'couscous.jpg', description: 'Couscous with lamb, chicken and vegetables.' },
        ],
      },
      {
        name: 'Sandwiches',
        type: 'sandwich',
        image: 'beef-shawarma.jpg',
        dishes: [
          { name: 'Beef Shawarma', price: 85, image: 'beef-shawarma.jpg', description: 'Shawarma beef, tahini and pickles in baladi bread.' },
          { name: 'Chicken Shawarma', price: 75, image: 'chicken-shawarma.jpg', description: 'Chicken shawarma with garlic sauce and pickles.' },
          { name: 'Kofta Sandwich', price: 70, image: 'beef-shawarma.jpg', description: 'Grilled kofta with tahini and pickles.' },
          { name: 'Falafel Sandwich', price: 30, image: 'chicken-shawarma.jpg', description: 'Falafel, tahini, salad and pickles.' },
          { name: 'Shish Tawook Plate', price: 210, image: 'grilled-chicken.jpg', description: 'Marinated chicken skewers with garlic sauce.' },
        ],
      },
      {
        name: 'Koshary',
        type: 'egyptian',
        image: 'couscous.jpg',
        dishes: [
          { name: 'Koshary Small', price: 45, image: 'couscous.jpg', description: 'Rice, lentils, pasta and chickpeas with tomato sauce.' },
          { name: 'Koshary Medium', price: 60, image: 'couscous.jpg', description: 'Rice, lentils, pasta and chickpeas with tomato sauce.' },
          { name: 'Koshary Special', price: 95, image: 'chakhchoukha.jpg', description: 'Large koshary with extra crispy onions and beef.' },
          { name: 'Koshary Large', price: 80, image: 'couscous.jpg', description: 'Rice, lentils, pasta and chickpeas with tomato sauce.' },
        ],
      },
      {
        name: 'Rice & Pasta',
        type: 'egyptian',
        image: 'patio-pasta.jpg',
        dishes: [
          { name: 'Rice with Chicken', price: 130, image: 'grilled-chicken.jpg', description: 'Baked rice with chicken and nuts.' },
          { name: 'Bechamel Pasta', price: 150, image: 'patio-pasta.jpg', description: 'Penne with bechamel sauce and minced beef.' },
          { name: 'Vegetable Pasta', price: 110, image: 'arrabbiata.jpg', description: 'Pasta with seasonal vegetables in tomato sauce.' },
        ],
      },
    ],
  },
  {
    key: 'crispy',
    address: 'شارع سعد زغلول، محطة الرمل',
    governorateName: 'الإسكندرية',
    centerName: 'قسم أول الرمل',
    cuisine: 'Fried chicken',
    name: 'Crispy Chicken Co.',
    email: 'crispy@madar.test',
    cover: 'kasbah-kitchen.jpg',
    categories: [
      {
        name: 'Fried Chicken',
        type: 'fried',
        image: 'grilled-chicken.jpg',
        dishes: [
          { name: 'Fried Chicken 4 Pieces', price: 180, image: 'grilled-chicken.jpg', description: 'Crispy fried chicken with fries and coleslaw.' },
          { name: 'Chicken Strips', price: 160, image: 'chicken-shawarma.jpg', description: 'Breaded chicken strips with dipping sauce.' },
          { name: 'Spicy Wings', price: 145, image: 'grilled-chicken.jpg', description: 'Hot buffalo wings with ranch dip.' },
          { name: 'Chicken Bucket 8 Pieces', price: 330, image: 'mixed-grill.jpg', description: 'Eight pieces of crispy chicken for sharing.' },
        ],
      },
      {
        name: 'Burger',
        type: 'burger',
        image: 'patio-burger.jpg',
        dishes: [
          { name: 'Beef Burger Classic', price: 120, image: 'patio-burger.jpg', description: 'Beef patty, cheddar, lettuce and house sauce.' },
          { name: 'Double Cheese Burger', price: 165, image: 'patio-burger.jpg', description: 'Two beef patties with double cheddar and pickles.' },
          { name: 'Crispy Chicken Burger', price: 140, image: 'patio-burger.jpg', description: 'Fried chicken fillet, coleslaw and spicy mayo.' },
          { name: 'Chicken Zinger Burger', price: 150, image: 'patio-burger.jpg', description: 'Spicy crispy chicken fillet burger.' },
        ],
      },
      {
        name: 'Sandwiches',
        type: 'sandwich',
        image: 'chicken-shawarma.jpg',
        dishes: [
          { name: 'Chicken Fillet Sandwich', price: 70, image: 'chicken-shawarma.jpg', description: 'Grilled chicken fillet with lettuce and mayo.' },
          { name: 'Chicken Wrap', price: 95, image: 'beef-shawarma.jpg', description: 'Crispy chicken strips wrapped with salad and mayo.' },
          { name: 'Crispy Zinger', price: 80, image: 'patio-burger.jpg', description: 'Spicy crispy chicken in a sesame bun.' },
        ],
      },
      {
        name: 'Cold Drinks',
        type: 'drink',
        image: 'caesar-salad.jpg',
        dishes: [
          { name: 'Lemon Mint', price: 40, image: 'caesar-salad.jpg', description: 'Fresh lemon juice with mint and ice.' },
          { name: 'Cola', price: 25, image: 'greek-salad.jpg', description: 'Chilled soft drink can.' },
          { name: 'Mango Juice Fresh', price: 55, image: 'tikka-pizza.jpg', description: 'Fresh mango blended with milk.' },
        ],
      },
    ],
  },
  {
    key: 'sweetsip',
    address: 'شارع النيل، الزقازيق',
    governorateName: 'الشرقية',
    centerName: 'الزقازيق',
    cuisine: 'Desserts',
    name: 'Sweet & Sip',
    email: 'sweetsip@madar.test',
    cover: 'dar-pasta.jpg',
    categories: [
      {
        name: 'Desserts',
        type: 'dessert',
        image: 'garlic-bread.jpg',
        dishes: [
          { name: 'Baklava Plate', price: 120, image: 'garlic-bread.jpg', description: 'Pistachio baklava with honey syrup.' },
          { name: 'Om Ali', price: 95, image: 'patio-pasta.jpg', description: 'Baked milk dessert with nuts and raisins.' },
          { name: 'Rice Pudding', price: 60, image: 'couscous.jpg', description: 'Creamy rice pudding with cinnamon.' },
          { name: 'Chocolate Cake', price: 110, image: 'garlic-bread.jpg', description: 'Dark chocolate layer cake with ganache.' },
          { name: 'Basbousa', price: 55, image: 'patio-pasta.jpg', description: 'Semolina cake with coconut and syrup.' },
        ],
      },
      {
        name: 'Hot Drinks',
        type: 'coffee',
        image: 'chakhchoukha.jpg',
        dishes: [
          { name: 'Turkish Coffee', price: 35, image: 'chakhchoukha.jpg', description: 'Finely ground coffee brewed on the stove.' },
          { name: 'Tea', price: 20, image: 'chakhchoukha.jpg', description: 'Black tea with fresh mint on request.' },
          { name: 'Espresso', price: 40, image: 'chakhchoukha.jpg', description: 'Single shot of dark roast espresso.' },
          { name: 'Arabic Coffee', price: 30, image: 'chakhchoukha.jpg', description: 'Cardamom scented arabic coffee.' },
        ],
      },
      {
        name: 'Cold Drinks',
        type: 'drink',
        image: 'greek-salad.jpg',
        dishes: [
          { name: 'Iced Latte', price: 65, image: 'greek-salad.jpg', description: 'Espresso with cold milk over ice.' },
          { name: 'Lemon Mint', price: 40, image: 'caesar-salad.jpg', description: 'Fresh lemon juice with mint and ice.' },
        ],
      },
      {
        name: 'Juices',
        type: 'drink',
        image: 'arrabbiata.jpg',
        dishes: [
          { name: 'Orange Juice', price: 45, image: 'arrabbiata.jpg', description: 'Freshly squeezed orange juice.' },
          { name: 'Mango Juice', price: 55, image: 'tikka-pizza.jpg', description: 'Seasonal mango juice, no added sugar.' },
          { name: 'Strawberry Juice', price: 50, image: 'tikka-pizza.jpg', description: 'Fresh strawberries blended with ice.' },
          { name: 'Lemon Juice', price: 35, image: 'arrabbiata.jpg', description: 'Fresh lemon juice with a little sugar.' },
        ],
      },
    ],
  },
];

module.exports = { MERCHANTS };
