#!/bin/bash

touch -p cypress/integration/{cards.feature,carousel.feature,cart.feature,commands_utils.feature,contact.feature,example.feature,header.feature,log_in.feature,place_order.feature,product.feature,purchase.feature,sign_up.feature}

mkdir -p cypress/integration/features/{cards,carousel,cart,commands_utils,contact,example,header,login,place_order,product,purchase,sign_up}

touch cypress/integration/{cards/cards.js,carousel/carousel.js,cart/cart.js,commands_utils/commands_utils.js,contact/contact.js,example/example.js,header/header.js,login/login.js,place_order/place_order.js,product/product.js,purchase/purchase.js,sign_up/sign_up.js}

touch cypress/support/{{utils.js,locators.js}}

mkdir -p cypress/support/pagesObject

touch cypress/support/pagesObject/{CartPage.js,CommandsUtilsPage.js,ContactWindow.js,ExamplePage.js,HomePage.js,LoginWindow.js,PlaceOrderWindow.js,ProductPage.js,PurchaseWindow.js,SignupWindow.js}

echo "Cypress project demoblaze structure created successfully"
