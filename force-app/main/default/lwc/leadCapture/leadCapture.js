import { LightningElement, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

export default class LeadCapture extends NavigationMixin(LightningElement) {
    @track isSuccess = false;
    @track createdLeadId;
    @track createdLeadName;
    @track createdLeadCompany;
    
    handleSuccess(event) {
        this.createdLeadId = event.detail.id;
        const fields = event.detail.fields;
        
        this.createdLeadName = `${fields.FirstName?.value || ''} ${fields.LastName.value}`.trim();
        this.createdLeadCompany = fields.Company.value;
        this.isSuccess = true;
        
        this.showToast(
            'Lead Captured',
            `${this.createdLeadName} has been added with automatic scoring.`,
            'success'
        );
        
        this.dispatchEvent(new CustomEvent('leadcreated', {
            detail: { 
                leadId: this.createdLeadId,
                leadName: this.createdLeadName,
                company: this.createdLeadCompany
            }
        }));
    }
    
    handleError(event) {
        const errorMessage = event.detail.message || 'An error occurred while capturing the lead.';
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
    
    handleCaptureAnother() {
        this.isSuccess = false;
        this.createdLeadId = null;
        this.createdLeadName = null;
        this.createdLeadCompany = null;
    }
    
    handleViewLead() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.createdLeadId,
                objectApiName: 'Lead',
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
