#!/bin/bash

#Include utils
source ../utils/utils.sh

kata="nvimdiff-exercise"
make-exercise-repo

# 1. The common ancestor (BASE) on master
cat > dessert.txt <<'EOF'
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
EOF
cat > menu.txt <<'EOF'
# Starters
Appetizer: Salad

# Mains
Main: Pasta

# Desserts
Dessert: Cake

# Drinks
Drink: Water
EOF
cat > ingredients.txt <<'EOF'
Flour
Sugar
Eggs
Milk
Butter
EOF
cat > specials.txt <<'EOF'
Monday: Pancakes
Friday: Waffles
EOF
git add dessert.txt menu.txt ingredients.txt specials.txt
git commit -m "Initial menu"

# 2. feature-vanilla: starts from the initial commit, used for the rebase part
git checkout -b feature-vanilla
sed -i.bak 's/^Flavor: Vanilla$/Flavor: Vanilla Bean/' dessert.txt && rm dessert.txt.bak
git commit -am "Use real vanilla beans"
sed -i.bak 's/^Drink: Water$/Drink: Coffee/' menu.txt && rm menu.txt.bak
git commit -am "Serve coffee with dessert"

# 3. feature-strawberry: your local work
git checkout master
git checkout -b feature-strawberry
cat > dessert.txt <<'EOF'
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
EOF
cat > menu.txt <<'EOF'
# Starters
Appetizer: Salad

# Mains
Main: Steak

# Desserts
Dessert: Cake

# Drinks
Drink: Lemonade
EOF
echo -e "Strawberries\nCream" >> ingredients.txt
echo "Wednesday: Strawberry shortcake" >> specials.txt
git commit -am "Strawberry season"

# 4. feature-chocolate: what a colleague pushed
git checkout master
git checkout -b feature-chocolate
cat > dessert.txt <<'EOF'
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
EOF
cat > menu.txt <<'EOF'
# Starters
Appetizer: Bruschetta

# Mains
Main: Pizza

# Desserts
Dessert: Cake

# Drinks
Drink: Wine
EOF
echo -e "Cocoa\nDark Chocolate" >> ingredients.txt
git commit -am "Chocolate everything"
git rm -q specials.txt
git commit -m "Remove specials, they are now on the menu"

# 5. Your work is already on master, the colleague's work is not
git checkout master
git merge feature-strawberry --ff-only
