import { LightningElement, wire, track } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import getContacts from '@salesforce/apex/ContactController.getContacts';
import deleteContact from '@salesforce/apex/ContactController.deleteContact';

const COLUMNS = [
    { 
        label: 'Name', 
        fieldName: 'Name', 
        type: 'text', 
        sortable: true,
        cellAttributes: { class: 'slds-text-title_bold' }
    },
    { 
        label: 'Email', 
        fieldName: 'Email', 
        type: 'email', 
        sortable: true 
    },
    { 
        label: 'Phone', 
        fieldName: 'Phone', 
        type: 'phone', 
        sortable: true 
    },
    { 
        label: 'Title', 
        fieldName: 'Title', 
        type: 'text', 
        sortable: true 
    },
    { 
        label: 'Account', 
        fieldName: 'AccountName', 
        type: 'text', 
        sortable: true 
    },
    { 
        label: 'City', 
        fieldName: 'MailingCity', 
        type: 'text', 
        sortable: true 
    },
    {
        type: 'action',
        typeAttributes: {
            rowActions: [
                { label: 'View', name: 'view' },
                { label: 'Edit', name: 'edit' },
                { label: 'Delete', name: 'delete' }
            ]
        }
    }
];

export default class ContactList extends NavigationMixin(LightningElement) {
    @track searchTerm = '';
    @track sortedBy = 'Name';
    @track sortedDirection = 'asc';
    
    columns = COLUMNS;
    wiredContactsResult;
    
    @wire(getContacts, { searchTerm: '$searchTerm' })
    contacts(result) {
        this.wiredContactsResult = result;
        if (result.data) {
            this.processContacts(result.data);
        }
    }
    
    processContacts(data) {
        this.wiredContactsResult.data = data.map(contact => ({
            ...contact,
            AccountName: contact.Account ? contact.Account.Name : ''
        }));
    }
    
    get hasContacts() {
        return this.contacts.data && this.contacts.data.length > 0;
    }
    
    get contactCount() {
        return this.contacts.data ? this.contacts.data.length : 0;
    }
    
    get isLoading() {
        return !this.contacts.data && !this.contacts.error;
    }
    
    get errorMessage() {
        return this.contacts.error ? this.contacts.error.body.message : '';
    }
    
    handleSearchChange(event) {
        window.clearTimeout(this.delayTimeout);
        const searchValue = event.target.value;
        
        this.delayTimeout = setTimeout(() => {
            this.searchTerm = searchValue;
        }, 300);
    }
    
    handleSort(event) {
        this.sortedBy = event.detail.fieldName;
        this.sortedDirection = event.detail.sortDirection;
        this.sortData(this.sortedBy, this.sortedDirection);
    }
    
    sortData(fieldName, direction) {
        const parseData = JSON.parse(JSON.stringify(this.contacts.data));
        const isReverse = direction === 'asc' ? 1 : -1;
        
        parseData.sort((a, b) => {
            const valueA = a[fieldName] || '';
            const valueB = b[fieldName] || '';
            return isReverse * valueA.localeCompare(valueB);
        });
        
        this.wiredContactsResult.data = parseData;
    }
    
    handleRowAction(event) {
        const action = event.detail.action;
        const row = event.detail.row;
        
        switch (action.name) {
            case 'view':
                this.navigateToRecord(row.Id, 'view');
                break;
            case 'edit':
                this.navigateToRecord(row.Id, 'edit');
                break;
            case 'delete':
                this.handleDelete(row.Id, row.Name);
                break;
            default:
                break;
        }
    }
    
    navigateToRecord(recordId, mode) {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                objectApiName: 'Contact',
                actionName: mode
            }
        });
    }
    
    async handleDelete(contactId, contactName) {
        try {
            await deleteContact({ contactId: contactId });
            this.showToast('Success', `${contactName} was deleted`, 'success');
            await refreshApex(this.wiredContactsResult);
        } catch (error) {
            this.showToast('Error', error.body.message, 'error');
        }
    }
    
    handleRefresh() {
        refreshApex(this.wiredContactsResult);
        this.showToast('Refreshed', 'Contact list has been refreshed', 'success');
    }
    
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }
}
