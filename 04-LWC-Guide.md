# 04 - Lightning Web Components (LWC) Guide
## Modern Frontend Development on Salesforce

Lightning Web Components (LWC) is Salesforce's modern framework for building user interfaces. It's based on web standards and modern JavaScript.

## 🎯 What You'll Learn

- LWC fundamentals and component structure
- Calling Apex from LWC
- Component communication
- Handling user events
- Data tables and forms
- Building the Contact/Lead Management UI

**Estimated Time**: 3-4 hours

---

## Part 1: LWC Fundamentals

### What is LWC?

- **Standards-based**: Uses web components (Custom Elements, Shadow DOM, Templates)
- **Modern JavaScript**: ES6+ syntax (classes, modules, arrow functions)
- **Performance**: Faster than Aura framework
- **Smaller bundle size**: Lightweight components

### Component Structure

Every LWC component consists of 3-4 files:

```
componentName/
├── componentName.js          # JavaScript (logic)
├── componentName.html        # Template (structure)
├── componentName.css         # Styles (optional)
└── componentName.js-meta.xml # Configuration
```

---

## Part 2: Your First LWC Component

### Create Component

In VSCode:
1. Press `Ctrl+Shift+P` / `Cmd+Shift+P`
2. Type: **SFDX: Create Lightning Web Component**
3. Name: `helloWorld`
4. Location: `force-app/main/default/lwc`

### helloWorld.html

```html
<template>
    <lightning-card title="Hello World" icon-name="custom:custom14">
        <div class="slds-m-around_medium">
            <p class="slds-text-heading_medium">Hello, {greeting}!</p>
            <lightning-input 
                label="Enter your name" 
                value={name}
                onchange={handleNameChange}>
            </lightning-input>
        </div>
    </lightning-card>
</template>
```

### helloWorld.js

```javascript
import { LightningElement } from 'lwc';

export default class HelloWorld extends LightningElement {
    name = 'World';
    
    get greeting() {
        return `Hello, ${this.name}`;
    }
    
    handleNameChange(event) {
        this.name = event.target.value;
    }
}
```

### helloWorld.js-meta.xml

```xml
<?xml version="1.0" encoding="UTF-8"?>
<LightningComponentBundle xmlns="http://soap.sforce.com/2006/04/metadata">
    <apiVersion>59.0</apiVersion>
    <isExposed>true</isExposed>
    <targets>
        <target>lightning__AppPage</target>
        <target>lightning__RecordPage</target>
        <target>lightning__HomePage</target>
    </targets>
</LightningComponentBundle>
```

### Deploy and Test

```bash
sf project deploy start --source-dir force-app/main/default/lwc/helloWorld
```

Then:
1. Open your Salesforce org: `sf org open`
2. Go to Setup → Lightning App Builder
3. Create a new Lightning Page
4. Drag your `helloWorld` component onto the page

---

## Part 3: Calling Apex from LWC

### Two Methods to Call Apex

1. **@wire** - For read-only, cacheable data
2. **Imperative** - For create/update/delete operations

### Using @wire (Read Data)

**contactList.html**
```html
<template>
    <lightning-card title="Contact List" icon-name="standard:contact">
        <div class="slds-m-around_medium">
            <!-- Search Box -->
            <lightning-input 
                label="Search" 
                type="search"
                onchange={handleSearch}
                value={searchTerm}>
            </lightning-input>
            
            <!-- Loading Spinner -->
            <template if:true={isLoading}>
                <lightning-spinner alternative-text="Loading"></lightning-spinner>
            </template>
            
            <!-- Error Message -->
            <template if:true={error}>
                <div class="slds-text-color_error">
                    Error loading contacts: {error}
                </div>
            </template>
            
            <!-- Contact Table -->
            <template if:true={contacts.data}>
                <lightning-datatable
                    key-field="Id"
                    data={contacts.data}
                    columns={columns}
                    hide-checkbox-column>
                </lightning-datatable>
            </template>
        </div>
    </lightning-card>
</template>
```

**contactList.js**
```javascript
import { LightningElement, wire } from 'lwc';
import getContacts from '@salesforce/apex/ContactController.getContacts';

const COLUMNS = [
    { label: 'Name', fieldName: 'Name', type: 'text' },
    { label: 'Email', fieldName: 'Email', type: 'email' },
    { label: 'Phone', fieldName: 'Phone', type: 'phone' },
    { label: 'Title', fieldName: 'Title', type: 'text' },
    { label: 'Department', fieldName: 'Department', type: 'text' }
];

export default class ContactList extends LightningElement {
    searchTerm = '';
    columns = COLUMNS;
    error;
    
    // Wire the Apex method
    @wire(getContacts, { searchTerm: '$searchTerm' })
    contacts;
    
    get isLoading() {
        return !this.contacts.data && !this.contacts.error;
    }
    
    handleSearch(event) {
        // Debounce search to avoid too many server calls
        window.clearTimeout(this.delayTimeout);
        const searchTerm = event.target.value;
        
        this.delayTimeout = setTimeout(() => {
            this.searchTerm = searchTerm;
        }, 300);
    }
}
```

### Using Imperative Calls (Write Data)

**contactCreator.html**
```html
<template>
    <lightning-card title="Create Contact" icon-name="standard:contact">
        <div class="slds-m-around_medium">
            <lightning-record-edit-form object-api-name="Contact">
                <!-- First Name -->
                <lightning-input-field field-name="FirstName" required>
                </lightning-input-field>
                
                <!-- Last Name -->
                <lightning-input-field field-name="LastName" required>
                </lightning-input-field>
                
                <!-- Email -->
                <lightning-input-field field-name="Email">
                </lightning-input-field>
                
                <!-- Phone -->
                <lightning-input-field field-name="Phone">
                </lightning-input-field>
                
                <!-- Department -->
                <lightning-input-field field-name="Department">
                </lightning-input-field>
                
                <!-- Buttons -->
                <div class="slds-m-top_medium">
                    <lightning-button
                        variant="brand"
                        label="Save"
                        onclick={handleSave}
                        disabled={isSaving}>
                    </lightning-button>
                    <lightning-button
                        label="Cancel"
                        onclick={handleCancel}
                        class="slds-m-left_small">
                    </lightning-button>
                </div>
            </lightning-record-edit-form>
            
            <!-- Success Message -->
            <template if:true={showSuccess}>
                <div class="slds-notify slds-notify_toast slds-theme_success">
                    Contact created successfully!
                </div>
            </template>
        </div>
    </lightning-card>
</template>
```

**contactCreator.js**
```javascript
import { LightningElement } from 'lwc';
import createContact from '@salesforce/apex/ContactController.createContact';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ContactCreator extends LightningElement {
    isSaving = false;
    showSuccess = false;
    
    handleSave() {
        this.isSaving = true;
        
        // Get form values
        const fields = {};
        const inputFields = this.template.querySelectorAll('lightning-input-field');
        
        inputFields.forEach(field => {
            fields[field.fieldName] = field.value;
        });
        
        // Call Apex
        createContact({ newContact: fields })
            .then(result => {
                // Success
                this.showSuccess = true;
                this.showToast('Success', 'Contact created!', 'success');
                
                // Clear form
                inputFields.forEach(field => {
                    field.reset();
                });
                
                // Hide success message after 3 seconds
                setTimeout(() => {
                    this.showSuccess = false;
                }, 3000);
            })
            .catch(error => {
                // Error
                this.showToast('Error', error.body.message, 'error');
            })
            .finally(() => {
                this.isSaving = false;
            });
    }
    
    handleCancel() {
        // Clear all fields
        const inputFields = this.template.querySelectorAll('lightning-input-field');
        inputFields.forEach(field => {
            field.reset();
        });
    }
    
    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(event);
    }
}
```

---

## Part 4: Lightning Data Service (LDS)

### Using lightning-record-form

Simplest way to display/edit records - no Apex needed!

**contactQuickView.html**
```html
<template>
    <lightning-card>
        <lightning-record-form
            record-id={recordId}
            object-api-name="Contact"
            layout-type="Full"
            mode="view">
        </lightning-record-form>
    </lightning-card>
</template>
```

**contactQuickView.js**
```javascript
import { LightningElement, api } from 'lwc';

export default class ContactQuickView extends LightningElement {
    @api recordId; // Set automatically on record pages
}
```

---

## Part 5: Lead Scorer Component

**leadScorer.html**
```html
<template>
    <lightning-card title="Lead Scorer" icon-name="standard:lead">
        <div class="slds-m-around_medium">
            <!-- Lead Selector -->
            <lightning-combobox
                name="leads"
                label="Select Lead"
                value={selectedLeadId}
                placeholder="Choose a lead"
                options={leadOptions}
                onchange={handleLeadChange}>
            </lightning-combobox>
            
            <!-- Score Display -->
            <template if:true={selectedLeadId}>
                <div class="slds-m-top_large">
                    <div class="score-container">
                        <div class={scoreClass}>
                            <p class="score-label">Current Score</p>
                            <p class="score-value">{currentScore}</p>
                        </div>
                    </div>
                    
                    <!-- Scoring Criteria -->
                    <div class="slds-m-top_medium">
                        <h3 class="slds-text-heading_small">Scoring Criteria</h3>
                        
                        <lightning-input
                            type="checkbox"
                            label="Email Opened (10 points)"
                            checked={emailOpened}
                            onchange={handleCriteriaChange}
                            data-field="emailOpened">
                        </lightning-input>
                        
                        <lightning-input
                            type="checkbox"
                            label="Website Visited (15 points)"
                            checked={websiteVisited}
                            onchange={handleCriteriaChange}
                            data-field="websiteVisited">
                        </lightning-input>
                        
                        <lightning-input
                            type="checkbox"
                            label="Form Submitted (20 points)"
                            checked={formSubmitted}
                            onchange={handleCriteriaChange}
                            data-field="formSubmitted">
                        </lightning-input>
                    </div>
                    
                    <!-- Update Button -->
                    <div class="slds-m-top_medium">
                        <lightning-button
                            variant="brand"
                            label="Update Score"
                            onclick={handleUpdateScore}
                            disabled={isUpdating}>
                        </lightning-button>
                    </div>
                </div>
            </template>
        </div>
    </lightning-card>
</template>
```

**leadScorer.js**
```javascript
import { LightningElement, wire } from 'lwc';
import getLeadsByStatus from '@salesforce/apex/LeadController.getLeadsByStatus';
import { refreshApex } from '@salesforce/apex';

export default class LeadScorer extends LightningElement {
    selectedLeadId;
    leadOptions = [];
    currentScore = 0;
    emailOpened = false;
    websiteVisited = false;
    formSubmitted = false;
    isUpdating = false;
    wiredLeadsResult;
    
    @wire(getLeadsByStatus, { status: '' })
    wiredLeads(result) {
        this.wiredLeadsResult = result;
        if (result.data) {
            this.leadOptions = result.data.map(lead => ({
                label: `${lead.Name} - ${lead.Company}`,
                value: lead.Id
            }));
        }
    }
    
    get scoreClass() {
        if (this.currentScore >= 50) {
            return 'score-box score-high';
        } else if (this.currentScore >= 30) {
            return 'score-box score-medium';
        }
        return 'score-box score-low';
    }
    
    handleLeadChange(event) {
        this.selectedLeadId = event.detail.value;
        this.calculateScore();
    }
    
    handleCriteriaChange(event) {
        const field = event.target.dataset.field;
        this[field] = event.target.checked;
        this.calculateScore();
    }
    
    calculateScore() {
        let score = 0;
        if (this.emailOpened) score += 10;
        if (this.websiteVisited) score += 15;
        if (this.formSubmitted) score += 20;
        this.currentScore = score;
    }
    
    handleUpdateScore() {
        this.isUpdating = true;
        
        // Update score logic here (call Apex)
        // For now, just refresh
        setTimeout(() => {
            this.isUpdating = false;
            this.showToast('Success', 'Score updated!', 'success');
        }, 1000);
    }
    
    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(event);
    }
}
```

**leadScorer.css**
```css
.score-container {
    display: flex;
    justify-content: center;
    margin: 20px 0;
}

.score-box {
    border-radius: 8px;
    padding: 30px;
    text-align: center;
    min-width: 200px;
}

.score-high {
    background-color: #04844b;
    color: white;
}

.score-medium {
    background-color: #ffb75d;
    color: #080707;
}

.score-low {
    background-color: #ea001e;
    color: white;
}

.score-label {
    font-size: 14px;
    margin-bottom: 8px;
    opacity: 0.9;
}

.score-value {
    font-size: 48px;
    font-weight: bold;
    margin: 0;
}
```

---

## Part 6: Component Communication

### Parent to Child (@api)

**Parent Component**
```javascript
import { LightningElement } from 'lwc';

export default class ParentComponent extends LightningElement {
    contactId = '003XXXXXXXXXXXXXXX';
}
```

```html
<template>
    <c-child-component contact-id={contactId}></c-child-component>
</template>
```

**Child Component**
```javascript
import { LightningElement, api } from 'lwc';

export default class ChildComponent extends LightningElement {
    @api contactId; // Public property
    
    @api
    refresh() {
        // Public method that parent can call
    }
}
```

### Child to Parent (Events)

**Child Component**
```javascript
export default class ChildComponent extends LightningElement {
    handleClick() {
        // Create and dispatch custom event
        const event = new CustomEvent('contactselected', {
            detail: { contactId: this.contactId }
        });
        this.dispatchEvent(event);
    }
}
```

**Parent Component**
```html
<template>
    <c-child-component oncontactselected={handleContactSelected}>
    </c-child-component>
</template>
```

```javascript
export default class ParentComponent extends LightningElement {
    handleContactSelected(event) {
        const contactId = event.detail.contactId;
        // Handle the event
    }
}
```

---

## Part 7: Lifecycle Hooks

```javascript
import { LightningElement } from 'lwc';

export default class LifecycleExample extends LightningElement {
    constructor() {
        super();
        console.log('Constructor called');
        // Initialize properties
    }
    
    connectedCallback() {
        console.log('Component inserted into DOM');
        // Load data, add event listeners
    }
    
    renderedCallback() {
        console.log('Component rendered');
        // DOM manipulation (use sparingly)
    }
    
    disconnectedCallback() {
        console.log('Component removed from DOM');
        // Cleanup: remove event listeners, clear timers
    }
    
    errorCallback(error, stack) {
        console.log('Error occurred', error);
        // Handle errors in component tree
    }
}
```

---

## Part 8: Working with Data Tables

### Advanced Data Table with Actions

**contactListAdvanced.html**
```html
<template>
    <lightning-card title="Contacts" icon-name="standard:contact">
        <div class="slds-m-around_medium">
            <lightning-datatable
                key-field="Id"
                data={contacts}
                columns={columns}
                onrowaction={handleRowAction}
                sorted-by={sortedBy}
                sorted-direction={sortedDirection}
                onsort={handleSort}>
            </lightning-datatable>
        </div>
    </lightning-card>
</template>
```

**contactListAdvanced.js**
```javascript
import { LightningElement, wire } from 'lwc';
import getContacts from '@salesforce/apex/ContactController.getContacts';
import { deleteRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';

const COLUMNS = [
    { label: 'Name', fieldName: 'Name', type: 'text', sortable: true },
    { label: 'Email', fieldName: 'Email', type: 'email', sortable: true },
    { label: 'Phone', fieldName: 'Phone', type: 'phone' },
    { label: 'Account', fieldName: 'AccountName', type: 'text' },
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

export default class ContactListAdvanced extends LightningElement {
    columns = COLUMNS;
    contacts = [];
    sortedBy;
    sortedDirection = 'asc';
    wiredContactsResult;
    
    @wire(getContacts, { searchTerm: '' })
    wiredContacts(result) {
        this.wiredContactsResult = result;
        if (result.data) {
            this.contacts = result.data.map(contact => ({
                ...contact,
                AccountName: contact.Account ? contact.Account.Name : ''
            }));
        }
    }
    
    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        
        switch (actionName) {
            case 'view':
                this.viewContact(row.Id);
                break;
            case 'edit':
                this.editContact(row.Id);
                break;
            case 'delete':
                this.deleteContact(row.Id);
                break;
        }
    }
    
    viewContact(contactId) {
        // Navigate to record page
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: contactId,
                objectApiName: 'Contact',
                actionName: 'view'
            }
        });
    }
    
    editContact(contactId) {
        // Open edit modal or navigate
        console.log('Edit contact:', contactId);
    }
    
    deleteContact(contactId) {
        if (confirm('Are you sure you want to delete this contact?')) {
            deleteRecord(contactId)
                .then(() => {
                    this.showToast('Success', 'Contact deleted', 'success');
                    return refreshApex(this.wiredContactsResult);
                })
                .catch(error => {
                    this.showToast('Error', error.body.message, 'error');
                });
        }
    }
    
    handleSort(event) {
        this.sortedBy = event.detail.fieldName;
        this.sortedDirection = event.detail.sortDirection;
        this.sortData(this.sortedBy, this.sortedDirection);
    }
    
    sortData(fieldName, direction) {
        const data = [...this.contacts];
        const reverse = direction === 'asc' ? 1 : -1;
        
        data.sort((a, b) => {
            let aVal = a[fieldName] || '';
            let bVal = b[fieldName] || '';
            return reverse * ((aVal > bVal) - (bVal > aVal));
        });
        
        this.contacts = data;
    }
    
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }
}
```

---

## Part 9: Forms and Validation

### Custom Form with Validation

```javascript
export default class CustomForm extends LightningElement {
    firstName = '';
    lastName = '';
    email = '';
    
    handleInputChange(event) {
        const field = event.target.name;
        this[field] = event.target.value;
    }
    
    handleSubmit() {
        // Validate all fields
        const allValid = [...this.template.querySelectorAll('lightning-input')]
            .reduce((validSoFar, inputCmp) => {
                inputCmp.reportValidity();
                return validSoFar && inputCmp.checkValidity();
            }, true);
        
        if (allValid) {
            // Submit form
            this.saveContact();
        }
    }
    
    saveContact() {
        const contact = {
            FirstName: this.firstName,
            LastName: this.lastName,
            Email: this.email
        };
        
        createContact({ newContact: contact })
            .then(result => {
                this.showToast('Success', 'Contact created', 'success');
                this.resetForm();
            })
            .catch(error => {
                this.showToast('Error', error.body.message, 'error');
            });
    }
    
    resetForm() {
        this.firstName = '';
        this.lastName = '';
        this.email = '';
    }
}
```

---

## Part 10: Best Practices

### 1. Component Design
- Keep components small and focused
- One responsibility per component
- Reusable components

### 2. Performance
- Use cacheable=true for read operations
- Debounce search inputs
- Lazy load data when possible
- Use pagination for large datasets

### 3. Error Handling
- Always handle promise rejections
- Show user-friendly error messages
- Log errors for debugging

### 4. Security
- Never trust client-side validation alone
- Always validate on server (Apex)
- Use with sharing in Apex

### 5. Testing
- Write Jest tests for JavaScript logic
- Test edge cases
- Mock Apex calls in tests

---

## Deployment

### Deploy All LWC Components

```bash
sf project deploy start --source-dir force-app/main/default/lwc
```

### Add to Lightning Page

1. Open Salesforce org: `sf org open`
2. Setup → Lightning App Builder
3. Edit or create a page
4. Drag your components onto the page
5. Save and activate

---

## Quick Reference

### Import Statements
```javascript
import { LightningElement, api, wire, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getContacts from '@salesforce/apex/ContactController.getContacts';
```

### Property Decorators
```javascript
@api recordId;           // Public property
@track privateData = {}; // Tracked (reactive) property
@wire(getData) data;     // Wired property
```

### Common Base Components
- `<lightning-card>` - Container with title
- `<lightning-button>` - Button
- `<lightning-input>` - Input field
- `<lightning-combobox>` - Dropdown
- `<lightning-datatable>` - Data table
- `<lightning-record-form>` - Auto-generated form
- `<lightning-spinner>` - Loading indicator

---

## Next Steps

✅ You've learned:
- LWC fundamentals
- Calling Apex methods
- Component communication
- Data tables and forms
- Best practices

**Next Guide**: `05-REST-API-Guide.md` - Build REST APIs for external integration!
