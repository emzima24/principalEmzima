import {
  Given,
  When,
  And,
  Then
} from "cypress-cucumber-preprocessor/steps";

const CATEGORY = 'selectedCategory';
const SELECTED_PRODUCT = 'selectedProductName';
Given('I open the {string} website', () => {
  cy.CommandsUtilsPage.goMainUrl();
});

When("I select {string} category", (categoryName) => {
  cy.CommandsUtilsPage.clickCategoryByNameOrRandom(categoryName);
});

Then("A JSON file should be generated with {string} products in it", (length) => {
  cy.CommandsUtilsPage.getAlias(CATEGORY).should('exist').then((categoryName) => {
    cy.CommandsUtilsPage.saveProductsByCategory(categoryName).then(({
      filePath,
      products
    }) => {
      expect(products).to.have.length(Number(length));

      cy.CommandsUtilsPage.readJsonFile(filePath)
        .should('exist')
        .its('length')
        .should('eq', Number(length));
    });
  });
});

And('I click on the image of the card of a random product.', () => {
  cy.CommandsUtilsPage.clickProductByImageRandom();
});

Then('I should be taken to the product page', () => {
  cy.CommandsUtilsPage.getAlias(SELECTED_PRODUCT).then(expectedName => {
    cy.CommandsUtilsPage.getProductDataFromFixtures(expectedName).then(productData => {
      cy.CommandsUtilsPage.getProductTitleOnProd().should('eq', expectedName);
      cy.CommandsUtilsPage.getProductPriceOnProd().should('contain', productData.price);
      cy.CommandsUtilsPage.getProductDescriptionOnProd().should('eq', productData.description);
    });
  });
});

And('I click on the image of the card of a random product', () => {
  cy.CommandsUtilsPage.clickProductByImageRandom();
});

And('I click a random product by title', () => {
  cy.CommandsUtilsPage.clickProductByTitleRandom();
});

And('I search and click on {string}', (productName) => {
  cy.CommandsUtilsPage.clickProductByTitleWithNextButton(productName);
});

When('I add between {string} and {string} products randomly to the cart, {string}', (min, max, isRepeatProduct) => {
  const IS_REPEAT_PRODUCT = isRepeatProduct === 'true';
  cy.CommandsUtilsPage.clickRandomMultipleProductsWithNextButton(parseInt(min, 10), parseInt(max, 10), IS_REPEAT_PRODUCT);
});

And('I click on the cart button', () => {
  cy.CommandsUtilsPage.clickCart();
});

Then('I should see the products in the car', () => {
  const SELECTED_PRODUCTS = Cypress.env("selectedProductName") || [];
  const EXPECTED_TITLES = SELECTED_PRODUCTS.map(p => String(p).trim());

  cy.log('Productos seleccionados:', JSON.stringify(EXPECTED_TITLES));
  cy.log(`Cantidad real de productos seleccionados: ${EXPECTED_TITLES.length}`);
  EXPECTED_TITLES.forEach((p, i) => cy.log(`Esperado [${i}]: "${p}"`));

  cy.CommandsUtilsPage.getListProductsInCart().then((products) => {
    const CART_TITLES = products.map(p => String(p.title).trim());
    cy.log('Productos en carrito:' + CART_TITLES);
    CART_TITLES.forEach((p, i) => cy.log(`Carro [${i}]: "${p}"`));

    const SORTED_CART = [...CART_TITLES].sort();
    const SORTED_EXPECTED = [...EXPECTED_TITLES].sort();

    cy.log("Ordenados carrito: " + JSON.stringify(SORTED_CART));
    cy.log("Ordenados esperados: " + JSON.stringify(SORTED_EXPECTED));

    expect(SORTED_CART.length).to.equal(SORTED_EXPECTED.length,
      `La cantidad de productos en el carrito (${SORTED_CART.length}) no coincide con la cantidad seleccionada (${SORTED_EXPECTED.length})`);

    expect(SORTED_CART, 'Los productos en el carrito no coinciden con los seleccionados')
      .to.deep.equal(SORTED_EXPECTED);

  });
});

Given('I\'m in the shopping cart and there are between {string} and {string} products in it, {string},{string} {string}', (min, max, isRepeatProduct, isEnsureRepeated,titleProduct) => {
  cy.CommandsUtilsPage.goMainUrl();
  const IS_REPEAT_PRODUCT = isRepeatProduct === 'true';
  const IS_ENSURE_REPEATED = isEnsureRepeated === 'true';
  cy.CommandsUtilsPage.clickRandomMultipleProductsWithNextButton(parseInt(min, 10), parseInt(max, 10), IS_REPEAT_PRODUCT,IS_ENSURE_REPEATED,titleProduct);
  cy.CommandsUtilsPage.clickCart();
});

When('I click the delete link to remove the item by row position {string} or product title {string}', (position, titleProduct) => {
  cy.CommandsUtilsPage.getListProductsInCart().then((products) => {
    const CART_TITLES = products.map(p => String(p.title).trim());
  });
  cy.CommandsUtilsPage.clickDeleteFromCart(position, titleProduct);
});

Then('You should see a smaller quantity of products in your shopping cart', () => {
  cy.CommandsUtilsPage.getAlias('qtyAdded').then(expectedQty => {
    cy.CommandsUtilsPage.getListProductsInCart().then(cartProducts => {
      const CART_TITLES_AFTER_DELETE = cartProducts.map(p => p.title);
      cy.log(`Cantidad esperada luego de borrar: ${expectedQty}`);
      cy.log(`Cantidad real en carrito: ${CART_TITLES_AFTER_DELETE.length}`);
      expect(CART_TITLES_AFTER_DELETE.length).to.equal(expectedQty);
    });
  });
});