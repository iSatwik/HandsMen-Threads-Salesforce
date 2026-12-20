# HandsMen Threads – Elevating the Art of Sophistication in Men's Fashion

Salesforce CRM project built for the **SkillWallet (SmartInternz) Salesforce Virtual Internship**.

**Developer:** Tadoori Satwik — B.Tech CSE, Geethanjali College of Engineering and Technology (GCET), Hyderabad

---

## Problem statement

HandsMen Threads is a premium men's fashion brand that needs one Salesforce platform to manage customers, products, orders, inventory and marketing campaigns, while keeping data accurate and automating its day-to-day processes.

## What the solution does

| Business need | How it is solved in Salesforce |
|---|---|
| Store all business data in one place | 5 custom objects with lookup and master-detail relationships |
| Keep data accurate from the UI | Validation rules on Order, Inventory and Customer |
| **Automated order confirmations** | Record-triggered flow sends an email when an order is Confirmed |
| **Dynamic loyalty program** | Scheduled flow + Apex trigger set Gold / Silver / Bronze from total purchases |
| **Proactive stock alerts** | Record-triggered flow emails the inventory manager when stock drops below 5 |
| **Scheduled bulk updates** | Batch Apex `InventoryBatchJob`, scheduled daily at 12 AM |
| Role-based data security | Profiles, roles, users and permission sets |

## Data model

| Object | Record name | Key fields |
|---|---|---|
| HandsMen Customer (`HandsMen_Customer__c`) | HandsMen Customer Name (Text) | First Name, Last Name, Full Name (formula), Email, Phone, Loyalty Status (Gold/Silver/Bronze), Total Purchases |
| HandsMen Product (`HandsMen_Product__c`) | HandsMen Product Name (Text) | SKU, Price, Stock Quantity, Order (lookup) |
| HandsMen Order (`HandsMen_Order__c`) | HandsMen OrderNumber (Auto `O-{0000}`) | Customer (lookup), Product (lookup), Quantity, Status (Pending/Confirmed/Rejection), Total Amount, Customer Email |
| Inventory (`Inventory__c`) | Inventory Number (Auto `I-{0000}`) | Product (master-detail), Stock Quantity, Warehouse, Stock Status (formula) |
| Marketing Campaign (`Marketing_Campaign__c`) | Marketing Campaign Number (Auto `MC-{0000}`) | Customer (lookup), Start Date, End Date |

**Formula fields**
- `Inventory__c.Stock_Status__c` → `IF(Stock_Quantity__c > 10, "Available", "Low Stock")`
- `HandsMen_Customer__c.Full_Name__c` → `FirstName__c & " " & LastName__c`

## Validation rules

| Object | Rule | Error message |
|---|---|---|
| HandsMen Order | `Total_Amount__c <= 0` | Please Enter Correct Amount |
| Inventory | `Stock_Quantity__c <= 0` | The inventory count is never less than zero. |
| HandsMen Customer | `NOT(CONTAINS(Email__c, "@gmail.com"))` | Please fill Correct Gmail |

## Security

| Item | Details |
|---|---|
| Profile | **Platform 1** (Salesforce Platform licence) – access to Products and Inventory |
| Roles (under CEO) | **Sales**, **Inventory**, **Marketing** |
| Users | Niklaus Mikaelson (Sales), Kol Mikaelson (Inventory), Rebekah Mikaelson (Marketing), Elijah Mikaelson (Sales) |
| Permission set | **Permission_Platform_1** – Read/Create/Edit/Delete on Customer and Order, assigned to Niklaus |

## Email templates & alerts

| Template | Type | Sent when |
|---|---|---|
| Order_Confirmation_Email ("Your Order has been Confirmed!") | HTML | An order is updated to Confirmed |
| Low Stock Alert | Text | Inventory stock < 5 |
| Loyalty Program Email | HTML | Customer qualifies for loyalty rewards |

## Flows

| Flow | Type | Logic |
|---|---|---|
| Order Confirmation Flow | Record-triggered (Order, on update) | Status = Confirmed → send Order Confirmation Email Alert |
| Stock Alert Flow | Record-triggered (Inventory, create/update) | Stock_Quantity__c < 5 → send Low Stock Email Alert |
| Loyalty Status Update Flow | Scheduled, daily 12 AM | Get all customers → loop → Gold if > 1000, Bronze if < 500, else Silver |

## Apex

| Component | Type | Purpose |
|---|---|---|
| `OrderTriggerHandler` | Class | `validateOrderQuantity` (Confirmed > 500, Pending > 200, Rejection = 0), order total, stock deduction, customer purchase totals |
| `OrderTrigger` | Trigger (Order, before) | Runs `validateOrderQuantity` |
| `OrderTotalTrigger` | Trigger (Order, before) | Total_Amount__c = Quantity × Product Price |
| `StockDeductionTrigger` | Trigger (Order, after) | Reduces Inventory stock when an order is Confirmed |
| `CustomerTrigger` + `LoyaltyService` | Trigger + class | Updates loyalty status from total purchases |
| `InventoryBatchJob` | Batch + Schedulable | Restocks low inventory and syncs product stock — scheduled as **Daily Inventory Sync** (`0 0 0 * * ?`) |
| `LoyaltyPointsBatch` | Batch + Schedulable | Weekly (Sunday 12 AM) recalculation of customer purchases |
| `HandsMenThreadsTest` | Test class | 5 tests, ~99% coverage |

Schedule the batch job (Developer Console → Execute Anonymous):

```apex
System.schedule('Daily Inventory Sync', '0 0 0 * * ?', new InventoryBatchJob());
```

## Extended features

- **Apex design:** `ILoyaltyTier` interface, abstract `LoyaltyTier`, and `GoldTier` / `SilverTier` / `BronzeTier` subclasses. Thresholds, restock quantity and a trigger on/off switch come from the `HandsMen_Setting__mdt` custom metadata type. The trigger handler has a recursion guard.
- **Testing:** `TestDataFactory` + `HandsMenThreadsTest` (10 tests: positive, negative, bulk 200 records, `System.runAs`). 10/10 pass with 97% overall coverage, and every class and trigger is at 87% or more.
- **Lightning Web Component:** `customerOrderSummary` (Customer Order Center). It has a customer picker, a loyalty summary, an orders table and a "Confirm order" row action, along with loading, empty and error states, a toast and `refreshApex`. It is shown on the *Order Center* app page.
- **Screen flow:** *New Order Wizard* checks quantities on the screen itself (Pending > 200, Confirmed > 500) and shows a fault screen if saving fails.
- **Approval process:** marketing campaigns with a budget above INR 1,00,000 go to the marketing head for approval.
- **Data quality:** a matching rule and duplicate rule on HandsMen Customer (email or phone) block duplicates. `Customer_Code__c` is an external ID used as the upsert key for data loads.
- **Reports & dashboards:** custom report types *Customers with Orders* and *Products with Inventory*. There is a summary report, a matrix report with an order-size bucket and an Average Order Value summary formula, and a stock report. The dynamic dashboard *HandsMen Sales Overview* runs as the logged-in user.

## Repository structure

```
force-app/main/default/
  classes/    Apex classes + test class
  triggers/   Apex triggers
docs/
  DEMO_SCRIPT.md   walkthrough used for the project demo video
```

## Project documentation

Full project documentation (PDF): [docs/HandsMen_Threads_Documentation.pdf](docs/HandsMen_Threads_Documentation.pdf)

## Demo

- Demo video: https://youtu.be/PIq_iIyQ-cU
