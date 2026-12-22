@echo off

mkdir cypress\integration\cards.feature 2>nul
mkdir cypress\integration\carousel.feature 2>nul
mkdir cypress\integration\cart.feature 2>nul
mkdir cypress\integration\commands_utils.feature 2>nul
mkdir cypress\integration\contact.feature 2>nul
mkdir cypress\integration\example.feature 2>nul
mkdir cypress\integration\header.feature 2>nul
mkdir cypress\integration\log_in.feature 2>nul
mkdir cypress\integration\place_order.feature 2>nul
mkdir cypress\integration\product.feature 2>nul
mkdir cypress\integration\purchase.feature 2>nul
mkdir cypress\integration\sign_up.feature 2>nul

mkdir cypress\integration\features\cards 2>nul
mkdir cypress\integration\features\carousel 2>nul
mkdir cypress\integration\features\cart 2>nul
mkdir cypress\integration\features\commands_utils 2>nul
mkdir cypress\integration\features\contact 2>nul
mkdir cypress\integration\features\example 2>nul
mkdir cypress\integration\features\header 2>nul
mkdir cypress\integration\features\login 2>nul
mkdir cypress\integration\features\place_order 2>nul
mkdir cypress\integration\features\product 2>nul
mkdir cypress\integration\features\purchase 2>nul
mkdir cypress\integration\features\sign_up 2>nul

type nul > cypress\integration\features\cards\cards.js
type nul > cypress\integration\features\carousel\carousel.js
type nul > cypress\integration\features\cart\cart.js
type nul > cypress\integration\features\commands_utils\commands_utils.js
type nul > cypress\integration\features\contact\contact.js
type nul > cypress\integration\features\example\example.js
type nul > cypress\integration\features\header\header.js
type nul > cypress\integration\features\login\login.js
type nul > cypress\integration\features\place_order\place_order.js
type nul > cypress\integration\features\product\product.js
type nul > cypress\integration\features\purchase\purchase.js
type nul > cypress\integration\features\sign_up\sign_up.js

type nul > cypress\support\utils.js
type nul > cypress\support\locators.js

mkdir cypress\support\pagesObject 2>nul
type nul > cypress\support\pagesObject\CartPage.js
type nul > cypress\support\pagesObject\CommandsUtilsPage.js
type nul > cypress\support\pagesObject\ContactWindow.js
type nul > cypress\support\pagesObject\ExamplePage.js
type nul > cypress\support\pagesObject\HomePage.js
type nul > cypress\support\pagesObject\LoginWindow.js
type nul > cypress\support\pagesObject\PlaceOrderWindow.js
type nul > cypress\support\pagesObject\ProductPage.js
type nul > cypress\support\pagesObject\PurchaseWindow.js
type nul > cypress\support\pagesObject\SignupWindow.js

echo Cypress project demoblaze structure created successfully
pause
