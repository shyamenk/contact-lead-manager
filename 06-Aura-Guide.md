# 06 - Aura Component Framework Guide
## Understanding the Legacy Framework

Aura is Salesforce's legacy UI framework. While LWC is now the modern standard, you'll encounter Aura in existing code.

## 🎯 What You'll Learn

- What is Aura and why it exists
- Aura vs LWC comparison
- Reading and understanding Aura code
- When you'll encounter Aura
- Migration considerations

**Estimated Time**: 1-2 hours

---

## Part 1: What is Aura?

### History

- **2014**: Aura framework introduced (Lightning Components)
- **2019**: LWC introduced as the modern standard
- **Today**: Aura is in maintenance mode

### Why Learn Aura?

1. **Legacy Code**: Many orgs have existing Aura components
2. **Understanding**: Need to read/maintain Aura code
3. **Migration**: Converting Aura to LWC
4. **Interviews**: May be asked about both

---

## Part 2: Aura vs LWC Comparison

### Component Structure

**Aura Component:**
```
contactListAura/
├── contactListAura.cmp          # Template (HTML-like)
├── contactListAuraController.js # Client-side controller
├── contactListAuraHelper.js     # Helper methods
├── contactListAuraRenderer.js   # Renderer (rare)
├── contactListAura.css          # Styles
└── contactListAura.auradoc      # Documentation
```

**LWC Component:**
```
contactList/
├── contactList.html  # Template
├── contactList.js    # JavaScript (all logic)
├── contactList.css   # Styles
└── contactList.js-meta.xml # Metadata
```

### Syntax Comparison

#### Creating a Component

**Aura:**
```xml
<aura:component implements="force:appHostable">
    <aura:attribute name="greeting" type="String" default="World"/>
    <div class="slds-m-around_medium">
        <p>Hello, {!v.greeting}!</p>
        <lightning:input label="Name" value="{!v.greeting}"/>
    </div>
</aura:component>
```

**LWC:**
```html
<template>
    <div class="slds-m-around_medium">
        <p>Hello, {greeting}!</p>
        <lightning-input label="Name" value={greeting}></lightning-input>
    </div>
</template>
```

```javascript
import { LightningElement, track } from 'lwc';
export default class HelloWorld extends LightningElement {
    @track greeting = 'World';
}
```

#### Calling Apex

**Aura Controller:**
```javascript
({
    doInit: function(component, event, helper) {
        var action = component.get("c.getContacts");
        action.setParams({ searchTerm: "" });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.contacts", response.getReturnValue());
            }
        });
        $A.enqueueAction(action);
    }
})
```

**LWC:**
```javascript
import { LightningElement, wire } from 'lwc';
import getContacts from '@salesforce/apex/ContactController.getContacts';

export default class ContactList extends LightningElement {
    @wire(getContacts, { searchTerm: '' })
    contacts;
}
```

#### Events

**Aura (Application Event):**
```xml
<!-- Event Definition -->
<aura:event type="APPLICATION">
    <aura:attribute name="contactId" type="String"/>
</aura:event>

<!-- Fire Event -->
var event = $A.get("e.c:ContactSelectedEvent");
event.setParams({ contactId: contactId });
event.fire();

<!-- Handle Event -->
<aura:handler event="c:ContactSelectedEvent" action="{!c.handleContactSelected}"/>
```

**LWC:**
```javascript
// Fire Event
this.dispatchEvent(new CustomEvent('contactselected', {
    detail: { contactId: this.contactId }
}));

// Handle Event (in parent)
<c-child oncontactselected={handleContactSelected}></c-child>
```

---

## Part 3: Example Aura Component

### contactListAura.cmp

```xml
<aura:component controller="ContactController" implements="force:appHostable">
    <!-- Attributes -->
    <aura:attribute name="contacts" type="Contact[]"/>
    <aura:attribute name="searchTerm" type="String" default=""/>
    <aura:attribute name="isLoading" type="Boolean" default="true"/>
    
    <!-- Handlers -->
    <aura:handler name="init" value="{!this}" action="{!c.doInit}"/>
    
    <!-- Markup -->
    <div class="slds-m-around_medium">
        <lightning:card title="Contact List" iconName="standard:contact">
            
            <!-- Search Input -->
            <lightning:input 
                label="Search" 
                type="search"
                value="{!v.searchTerm}"
                onchange="{!c.handleSearch}"/>
            
            <!-- Loading Spinner -->
            <aura:if isTrue="{!v.isLoading}">
                <lightning:spinner alternativeText="Loading"/>
            </aura:if>
            
            <!-- Contact Table -->
            <aura:if isTrue="{!not(v.isLoading)}">
                <lightning:datatable
                    keyField="Id"
                    data="{!v.contacts}"
                    columns="{!v.columns}"
                    hideCheckboxColumn="true"/>
            </aura:if>
            
        </lightning:card>
    </div>
</aura:component>
```

### contactListAuraController.js

```javascript
({
    // Initialize component
    doInit: function(component, event, helper) {
        // Define columns
        component.set('v.columns', [
            { label: 'Name', fieldName: 'Name', type: 'text' },
            { label: 'Email', fieldName: 'Email', type: 'email' },
            { label: 'Phone', fieldName: 'Phone', type: 'phone' },
            { label: 'Department', fieldName: 'Department', type: 'text' }
        ]);
        
        // Load initial data
        helper.loadContacts(component);
    },
    
    // Handle search
    handleSearch: function(component, event, helper) {
        // Debounce search
        var searchTerm = component.get('v.searchTerm');
        window.clearTimeout(component.get('v.delayTimeout'));
        
        var timeout = window.setTimeout(function() {
            helper.loadContacts(component);
        }, 300);
        
        component.set('v.delayTimeout', timeout);
    }
})
```

### contactListAuraHelper.js

```javascript
({
    loadContacts: function(component) {
        component.set('v.isLoading', true);
        
        var action = component.get('c.getContacts');
        action.setParams({
            searchTerm: component.get('v.searchTerm')
        });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === 'SUCCESS') {
                component.set('v.contacts', response.getReturnValue());
            } else if (state === 'ERROR') {
                var errors = response.getError();
                var message = 'Unknown error';
                if (errors && errors[0] && errors[0].message) {
                    message = errors[0].message;
                }
                console.error('Error loading contacts:', message);
            }
            component.set('v.isLoading', false);
        });
        
        $A.enqueueAction(action);
    }
})
```

---

## Part 4: Key Differences

### 1. Data Binding

**Aura:**
- Two-way binding by default: `{!v.attribute}`
- One-way binding: `{#v.attribute}`

**LWC:**
- One-way binding by default: `{property}`
- Two-way binding with events

### 2. Component Communication

**Aura:**
- Application events (pub-sub across app)
- Component events (parent-child)
- `$A` framework methods

**LWC:**
- Custom events (DOM events)
- Public properties (@api)
- Lightning Message Service

### 3. Performance

**LWC:**
- ✅ Faster rendering
- ✅ Smaller bundle size
- ✅ Better browser support
- ✅ Web standards-based

**Aura:**
- ⚠️ Larger framework overhead
- ⚠️ Proprietary syntax
- ⚠️ More complex lifecycle

### 4. Development Experience

**LWC:**
- ✅ Modern JavaScript (ES6+)
- ✅ Better tooling
- ✅ Easier testing
- ✅ Cleaner code

**Aura:**
- ⚠️ More boilerplate
- ⚠️ Separate controller/helper files
- ⚠️ Complex event system

---

## Part 5: When You'll Encounter Aura

### Common Scenarios

1. **Legacy Applications**
   - Existing orgs with Aura components
   - Need to maintain/extend functionality

2. **Specialized Features**
   - Some features still require Aura
   - Quick Actions with specific requirements
   - Certain Lightning page types

3. **Third-Party Packages**
   - AppExchange apps may use Aura
   - Integration with legacy code

4. **Migration Projects**
   - Converting Aura to LWC
   - Phased migration approach

---

## Part 6: Reading Aura Code Tips

### Understanding v. Notation

```xml
{!v.attribute}  <!-- Get value -->
{!c.method}     <!-- Controller method -->
{!m.message}    <!-- Custom label -->
{!$Label.c.CustomLabel}  <!-- Custom label -->
{!$Resource.MyResource}  <!-- Static resource -->
```

### Common Patterns

**Conditional Rendering:**
```xml
<aura:if isTrue="{!v.showContent}">
    <!-- Content if true -->
    <aura:set attribute="else">
        <!-- Content if false -->
    </aura:set>
</aura:if>
```

**Iteration:**
```xml
<aura:iteration items="{!v.contacts}" var="contact">
    <p>{!contact.Name}</p>
</aura:iteration>
```

**Dynamic Attributes:**
```xml
<div class="{!'slds-box ' + (v.isActive ? 'active' : '')}">
```

---

## Part 7: Migration Strategy

### Aura to LWC Migration

**Step 1: Identify Components**
- List all Aura components
- Categorize by complexity
- Prioritize most-used components

**Step 2: Plan Migration**
- Start with simple components
- Test thoroughly
- Migrate incrementally

**Step 3: Rewrite**
- Don't just translate - refactor
- Use LWC best practices
- Simplify where possible

**Example Migration:**

**Before (Aura):**
```javascript
({
    doInit: function(component) {
        var action = component.get("c.getData");
        action.setCallback(this, function(response) {
            component.set("v.data", response.getReturnValue());
        });
        $A.enqueueAction(action);
    }
})
```

**After (LWC):**
```javascript
import { LightningElement, wire } from 'lwc';
import getData from '@salesforce/apex/Controller.getData';

export default class MyComponent extends LightningElement {
    @wire(getData) data;
}
```

---

## Part 8: Aura-LWC Coexistence

### Using LWC in Aura

You can embed LWC in Aura pages:

**Aura Component:**
```xml
<aura:component>
    <c:myLwcComponent recordId="{!v.recordId}"></c:myLwcComponent>
</aura:component>
```

### Communication Between Frameworks

**Lightning Message Service:**
```javascript
// Aura - Subscribe
var subscription = empApi.subscribe(channel, -1, callback);

// LWC - Publish
import { publish, MessageContext } from 'lightning/messageService';
import CHANNEL from '@salesforce/messageChannel/MyChannel__c';

publish(this.messageContext, CHANNEL, { data: 'value' });
```

---

## Part 9: Best Practices

### If You Must Write Aura

1. **Keep it Simple**
   - Minimal logic in controllers
   - Use helper for complex operations

2. **Follow Patterns**
   - Use helper methods
   - Proper error handling
   - Consistent naming

3. **Performance**
   - Minimize DOM manipulation
   - Use component facets wisely
   - Lazy load data

4. **Documentation**
   - Comment complex logic
   - Document component usage
   - Maintain auradoc files

---

## Part 10: The Future

### Salesforce's Direction

- **LWC is the future** - all new development
- **Aura in maintenance mode** - no new features
- **Gradual deprecation** - long timeline
- **Coexistence supported** - can mix both

### Recommendations

1. **New Development**: Always use LWC
2. **Existing Aura**: Maintain but plan migration
3. **Learning Priority**: Focus on LWC first
4. **Career**: LWC skills more valuable

---

## Quick Reference

### Aura Component Lifecycle

```javascript
({
    doInit: function(component) {
        // On initialization
    },
    afterScriptsLoaded: function(component) {
        // After dependencies loaded
    },
    render: function(component) {
        // On render
    },
    rerender: function(component) {
        // On re-render
    },
    unrender: function(component) {
        // On destruction
    }
})
```

### Common Aura Framework Methods

```javascript
// Get/Set attributes
component.get('v.attribute');
component.set('v.attribute', value);

// Find components
component.find('componentId');

// Fire events
component.getEvent('eventName').fire();

// Navigate
var navService = component.find("navService");
navService.navigate({ type: 'standard__recordPage', ... });
```

---

## Summary

### Key Takeaways

✅ Aura is legacy but still prevalent
✅ LWC is simpler and more performant
✅ Focus learning on LWC
✅ Understand Aura to read existing code
✅ Plan migration for Aura components

### When to Use What

- **New Components**: LWC
- **Maintaining Existing**: Aura (for now)
- **Simple CRUD**: lightning-record-form (LWC)
- **Complex UI**: LWC
- **Quick Actions**: Can use either

---

## Next Steps

✅ You've learned:
- What Aura is and its history
- Key differences from LWC
- How to read Aura code
- Migration strategies

**Next Guide**: `07-Sample-Data-Scripts.md` - Populate your org with test data!

---

**Remember**: While you should understand Aura, prioritize LWC skills for your career as a Salesforce Full Stack Developer!
