# Lab 10 development feature checklist

This checklist follows the instructor's feature list. Points are **requested**, not awarded. Marker judgment determines final credit. Hosting and features not shown below are not claimed. The maximum Lab 10 mark is 50 plus up to 10 bonus marks.

| Category | Feature | Requested points | Evidence |
| --- | --- | ---: | --- |
| Documentation | Executive summary | 2 | `README-Lab10.md` |
| Documentation | System features | 2 | `README-Lab10.md` |
| Documentation | Web and AI source list | 3 | `README-Lab10.md`; add this chat's share URL before submission |
| Documentation | Walkthrough with screenshots | 8 | `docs/WALKTHROUGH.md` and `docs/screenshots/` |
| Main page | Name search, category browse, product list | 3 | `shop/index.jsp`, `shop/listprod.jsp` |
| Main page | Images in product list | 1 | `shop/listprod.jsp`, `shop/img/product-*.jpg` |
| Main page | Menu and logged-in user | 2 | `shop/header.jsp` |
| Main page | Products based on sales | 2 | `shop/index.jsp` |
| Main page | User-friendly layout | 2 | `shop/style.css` |
| Main page | Recommendation based on prior orders | 4 | `shop/index.jsp` |
| Cart | Add, view, update, remove, formatting | 5 | `shop/addcart.jsp`, `shop/showcart.jsp`, `shop/updatecart.jsp` |
| Checkout | Customer ID, delivery/payment info, validation | 5 | `shop/checkout.jsp`, `shop/order.jsp` |
| Detail | Description and database image | 2 | `shop/product.jsp`, `shop/displayImage.jsp` |
| Accounts | Create, validate, edit, login/logout, own orders | 8 | `shop/register.jsp`, `shop/editAccount.jsp`, `shop/validateLogin.jsp`, `shop/myorders.jsp` |
| Reviews | Enter, display, one review per purchaser per product | 5 | `shop/product.jsp`, `shop/saveReview.jsp`, unique SQL index |
| Inventory | Display and edit by warehouse | 5 | `shop/product.jsp`, `shop/inventory.jsp` |
| Admin | Login protection, sales report and graph | 5 | `shop/adminAuth.jsp`, `shop/admin.jsp` |
| Admin | Add/update/delete product | 4 | `shop/adminProducts.jsp` |
| Admin | Change order status/ship | 1 | `shop/listorder.jsp`, `shop/ship.jsp` |
| Admin | Database restore | 1 | `shop/loaddata.jsp` |

**Total requested: 70 points before the course cap.** The source list's conversation URL is pending, so do not assume all three source-list points until it is filled. The course caps the awarded total at 60. The application has a [public URL](https://cosc304finalproject.netlify.app/shop/) through Netlify, but Tomcat and SQL Server still run on a local Mac; the 10 cloud-hosting points are not claimed.
