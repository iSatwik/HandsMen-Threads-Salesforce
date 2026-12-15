# HandsMen Threads – Demo Video Script

**Length:** about 8–9 minutes  •  **Format:** screen recording with your voice  •  **Tone:** calm, confident, like explaining to a client

---

## Before you hit record (5 minutes of prep)

- [ ] Log in to your Salesforce org and open the **HandsMen Threads** app (App Launcher → HandsMen Threads).
- [ ] Open these tabs in order so you can switch quickly:
  1. HandsMen Threads app (home)
  2. Setup → Object Manager
  3. Gmail (your satwik.tadoori inbox)
  4. Developer Console
- [ ] In Gmail, open any older Salesforce email → **Report as not spam**, so new emails land in your inbox.
- [ ] Check that the **Bespoke Navy Suit** inventory has at least **600** in stock (Inventorys tab). If not, edit it to 1000.
- [ ] Close WhatsApp, notifications and other noisy tabs. Zoom the browser to 90% so more fits on screen.
- [ ] Recorder: OBS Studio or Xbox Game Bar (**Win + Alt + R**). Record at 1080p with your microphone on.

> **Tip:** speak a bit slower than normal. If you stumble, pause for 2 seconds and repeat the sentence. You can cut it later.

---

## Scene 1 – Introduction (0:00 – 0:40)

**On screen:** HandsMen Threads app home page.

**Say:**
> "Hello everyone, I'm **Tadoori Satwik**, a B.Tech Computer Science student at **Geethanjali College of Engineering and Technology**, Hyderabad.
> This is my SkillWallet Salesforce internship project, **HandsMen Threads – Elevating the Art of Sophistication in Men's Fashion**.
>
> HandsMen Threads is a premium men's fashion brand. They wanted one Salesforce platform to manage their **customers, products, orders, inventory and marketing campaigns**, keep their data accurate, and automate their daily work.
>
> In this demo I'll walk through the **data model, data quality rules, security setup, email automation, flows, Apex triggers and batch jobs**, and show everything working live."

---

## Scene 2 – The business problem (0:40 – 1:15)

**On screen:** stay on the app home, or briefly show the SkillWallet project Overview page.

**Say:**
> "The business had four main requirements:
> **One**, when an order is confirmed, the customer should automatically get a confirmation email.
> **Two**, a loyalty program: customers become Bronze, Silver or Gold based on how much they've purchased.
> **Three**, when stock of any product drops below five units, the warehouse team should get an alert.
> **And four**, every night at midnight the system should process bulk updates and keep inventory accurate.
> Let me show how I built each of these."

---

## Scene 3 – Data model: objects and relationships (1:15 – 2:30)

**On screen:** Setup → **Object Manager** → type **HandsMen** in Quick Find.

**Say:**
> "I started with the data model. I created **five custom objects**: HandsMen Customer, HandsMen Product, HandsMen Order, Inventory and Marketing Campaign."

**Click:** HandsMen Order → **Fields & Relationships**.

**Say:**
> "The HandsMen Order object is the centre of the system. It has a **lookup to the Customer** and a **lookup to the Product**, plus Quantity, Status (Pending, Confirmed or Rejection) and Total Amount.
> Order numbers are **auto-numbered** in the format O-0001."

**Click:** back → **Inventory** → Fields & Relationships.

**Say:**
> "Inventory is linked to Product with a **master-detail relationship**, so every inventory record must belong to a product, and if a product is deleted its inventory goes with it.
> I also added a **formula field, Stock Status**, which shows *Available* when stock is above 10, and *Low Stock* otherwise."

**Click:** back → **HandsMen Customer** → Fields & Relationships.

**Say:**
> "On the customer I have First Name, Last Name, and a **Full Name formula** that joins them, plus Email, Phone, **Loyalty Status** as a picklist with Gold, Silver and Bronze, and Total Purchases."

---

## Scene 4 – The Lightning app (2:30 – 2:50)

**On screen:** switch to the HandsMen Threads app tab. Hover over the navigation bar.

**Say:**
> "All of this is packaged in a custom **Lightning App, HandsMen Threads**, with tabs for every object, plus Reports, Dashboards, Accounts and Contacts, so the team has everything in one place."

---

## Scene 5 – Data quality: validation rules (2:50 – 3:50)

**Click:** **HandsMen Customers** tab → **New**.
Fill in: Name `Test User`, First Name `Test`, Last Name `User`, Email **`test@yahoo.com`** → **Save**.

**Say (when the error appears):**
> "Data quality is enforced directly from the UI. The business only accepts Gmail addresses, so if I enter a Yahoo email, the validation rule stops me: *Please fill Correct Gmail*."

**Click:** Cancel. Go to **HandsMen Orders** → **New**.
Product: `Bespoke Navy Suit`, Customer: `Satwik Tadoori`, Status: **Confirmed**, Quantity: **100** → **Save**.

**Say:**
> "Orders have business rules too. My Apex trigger checks quantities: a **confirmed order must be more than 500 units**, a pending order more than 200, and a rejected order must be zero. Here I tried to confirm only 100 units, so it's blocked."

**Click:** Cancel.

**Say:**
> "There are also rules that stop the total amount from being zero or negative, and stop inventory from dropping to zero or below."

---

## Scene 6 – Security model (3:50 – 4:50)

**On screen:** Setup → Quick Find **Roles** → **Set Up Roles** → Expand All.

**Say:**
> "Next, security. Under the CEO I created three roles: **Sales, Inventory and Marketing**, which control who can see whose records."

**Click:** Quick Find **Users** → Users.

**Say:**
> "I created users for each team: **Niklaus Mikaelson** in Sales, **Kol Mikaelson** in Inventory, **Rebekah** in Marketing and **Elijah** in Sales. They use the **Platform 1** profile, which I cloned and gave access to products and inventory."

**Click:** Quick Find **Permission Sets** → **Permission_Platform_1** → Object Settings.

**Say:**
> "Extra access is given with a permission set, **Permission_Platform_1**, which grants full read, create, edit and delete on Customers and Orders. I assigned it to Niklaus. This follows the principle of least privilege: the profile gives basic access, and the permission set adds more only where it's needed."

---

## Scene 7 – Live demo: order confirmation (4:50 – 6:20)  ⭐ main highlight

**Click:** **HandsMen Orders** → **New**.
Product: **Bespoke Navy Suit**, Customer: **Satwik Tadoori**, Status: **Pending**, Quantity: **600**. Leave Total Amount empty → **Save**.

**Say:**
> "Now the main flow. A customer places a bulk order of 600 suits. Notice that I didn't type the total amount."

**Point at:** Total Amount on the saved record.

> "The **OrderTotalTrigger** calculated it automatically: quantity times the product price. It also copied the customer's email onto the order."

**Before confirming:** open the **Inventorys** tab in a new browser tab and note the suit stock (for example 1000). Switch back.

**Click:** Edit → Status **Confirmed** → **Save**.

**Say:**
> "Now I confirm the order. Three automations run at once:
> **First**, the **Order Confirmation Flow**, a record-triggered flow, sends the customer an email.
> **Second**, the **StockDeductionTrigger** reduces the inventory.
> **Third**, the customer's total purchases are updated, which updates their loyalty status."

**Switch to:** Gmail → refresh → open **"Your Order has been Confirmed!"**

**Say:**
> "Here's the confirmation email, with the order number, product, quantity and total amount, sent automatically using my email template and email alert."

**Switch to:** Inventorys tab → refresh.

**Say:**
> "The suit stock dropped by 600, from 1000 to 400."

**Switch to:** HandsMen Customers → **Satwik Tadoori**.

**Say:**
> "And the customer's Total Purchases went up, so the Loyalty Status is now **Gold**."

---

## Scene 8 – Live demo: low-stock alert (6:20 – 7:10)

**Click:** Inventorys → open the **Bespoke Navy Suit** record → edit **Stock Quantity** to **4** → **Save**.

**Say:**
> "Now let's say stock runs low. I'll set the quantity to 4."

**Point at:** Stock Status now says **Low Stock**.

> "The Stock Status formula immediately shows *Low Stock*. And because the stock is below five, the **Stock Alert Flow** fires and emails the inventory manager."

**Switch to:** Gmail → refresh → open the **Low Stock Alert** email.

> "Here's the alert, with the product name, warehouse and current stock, so the warehouse team can restock before we run out."

---

## Scene 9 – Scheduled automation (7:10 – 8:10)

**Click:** Setup → Quick Find **Flows** → open **Loyalty Status Update Flow**.

**Say:**
> "Some work should happen automatically every day. This is a **schedule-triggered flow** that runs every night at midnight. It gets all customers, **loops** through them, and a **decision** sets the loyalty status: **Gold** if purchases are above 1000, **Bronze** if below 500, otherwise **Silver**."

**Click:** Setup → Quick Find **Scheduled Jobs**.

**Say:**
> "For bulk processing I wrote a **Batch Apex** class, **InventoryBatchJob**. It's scheduled as **Daily Inventory Sync**, which runs every day at 12 AM. It finds low stock, restocks it, and keeps product stock levels in sync. Batch Apex processes records in chunks, so it can handle thousands of records without hitting Salesforce limits."

---

## Scene 10 – Apex code and testing (8:10 – 8:50)

**Click:** Developer Console → **File → Open** → `OrderTriggerHandler`. Scroll slowly.

**Say:**
> "Here's the Apex behind it. **OrderTriggerHandler** holds the logic: quantity validation, order totals, stock deduction and customer purchase totals. I kept the logic in a handler class and the triggers thin, which is Salesforce best practice. The code is also **bulkified**, so it works for one order or hundreds at once."

**Click:** **Test → New Run** → select `HandsMenThreadsTest` → Run. Show the green results.

> "All of it is covered by my test class. Every test passes, with about 99% code coverage."

---

## Scene 11 – Conclusion (8:50 – 9:20)

**On screen:** back to the HandsMen Threads app home, or the GitHub repo page.

**Say:**
> "So to summarise, HandsMen Threads now has:
> a clean **data model** with relationships and formula fields,
> **validation rules** for data quality,
> a proper **security model** with roles, profiles and permission sets,
> **automated emails** for order confirmations and low stock,
> a **scheduled flow** for the loyalty program,
> and **Apex triggers and batch jobs** for business logic and nightly processing.
>
> The full code and documentation are on my GitHub: **github.com/iSatwik/HandsMen-Threads-Salesforce**.
> Thank you for watching!"

---

## If something goes wrong while recording

| Problem | Fix |
|---|---|
| Order won't confirm: "Quantity must be more than 500" | Use 600 or more |
| Order won't save: "Quantity must be more than 200" | Pending orders need 201+ |
| Confirming gives an inventory error | Not enough stock. Set that product's inventory to 1000 first |
| Email didn't arrive | Wait 30–60 seconds, refresh, and check Spam |
| Customer email rejected | It must contain `@gmail.com` |
| Need a fresh customer for the demo | Use `satwik.tadoori+demo@gmail.com` (it still reaches your inbox) |

## After recording

1. Trim the start and end (Clipchamp on Windows is free).
2. Upload to **YouTube → Unlisted**, or Google Drive → Share → *Anyone with the link*.
3. Paste the link into SkillWallet → **Add Demo Link**.
