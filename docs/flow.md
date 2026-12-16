# خريطة الفلو

## المسار الكامل
```
Splash
  └─ Onboarding (3 صفحات: Discover → Track → Dinner at your door)
        ├─ Skip / Get started ─────────────► Login
        └─ Sign in ───────────────────────► Login
Login ──► Home (main)
Register ──► Success ──► Home
Login ──► Forgot Password ──► Verify Code ──► Reset Password ──► Success ──► Login
```

## التابات الخمسة
| التاب | الشاشة | ملاحظات |
| --- | --- | --- |
| Home | `HomePage` | Search، Notifications، Offers carousel، Popular dishes، Nearby restaurants |
| Explore | `ExplorePage` | Categories + Explore food grid |
| Favorites | `FavoritesPage` | الفلتر (All/Pizzas/Grills/Others) + البادج بعدد العناصر |
| Cart | `CartPage` | عناصر السلة + البرومو + الإجمالي + Checkout |
| Profile | `ProfilePage` | بيانات المستخدم + قائمة الحساب + Log Out |

## فروع الفلو
```
Home ──► Product detail ──► Add ──► Cart
Home ──► Restaurant detail ──► Product detail
Home ──► Restaurants list ──► Restaurant detail
Explore ──► Restaurants list ──► Restaurant detail ──► Product detail
Cart ──► Checkout ──► Order placed ──► Order Delivered
Profile ──► My Orders (Active/Past) ──► Order details ──► Order again ──► Cart
Profile ──► Addresses / Payment Methods / Offers / Help / Settings
Profile ──► Favorites / Cart
Profile ──► Log Out ──► Login   (السجل بيتفضّى، مفيش رجوع للهوم)
```

## الراوتس
| الراوت | الشاشة |
| --- | --- |
| `/splash` | Splash |
| `/` | Onboarding |
| `/login`, `/register` | Login، Register |
| `/forgot-password`, `/verify-code`, `/reset-password`, `/auth-success` | مسار استعادة كلمة السر |
| `/main` و`/main/explore`، `/main/favorites`، `/main/cart`، `/main/profile` | التابات |
| `/product`, `/restaurant`, `/restaurants` | المنتج والمطاعم |
| `/checkout`, `/order-placed`, `/order-delivered`, `/order-detail` | الطلب |
| `/orders`, `/addresses`, `/payment-methods`, `/help`, `/settings` | حساب المستخدم |

## قواعد
- كل شاشة ليها Back بيرجّع للمكان الصح؛ مفيش شاشة مسدودة.
- التاب الحالي متحدد في الـbottom nav، والبادج بيتحسب من الحقيقة (عدد عناصر السلة/الفافوريت).
- تسجيل الخروج بيمسح الجلسة وبيستخدم `pushNamedAndRemoveUntil(login)` فمفيش رجوع للهوم.
- حالة السلة/الفافوريت/الجلسة في Riverpod، مبتضيعش مع التنقل.
