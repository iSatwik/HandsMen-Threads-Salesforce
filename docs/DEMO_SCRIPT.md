# HandsMen Threads – Demo Video Script (about 5 minutes)

Record your screen (OBS, or Win + Alt + R with Xbox Game Bar). Log in to the org first, open the **HandsMen Threads** app, and keep Gmail open in another tab.

---

## 1. Intro (20 sec)
**Show:** the HandsMen Threads app home.
**Say:** "Hi, I'm Tadoori Satwik from Geethanjali College of Engineering and Technology. This is my SkillWallet Salesforce project, HandsMen Threads, a CRM for a men's fashion brand. It manages customers, products, orders, inventory and marketing campaigns, and automates order confirmations, loyalty status and stock alerts."

## 2. Data model (45 sec)
**Show:** Setup → Object Manager → search "HandsMen", then open HandsMen Order → Fields & Relationships.
**Say:** "I created five custom objects: HandsMen Customer, Product, Order, Inventory and Marketing Campaign. Orders are linked to customers and products with lookups, and Inventory is a master-detail child of Product. Order numbers are auto-numbered, like O-0001."
**Also show:** Inventory → the Stock Status formula field.

## 3. App & tabs (15 sec)
**Show:** the app navigation bar.
**Say:** "All the objects are available as tabs in the HandsMen Threads Lightning app, along with Reports, Dashboards, Accounts and Contacts."

## 4. Validation rules (30 sec)
**Show:** HandsMen Customers → New → type an email like `test@yahoo.com` → Save.
**Say:** "Data quality is enforced from the UI. Customer emails must be Gmail addresses…" (error: *Please fill Correct Gmail*).
**Then:** HandsMen Orders → New → Status *Confirmed*, Quantity *100* → Save.
**Say:** "…and my Apex trigger requires more than 500 units for a confirmed order."

## 5. Security (30 sec)
**Show:** Setup → Users (Niklaus, Kol, Rebekah, Elijah) → Roles → Permission Sets → Permission_Platform_1.
**Say:** "I set up the Platform 1 profile, Sales, Inventory and Marketing roles under the CEO, four users, and the Permission_Platform_1 permission set, which gives full access to customers and orders."

## 6. Order confirmation – live demo (60 sec)
**Show:** HandsMen Orders → New → Customer: *Satwik Tadoori*, Product: *Classic White Linen Shirt*, Status: *Pending*, Quantity: *600* → Save.
**Say:** "The OrderTotalTrigger calculates the total amount automatically: 600 × price."
**Then:** Edit → Status *Confirmed* → Save.
**Say:** "When I confirm the order, three things happen. The Order Confirmation Flow sends an email, the StockDeductionTrigger reduces inventory, and the customer's total purchases and loyalty status update."
**Show:** Gmail → the "Your Order has been Confirmed!" email → back to Inventory (stock reduced) → Customer (Loyalty Status = Gold).

## 7. Low-stock alert (45 sec)
**Show:** an Inventory record → edit Stock Quantity to **4** → Save.
**Say:** "When stock drops below five, the Stock Alert Flow emails the inventory manager."
**Show:** Gmail → the Low Stock Alert email. Point out that Stock Status shows *Low Stock*.

## 8. Scheduled automation (40 sec)
**Show:** Setup → Flows → Loyalty Status Update Flow (open it).
**Say:** "This scheduled flow runs every day at midnight. It loops through all customers and sets Gold above 1000, Bronze below 500, otherwise Silver."
**Then:** Setup → Scheduled Jobs → *Daily Inventory Sync*.
**Say:** "The InventoryBatchJob batch class runs daily at midnight to restock low inventory and sync product stock levels."

## 9. Apex & tests (20 sec)
**Show:** Developer Console → OrderTriggerHandler → Test → Run All, showing tests passing.
**Say:** "All Apex logic is covered by test classes with about 99% coverage."

## 10. Outro (10 sec)
**Say:** "That's HandsMen Threads, a complete Salesforce solution with data modelling, security, flows, Apex triggers and batch jobs. Thank you!"

---

**Tips**
- Before recording, mark the Salesforce emails in Gmail as **Not spam** so new ones land in your inbox.
- Use quantities above 500 to confirm an order and above 200 for a Pending order.
- Upload to YouTube as **Unlisted** or to Google Drive (set to "Anyone with the link"), then paste the link into SkillWallet.
