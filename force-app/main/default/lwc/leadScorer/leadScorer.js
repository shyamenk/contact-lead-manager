import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getLeadScore from '@salesforce/apex/LeadScoringService.getLeadScore';
import updateScoreCriteria from '@salesforce/apex/LeadScoringService.updateScoreCriteria';

export default class LeadScorer extends LightningElement {
    @api recordId;
    
    @track score = 0;
    @track emailOpened = false;
    @track websiteVisited = false;
    @track formSubmitted = false;
    @track lastActivityDate;
    @track isLoading = true;
    @track isSaving = false;
    @track hasScore = false;
    @track error;
    
    connectedCallback() {
        this.loadScore();
    }
    
    async loadScore() {
        this.isLoading = true;
        this.error = null;
        
        try {
            const result = await getLeadScore({ leadId: this.recordId });
            
            if (result) {
                this.score = result.Score__c || 0;
                this.emailOpened = result.Email_Opened__c || false;
                this.websiteVisited = result.Website_Visited__c || false;
                this.formSubmitted = result.Form_Submitted__c || false;
                this.lastActivityDate = result.Last_Activity_Date__c;
                this.hasScore = true;
            } else {
                this.hasScore = false;
            }
        } catch (error) {
            this.error = error.body?.message || 'Error loading score';
            this.hasScore = false;
        } finally {
            this.isLoading = false;
        }
    }
    
    get scoreRating() {
        if (this.score >= 80) return 'Hot';
        if (this.score >= 50) return 'Warm';
        return 'Cold';
    }
    
    get scoreContainerClass() {
        const base = 'score-container';
        if (this.score >= 80) return `${base} score-hot`;
        if (this.score >= 50) return `${base} score-warm`;
        return `${base} score-cold`;
    }
    
    get ratingBadgeClass() {
        const base = 'slds-badge slds-m-top_small';
        if (this.score >= 80) return `${base} slds-badge_success`;
        if (this.score >= 50) return `${base} slds-badge_warning`;
        return `${base} slds-badge_lightest`;
    }
    
    get progressVariant() {
        if (this.score >= 80) return 'success';
        if (this.score >= 50) return 'warning';
        return 'base';
    }
    
    get formattedLastActivity() {
        if (!this.lastActivityDate) return 'Never';
        return new Date(this.lastActivityDate).toLocaleDateString();
    }
    
    handleEmailChange(event) {
        this.emailOpened = event.target.checked;
    }
    
    handleWebsiteChange(event) {
        this.websiteVisited = event.target.checked;
    }
    
    handleFormChange(event) {
        this.formSubmitted = event.target.checked;
    }
    
    async handleUpdateScore() {
        this.isSaving = true;
        
        try {
            const result = await updateScoreCriteria({
                leadId: this.recordId,
                emailOpened: this.emailOpened,
                websiteVisited: this.websiteVisited,
                formSubmitted: this.formSubmitted
            });
            
            this.score = result.Score__c;
            this.lastActivityDate = result.Last_Activity_Date__c;
            
            this.showToast('Success', `Score updated to ${this.score}`, 'success');
            
            this.dispatchEvent(new CustomEvent('scoreupdated', {
                detail: { score: this.score, rating: this.scoreRating }
            }));
        } catch (error) {
            this.showToast('Error', error.body?.message || 'Error updating score', 'error');
        } finally {
            this.isSaving = false;
        }
    }
    
    async handleCreateScore() {
        this.isSaving = true;
        
        try {
            const result = await updateScoreCriteria({
                leadId: this.recordId,
                emailOpened: false,
                websiteVisited: false,
                formSubmitted: false
            });
            
            this.score = result.Score__c;
            this.emailOpened = result.Email_Opened__c;
            this.websiteVisited = result.Website_Visited__c;
            this.formSubmitted = result.Form_Submitted__c;
            this.lastActivityDate = result.Last_Activity_Date__c;
            this.hasScore = true;
            
            this.showToast('Success', 'Lead score created', 'success');
        } catch (error) {
            this.showToast('Error', error.body?.message || 'Error creating score', 'error');
        } finally {
            this.isSaving = false;
        }
    }
    
    handleRefresh() {
        this.loadScore();
    }
    
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }
}
