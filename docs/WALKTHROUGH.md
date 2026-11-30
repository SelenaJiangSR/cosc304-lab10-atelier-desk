# Marker walkthrough

Open the [public application](https://cosc304finalproject.netlify.app/shop/) from any computer. It works while the host Mac, Docker Desktop, and ngrok tunnel are running. For a local fallback, start the Docker stack using `README-Lab10.md`, then open `http://localhost:8086/shop/`.
The screenshots were captured during an end-to-end test. The delivered database was then reset to its five original demo orders and no reviews; repeat the steps below to recreate test records.

## 1. Home and catalog

The home page has quick search, category links and products ranked by quantities in existing orders. The catalog lists local product images, names, categories and prices. Search for **Oak Desk Tray**; open it to see the description, inventory and database-backed image. A signed-in customer with order history also sees a recommendation based on purchased categories.

![Home page](screenshots/home.png)

![Catalog](screenshots/listprod.png)

![Product detail, stock and reviews](screenshots/product.png)

## 2. Customer and checkout

Select **Log in**. Use `bobby` / `304Bobby!`, or create a new account. The **My orders** page lists only that customer's orders. Add a product to the cart, update its quantity or remove it. At checkout enter the customer ID and password, delivery address, payment method and only a demo last-four value. The server validates input and recalculates prices from the database before saving the order.

![Checkout form](screenshots/checkout.png)

Purchased products expose a review form on their detail page. The server rejects reviews from non-purchasers, and a unique database index prevents a second review by the same customer on the same product.

## 3. Administrator

Log out, then sign in as `arnold` using the administrator password supplied privately with the Canvas submission. The password is stored in the student's local, untracked `.env` file; the original seed password is disabled for administrator login on the public site. The **Admin dashboard** shows total sales by date and a bar chart. **Orders and shipping** lists orders; choose **Ship from main warehouse** to create a shipment and decrease inventory. Order #1 has sufficient seeded inventory. Order #3 demonstrates the insufficient-stock message. **Inventory** edits stock quantities. **Manage products** adds, updates and deletes products when no order references them. **Reset demo database** restores the initial dataset after confirmation.

![Administrator dashboard and chart](screenshots/admin.png)

Admin pages return HTTP 403 for signed-in non-admin customers; anonymous visitors are directed to login. Shipping only accepts POST. The reset page is admin-only.
