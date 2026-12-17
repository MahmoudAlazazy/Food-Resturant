/// Copy used across the app, taken from the reference screens.
abstract final class AppStrings {
  static const String appName = 'Madar Food';
  static const String appNameFirstLine = 'Madar';
  static const String appNameSecondLine = 'Food';

  static const String currency = 'EGP';

  // Onboarding
  static const String onboardingBadge = '#Cairo';
  static const String onboardingTitle = 'Dinner at your door';
  static const String onboardingSubtitle =
      'A selection of delicious Egyptian and international dishes, '
      'delivered fast in Cairo.';
  static const String onboardingCta = 'Get started';
  static const String onboardingSignInQuestion = 'Already have an account? ';
  static const String onboardingSignIn = 'Sign in';
  static const String onboardingSkip = 'Skip';
  static const String onboardingNext = 'Continue';
  static const String onboardingDiscoverTitle = 'Discover the best of Cairo';
  static const String onboardingDiscoverSubtitle =
      'Hundreds of Egyptian and international dishes from the restaurants '
      'around you.';
  static const String onboardingTrackTitle = 'Track your order live';
  static const String onboardingTrackSubtitle =
      'Follow your meal from the kitchen to your door, minute by minute.';

  // Shared labels
  static const String deliverTo = 'Deliver to';
  static const String placeTahrir = 'Tahrir Square';
  static const String placeTahrirCairo = 'Tahrir Square, Cairo';
  static const String searchDishRestaurant = 'Search dish, restaurant...';
  static const String searchFoodRestaurant = 'Search for food, restaurant...';
  static const String searchPrompt = 'Search for a dish or a restaurant';
  static const String searchNoResults = 'Nothing matched';
  static const String dishes = 'Dishes';
  static String restaurantCount(int count) =>
      count == 1 ? '1 restaurant' : '$count restaurants';

  static const String seeAll = 'See all';
  static const String exclusiveOffers = 'Exclusive offers';
  static const String categories = 'Categories';
  static const String popularDishes = 'Popular dishes';
  static const String orderNow = 'Order now';
  static const String combos = 'Combos';
  static const String specials = 'Specials';
  static const String nearbyRestaurants = 'Nearby restaurants';
  static const String popularRestaurants = 'Popular restaurants';
  static const String exploreFood = 'Explore food';
  static const String restaurants = 'Restaurants';
  static const String filterAll = 'All';
  static const String filterTopRated = 'Top rated';
  static const String filterOffers = 'Offers';

  // Product detail
  static const String preparationTime = 'Preparation time';
  static const String cuisine = 'Cuisine';
  static const String selectSize = 'Select size';
  static const String add = 'Add';
  static const String sizeSmall = 'Small';
  static const String sizeRegular = 'Regular';
  static const String sizeLarge = 'Large';
  static const String from = 'From';
  static const String shareProduct = 'Share product';
  static const String shareImageShared = 'Picture shared';
  static const String shareImageSaved = 'Picture saved to your downloads';
  static const String shareImageDismissed = 'Sharing cancelled';
  static const String shareImageFailed = 'Could not make the picture';
  static const String shareImageUnsupported =
      'Sharing a picture is not available on this device yet';

  // Restaurant detail
  static const String menuTab = 'Menu';
  static const String reviewsTab = 'Reviews';
  static const String infoTab = 'Info';

  // Orders
  static const String yourOrders = 'Your Orders';
  static const String activeTab = 'Active';
  static String activeTabLabel(int count) => '$activeTab ($count)';
  static const String pastTab = 'Past';
  static const String noActiveOrders = 'No active orders yet';
  static const String noPastOrders = 'No past orders yet';
  static const String delivered = 'Delivered';
  static const String preparing = 'Preparing';
  static const String onTheWay = 'On the way';
  static const String cancelled = 'Cancelled';
  static const String items = 'Items';
  static const String deliveryAddress = 'Delivery address';
  static const String paymentMethod = 'Payment method';
  static const String placedOn = 'Placed';
  static const String orderAgain = 'Order Again';
  static const String cancelOrder = 'Cancel order';
  static const String cancellingOrder = 'Cancelling...';
  static const String cancelOrderTitle = 'Cancel this order?';
  static const String cancelOrderBody =
      'The kitchen has not started it yet, so you can still call it off. '
      'Cancelling cannot be undone.';
  static const String keepOrder = 'Keep order';

  // Order delivered
  static const String orderDeliveredTitle = 'Order Delivered';
  static String orderDeliveredBody(String number) => number.isEmpty
      ? 'Your order has been\nsuccessfully delivered.'
      : 'Your order #$number has been\nsuccessfully delivered.';
  static const String viewReceipt = 'View Receipt';
  static const String rateOrder = 'Rate Order';

  // Favorites
  static const String favoritesTitle = 'Favorites';
  static const String favoritesAll = 'All';
  static const String favoritesPizzas = 'Pizzas';
  static const String favoritesGrills = 'Grills';
  static const String favoritesOthers = 'Others';
  static const String favoritesEmpty =
      'Nothing saved here yet. Tap the heart on a dish or a restaurant and it lands in this list.';

  // Cart
  static const String cartTitle = 'Your Cart';
  static const String promoHint = 'Enter promo code';
  static const String promoApply = 'Apply';
  static const String subtotal = 'Subtotal';
  static const String deliveryFee = 'Delivery Fee';
  static const String total = 'Total';
  static const String loadingOrders = 'Reading your orders...';
  static const String orderNotOnAccount =
      'This order is not on your account. Open your orders to see the ones that are.';
  static const String myOrders = 'My orders';

  static const String checkout = 'Checkout';

  // Profile
  static const String profile = 'Profile';
  static const String profileDetailsTitle = 'Profile details';
  static const String favorites = 'Favorites';
  static const String cart = 'Cart';
  static const String logOut = 'Log Out';
  static const String profileName = 'Amine';
  static const String profileCity = 'Cairo';
  static const String addresses = 'Addresses';
  static const String paymentMethods = 'Payment Methods';
  static const String offers = 'Offers';
  static const String help = 'Help';

  // Checkout and order flow
  static const String checkoutTitle = 'Checkout';
  static const String paymentMethodsTitle = 'Payment Methods';
  static const String orderSummary = 'Order summary';
  static const String payOnDelivery = 'Pay when the order arrives';
  static const String editPaymentMethod = 'Edit payment method';
  static const String paymentNameLabel = 'Name on the card';
  static const String paymentNameHint = 'What you call this card';
  static const String makePaymentDefault = 'Use this card by default';
  static const String deletePaymentMethod = 'Delete this card';
  static const String saveChanges = 'Save changes';
  static const String savingChanges = 'Saving...';
  static const String phoneNumber = 'Phone number';
  static const String phoneHelp =
      'The kitchen calls this number about your order.';
  static const String invalidPhone =
      'Enter an Egyptian mobile number, like 01012345678.';
  static const String phoneSaved = 'Phone number saved';
  static const String savePhone = 'Save phone number';
  static const String phoneRequiredForOrder =
      'Add your phone number from your profile before placing an order, so the '
      'kitchen can call you.';
  static const String openProfile = 'Open profile';
  static const String addressRequiredForOrder =
      'Add a delivery address before placing your order.';
  static const String paymentRequiredForOrder =
      'Choose a payment method before placing your order.';
  static const String newCartTitle = 'Start a new cart?';
  static String newCartBody(String current, String next) => current.isEmpty
      ? 'This dish is from $next. Your cart will only hold its dishes.'
      : 'Your cart has dishes from $current. Adding this clears it and starts '
            'from $next, because one delivery comes from one restaurant.';
  static const String startNewCart = 'Start new cart';
  static const String keepCart = 'Keep my cart';
  static const String keepCard = 'Keep card';
  static const String deletePaymentTitle = 'Delete this card?';
  static String deletePaymentBody(String name) =>
      'Checkout will no longer offer $name. You can add it again later.';
  static const String noAddressYet = 'No delivery address saved yet';
  static const String noPaymentYet = 'No payment method saved yet';

  static const String paymentMethodsEmptyBody =
      'Add cash on delivery and it is ready at checkout. Cards are saved by the '
      'payment provider when you pay with one.';

  static const String paymentMethodsCardsNote =
      'Cards are added by the payment provider at checkout; cash on delivery is '
      'added here.';

  static const String paymentMethodsSignedOutTitle =
      'Sign in to save a payment method';

  static const String paymentMethodsSignedOutBody =
      'Payment methods belong to your account, so they follow you to any '
      'device. Sign in and they are listed here.';
  static const String addAddress = 'Add address';
  static const String addCash = 'Add cash on delivery';
  static const String cashOnDelivery = 'Cash on delivery';
  static const String addressLabel = 'Label';
  static const String addressLine = 'Street address';
  static const String addressCity = 'City';
  static const String save = 'Save';
  static const String addressLabelRequired = 'Label is required';
  static const String addressLineRequired = 'Street address is required';
  static const String addressCityRequired = 'City is required';
  static const String placeOrder = 'Place order';
  static const String placingOrder = 'Placing order...';
  static const String orderPlacedTitle = 'Order placed!';
  static const String orderPlacedEmptyTitle = 'No order to show';
  static const String orderPlacedEmptyBody =
      'This screen appears after you place an order. The orders you have placed are in your orders list.';
  static const String orderPlacedBody =
      'The restaurant is preparing your food. You can follow every step from '
      'your orders.';
  static const String trackOrder = 'Track order';
  static const String backToHome = 'Back to Home';
  static const String orderDetails = 'Order details';
  static const String addressesTitle = 'Addresses';
  // Addresses
  static const String savedAddresses = 'Saved addresses';
  static const String defaultBadge = 'Default';
  static const String addressNote =
      'The address picked here is the one used at checkout. You can still '
      'switch it from the checkout page.';
  static const String addNewAddress = '+ Add new address';
  static const String addAddressTitle = 'Add address';
  static const String addressDragPin = 'Drag the map to move the pin';
  static const String addressPickOnMap = 'Pick the spot on the map';
  static const String addressLooking = 'Finding the address...';
  static const String addressChange = 'Change';
  static const String mapAttribution = '© OpenStreetMap contributors';
  static const String addressDetailsHint = 'Building, floor, apartment';
  static const String addressNotesHint = 'Notes for the driver (optional)';
  static const String saveAddress = 'Save address';
  static const String savingAddress = 'Saving...';
  static const String manageAddresses = 'Manage addresses';
  static const String addressLocationDenied =
      'Location is off for this app. Drag the map to the right spot instead.';

  static const String helpTitle = 'Help';
  static const String settingsTitle = 'Settings';
  static const String offersTitle = 'Offers';

  // Auth
  static const String authHeadline = 'Delicious food,\ndelivered to you';
  static const String loginTitle = 'Welcome Back!';
  static const String loginSubtitle = 'Sign in to your account';
  static const String emailHint = 'Email address';
  static const String passwordHint = 'Password';
  static const String fullNameHint = 'Full Name';
  static const String phoneHint = 'Phone Number';
  static const String confirmPasswordHint = 'Confirm Password';
  static const String rememberMe = 'Remember me';
  static const String forgotPassword = 'Forgot password?';
  static const String loginCta = 'Login';
  static const String registerTitle = 'Create Account';
  static const String registerSubtitle =
      'Join Madar Food and enjoy delicious meals';
  static const String agreePrefix = 'I agree to the ';
  static const String terms = 'Terms & Conditions';
  static const String agreeMiddle = ' and ';
  static const String privacy = 'Privacy Policy';
  static const String registerCta = 'Register';
  static const String orDivider = 'or';
  static const String continueWithGoogle = 'Continue with Google';
  static const String noAccount = "Don't have an account? ";
  static const String haveAccount = 'Already have an account? ';
  static const String registerLink = 'Register';
  static const String loginLink = 'Login';
  static const String forgotTitle = 'Forgot Password?';
  static const String forgotSubtitle =
      'Enter the email linked to your account and we will send you a '
      'verification code.';
  static const String sendCode = 'Send Code';
  static const String backToLogin = 'Back to Login';
  static const String verifyTitle = 'Verify Code';
  static const String verifySubtitle = 'Enter the 6 digit code we sent to ';
  static const String verifyCta = 'Verify';
  static const String resendCode = 'Resend code';
  static const String resendIn = 'Resend code in ';
  static const String resetTitle = 'Reset Password';
  static const String resetSubtitle =
      'Choose a new password for your account.';
  static const String resetCta = 'Reset Password';
  static const String successTitle = 'All set!';
  static const String successRegisterBody =
      'Your account is ready. Start exploring the best food around you.';
  static const String successResetBody =
      'Your password has been changed. Sign in with your new password.';
  static const String successContinue = 'Continue';
  static const String successGoToLogin = 'Back to Login';

  // Validation
  static const String errorRequired = 'This field is required';
  static const String errorEmail = 'Enter a valid email address';
  static const String errorPhone = 'Enter a valid phone number';
  static const String errorPassword =
      'Use 8 characters or more with letters and numbers';
  static const String errorMismatch = 'Passwords do not match';
  static const String errorCode = 'Enter the 6 digit code';
  static const String errorTerms = 'Please accept the terms to continue';
  static const String errorCredentials = 'Email or password is not correct';
  static const String demoAccountEmail = 'amine@madar.food';
  static const String errorUnknown = 'Something went wrong. Try again.';

  // Bottom navigation
  static const String navHome = 'Home';
  static const String navExplore = 'Explore';
  static const String navFavorites = 'Favorites';
  static const String navCart = 'Cart';
  static const String navProfile = 'Profile';
}
