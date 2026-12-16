import json, os, time, urllib.request, urllib.error
#!/usr/bin/env python3
"""Seed four merchant restaurants with their own menus on a running API.

The store is in memory, so re-run this after any API restart:

    python3 backend/scripts/seed-merchants.py

Photos are fetched from the Pexels public CDN (free licence), then uploaded
through POST /api/uploads and stored on the records, the same way a merchant
uploads their own images.
"""

API='https://madar-food-api.onrender.com/api'
import tempfile
PEXELS = {
 'pizza':['15478006','33593001'], 'rice_pasta':['13688371','16569552'], 'salad':['37338047','10980014'],
 'baklava_dessert':['8696281','36173251'], 'grilled_kebab':['37080253','1566872'], 'koshary':['10445962','9133003'],
 'shawarma_sandwich':['14774690','28897047'], 'fried_chicken':['4061475','1860202'], 'burger':['18713424','10322494'],
 'iced_drink':['18375094','15185858'], 'tea_cup':['20368676','6545322'], 'orange_juice':['8679355','18679302'],
 'noodles':['8108054','4223943'], 'seafood_shrimp':['36720618','31150215'], 'feteer':['14699209','38356208'],
}
IMG_DIR = tempfile.mkdtemp(prefix='madar-seed-')

def ensure_photos():
    import urllib.request
    for key, ids in PEXELS.items():
        for i, pid in enumerate(ids):
            path = os.path.join(IMG_DIR, f'{key}_{i}.jpg')
            if os.path.exists(path):
                continue
            url = f'https://images.pexels.com/photos/{pid}/pexels-photo-{pid}.jpeg?auto=compress&cs=tinysrgb&w=800'
            req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
            with urllib.request.urlopen(req, timeout=30) as r:
                open(path, 'wb').write(r.read())

def req(path, method='GET', body=None, token=None, raw=None, ctype=None):
    r=urllib.request.Request(f'{API}/{path}', method=method, data=raw)
    r.add_header('Accept','application/json')
    if token: r.add_header('Authorization', f'Bearer {token}')
    if body is not None:
        r.add_header('Content-Type','application/json'); r.data=json.dumps(body).encode()
    if ctype: r.add_header('Content-Type', ctype)
    try:
        with urllib.request.urlopen(r, timeout=45) as resp:
            data=resp.read()
            return resp.status, (json.loads(data) if data else None)
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode()[:200]

def upload(token, path):
    boundary='----madar'
    data=open(path,'rb').read()
    body=(f'--{boundary}\r\nContent-Disposition: form-data; name="file"; filename="{os.path.basename(path)}"\r\nContent-Type: image/jpeg\r\n\r\n').encode()+data+f'\r\n--{boundary}--\r\n'.encode()
    st,res=req('uploads','POST',token=token,raw=body,ctype=f'multipart/form-data; boundary={boundary}')
    return res['data']['url'] if st==201 else None

RESTAURANTS=[
 ('napoli','Trattoria Napoli','napoli-qa@madar.test',[
   ('Pizza',[('Margherita','pizza',140,'Tomato sauce, mozzarella and fresh basil.'),('Pepperoni','pizza',185,'Beef pepperoni, mozzarella and oregano.'),('Quattro Formaggi','pizza',175,'Mozzarella, cheddar, roumy and blue cheese.'),('Chicken Ranch','pizza',195,'Grilled chicken, ranch sauce and sweetcorn.')]),
   ('Pasta',[('Penne Arrabbiata','rice_pasta',130,'Penne in spicy tomato sauce with garlic.'),('Fettuccine Alfredo','rice_pasta',160,'Creamy parmesan sauce with butter.'),('Lasagna Bolognese','rice_pasta',190,'Layered pasta with beef ragu and bechamel.'),('Seafood Linguine','rice_pasta',215,'Linguine with shrimp and white wine sauce.')]),
   ('Salads',[('Caesar Salad','salad',130,'Romaine, parmesan, croutons and caesar dressing.'),('Caprese','salad',120,'Tomato, mozzarella and basil with olive oil.'),('Rocket Parmesan','salad',110,'Rocket leaves with shaved parmesan.')]),
   ('Desserts',[('Tiramisu','baklava_dessert',115,'Coffee soaked sponge with mascarpone.'),('Panna Cotta','baklava_dessert',95,'Vanilla cream with berry sauce.')]),
 ]),
 ('grillhouse','Shawarma & Grill House','grill-qa@madar.test',[
   ('Grill',[('Mixed Grill','grilled_kebab',380,'Kofta, shish tawook and lamb chops with rice.'),('Kofta Kebab','grilled_kebab',220,'Charcoal grilled minced beef skewers with tahini.'),('Shish Tawook','grilled_kebab',210,'Marinated chicken skewers with garlic sauce.'),('Lamb Chops','grilled_kebab',340,'Grilled lamb chops with herbs.')]),
   ('Sandwiches',[('Beef Shawarma','shawarma_sandwich',85,'Shawarma beef, tahini and pickles in baladi bread.'),('Chicken Shawarma','shawarma_sandwich',75,'Chicken shawarma with garlic sauce.'),('Liver Sandwich','shawarma_sandwich',65,'Alexandrian style liver with pepper and lemon.'),('Falafel Sandwich','shawarma_sandwich',30,'Falafel, tahini, salad and pickles.')]),
   ('Koshary',[('Koshary Medium','koshary',60,'Rice, lentils, pasta and chickpeas with tomato sauce.'),('Koshary Large','koshary',80,'Rice, lentils, pasta and chickpeas with tomato sauce.'),('Koshary Special','koshary',95,'Large koshary with extra crispy onions and beef.')]),
   ('Rice & Pasta',[('Rice with Chicken','rice_pasta',130,'Baked rice with chicken and nuts.'),('Bechamel Pasta','rice_pasta',150,'Penne with bechamel sauce and minced beef.'),('Vegetable Pasta','rice_pasta',110,'Pasta with seasonal vegetables in tomato sauce.')]),
 ]),
 ('crispy','Crispy Chicken Co.','crispy-qa@madar.test',[
   ('Fried Chicken',[('Fried Chicken 4 Pieces','fried_chicken',180,'Crispy fried chicken with fries and coleslaw.'),('Chicken Strips','fried_chicken',160,'Breaded chicken strips with dipping sauce.'),('Spicy Wings','fried_chicken',145,'Hot buffalo wings with ranch dip.'),('Chicken Bucket 8 Pieces','fried_chicken',330,'Eight pieces of crispy chicken for sharing.')]),
   ('Burger',[('Beef Burger Classic','burger',120,'Angus beef patty, cheddar, lettuce and house sauce.'),('Double Cheese Burger','burger',165,'Two beef patties with double cheddar and pickles.'),('Crispy Chicken Burger','burger',140,'Fried chicken fillet, coleslaw and spicy mayo.'),('Mushroom Swiss Burger','burger',175,'Beef patty, sauteed mushrooms and Swiss cheese.')]),
   ('Sandwiches',[('Chicken Fillet Sandwich','shawarma_sandwich',70,'Grilled chicken fillet with lettuce and mayo.'),('Crispy Zinger','shawarma_sandwich',80,'Spicy crispy chicken in a sesame bun.')]),
   ('Cold Drinks',[('Iced Coffee','iced_drink',60,'Cold brew coffee with milk and ice.'),('Lemon Mint','iced_drink',40,'Fresh lemon juice with mint and ice.'),('Cola','iced_drink',25,'Chilled soft drink can.')]),
 ]),
 ('sweetsip','Sweet & Sip','sweetsip-qa@madar.test',[
   ('Desserts',[('Baklava Plate','baklava_dessert',120,'Pistachio baklava with honey syrup.'),('Om Ali','baklava_dessert',95,'Baked milk dessert with nuts and raisins.'),('Rice Pudding','baklava_dessert',60,'Creamy rice pudding with cinnamon.'),('Basbousa','baklava_dessert',55,'Semolina cake with coconut and syrup.')]),
   ('Hot Drinks',[('Turkish Coffee','tea_cup',35,'Finely ground coffee brewed on the stove.'),('Tea','tea_cup',20,'Black tea with fresh mint on request.'),('Espresso','tea_cup',40,'Single shot of dark roast espresso.'),('Hot Chocolate','tea_cup',45,'Milk with dark chocolate and cream.')]),
   ('Cold Drinks',[('Iced Latte','iced_drink',65,'Espresso with cold milk over ice.'),('Lemon Mint','iced_drink',40,'Fresh lemon juice with mint and ice.'),('Cola','iced_drink',25,'Chilled soft drink can.')]),
   ('Juices',[('Orange Juice','orange_juice',45,'Freshly squeezed orange juice.'),('Mango Juice','orange_juice',55,'Seasonal mango juice, no added sugar.'),('Strawberry Juice','orange_juice',50,'Fresh strawberries blended with ice.'),('Sugarcane Juice','orange_juice',30,'Fresh pressed sugarcane juice.')]),
 ]),
]
out={}
ensure_photos()
for key,name,email,cats in RESTAURANTS:
    st,res=req('restaurant/auth/register','POST',{'restaurantName':name,'email':email,'password':'strongpass123'})
    if st!=201:
        st2,login=req('restaurant/auth/login','POST',{'email':email,'password':'strongpass123'})
        if st2!=200: print('ACCOUNT FAIL', name, st, res); continue
        token=login['data']['token']; acct=login['data']['account']
    else:
        token=res['data']['token']; acct=res['data']['account']
    rid=acct['restaurantId']
    print('account', name, rid, flush=True)
    # cover + logo images for the restaurant record
    cover=upload(token,os.path.join(IMG_DIR, 'pizza_0.jpg'))
    logo=upload(token,os.path.join(IMG_DIR, 'burger_0.jpg'))
    req(f'restaurants/{rid}','PATCH',{'image':cover},token=token)
    imgs={}
    for cname,items in cats:
        key_img=items[0][1]
        urls=[upload(token, os.path.join(IMG_DIR, f'{key_img}_{i}.jpg')) for i in range(2)]
        urls=[u for u in urls if u]
        imgs[cname]=urls
        cid=f'{key}-'+cname.lower().replace(' & ','-').replace(' ','-')
        st,res=req('admin/categories','POST',{'id':cid,'name':cname,'icon':'food','image':urls[0] if urls else None,'description':'','isActive':True},token=token)
        print('  cat', cname, st, flush=True)
        for i,(pname,_,price,desc) in enumerate(items):
            slug='-'.join(w.lower() for w in pname.replace('&','').split() if w.isalnum())
            st2,_=req('admin/dishes','POST',{'id':f'{cid}-{slug}','name':pname,'categoryId':cid,'priceEgp':price,'description':desc,
              'image':urls[i % len(urls)] if urls else None,'stockQuantity':15+i*5,'unit':'Piece','calories':250+i*40,
              'prepTimeMinutes':10+i*4,'tags':[],'isAvailable':True,'isFeatured':False,'inStock':True},token=token)
            if st2 not in (200,201): print('   dish fail', pname, st2, flush=True)
    out[key]={'email':email,'token':token,'restaurantId':rid,'name':name,'cover':cover,'logo':logo}
json.dump(out, open('/tmp/four.json','w'), indent=1)
print('accounts done', len(out), flush=True)
