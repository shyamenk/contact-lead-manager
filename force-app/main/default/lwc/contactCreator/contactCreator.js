import { LightningElement, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

export default class ContactCreator extends NavigationMixin(LightningElement) {
    @track isSuccess = false;
    @track createdContactId;
    @track createdContactName;
    
    handleSuccess(event) {
        this.createdContactId = event.detail.id;
        const fields = event.detail.fields;
        this.createdContactName = `${fields.FirstName?.value || ''} ${fields.LastName.value}`.trim();
        this.isSuccess = true;
        
        this.showToast(
            'Success',
            `Contact "${this.createdContactName}" created successfully!`,
            'success'
        );
        
        this.dispatchEvent(new CustomEvent('contactcreated', {
            detail: { contactId: this.createdContactId }
        }));
    }
    
    handleError(event) {
        const errorMessage = event.detail.message || 'An error occurred while creating the contact.';
        this.showToast('Error', errorMessage, 'error');
    }
    
    handleReset() {
        const inputFields = this.template.querySelectorAll('lightning-input-field');
        if (inputFields) {
            inputFields.forEach(field => {
                field.reset();
            });
        }
    }
    
    handleCreateAnother() {
        this.isSuccess = false;
        this.createdContactId = null;
        this.createdContactName = null;
    }
    
    handleViewContact() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.createdContactId,
                objectApiName: 'Contact',
                actionName: 'view'
            }
        });
    }
    
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }
}
