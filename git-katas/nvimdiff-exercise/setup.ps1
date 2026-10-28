. ..\utils\make-exercise-repo.ps1

# 1. The common ancestor (BASE) on master
Set-Content -Path dessert.txt -Value @'
# Dessert of the day
Base: Ice Cream
Flavor: Vanilla
Description: Creamy and fresh
Allergens: Milk
Served: All day
Chef: Maria

# Extras
Sauce: None
Topping: None
Spoon: Yes
Napkin: Yes
Wafer: No
Water: On request

# Serving
Container: Cone
Temperature: Frozen
Plate: White
Garnish: Mint leaf
Portion: Small

# Pricing
Price: 3 EUR
'@
Set-Content -Path menu.txt -Value @'
# Starters
Appetizer: Salad

# Mains
Main: Pasta

# Desserts
Dessert: Cake

# Drinks
Drink: Water
'@
Set-Content -Path ingredients.txt -Value @'
Flour
Sugar
Eggs
Milk
Butter
'@
Set-Content -Path specials.txt -Value @'
Monday: Pancakes
Friday: Waffles
'@
git add dessert.txt menu.txt ingredients.txt specials.txt
git commit -m "Initial menu"

# 2. feature-vanilla: starts from the initial commit, used for the rebase part
git checkout -b feature-vanilla
(Get-Content dessert.txt) -replace '^Flavor: Vanilla$', 'Flavor: Vanilla Bean' | Set-Content dessert.txt
git commit -am "Use real vanilla beans"
(Get-Content menu.txt) -replace '^Drink: Water$', 'Drink: Coffee' | Set-Content menu.txt
git commit -am "Serve coffee with dessert"

# 3. feature-strawberry: your local work
git checkout master
git checkout -b feature-strawberry
Set-Content -Path dessert.txt -Value @'
# Dessert of the day
Base: Ice Cream
Flavor: Strawberry
Description: Creamy and fresh
Allergens: Milk
Served: All day
Chef: Maria

# Extras
Sauce: None
Topping: Chocolate Chips
Spoon: Yes
Napkin: Yes
Wafer: No
Water: On request

# Serving
Container: Cup
Temperature: Frozen
Plate: White
Garnish: Mint leaf
Portion: Large

# Pricing
Price: 3 EUR
'@
Set-Content -Path menu.txt -Value @'
# Starters
Appetizer: Salad

# Mains
Main: Steak

# Desserts
Dessert: Cake

# Drinks
Drink: Lemonade
'@
Add-Content -Path ingredients.txt -Value "Strawberries", "Cream"
Add-Content -Path specials.txt -Value "Wednesday: Strawberry shortcake"
git commit -am "Strawberry season"

# 4. feature-chocolate: what a colleague pushed
git checkout master
git checkout -b feature-chocolate
Set-Content -Path dessert.txt -Value @'
# Dessert of the day
Base: Ice Cream
Flavor: Chocolate
Description: Creamy and fresh
Allergens: Milk
Served: All day
Chef: Maria

# Extras
Sauce: Fudge
Topping: Sprinkles
Spoon: Yes
Napkin: Yes
Wafer: No
Water: On request

# Serving
Container: Bowl
Temperature: Frozen
Plate: White
Garnish: Mint leaf
Portion: Small

# Pricing
Price: 4 EUR
'@
Set-Content -Path menu.txt -Value @'
# Starters
Appetizer: Bruschetta

# Mains
Main: Pizza

# Desserts
Dessert: Cake

# Drinks
Drink: Wine
'@
Add-Content -Path ingredients.txt -Value "Cocoa", "Dark Chocolate"
git commit -am "Chocolate everything"
git rm -q specials.txt
git commit -m "Remove specials, they are now on the menu"

# 5. Your work is already on master, the colleague's work is not
git checkout master
git merge feature-strawberry --ff-only
