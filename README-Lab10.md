# COSC 304 Lab 10 — Atelier Desk

**Live application:** https://cosc304finalproject.netlify.app/shop/

**Source repository:** https://github.com/SelenaJiangSR/cosc304-lab10-atelier-desk

**Final report PDF for Canvas:** [docs/Atelier-Desk-Final-Report.pdf](docs/Atelier-Desk-Final-Report.pdf)

The live application can be opened from another computer in a regular browser without a Netlify or ngrok account. It serves the original Java/JSP and SQL Server application, not a static copy. Its availability depends on this Mac remaining awake with Docker Desktop and the ngrok tunnel running; Netlify provides the public URL and proxies requests to this local backend.

## Executive summary

Atelier Desk is a Java/JSP and SQL Server web store for desk accessories, stationery and art supplies. It extends the Lab 9 Java/JSP project. Customers can browse 29 products, search by name or category, inspect an item, build a cart, create an account, place an order with shipping and demo payment details, review purchased items, and see their order history. Administrators can inspect all orders, ship them from the main warehouse, manage products and stock, view daily sales, and restore the demo data. A customer can only review an item they purchased, once per item.

The visual catalog uses locally stored photorealistic JPEG product images generated with OpenAI image generation. The seeded order and product IDs remain compatible with the Lab 9 shipping exercise. Product names, descriptions and categories differ from the instructor's grocery sample. The home page uses sales quantities for best sellers and a signed-in customer's purchased categories for recommendations.

## Run locally

Requires Docker Desktop. From this directory:

```sh
cp .env.example .env
# Edit .env and set private COSC304_DB_PASSWORD and COSC304_ADMIN_PASSWORD values before starting.
COSC304_APP_PORT=8086 COSC304_SQL_PORT=1436 COSC304_APP_CONTAINER=cosc304-lab10-app COSC304_SQL_CONTAINER=cosc304-lab10-db docker compose up -d --build
```

Open **http://localhost:8086/shop/**. The database initializes from `ddl/SQLServer_orderdb.ddl` on a fresh Docker volume. After changing the DDL with an existing volume, sign in as admin and use **Reset demo database**, or remove the *Lab 10 project volume* and start again. Reset deletes data created after initialization.

The local site URL is `http://localhost:8086/shop/`. The public site URL is **https://cosc304finalproject.netlify.app/shop/**. The public URL is available only while this computer, Docker Desktop, and the ngrok tunnel remain running.

### Deployment compatibility

This version needs Tomcat to execute JSP pages and SQL Server to store data. Importing the repository directly into Netlify will not run that backend. Netlify's [server runtime](https://docs.netlify.com/build/server/get-started/) uses Node.js. A public Netlify URL can proxy to the Docker stack through an HTTPS tunnel while this computer, Docker Desktop, and the tunnel remain running. The backend still runs on this computer.

To bring the public site back after a restart, open Docker Desktop, then run `sh start-public-site.sh` from this directory and leave that Terminal window open. The script uses a local ngrok binary in `.local/ngrok` and the account token saved in the local ngrok configuration. Neither the binary nor the token is committed to GitHub. The assigned ngrok domain is fixed, so the Netlify URL stays the same when the tunnel restarts. When the Mac sleeps or is off, the public URL cannot reach Tomcat.

## Demo accounts

| Role | Username | Password | Use |
| --- | --- | --- | --- |
| Administrator | `arnold` | Provide `COSC304_ADMIN_PASSWORD` privately with the Canvas submission; the value is in the local, untracked `.env` file | Dashboard, orders, shipping, products, inventory, reset |
| Customer | `bobby` | `304Bobby!` | Order history and reviews of purchased products |
| Customer without orders | `darren` | `304Darren!` | Empty order history |

The checkout page requests a customer ID and password. Seeded IDs are `arnold` = 1, `bobby` = 2 and `darren` = 4. New accounts receive the next ID. Payment fields are a course demo: only the method and last four digits are stored. Do not enter a full card number.

## System features and files

- Catalog search and categories: `shop/listprod.jsp`; dynamic best sellers and recommendations: `shop/index.jsp`.
- Cart, validation and checkout: `shop/addcart.jsp`, `shop/showcart.jsp`, `shop/updatecart.jsp`, `shop/checkout.jsp`, `shop/order.jsp`.
- Login, registration and account updates: `shop/validateLogin.jsp`, `shop/register.jsp`, `shop/editAccount.jsp`, `shop/passwordUtil.jsp`.
- Purchase-gated reviews and stock display: `shop/product.jsp`, `shop/saveReview.jsp`.
- Admin permissions, sales chart, products, stock and shipping: `shop/adminAuth.jsp`, `shop/admin.jsp`, `shop/adminProducts.jsp`, `shop/inventory.jsp`, `shop/listorder.jsp`, `shop/ship.jsp`.
- Original catalog data and SQL constraints: `ddl/SQLServer_orderdb.ddl`; product images: `shop/img/product-*.jpg`.

New passwords use salted PBKDF2 hashes. The original Lab 9 seeded customer accounts retain their course-provided plaintext passwords for compatibility. Administrator login uses a separate local secret because the seed password is present in the published SQL script. This demo must not be used as a public production payment system.

## Submission guide

Upload the [final report PDF](docs/Atelier-Desk-Final-Report.pdf) to Canvas and paste both the [source repository](https://github.com/SelenaJiangSR/cosc304-lab10-atelier-desk) and the [live application](https://cosc304finalproject.netlify.app/shop/) URLs into the submission comment. The PDF includes the feature list and screenshot walkthrough. If the marker needs to test administrator features, provide the current `COSC304_ADMIN_PASSWORD` from `.env` in the Canvas submission comment, never in this public repository. Keep the Mac awake with Docker Desktop and ngrok running during marking.

## AI and internet sources

- [COSC 304 Lab 10 instructions](https://github.com/rlawrenc/cosc_304/tree/main/labs/lab10)
- [COSC 304 Lab 9 instructions](https://github.com/rlawrenc/cosc_304/tree/main/labs/lab9)
- OpenAI Codex desktop chat used to develop this Lab 10 continuation on 2026-11-30. The student has not provided a public conversation URL.
- OpenAI image generation was used in this chat to create the 29 fictional product photos and the Atelier Desk logo. The product photos are generated illustrations in a photographic style, not photographs of real merchandise.
- No code from other current or past students was used.
