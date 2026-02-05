# 02 - Project Architecture
## Contact/Lead Management System Overview

This guide explains what you'll build and how all the pieces fit together.

## 🎯 Application Overview

You're building a **Contact/Lead Management System** - a Salesforce application that helps sales teams manage their contacts and leads with custom features.

### What It Does

1. **Contact Management**
   - View all contacts in a searchable list
   - Create new contacts
   - Edit contact information
   - Track contact interactions
   - Assign contacts to different categories

2. **Lead Management**
   - Capture new leads
   - Convert leads to contacts
   - Track lead sources
   - Score leads based on criteria
   - View lead conversion analytics

3. **External Integration**
   - REST API endpoints for external systems
   - Webhook for lead creation from website forms
   - Data export capabilities

---

## 🏗️ Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                    SALESFORCE PLATFORM                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │              FRONTEND (User Interface)                    │  │
│  │                                                           │  │
│  │  ┌─────────────────┐       ┌─────────────────┐          │  │
│  │  │  LWC Components │       │ Aura Component  │          │  │
│  │  │  (Modern)       │       │ (Legacy Example)│          │  │
│  │  ├─────────────────┤       └─────────────────┘          │  │
│  │  │ - ContactList   │                                     │  │
│  │  │ - LeadCreator   │                                     │  │
│  │  │ - LeadScorer    │                                     │  │
│  │  └─────────────────┘                                     │  │
│  └────────────┬─────────────────────────────────────────────┘  │
│               │ @wire, imperative calls                        │
│               ↓                                                 │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │           BACKEND (Business Logic)                        │  │
│  │                                                           │  │
│  │  ┌─────────────────────────────────────────────────────┐ │  │
│  │  │              Apex Classes                            │ │  │
│  │  ├─────────────────────────────────────────────────────┤ │  │
│  │  │ - ContactController: Handle contact operations      │ │  │
│  │  │ - LeadController: Handle lead operations            │ │  │
│  │  │ - LeadScoringService: Calculate lead scores         │ │  │
│  │  │ - ContactHelper: Utility methods                    │ │  │
│  │  └─────────────────────────────────────────────────────┘ │  │
│  │                                                           │  │
│  │  ┌─────────────────────────────────────────────────────┐ │  │
│  │  │              Apex Triggers                           │ │  │
│  │  ├─────────────────────────────────────────────────────┤ │  │
│  │  │ - ContactTrigger: Before/After contact events       │ │  │
│  │  │ - LeadTrigger: Before/After lead events             │ │  │
│  │  └─────────────────────────────────────────────────────┘ │  │
│  │                                                           │  │
│  │  ┌─────────────────────────────────────────────────────┐ │  │
│  │  │              REST API Classes                        │ │  │
│  │  ├─────────────────────────────────────────────────────┤ │  │
│  │  │ - ContactRestService: Contact CRUD via REST         │ │  │
│  │  │ - LeadRestService: Lead creation endpoint           │ │  │
│  │  └─────────────────────────────────────────────────────┘ │  │
│  └────────────┬─────────────────────────────────────────────┘  │
│               │ SOQL, DML                                       │
│               ↓                                                 │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │                DATABASE LAYER                             │  │
│  │                                                           │  │
│  │  Standard Objects:        Custom Objects:                │  │
│  │  - Contact               - Lead_Score__c                 │  │
│  │  - Lead                  - Contact_Category__c           │  │
│  │  - Account                                               │  │
│  └──────────────────────────────────────────────────────────┘  │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
                              ↑
                              │ REST API Calls
                              │
                    ┌─────────┴──────────┐
                    │  External Systems  │
                    │  - Website Forms   │
                    │  - Mobile Apps     │
                    │  - 3rd Party Tools │
                    └────────────────────┘
```

---

## 📊 Data Model

### Standard Objects (Built into Salesforce)

#### **Contact**
Represents a person related to your business.

**Key Fields**:
- `FirstName` (Text)
- `LastName` (Text)
- `Email` (Email)
- `Phone` (Phone)
- `AccountId` (Lookup to Account)
- `Title` (Text)
- `Department` (Text)

#### **Lead**
Represents a potential customer.

**Key Fields**:
- `FirstName` (Text)
- `LastName` (Text)
- `Company` (Text)
- `Email` (Email)
- `Phone` (Phone)
- `Status` (Picklist: Open, Contacted, Qualified, Unqualified)
- `LeadSource` (Picklist: Web, Phone, Email, Referral)
- `Rating` (Picklist: Hot, Warm, Cold)

### Custom Objects (You'll Create These)

#### **Lead_Score__c**
Tracks scoring information for leads.

**Fields**:
- `Name` (Auto Number)
- `Lead__c` (Lookup to Lead) - Master-Detail relationship
- `Score__c` (Number) - Calculated score
- `Email_Opened__c` (Checkbox)
- `Website_Visited__c` (Checkbox)
- `Form_Submitted__c` (Checkbox)
- `Last_Activity_Date__c` (Date)

#### **Contact_Category__c**
Categorizes contacts for better organization.

**Fields**:
- `Name` (Text)
- `Contact__c` (Lookup to Contact)
- `Category__c` (Picklist: VIP, Partner, Customer, Prospect)
- `Priority__c` (Number)
- `Notes__c` (Long Text Area)

### Relationships

```
Account (1) ──────── (*) Contact
                          │
                          │ (Custom Lookup)
                          ↓
                     Contact_Category__c

Lead (1) ────────────── (1) Lead_Score__c
                        (Master-Detail)
```

---

## 🔧 Component Breakdown

### Lightning Web Components (LWC)

#### 1. **contactList**
- **Purpose**: Display all contacts in a searchable data table
- **Features**:
  - Search by name or email
  - Sort by columns
  - Pagination
  - Edit inline
- **Apex Class**: `ContactController.cls`

#### 2. **contactCreator**
- **Purpose**: Form to create new contacts
- **Features**:
  - Input validation
  - Related account selection
  - Category assignment
  - Success/error messages
- **Apex Class**: `ContactController.cls`

#### 3. **leadScorer**
- **Purpose**: Display and update lead scores
- **Features**:
  - Show score breakdown
  - Update scoring criteria
  - Visual score indicator
  - Refresh scores
- **Apex Class**: `LeadScoringService.cls`

#### 4. **leadCapture**
- **Purpose**: Quick lead creation form
- **Features**:
  - Minimal fields for quick entry
  - Auto-score on creation
  - Duplicate detection
- **Apex Class**: `LeadController.cls`

### Apex Classes

#### 1. **ContactController**
```apex
public with sharing class ContactController {
    @AuraEnabled(cacheable=true)
    public static List<Contact> getContacts(String searchTerm)
    
    @AuraEnabled
    public static Contact createContact(Contact newContact)
    
    @AuraEnabled
    public static void updateContact(Contact contactToUpdate)
}
```

#### 2. **LeadController**
```apex
public with sharing class LeadController {
    @AuraEnabled
    public static Lead createLead(Lead newLead)
    
    @AuraEnabled(cacheable=true)
    public static List<Lead> getLeadsByStatus(String status)
}
```

#### 3. **LeadScoringService**
```apex
public class LeadScoringService {
    public static Integer calculateScore(Id leadId)
    
    public static void updateLeadScores(List<Id> leadIds)
    
    private static Integer getActivityScore(Lead lead)
}
```

#### 4. **ContactRestService**
```apex
@RestResource(urlMapping='/api/contacts/*')
global with sharing class ContactRestService {
    @HttpGet
    global static List<Contact> getContacts()
    
    @HttpPost
    global static Contact createContact(Contact newContact)
}
```

### Apex Triggers

#### 1. **ContactTrigger**
```apex
trigger ContactTrigger on Contact (before insert, after insert, before update) {
    // Validate email format
    // Auto-assign categories
    // Log contact creation
}
```

#### 2. **LeadTrigger**
```apex
trigger LeadTrigger on Lead (after insert, after update) {
    // Calculate initial score
    // Update score on status change
    // Send notification on qualified lead
}
```

---

## 🔄 Data Flow Examples

### Example 1: Creating a Contact

```
User fills form in LWC (contactCreator)
        ↓
JavaScript calls Apex method
        ↓
ContactController.createContact(newContact)
        ↓
Validates data
        ↓
INSERT DML operation
        ↓
ContactTrigger fires (before insert)
        ↓
Additional validation/processing
        ↓
Record saved to database
        ↓
ContactTrigger fires (after insert)
        ↓
Create default Contact_Category__c
        ↓
Success message to LWC
        ↓
UI updates with new contact
```

### Example 2: External Lead Creation via REST API

```
Website form submission
        ↓
POST request to /api/leads
        ↓
LeadRestService.createLead()
        ↓
Validates required fields
        ↓
Creates Lead record
        ↓
LeadTrigger fires (after insert)
        ↓
LeadScoringService.calculateScore()
        ↓
Creates Lead_Score__c record
        ↓
Returns Lead ID to external system
```

---

## 📁 Project File Structure

```
contact-lead-manager/
├── force-app/
│   └── main/
│       └── default/
│           ├── classes/
│           │   ├── ContactController.cls
│           │   ├── ContactController.cls-meta.xml
│           │   ├── LeadController.cls
│           │   ├── LeadController.cls-meta.xml
│           │   ├── LeadScoringService.cls
│           │   ├── LeadScoringService.cls-meta.xml
│           │   ├── ContactRestService.cls
│           │   ├── ContactRestService.cls-meta.xml
│           │   ├── LeadRestService.cls
│           │   └── LeadRestService.cls-meta.xml
│           │
│           ├── triggers/
│           │   ├── ContactTrigger.trigger
│           │   ├── ContactTrigger.trigger-meta.xml
│           │   ├── LeadTrigger.trigger
│           │   └── LeadTrigger.trigger-meta.xml
│           │
│           ├── lwc/
│           │   ├── contactList/
│           │   │   ├── contactList.js
│           │   │   ├── contactList.html
│           │   │   ├── contactList.css
│           │   │   └── contactList.js-meta.xml
│           │   ├── contactCreator/
│           │   ├── leadScorer/
│           │   └── leadCapture/
│           │
│           ├── aura/
│           │   └── contactListAura/  (legacy example)
│           │
│           ├── objects/
│           │   ├── Lead_Score__c/
│           │   │   ├── Lead_Score__c.object-meta.xml
│           │   │   └── fields/
│           │   └── Contact_Category__c/
│           │
│           └── tabs/
│               ├── Contact_Management.tab-meta.xml
│               └── Lead_Dashboard.tab-meta.xml
│
├── scripts/
│   └── apex/
│       └── create-sample-data.apex
│
└── sfdx-project.json
```

---

## 🎓 Technology Integration

### How Technologies Work Together

1. **LWC (Frontend) ↔ Apex (Backend)**
   - LWC calls Apex using `@wire` decorator or imperative calls
   - Apex returns data to LWC
   - Communication is asynchronous

2. **Apex ↔ Database**
   - Apex uses SOQL to query data
   - Apex uses DML (Insert, Update, Delete) to modify data
   - All database operations are transactional

3. **Triggers ↔ Apex Classes**
   - Triggers call service classes for complex logic
   - Keeps trigger code clean and testable
   - Follows best practices (trigger framework pattern)

4. **REST API ↔ External Systems**
   - External systems make HTTP requests
   - Salesforce authenticates via OAuth or session ID
   - REST classes process requests and return JSON

---

## 🔐 Security Model

### Sharing and Visibility

- **with sharing**: Enforces Salesforce sharing rules
- **without sharing**: Bypasses sharing rules (use carefully)
- **inherited sharing**: Uses caller's sharing context

### Field-Level Security

- Components respect field-level security
- Users see only fields they have access to
- Apex can bypass (if needed) with `Security.stripInaccessible()`

---

## 🧪 Testing Strategy

Each component type requires different testing:

1. **Apex Classes**: Unit tests (75% coverage required)
2. **Triggers**: Test all trigger scenarios
3. **LWC**: Jest tests for JavaScript logic
4. **REST APIs**: Test with Postman and Apex tests
5. **Integration**: End-to-end testing

---

## 📈 Learning Path Through Architecture

**Recommended Order**:

1. **Start with Data Model** (Objects and Fields)
   - Understand what you're storing
   
2. **Build Apex Classes** (Backend Logic)
   - Create the foundation
   
3. **Create LWC Components** (Frontend)
   - Build the user interface
   
4. **Add Triggers** (Automation)
   - Automate business logic
   
5. **Implement REST APIs** (Integration)
   - Enable external access
   
6. **Review Aura** (Legacy Understanding)
   - Compare with LWC

---

## 🎯 Key Takeaways

- **Separation of Concerns**: UI (LWC) separate from logic (Apex)
- **Reusability**: Components and classes can be reused
- **Scalability**: Architecture supports growth
- **Maintainability**: Clear structure makes updates easier
- **Security**: Built-in security at every layer

---

## Next Steps

Now that you understand the architecture, let's start building!

**Next Guide**: `03-Apex-Guide.md` - We'll start with the backend (Apex classes and triggers)

---

## Quick Reference

### Component Communication Patterns

```javascript
// LWC calling Apex (cached)
@wire(getContacts, { searchTerm: '$searchTerm' })
contacts;

// LWC calling Apex (imperative)
createContact({ contact: newContact })
    .then(result => { /* success */ })
    .catch(error => { /* error */ });
```

### Apex Database Operations

```apex
// Query
List<Contact> contacts = [SELECT Id, Name FROM Contact WHERE Email != null];

// Insert
insert newContact;

// Update
update existingContact;

// Delete
delete oldContact;
```

---

**Ready to code?** → Continue to `03-Apex-Guide.md`
