import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getCustomers from '@salesforce/apex/CustomerOrderController.getCustomers';
import getOrders from '@salesforce/apex/CustomerOrderController.getOrders';
import getCustomerInfo from '@salesforce/apex/CustomerOrderController.getCustomerInfo';
import confirmOrder from '@salesforce/apex/CustomerOrderController.confirmOrder';

const COLUMNS = [
    { label: 'Order', fieldName: 'orderNumber' },
    { label: 'Product', fieldName: 'product' },
    { label: 'Quantity', fieldName: 'quantity', type: 'number' },
    { label: 'Total Amount', fieldName: 'totalAmount', type: 'currency', typeAttributes: { currencyCode: 'INR' } },
    { label: 'Status', fieldName: 'status' },
    {
        type: 'action',
        typeAttributes: { rowActions: [{ label: 'Confirm order', name: 'confirm' }] }
    }
];

export default class CustomerOrderSummary extends LightningElement {
    columns = COLUMNS;
    customerId;
    customerOptions = [];
    orders = [];
    customerInfo;
    errorMessage;
    isLoading = false;

    wiredOrdersResult;
    wiredInfoResult;

    // Model -> View: list of customers for the picker
    @wire(getCustomers)
    wiredCustomers({ data, error }) {
        if (data) {
            this.customerOptions = data.map((c) => ({ label: c.Name, value: c.Id }));
        } else if (error) {
            this.errorMessage = this.reduceError(error);
        }
    }

    @wire(getOrders, { customerId: '$customerId' })
    wiredOrders(result) {
        this.wiredOrdersResult = result;
        if (result.data) {
            this.orders = result.data;
            this.errorMessage = undefined;
            this.isLoading = false;
        } else if (result.error) {
            this.errorMessage = this.reduceError(result.error);
            this.isLoading = false;
        }
    }

    @wire(getCustomerInfo, { customerId: '$customerId' })
    wiredInfo(result) {
        this.wiredInfoResult = result;
        if (result.data) {
            this.customerInfo = result.data;
        }
    }

    get hasOrders() {
        return this.customerId && !this.isLoading && this.orders.length > 0;
    }

    get showEmpty() {
        return this.customerId && !this.isLoading && !this.errorMessage && this.orders.length === 0;
    }

    get loyaltyClass() {
        const tier = this.customerInfo ? this.customerInfo.loyalty : '';
        return 'badge badge-' + (tier || 'none').toLowerCase();
    }

    handleCustomerChange(event) {
        this.customerId = event.detail.value;
        this.isLoading = true;
        this.orders = [];
    }

    // Controller action: confirm an order, then toast + refresh
    async handleRowAction(event) {
        if (event.detail.action.name !== 'confirm') return;
        const row = event.detail.row;
        try {
            await confirmOrder({ orderId: row.id });
            this.dispatchEvent(new ShowToastEvent({
                title: 'Order confirmed',
                message: row.orderNumber + ' is confirmed. Stock and loyalty were updated.',
                variant: 'success'
            }));
            await Promise.all([refreshApex(this.wiredOrdersResult), refreshApex(this.wiredInfoResult)]);
        } catch (error) {
            this.dispatchEvent(new ShowToastEvent({
                title: 'Could not confirm order',
                message: this.reduceError(error),
                variant: 'error'
            }));
        }
    }

    reduceError(error) {
        if (error && error.body && error.body.message) return error.body.message;
        return error && error.message ? error.message : 'Something went wrong.';
    }
}
