/* Madar Food — static site behaviour */
(function () {
  "use strict";

  var V = "?v=5";
  var ICON = {
    pin: '<svg viewBox="0 0 24 24" class="icon"><path d="M12 21s7-6.3 7-11a7 7 0 1 0-14 0c0 4.7 7 11 7 11Z"/><circle cx="12" cy="10" r="2.5"/></svg>',
    fire: '<svg viewBox="0 0 24 24" class="icon"><path d="M12 3s5 4.5 5 9a5 5 0 0 1-10 0c0-1.6.7-3 1.5-4"/></svg>',
    clock: '<svg viewBox="0 0 24 24" class="icon"><circle cx="12" cy="12" r="8"/><path d="M12 8v4l3 2"/></svg>',
    star: '<svg viewBox="0 0 24 24" class="icon"><path d="m12 4 2.4 4.9 5.4.8-3.9 3.8.9 5.4-4.8-2.5-4.8 2.5.9-5.4L4.2 9.7l5.4-.8Z"/></svg>',
    arrow: '<svg viewBox="0 0 24 24" class="icon"><path d="M7 17 17 7M9 7h8v8"/></svg>',
    search: '<svg viewBox="0 0 24 24" class="icon"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>',
    tag: '<svg viewBox="0 0 24 24" class="icon"><path d="M20 12.5 12.5 20 4 11.5V4h7.5Z"/><circle cx="8" cy="8" r="1.2"/></svg>',
    truck: '<svg viewBox="0 0 24 24" class="icon"><path d="M3 7h11v9H3zM14 10h4l3 3v3h-7z"/><circle cx="7" cy="18" r="1.6"/><circle cx="17" cy="18" r="1.6"/></svg>',
    bag: '<svg viewBox="0 0 24 24" class="icon"><path d="M5 8h14l-1 12H6Z"/><path d="M9 8a3 3 0 0 1 6 0"/></svg>',
    table: '<svg viewBox="0 0 24 24" class="icon"><path d="M3 10h18M6 10v10M18 10v10"/><path d="M8 10V6a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v4"/></svg>',
    cake: '<svg viewBox="0 0 24 24" class="icon"><path d="M4 20h16v-7H4z"/><path d="M4 13c2 1.5 4 1.5 6 0s4-1.5 6 0 4 1.5 4 0"/><path d="M12 6v3"/></svg>',
    gift: '<svg viewBox="0 0 24 24" class="icon"><path d="M4 11h16v9H4zM4 8h16v3H4z"/><path d="M12 8v12"/></svg>',
    users: '<svg viewBox="0 0 24 24" class="icon"><circle cx="9" cy="9" r="3"/><path d="M3 19a6 6 0 0 1 12 0"/><path d="M16 6.5a3 3 0 0 1 0 5.8M17 19a6 6 0 0 0-2-4.4"/></svg>',
    list: '<svg viewBox="0 0 24 24" class="icon"><path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/></svg>',
    heart: '<svg viewBox="0 0 24 24" class="icon"><path d="M12 20s-7-4.4-7-9a4 4 0 0 1 7-2.6A4 4 0 0 1 19 11c0 4.6-7 9-7 9Z"/></svg>'
  };

  var DISHES = [
    { name: "فراخ مشوية", rest: "مشويات الأمانة", cuisine: "Grill", city: "الدقهلية", price: 187, old: null, disc: 0, cal: 189, prep: 24, rating: 4.6, img: "dish-grill.jpg" },
    { name: "بيتزا مارجريتا", rest: "بيتزا الخير", cuisine: "Pizza", city: "الدقهلية", price: 167, old: null, disc: 0, cal: 661, prep: 31, rating: 4.2, img: "dish-pizza.jpg" },
    { name: "شاورما فراخ", rest: "شاورما الزيتون", cuisine: "Shawarma", city: "الشرقية", price: 94, old: null, disc: 0, cal: 259, prep: 12, rating: 4.2, img: "dish-shawarma.jpg" },
    { name: "برجر لحم كلاسيك", rest: "مطعم الرزق", cuisine: "Burgers", city: "الدقهلية", price: 121, old: null, disc: 0, cal: 760, prep: 35, rating: 4.3, img: "dish-burger.jpg" },
    { name: "سمك قشر بياض", rest: "أسماك الشمس", cuisine: "Seafood", city: "دمياط", price: 288, old: null, disc: 0, cal: 454, prep: 11, rating: 3.8, img: "dish-seafood.jpg" },
    { name: "كشري كبير", rest: "كشري الكبير", cuisine: "Egyptian", city: "القليوبية", price: 70, old: null, disc: 0, cal: 680, prep: 14, rating: 4.2, img: "dish-koshari.jpg" },
    { name: "طعمية", rest: "كشري الجندي", cuisine: "Egyptian", city: "الدقهلية", price: 25, old: 34, disc: 15, cal: 284, prep: 15, rating: 3.9, img: "dish-taameya.jpg" },
    { name: "مولتن كيك", rest: "حلويات الرزق", cuisine: "Desserts", city: "الدقهلية", price: 97, old: null, disc: 0, cal: 316, prep: 26, rating: 3.6, img: "dish-cake.jpg" },
    { name: "باستا أرابياتا", rest: "بيتزا الشبراوي", cuisine: "Pizza", city: "الغربية", price: 181, old: null, disc: 0, cal: 135, prep: 16, rating: 3.9, img: "dish-pasta.jpg" },
    { name: "عصير مانجو", rest: "شاورما الرزق", cuisine: "Juices", city: "الشرقية", price: 57, old: null, disc: 0, cal: 683, prep: 35, rating: 4.4, img: "dish-juice.jpg" },
    { name: "سلطة خضراء", rest: "مطعم الواحة", cuisine: "Salads", city: "القاهرة", price: 63, old: null, disc: 0, cal: 120, prep: 9, rating: 4.1, img: "dish-salad.jpg" },
    { name: "قهوة تركي", rest: "قهوة البلد", cuisine: "Coffee", city: "الجيزة", price: 35, old: null, disc: 0, cal: 40, prep: 7, rating: 4.5, img: "dish-coffee.jpg" }
  ];

  var OFFERS = [
    { title: "خصم 20% على البيتزا", sub: "على كل أنواع البيتزا الأسبوع ده", disc: 20, img: "dish-pizza.jpg", dish: "بيتزا مارجريتا" },
    { title: "بطاطس مجانية", sub: "مع أي طلب فوق 300 ج.م", disc: 0, img: "dish-burger.jpg", dish: "برجر لحم كلاسيك" },
    { title: "خصم 15% على المشويات", sub: "كل يوم بعد الساعة 7 بالليل", disc: 15, img: "dish-grill.jpg", dish: "فراخ مشوية" },
    { title: "كومبو لشخصين", sub: "طبقين وحلويات بسعر واحد", disc: 10, img: "dish-koshari.jpg", dish: "كشري كبير" },
    { title: "خصم 25% على الحلويات", sub: "على مولتن كيك وبسبوسة", disc: 25, img: "dish-cake.jpg", dish: "مولتن كيك" }
  ];

  var WHY = [
    { icon: "search", title: "بحث ذكي", text: "دور على طبقتك بالمطعم أو النوع أو السعر أو المنطقة." },
    { icon: "list", title: "خيارات متنوعة", text: "أكتر من 860 مطعم في 27 محافظة بأسعار وأصناف مختلفة." },
    { icon: "star", title: "مقارنة سهلة", text: "قارن الأسعار والتقييمات ووقت التوصيل قبل ما تطلب." },
    { icon: "heart", title: "تقييمات حقيقية", text: "شوف تقييم كل مطعم من الناس اللي طلبوا منه فعلاً." },
    { icon: "tag", title: "عروض يومية", text: "خصومات على أطباق مختارة بتتحدث كل يوم." },
    { icon: "truck", title: "توصيل ومتابعة", text: "تابع طلبك من المطبخ لحد الباب بخطوات واضحة." }
  ];

  var CITIES = [
    { name: "القاهرة", areas: "46 منطقة" }, { name: "الجيزة", areas: "26 منطقة" },
    { name: "الدقهلية", areas: "22 منطقة" }, { name: "الشرقية", areas: "25 منطقة" },
    { name: "الإسكندرية", areas: "19 منطقة" }, { name: "القلوبية", areas: "16 منطقة" },
    { name: "الغربية", areas: "15 منطقة" }, { name: "المنوفية", areas: "12 منطقة" },
    { name: "كفر الشيخ", areas: "14 منطقة" }, { name: "دمياط", areas: "10 مناطق" }
  ];

  var SERVICES = [
    { icon: "truck", color: "#3A9C88", title: "توصيل للمنزل", text: "بنوصل طلبك من المطعم لباب بيتك، وتقدر تتابع حالة الطلب لحد ما يوصل." },
    { icon: "bag", color: "#E1B33A", title: "استلام من الفرع", text: "لو قريب من المطعم، اطلب استلام وجهز طلبك في الوقت اللي يناسبك." },
    { icon: "table", color: "#8B7CE8", title: "حجز طاولة", text: "بنساعدك تحجز طاولتك في المطعم اللي تختاره، وتختار الوقت وعدد الأفراد." },
    { icon: "cake", color: "#E45151", title: "مناسبات وبوفيهات", text: "طلبات كبيرة للمناسبات والاجتماعات، بترتيب مسبق مع المطعم." }
  ];

  var EXTRAS = [
    { icon: "gift", color: "#E45151", title: "تغليف هدايا", text: "طلبك يوصلك مغلف بشكل مناسب لو هتقدمه كهدية، بطلب مسبق." },
    { icon: "users", color: "#3A9C88", title: "طلبات الشركات", text: "طلبات جماعية للمكاتب بفواتير منظمة وتسليم في وقت محدد." },
    { icon: "list", color: "#8B7CE8", title: "قوائم مخصصة", text: "قائمة أطباق مختارة تناسب ميزانيتك أو عدد الضيوف." },
    { icon: "heart", color: "#E1B33A", title: "نقاط الولاء", text: "اجمع نقاط من طلباتك واستخدمها في خصومات على الطلبات الجاية." }
  ];

  var POSTS = [
    { cat: "tips", title: "إزاي تختار مطعم للعزومة من غير ما تحتار", excerpt: "قبل ما تطلب لعزومة، في حاجات بسيطة بتفرق في الاختيار: عدد الأفراد، نوع الأكل، ووقت التحضير.", date: "15/12/2026", img: "blog1.jpg" },
    { cat: "tips", title: "إيه اللي يخلي طلبك يوصل سخن؟", excerpt: "المسافة ووقت التحضير ونوع التغليف بيفرقوا في حرارة الأكل لما يوصل، وده اللي تاخده في الحسبان.", date: "12/12/2026", img: "blog2.jpg" },
    { cat: "offers", title: "إزاي تستفيد من عروض مدار فود", excerpt: "العروض بتتحدث كل يوم على أطباق مختلفة، وطريقة استخدامها بسيطة وواضحة قبل تأكيد الطلب.", date: "09/12/2026", img: "blog3.jpg" },
    { cat: "restaurants", title: "أطباق شرقية تنفع للتوصيل", excerpt: "في أطباق بتحافظ على طعمها بعد التوصيل أكتر من غيرها، ودي قايمة مختارة من مطاعم المدينة.", date: "05/12/2026", img: "blog4.jpg" },
    { cat: "tips", title: "٥ حاجات تراجعها قبل ما تأكد الطلب", excerpt: "العنوان، الأصناف، الرسوم، وقت التوصيل، وطريقة الدفع. مراجعة سريعة بتوفر وقت كتير.", date: "01/12/2026", img: "blog2.jpg" },
    { cat: "offers", title: "عروض الحلويات: إمتى تطلبها؟", excerpt: "الحلويات بتتأثر بوقت التوصيل، واختيار الوقت المناسب بيخلي الطعم أحسن.", date: "28/11/2026", img: "blog3.jpg" },
    { cat: "restaurants", title: "مطاعم المشويات: إيه اللي يميزها؟", excerpt: "طريقة الشوي ووقت التحضير ونوع اللحم من أهم الحاجات اللي بتفرق في طعم المشويات.", date: "24/11/2026", img: "blog4.jpg" }
  ];

  var CUISINES = ["Egyptian", "Burgers", "Pizza", "Grill", "Shawarma", "Seafood", "Desserts", "Juices", "Salads", "Coffee", "Pasta"];
  var CUISINE_AR = { Egyptian: "أكل مصري", Burgers: "برجر", Pizza: "بيتزا", Grill: "مشويات", Shawarma: "شاورما", Seafood: "أسماك", Desserts: "حلويات", Juices: "عصائر", Salads: "سلطات", Coffee: "قهوة", Pasta: "مكرونة" };

  function el(html) { var d = document.createElement("div"); d.innerHTML = html.trim(); return d.firstChild; }
  function money(n) { return n.toLocaleString("en-US") + " ج.م"; }

  /* ---------- render: cities ---------- */
  var citiesRow = document.getElementById("citiesRow");
  citiesRow.innerHTML = CITIES.map(function (c) {
    return '<div class="city-card"><strong>' + c.name + '</strong><span>' + c.areas + '</span></div>';
  }).join("");

  /* ---------- render: discover cards ---------- */
  var discoverDishes = DISHES.slice(0, 7);
  document.getElementById("discoverTrack").innerHTML = discoverDishes.map(function (d) {
    return '<article class="project-card">' +
      '<div class="pc-media"><img src="assets/img/' + d.img + V + '" alt="' + d.name + ' من ' + d.rest + '">' +
        '<div class="pc-badges"><span class="badge">' + ICON.pin + d.rest + '</span><span class="badge badge-green">' + d.rating.toFixed(1) + ' ★</span></div>' +
      '</div>' +
      '<div class="pc-body"><h3 class="pc-title">' + d.name + '</h3>' +
        '<span class="pc-chip">' + (CUISINE_AR[d.cuisine] || d.cuisine) + '</span>' +
        '<p class="pc-desc">' + d.name + ' من ' + d.rest + ' في ' + d.city + ' — بيتحضر بعد الطلب وبيوصل في حوالي ' + d.prep + ' دقيقة.</p>' +
        '<div class="pc-actions"><a class="pc-primary" href="#menu">اطلب الآن</a><a class="pc-ghost" href="#restaurants">شوف المطعم</a></div>' +
      '</div></article>';
  }).join("");

  /* ---------- render: newest dishes ---------- */
  function dishCard(d) {
    return '<article class="dish-card" data-name="' + d.name + '" data-cuisine="' + d.cuisine + '" data-rest="' + d.rest + '" data-city="' + d.city + '" data-price="' + d.price + '">' +
      '<div class="dc-media"><img src="assets/img/' + d.img + V + '" alt="' + d.name + '">' +
        '<div class="pc-badges"><span class="badge">' + ICON.pin + d.city + '</span>' +
        (d.disc ? '<span class="badge badge-green">خصم ' + d.disc + '%</span>' : '<span class="badge badge-green">' + (CUISINE_AR[d.cuisine] || d.cuisine) + '</span>') +
        '</div></div>' +
      '<div class="dc-body"><div class="dc-price">' + money(d.price) + (d.old ? '<s>' + money(d.old) + '</s>' : '') + '</div>' +
        '<p class="dc-name">' + d.name + '</p><p class="dc-rest">' + d.rest + '</p>' +
        '<div class="dc-specs">' +
          '<span class="spec">' + ICON.fire + d.cal + ' سعرات</span><span class="sep"></span>' +
          '<span class="spec">' + ICON.clock + d.prep + ' دقيقة</span><span class="sep"></span>' +
          '<span class="spec">' + ICON.star + d.rating.toFixed(1) + '</span>' +
        '</div></div></article>';
  }
  var newestTrack = document.getElementById("newestTrack");
  newestTrack.innerHTML = DISHES.map(dishCard).join("");

  /* ---------- render: offers ---------- */
  document.getElementById("offersTrack").innerHTML = OFFERS.map(function (o) {
    return '<article class="dish-card">' +
      '<div class="dc-media"><img src="assets/img/' + o.img + V + '" alt="' + o.title + '">' +
        '<div class="pc-badges">' + (o.disc ? '<span class="badge badge-green">خصم ' + o.disc + '%</span>' : '<span class="badge">هدية</span>') + '</div></div>' +
      '<div class="dc-body"><div class="dc-price">' + o.title + '</div>' +
        '<p class="dc-name">' + o.sub + '</p><p class="dc-rest">' + o.dish + '</p>' +
        '<div class="dc-specs"><span class="spec">' + ICON.tag + 'عرض متاح</span><span class="sep"></span><span class="spec">' + ICON.clock + 'لفترة محدودة</span></div>' +
      '</div></article>';
  }).join("");

  /* ---------- render: why ---------- */
  var STAGGER = [128, 96, 64, 40, 0, 0];
  document.getElementById("whyCards").innerHTML = WHY.map(function (w, i) {
    return '<div class="why-card" style="margin-top:' + STAGGER[i] + 'px"><span class="why-icon">' + ICON[w.icon] + '</span><h3>' + w.title + '</h3><p>' + w.text + '</p></div>';
  }).join("");

  /* ---------- render: services ---------- */
  function tile(t) {
    return '<div class="tile"><span class="tile-icon" style="color:' + t.color + ';border-color:' + t.color + '33;background:' + t.color + '12">' + ICON[t.icon] + '</span><h3>' + t.title + '</h3><p>' + t.text + '</p></div>';
  }
  document.getElementById("servicesGrid").innerHTML = SERVICES.map(tile).join("");
  document.getElementById("extraGrid").innerHTML = EXTRAS.map(tile).join("");

  /* ---------- render: categories ---------- */
  var CATS = [
    { label: "برجر", img: "cat-burger.jpg", cuisine: "Burgers" },
    { label: "بيتزا", img: "cat-pizza.jpg", cuisine: "Pizza" },
    { label: "مشويات", img: "cat-grill.jpg", cuisine: "Grill" },
    { label: "حلويات", img: "cat-dessert.jpg", cuisine: "Desserts" }
  ];
  document.getElementById("catGrid").innerHTML = CATS.map(function (c) {
    return '<div class="cat-card" data-cuisine="' + c.cuisine + '" role="button" tabindex="0"><div class="cat-media"><img src="assets/img/' + c.img + V + '" alt="أطباق ' + c.label + '"><span class="cat-arrow">' + ICON.arrow + '</span></div><span class="cat-label">' + c.label + '</span></div>';
  }).join("");

  /* ---------- blog ---------- */
  function renderBlog(cat) {
    var posts = POSTS.filter(function (p) { return p.cat === cat; });
    var feature = posts[0], list = posts.slice(1, 4);
    document.getElementById("blogFeature").innerHTML =
      '<img src="assets/img/' + feature.img + V + '" alt=""><div class="bf-body"><h3>' + feature.title + '</h3><p>' + feature.excerpt + '</p><span class="bf-date">' + feature.date + '</span></div>';
    document.getElementById("blogList").innerHTML = list.map(function (p) {
      return '<article class="blog-item"><div class="bi-text"><h3>' + p.title + '</h3><p>' + p.excerpt + '</p><span class="bi-date">' + p.date + '</span></div>' +
        '<div class="bi-media"><img src="assets/img/' + p.img + V + '" alt=""><span class="bi-arrow">' + ICON.arrow + '</span></div></article>';
    }).join("");
  }
  renderBlog("tips");
  document.querySelectorAll(".blog-tabs .tab").forEach(function (tab) {
    tab.addEventListener("click", function () {
      document.querySelectorAll(".blog-tabs .tab").forEach(function (t) { t.classList.remove("active"); });
      tab.classList.add("active");
      renderBlog(tab.dataset.tab);
    });
  });

  /* ---------- search filters ---------- */
  var fCuisine = document.getElementById("fCuisine");
  var fRestaurant = document.getElementById("fRestaurant");
  var fCity = document.getElementById("fCity");
  CUISINES.forEach(function (c) {
    fCuisine.insertAdjacentHTML("beforeend", '<option value="' + c + '">' + (CUISINE_AR[c] || c) + "</option>");
  });
  var rests = [], cities = [];
  DISHES.forEach(function (d) { if (rests.indexOf(d.rest) < 0) rests.push(d.rest); if (cities.indexOf(d.city) < 0) cities.push(d.city); });
  rests.sort().forEach(function (r) { fRestaurant.insertAdjacentHTML("beforeend", '<option value="' + r + '">' + r + "</option>"); });
  cities.sort().forEach(function (c) { fCity.insertAdjacentHTML("beforeend", '<option value="' + c + '">' + c + "</option>"); });

  function applyFilter() {
    var cu = fCuisine.value, re = fRestaurant.value, ci = fCity.value;
    var min = parseFloat(document.getElementById("fMin").value), max = parseFloat(document.getElementById("fMax").value);
    var shown = 0;
    newestTrack.querySelectorAll(".dish-card").forEach(function (card) {
      var ok = (!cu || card.dataset.cuisine === cu) && (!re || card.dataset.rest === re) && (!ci || card.dataset.city === ci);
      if (!isNaN(min)) ok = ok && parseFloat(card.dataset.price) >= min;
      if (!isNaN(max)) ok = ok && parseFloat(card.dataset.price) <= max;
      card.style.display = ok ? "" : "none";
      if (ok) shown++;
    });
    var note = document.getElementById("filterNote");
    if (cu || re || ci || !isNaN(min) || !isNaN(max)) {
      note.hidden = false;
      note.innerHTML = shown ? ("بنعرض " + shown + " طبق حسب اختيارك. <a href=\"#menu\" id=\"clearFilter\">امسح الفلتر</a>") : ('مفيش أطباق مطابقة للفلتر ده. <a href="#menu" id="clearFilter">امسح الفلتر</a>');
      var clr = document.getElementById("clearFilter");
      if (clr) clr.addEventListener("click", function (e) { e.preventDefault(); resetFilter(); });
    } else { note.hidden = true; note.innerHTML = ""; }
  }
  function resetFilter() {
    fCuisine.value = ""; fRestaurant.value = ""; fCity.value = "";
    document.getElementById("fMin").value = ""; document.getElementById("fMax").value = "";
    newestTrack.querySelectorAll(".dish-card").forEach(function (c) { c.style.display = ""; });
    document.getElementById("filterNote").hidden = true;
  }
  document.getElementById("searchForm").addEventListener("submit", function (e) {
    e.preventDefault(); applyFilter();
    document.getElementById("menu").scrollIntoView({ behavior: "smooth", block: "start" });
  });
  document.querySelectorAll(".cat-card").forEach(function (c) {
    function go() { fCuisine.value = c.dataset.cuisine; applyFilter(); document.getElementById("menu").scrollIntoView({ behavior: "smooth" }); }
    c.addEventListener("click", go);
    c.addEventListener("keydown", function (e) { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); go(); } });
  });

  /* ---------- delivery / pickup toggle ---------- */
  document.querySelectorAll(".mode-btn").forEach(function (b) {
    b.addEventListener("click", function () {
      document.querySelectorAll(".mode-btn").forEach(function (x) { x.classList.remove("active"); });
      b.classList.add("active");
    });
  });

  /* ---------- header menus ---------- */
  var moreBtn = document.getElementById("moreBtn"), moreWrap = moreBtn.parentElement;
  moreBtn.addEventListener("click", function (e) {
    e.stopPropagation();
    var open = moreWrap.classList.toggle("open");
    moreBtn.setAttribute("aria-expanded", open ? "true" : "false");
  });
  document.addEventListener("click", function () {
    moreWrap.classList.remove("open");
    moreBtn.setAttribute("aria-expanded", "false");
  });
  var menuToggle = document.getElementById("menuToggle"), mainNav = document.getElementById("mainNav");
  menuToggle.addEventListener("click", function () {
    var open = mainNav.classList.toggle("open");
    menuToggle.setAttribute("aria-expanded", open ? "true" : "false");
  });
  mainNav.addEventListener("click", function (e) { if (e.target.tagName === "A") mainNav.classList.remove("open"); });

  /* ---------- swipers: drag + arrows + dots ---------- */
  document.querySelectorAll(".swiper").forEach(function (sw) {
    var track = sw.querySelector(".swiper-track");
    var prev = sw.querySelector(".swiper-prev"), next = sw.querySelector(".swiper-next");
    function step() { var first = track.firstElementChild; return first ? first.getBoundingClientRect().width + 16 : 300; }
    function dirSign() { return getComputedStyle(track).direction === "rtl" ? -1 : 1; }
    if (prev) prev.addEventListener("click", function () { track.scrollBy({ left: -step() * dirSign(), behavior: "smooth" }); });
    if (next) next.addEventListener("click", function () { track.scrollBy({ left: step() * dirSign(), behavior: "smooth" }); });
    var down = false, startX = 0, startScroll = 0, moved = 0;
    track.addEventListener("pointerdown", function (e) { down = true; moved = 0; startX = e.clientX; startScroll = track.scrollLeft; track.setPointerCapture(e.pointerId); });
    track.addEventListener("pointermove", function (e) {
      if (!down) return;
      var dx = e.clientX - startX; moved = Math.abs(dx);
      if (moved > 6) { track.style.scrollSnapType = "none"; track.scrollLeft = startScroll - dx; }
    });
    function end() { down = false; track.style.scrollSnapType = ""; }
    track.addEventListener("pointerup", end); track.addEventListener("pointercancel", end); track.addEventListener("pointerleave", end);
    track.addEventListener("click", function (e) { if (moved > 6) { e.preventDefault(); e.stopPropagation(); } }, true);
  });

  /* ---------- discover pagination dots ---------- */
  var dTrack = document.getElementById("discoverTrack"), dDots = document.getElementById("discoverDots");
  var pageCount = 4;
  dDots.innerHTML = Array.from({ length: pageCount }, function (_, i) { return '<span class="dot' + (i === 0 ? " active" : "") + '"></span>'; }).join("");
  dTrack.addEventListener("scroll", function () {
    var max = dTrack.scrollWidth - dTrack.clientWidth;
    var p = max > 0 ? Math.round((dTrack.scrollLeft / max) * (pageCount - 1)) : 0;
    dDots.querySelectorAll(".dot").forEach(function (d, i) { d.classList.toggle("active", i === p); });
  });

  /* ---------- reveal on scroll ---------- */
  var io = new IntersectionObserver(function (entries) {
    entries.forEach(function (en) { if (en.isIntersecting) { en.target.classList.add("in-view"); io.unobserve(en.target); } });
  }, { threshold: 0.15 });
  document.querySelectorAll(".reveal,.why").forEach(function (n) { io.observe(n); });

  /* ---------- active nav on scroll + to top ---------- */
  document.getElementById("toTop").addEventListener("click", function () { window.scrollTo({ top: 0, behavior: "smooth" }); });
  var navLinks = Array.prototype.slice.call(document.querySelectorAll(".main-nav .nav-link[href^='#']"));
  var targets = navLinks.map(function (a) { return document.querySelector(a.getAttribute("href")); });
  window.addEventListener("scroll", function () {
    var y = window.scrollY + 140, active = 0;
    targets.forEach(function (t, i) { if (t && t.offsetTop <= y) active = i; });
    navLinks.forEach(function (a, i) { a.classList.toggle("active", i === active); });
  }, { passive: true });
})();
