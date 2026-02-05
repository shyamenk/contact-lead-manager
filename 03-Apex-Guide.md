# 03 - Apex Guide
## Backend Development with Apex

Apex is Salesforce's backend programming language - similar to Java in syntax but specifically designed for the Salesforce platform.

## 🎯 What You'll Learn

- Apex fundamentals and syntax
- SOQL (Salesforce Object Query Language)
- DML operations (Database manipulation)
- Creating controllers for LWC
- Triggers and automation
- Best practices and patterns

**Estimated Time**: 3-4 hours

---

## Part 1: Apex Fundamentals

### What is Apex?

- **Strongly typed** language (like Java, TypeScript)
- **Object-oriented** (classes, inheritance, interfaces)
- **Cloud-based** execution on Salesforce servers
- **Integrated** with Salesforce database
- **Transactional** - automatic rollback on errors

### Your First Apex Class

Let's create a simple class to understand the syntax.

#### Create the Class

In VSCode:
1. Press `Ctrl+Shift+P` / `Cmd+Shift+P`
2. Type: **SFDX: Create Apex Class**
3. Name: `ContactHelper`
4. Location: `force-app/main/default/classes`

#### Code the Class

```apex
/**
 * Helper class for Contact operations
 * Demonstrates basic Apex concepts
 */
public with sharing class ContactHelper {
    
    // Class variable (constant)
    public static final String DEFAULT_DEPARTMENT = 'Sales';
    
    /**
     * Formats a contact's full name
     * @param firstName The contact's first name
     * @param lastName The contact's last name
     * @return Formatted full name
     */
    public static String formatFullName(String firstName, String lastName) {
        // String concatenation
        if (String.isBlank(firstName)) {
            return lastName;
        }
        if (String.isBlank(lastName)) {
            return firstName;
        }
        return firstName + ' ' + lastName;
    }
    
    /**
     * Validates email format
     * @param email Email to validate
     * @return True if valid, false otherwise
     */
    public static Boolean isValidEmail(String email) {
        // Pattern matching
        String emailRegex = '^[a-zA-Z0-9._|\\\\%#~`=?&/$^*!}{+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}$';
        Pattern pattern = Pattern.compile(emailRegex);
        Matcher matcher = pattern.matcher(email);
        return matcher.matches();
    }
    
    /**
     * Gets contact count by department
     * @param department Department to count
     * @return Number of contacts in department
     */
    public static Integer getContactCount(String department) {
        // Aggregate query
        AggregateResult[] results = [
            SELECT COUNT(Id) total 
            FROM Contact 
            WHERE Department = :department
        ];
        return (Integer)results[0].get('total');
    }
}
```

### Key Concepts in This Class

1. **Access Modifiers**
   - `public` - accessible everywhere
   - `private` - only within this class
   - `global` - accessible in any namespace (rarely used)

2. **Sharing Keywords**
   - `with sharing` - respects user's sharing rules
   - `without sharing` - runs in system mode
   - `inherited sharing` - uses caller's context

3. **Static Methods**
   - Called without instantiating: `ContactHelper.formatFullName(...)`
   - Common for utility methods

4. **Data Types**
   - `String`, `Integer`, `Boolean`, `Date`, `DateTime`
   - `List<T>`, `Set<T>`, `Map<K,V>`
   - `SObject` (generic Salesforce object)

---

## Part 2: SOQL (Salesforce Object Query Language)

SOQL is how you query data from Salesforce - similar to SQL but with differences.

### Basic SOQL Syntax

```apex
// Simple query
List<Contact> contacts = [SELECT Id, Name, Email FROM Contact];

// With WHERE clause
List<Contact> activeContacts = [
    SELECT Id, Name, Email, Phone 
    FROM Contact 
    WHERE IsActive__c = true
];

// With ORDER BY and LIMIT
List<Contact> recentContacts = [
    SELECT Id, Name, CreatedDate 
    FROM Contact 
    ORDER BY CreatedDate DESC 
    LIMIT 10
];

// With relationships (parent)
List<Contact> contactsWithAccount = [
    SELECT Id, Name, Account.Name, Account.Industry 
    FROM Contact 
    WHERE AccountId != null
];

// With relationships (children)
List<Account> accountsWithContacts = [
    SELECT Id, Name, 
        (SELECT Id, Name, Email FROM Contacts)
    FROM Account
];
```

### Variable Binding

```apex
// Using bind variables (prevents SOQL injection)
String searchEmail = 'john@example.com';
List<Contact> contacts = [
    SELECT Id, Name 
    FROM Contact 
    WHERE Email = :searchEmail
];

// Dynamic binding
String department = 'Sales';
Integer minContacts = 5;
List<Contact> results = [
    SELECT Id, Name 
    FROM Contact 
    WHERE Department = :department 
    AND NumberOfEmployees__c >= :minContacts
];
```

### SOQL Functions

```apex
// COUNT
Integer totalContacts = [SELECT COUNT() FROM Contact];

// Aggregate functions
AggregateResult[] results = [
    SELECT Department, COUNT(Id) total, AVG(AnnualRevenue) avgRevenue
    FROM Contact
    WHERE Department != null
    GROUP BY Department
    HAVING COUNT(Id) > 10
];

// Date functions
List<Contact> recentContacts = [
    SELECT Id, Name 
    FROM Contact 
    WHERE CreatedDate = THIS_MONTH
];
```

---

## Part 3: DML Operations

DML (Data Manipulation Language) lets you insert, update, delete, and undelete records.

### Insert

```apex
// Single record
Contact newContact = new Contact(
    FirstName = 'John',
    LastName = 'Doe',
    Email = 'john.doe@example.com',
    Department = 'Sales'
);
insert newContact; // newContact.Id is now populated

// Multiple records (bulk)
List<Contact> newContacts = new List<Contact>();
for (Integer i = 0; i < 10; i++) {
    newContacts.add(new Contact(
        FirstName = 'Contact',
        LastName = 'Number ' + i,
        Email = 'contact' + i + '@example.com'
    ));
}
insert newContacts; // All inserted in one transaction
```

### Update

```apex
// Single record
Contact existingContact = [SELECT Id, Email FROM Contact WHERE Id = :contactId];
existingContact.Email = 'newemail@example.com';
update existingContact;

// Multiple records
List<Contact> contactsToUpdate = [
    SELECT Id, Department 
    FROM Contact 
    WHERE Department = 'Old Dept'
];
for (Contact c : contactsToUpdate) {
    c.Department = 'New Dept';
}
update contactsToUpdate;
```

### Upsert

```apex
// Insert or update based on external ID or Id
Contact contact = new Contact(
    Email = 'unique@example.com', // External ID field
    FirstName = 'Jane',
    LastName = 'Smith'
);
upsert contact Email; // Matches on Email field
```

### Delete

```apex
// Delete records
List<Contact> contactsToDelete = [
    SELECT Id FROM Contact WHERE Email = null
];
delete contactsToDelete;

// Undelete (from recycle bin)
undelete contactsToDelete;
```

### Database Class Methods (Partial Success)

```apex
// Allow partial success instead of all-or-nothing
Database.SaveResult[] results = Database.insert(newContacts, false);

for (Database.SaveResult result : results) {
    if (result.isSuccess()) {
        System.debug('Inserted: ' + result.getId());
    } else {
        for (Database.Error error : result.getErrors()) {
            System.debug('Error: ' + error.getMessage());
        }
    }
}
```

---

## Part 4: Building Controllers for LWC

Controllers expose Apex methods to Lightning Web Components.

### ContactController Class

Create: `force-app/main/default/classes/ContactController.cls`

```apex
/**
 * Controller for Contact Lightning Web Components
 */
public with sharing class ContactController {
    
    /**
     * Get contacts with optional search filtering
     * @param searchTerm Search string for name or email
     * @return List of matching contacts
     */
    @AuraEnabled(cacheable=true)
    public static List<Contact> getContacts(String searchTerm) {
        try {
            String searchPattern = '%' + searchTerm + '%';
            return [
                SELECT Id, Name, FirstName, LastName, Email, Phone, 
                       Title, Department, Account.Name
                FROM Contact
                WHERE (Name LIKE :searchPattern 
                       OR Email LIKE :searchPattern)
                ORDER BY LastName, FirstName
                LIMIT 100
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving contacts: ' + e.getMessage());
        }
    }
    
    /**
     * Get a single contact by ID
     * @param contactId The contact's Salesforce ID
     * @return Contact record
     */
    @AuraEnabled(cacheable=true)
    public static Contact getContactById(Id contactId) {
        try {
            return [
                SELECT Id, Name, FirstName, LastName, Email, Phone,
                       Title, Department, MailingStreet, MailingCity,
                       MailingState, MailingPostalCode, AccountId,
                       Account.Name
                FROM Contact
                WHERE Id = :contactId
                LIMIT 1
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving contact: ' + e.getMessage());
        }
    }
    
    /**
     * Create a new contact
     * @param newContact Contact to create
     * @return Created contact with ID
     */
    @AuraEnabled
    public static Contact createContact(Contact newContact) {
        try {
            // Validation
            if (String.isBlank(newContact.LastName)) {
                throw new AuraHandledException('Last Name is required');
            }
            
            // Check for duplicates
            List<Contact> duplicates = [
                SELECT Id 
                FROM Contact 
                WHERE Email = :newContact.Email 
                AND Email != null
                LIMIT 1
            ];
            
            if (!duplicates.isEmpty()) {
                throw new AuraHandledException('A contact with this email already exists');
            }
            
            insert newContact;
            return newContact;
            
        } catch (DmlException e) {
            throw new AuraHandledException('Error creating contact: ' + e.getDmlMessage(0));
        } catch (Exception e) {
            throw new AuraHandledException('Error: ' + e.getMessage());
        }
    }
    
    /**
     * Update an existing contact
     * @param contactToUpdate Contact with updated fields
     * @return Updated contact
     */
    @AuraEnabled
    public static Contact updateContact(Contact contactToUpdate) {
        try {
            if (contactToUpdate.Id == null) {
                throw new AuraHandledException('Contact ID is required for update');
            }
            
            update contactToUpdate;
            return contactToUpdate;
            
        } catch (DmlException e) {
            throw new AuraHandledException('Error updating contact: ' + e.getDmlMessage(0));
        } catch (Exception e) {
            throw new AuraHandledException('Error: ' + e.getMessage());
        }
    }
    
    /**
     * Delete contacts
     * @param contactIds List of contact IDs to delete
     */
    @AuraEnabled
    public static void deleteContacts(List<Id> contactIds) {
        try {
            List<Contact> contactsToDelete = [
                SELECT Id FROM Contact WHERE Id IN :contactIds
            ];
            delete contactsToDelete;
        } catch (DmlException e) {
            throw new AuraHandledException('Error deleting contacts: ' + e.getDmlMessage(0));
        }
    }
    
    /**
     * Get contact count by department
     * @return Map of department to count
     */
    @AuraEnabled(cacheable=true)
    public static Map<String, Integer> getContactCountByDepartment() {
        Map<String, Integer> departmentCounts = new Map<String, Integer>();
        
        AggregateResult[] results = [
            SELECT Department, COUNT(Id) total
            FROM Contact
            WHERE Department != null
            GROUP BY Department
        ];
        
        for (AggregateResult result : results) {
            String department = (String)result.get('Department');
            Integer count = (Integer)result.get('total');
            departmentCounts.put(department, count);
        }
        
        return departmentCounts;
    }
}
```

### Understanding @AuraEnabled

```apex
@AuraEnabled(cacheable=true)  // For read-only operations, cached on client
@AuraEnabled                  // For write operations, not cached
```

- **cacheable=true**: Used with `@wire` in LWC, data is cached
- **No cacheable**: Used with imperative calls, always hits server

---

## Part 5: LeadController Class

Create: `force-app/main/default/classes/LeadController.cls`

```apex
/**
 * Controller for Lead management
 */
public with sharing class LeadController {
    
    /**
     * Create a new lead
     * @param newLead Lead to create
     * @return Created lead with ID
     */
    @AuraEnabled
    public static Lead createLead(Lead newLead) {
        try {
            // Required field validation
            if (String.isBlank(newLead.LastName)) {
                throw new AuraHandledException('Last Name is required');
            }
            if (String.isBlank(newLead.Company)) {
                throw new AuraHandledException('Company is required');
            }
            
            // Set default values
            if (String.isBlank(newLead.Status)) {
                newLead.Status = 'Open - Not Contacted';
            }
            
            insert newLead;
            return newLead;
            
        } catch (DmlException e) {
            throw new AuraHandledException('Error creating lead: ' + e.getDmlMessage(0));
        }
    }
    
    /**
     * Get leads by status
     * @param status Lead status to filter by
     * @return List of leads
     */
    @AuraEnabled(cacheable=true)
    public static List<Lead> getLeadsByStatus(String status) {
        try {
            if (String.isBlank(status)) {
                return [
                    SELECT Id, Name, Company, Email, Phone, Status, 
                           Rating, LeadSource, CreatedDate
                    FROM Lead
                    ORDER BY CreatedDate DESC
                    LIMIT 100
                ];
            } else {
                return [
                    SELECT Id, Name, Company, Email, Phone, Status,
                           Rating, LeadSource, CreatedDate
                    FROM Lead
                    WHERE Status = :status
                    ORDER BY CreatedDate DESC
                    LIMIT 100
                ];
            }
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving leads: ' + e.getMessage());
        }
    }
    
    /**
     * Update lead status
     * @param leadId Lead to update
     * @param newStatus New status value
     */
    @AuraEnabled
    public static void updateLeadStatus(Id leadId, String newStatus) {
        try {
            Lead leadToUpdate = new Lead(
                Id = leadId,
                Status = newStatus
            );
            update leadToUpdate;
        } catch (DmlException e) {
            throw new AuraHandledException('Error updating lead: ' + e.getDmlMessage(0));
        }
    }
    
    /**
     * Get leads with high scores
     * @param minScore Minimum score threshold
     * @return List of high-scoring leads
     */
    @AuraEnabled(cacheable=true)
    public static List<Lead> getHighScoreLeads(Integer minScore) {
        try {
            return [
                SELECT Id, Name, Company, Email, Rating,
                       (SELECT Score__c FROM Lead_Scores__r ORDER BY CreatedDate DESC LIMIT 1)
                FROM Lead
                WHERE Id IN (
                    SELECT Lead__c 
                    FROM Lead_Score__c 
                    WHERE Score__c >= :minScore
                )
                ORDER BY Name
                LIMIT 50
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving leads: ' + e.getMessage());
        }
    }
}
```

---

## Part 6: LeadScoringService Class

Create: `force-app/main/default/classes/LeadScoringService.cls`

```apex
/**
 * Service class for lead scoring logic
 */
public class LeadScoringService {
    
    // Scoring constants
    private static final Integer EMAIL_OPENED_POINTS = 10;
    private static final Integer WEBSITE_VISITED_POINTS = 15;
    private static final Integer FORM_SUBMITTED_POINTS = 20;
    private static final Integer HOT_RATING_BONUS = 25;
    private static final Integer WARM_RATING_BONUS = 15;
    
    /**
     * Calculate score for a lead
     * @param leadId The lead to score
     * @return Calculated score
     */
    public static Integer calculateScore(Id leadId) {
        Lead lead = [
            SELECT Id, Rating, Status, LeadSource,
                   (SELECT Email_Opened__c, Website_Visited__c, 
                           Form_Submitted__c 
                    FROM Lead_Scores__r 
                    ORDER BY CreatedDate DESC 
                    LIMIT 1)
            FROM Lead
            WHERE Id = :leadId
        ];
        
        Integer score = 0;
        
        // Check if lead has a score record
        if (!lead.Lead_Scores__r.isEmpty()) {
            Lead_Score__c leadScore = lead.Lead_Scores__r[0];
            
            if (leadScore.Email_Opened__c) {
                score += EMAIL_OPENED_POINTS;
            }
            if (leadScore.Website_Visited__c) {
                score += WEBSITE_VISITED_POINTS;
            }
            if (leadScore.Form_Submitted__c) {
                score += FORM_SUBMITTED_POINTS;
            }
        }
        
        // Rating bonus
        if (lead.Rating == 'Hot') {
            score += HOT_RATING_BONUS;
        } else if (lead.Rating == 'Warm') {
            score += WARM_RATING_BONUS;
        }
        
        // Lead source bonus
        if (lead.LeadSource == 'Web') {
            score += 10;
        } else if (lead.LeadSource == 'Referral') {
            score += 20;
        }
        
        return score;
    }
    
    /**
     * Update scores for multiple leads
     * @param leadIds List of lead IDs to score
     */
    public static void updateLeadScores(List<Id> leadIds) {
        List<Lead_Score__c> scoresToUpdate = new List<Lead_Score__c>();
        
        for (Id leadId : leadIds) {
            try {
                Integer score = calculateScore(leadId);
                
                // Get or create score record
                List<Lead_Score__c> existingScores = [
                    SELECT Id, Score__c 
                    FROM Lead_Score__c 
                    WHERE Lead__c = :leadId 
                    ORDER BY CreatedDate DESC 
                    LIMIT 1
                ];
                
                Lead_Score__c scoreRecord;
                if (!existingScores.isEmpty()) {
                    scoreRecord = existingScores[0];
                    scoreRecord.Score__c = score;
                } else {
                    scoreRecord = new Lead_Score__c(
                        Lead__c = leadId,
                        Score__c = score
                    );
                }
                scoresToUpdate.add(scoreRecord);
                
            } catch (Exception e) {
                System.debug('Error calculating score for lead ' + leadId + ': ' + e.getMessage());
            }
        }
        
        if (!scoresToUpdate.isEmpty()) {
            upsert scoresToUpdate;
        }
    }
    
    /**
     * Get average score by lead source
     * @return Map of source to average score
     */
    @AuraEnabled(cacheable=true)
    public static Map<String, Decimal> getAverageScoreBySource() {
        Map<String, Decimal> sourceScores = new Map<String, Decimal>();
        
        AggregateResult[] results = [
            SELECT Lead__r.LeadSource source, AVG(Score__c) avgScore
            FROM Lead_Score__c
            WHERE Lead__r.LeadSource != null
            GROUP BY Lead__r.LeadSource
        ];
        
        for (AggregateResult result : results) {
            String source = (String)result.get('source');
            Decimal avgScore = (Decimal)result.get('avgScore');
            sourceScores.put(source, avgScore.setScale(2));
        }
        
        return sourceScores;
    }
}
```

---

## Part 7: Exception Handling

### Try-Catch Blocks

```apex
public static void safeOperation() {
    try {
        // Risky operation
        Contact c = [SELECT Id FROM Contact WHERE Email = 'test@test.com' LIMIT 1];
        delete c;
    } catch (QueryException e) {
        System.debug('No contact found: ' + e.getMessage());
    } catch (DmlException e) {
        System.debug('Could not delete: ' + e.getMessage());
    } catch (Exception e) {
        System.debug('Unexpected error: ' + e.getMessage());
    } finally {
        // Always executes
        System.debug('Operation completed');
    }
}
```

### Custom Exceptions

```apex
public class InvalidContactException extends Exception {}

public static void validateContact(Contact c) {
    if (String.isBlank(c.Email)) {
        throw new InvalidContactException('Email is required');
    }
}
```

---

## Part 8: Collections

### Lists

```apex
// Initialize
List<String> names = new List<String>();
List<Contact> contacts = new List<Contact>();

// Add elements
names.add('John');
names.add('Jane');

// Access by index
String firstName = names[0];  // 'John'

// Size
Integer count = names.size();  // 2

// Iterate
for (String name : names) {
    System.debug(name);
}

// For loop with index
for (Integer i = 0; i < names.size(); i++) {
    System.debug(names[i]);
}
```

### Sets

```apex
// Initialize
Set<String> uniqueEmails = new Set<String>();

// Add elements (duplicates ignored)
uniqueEmails.add('test@test.com');
uniqueEmails.add('test@test.com');  // Ignored

// Check contains
Boolean hasEmail = uniqueEmails.contains('test@test.com');

// Size
Integer count = uniqueEmails.size();  // 1
```

### Maps

```apex
// Initialize
Map<Id, Contact> contactMap = new Map<Id, Contact>();
Map<String, Integer> departmentCount = new Map<String, Integer>();

// Add key-value pairs
departmentCount.put('Sales', 10);
departmentCount.put('Marketing', 5);

// Get value
Integer salesCount = departmentCount.get('Sales');  // 10

// Check if key exists
Boolean hasSales = departmentCount.containsKey('Sales');

// Iterate
for (String dept : departmentCount.keySet()) {
    Integer count = departmentCount.get(dept);
    System.debug(dept + ': ' + count);
}
```

---

## Part 9: Apex Triggers

Triggers are code that execute before or after database operations.

### ContactTrigger

Create: `force-app/main/default/triggers/ContactTrigger.trigger`

```apex
/**
 * Trigger for Contact object
 * Handles before and after events
 */
trigger ContactTrigger on Contact (before insert, before update, after insert, after update) {
    
    if (Trigger.isBefore) {
        if (Trigger.isInsert) {
            // Before insert logic
            ContactTriggerHandler.handleBeforeInsert(Trigger.new);
        } else if (Trigger.isUpdate) {
            // Before update logic
            ContactTriggerHandler.handleBeforeUpdate(Trigger.new, Trigger.oldMap);
        }
    }
    
    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            // After insert logic
            ContactTriggerHandler.handleAfterInsert(Trigger.new);
        } else if (Trigger.isUpdate) {
            // After update logic
            ContactTriggerHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}
```

### ContactTriggerHandler

Create: `force-app/main/default/classes/ContactTriggerHandler.cls`

```apex
/**
 * Handler class for ContactTrigger
 * Keeps trigger code clean and testable
 */
public class ContactTriggerHandler {
    
    /**
     * Before insert operations
     */
    public static void handleBeforeInsert(List<Contact> newContacts) {
        for (Contact c : newContacts) {
            // Validate email
            if (String.isNotBlank(c.Email) && !ContactHelper.isValidEmail(c.Email)) {
                c.Email.addError('Invalid email format');
            }
            
            // Set default department
            if (String.isBlank(c.Department)) {
                c.Department = ContactHelper.DEFAULT_DEPARTMENT;
            }
        }
    }
    
    /**
     * Before update operations
     */
    public static void handleBeforeUpdate(List<Contact> newContacts, Map<Id, Contact> oldMap) {
        for (Contact newContact : newContacts) {
            Contact oldContact = oldMap.get(newContact.Id);
            
            // Validate email if changed
            if (newContact.Email != oldContact.Email) {
                if (String.isNotBlank(newContact.Email) && 
                    !ContactHelper.isValidEmail(newContact.Email)) {
                    newContact.Email.addError('Invalid email format');
                }
            }
        }
    }
    
    /**
     * After insert operations
     */
    public static void handleAfterInsert(List<Contact> newContacts) {
        List<Contact_Category__c> categoriesToCreate = new List<Contact_Category__c>();
        
        for (Contact c : newContacts) {
            // Create default category
            categoriesToCreate.add(new Contact_Category__c(
                Contact__c = c.Id,
                Category__c = 'Prospect',
                Priority__c = 1
            ));
        }
        
        if (!categoriesToCreate.isEmpty()) {
            insert categoriesToCreate;
        }
    }
    
    /**
     * After update operations
     */
    public static void handleAfterUpdate(List<Contact> newContacts, Map<Id, Contact> oldMap) {
        // Add custom logic here
        // Example: Send notification when email changes
    }
}
```

### LeadTrigger

Create: `force-app/main/default/triggers/LeadTrigger.trigger`

```apex
/**
 * Trigger for Lead object
 */
trigger LeadTrigger on Lead (after insert, after update) {
    
    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            LeadTriggerHandler.handleAfterInsert(Trigger.new);
        } else if (Trigger.isUpdate) {
            LeadTriggerHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}
```

### LeadTriggerHandler

Create: `force-app/main/default/classes/LeadTriggerHandler.cls`

```apex
/**
 * Handler class for LeadTrigger
 */
public class LeadTriggerHandler {
    
    /**
     * After insert - calculate initial score
     */
    public static void handleAfterInsert(List<Lead> newLeads) {
        List<Id> leadIds = new List<Id>();
        List<Lead_Score__c> scoresToCreate = new List<Lead_Score__c>();
        
        for (Lead lead : newLeads) {
            // Create initial score record
            scoresToCreate.add(new Lead_Score__c(
                Lead__c = lead.Id,
                Score__c = 0,
                Email_Opened__c = false,
                Website_Visited__c = false,
                Form_Submitted__c = true  // Assumed since lead was created
            ));
            
            leadIds.add(lead.Id);
        }
        
        // Insert score records
        if (!scoresToCreate.isEmpty()) {
            insert scoresToCreate;
        }
        
        // Calculate scores
        if (!leadIds.isEmpty()) {
            LeadScoringService.updateLeadScores(leadIds);
        }
    }
    
    /**
     * After update - recalculate score if status changed
     */
    public static void handleAfterUpdate(List<Lead> newLeads, Map<Id, Lead> oldMap) {
        List<Id> leadsToScore = new List<Id>();
        
        for (Lead newLead : newLeads) {
            Lead oldLead = oldMap.get(newLead.Id);
            
            // If status or rating changed, recalculate score
            if (newLead.Status != oldLead.Status || 
                newLead.Rating != oldLead.Rating) {
                leadsToScore.add(newLead.Id);
            }
        }
        
        if (!leadsToScore.isEmpty()) {
            LeadScoringService.updateLeadScores(leadsToScore);
        }
    }
}
```

---

## Part 10: Testing Apex Code

Every Apex class needs test coverage (minimum 75%).

### ContactControllerTest

Create: `force-app/main/default/classes/ContactControllerTest.cls`

```apex
/**
 * Test class for ContactController
 */
@isTest
private class ContactControllerTest {
    
    /**
     * Setup test data
     */
    @TestSetup
    static void setupTestData() {
        // Create test contacts
        List<Contact> testContacts = new List<Contact>();
        for (Integer i = 0; i < 5; i++) {
            testContacts.add(new Contact(
                FirstName = 'Test',
                LastName = 'Contact ' + i,
                Email = 'test' + i + '@example.com',
                Department = 'Sales'
            ));
        }
        insert testContacts;
    }
    
    /**
     * Test getContacts method
     */
    @isTest
    static void testGetContacts() {
        Test.startTest();
        List<Contact> results = ContactController.getContacts('Test');
        Test.stopTest();
        
        System.assertEquals(5, results.size(), 'Should return 5 contacts');
    }
    
    /**
     * Test createContact method
     */
    @isTest
    static void testCreateContact() {
        Contact newContact = new Contact(
            FirstName = 'New',
            LastName = 'Contact',
            Email = 'new@example.com'
        );
        
        Test.startTest();
        Contact created = ContactController.createContact(newContact);
        Test.stopTest();
        
        System.assertNotEquals(null, created.Id, 'Contact should have Id');
        
        // Verify it was inserted
        Contact verified = [SELECT Id, Email FROM Contact WHERE Id = :created.Id];
        System.assertEquals('new@example.com', verified.Email);
    }
    
    /**
     * Test duplicate detection
     */
    @isTest
    static void testDuplicateDetection() {
        Contact duplicate = new Contact(
            FirstName = 'Duplicate',
            LastName = 'Contact',
            Email = 'test0@example.com'  // Already exists from setup
        );
        
        Boolean exceptionThrown = false;
        Test.startTest();
        try {
            ContactController.createContact(duplicate);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('already exists'));
        }
        Test.stopTest();
        
        System.assert(exceptionThrown, 'Should throw exception for duplicate');
    }
    
    /**
     * Test updateContact method
     */
    @isTest
    static void testUpdateContact() {
        Contact existing = [SELECT Id, Email FROM Contact LIMIT 1];
        existing.Email = 'updated@example.com';
        
        Test.startTest();
        Contact updated = ContactController.updateContact(existing);
        Test.stopTest();
        
        Contact verified = [SELECT Email FROM Contact WHERE Id = :existing.Id];
        System.assertEquals('updated@example.com', verified.Email);
    }
}
```

### Running Tests

**In VSCode:**
1. Open test class
2. Click **Run Test** above the test method
3. Or run all: `Ctrl+Shift+P` → **SFDX: Run Apex Tests**

**In CLI:**
```bash
sf apex run test --test-level RunLocalTests --result-format human
```

---

## Best Practices

### 1. Bulkification
Always design for bulk operations (200 records per transaction).

```apex
// BAD - Query inside loop
for (Contact c : contacts) {
    Account acc = [SELECT Id FROM Account WHERE Id = :c.AccountId];
}

// GOOD - Query outside loop
Set<Id> accountIds = new Set<Id>();
for (Contact c : contacts) {
    accountIds.add(c.AccountId);
}
Map<Id, Account> accountMap = new Map<Id, Account>(
    [SELECT Id FROM Account WHERE Id IN :accountIds]
);
```

### 2. Governor Limits
- Max 100 SOQL queries per transaction
- Max 150 DML statements per transaction
- Max 50,000 records retrieved by SOQL
- Max 10,000 records processed by DML

### 3. Security
- Use `with sharing` for user-context security
- Check `Security.stripInaccessible()` for FLS
- Validate user permissions

### 4. Error Handling
- Always use try-catch
- Provide meaningful error messages
- Log errors appropriately

### 5. Code Organization
- Keep triggers simple (one line per event)
- Use handler classes for logic
- Create service classes for complex operations
- Utility classes for reusable methods

---

## Deployment

### Deploy All Apex Code

```bash
# Deploy all classes and triggers
sf project deploy start --source-dir force-app/main/default/classes
sf project deploy start --source-dir force-app/main/default/triggers

# Or deploy everything
sf project deploy start --source-dir force-app
```

### Verify Deployment

```bash
# Run all tests
sf apex run test --test-level RunLocalTests --result-format human --code-coverage
```

---

## Next Steps

✅ You've learned:
- Apex syntax and fundamentals
- SOQL and DML operations
- Building controllers for LWC
- Creating and testing triggers
- Best practices

**Next Guide**: `04-LWC-Guide.md` - Build the frontend with Lightning Web Components!

---

## Quick Reference

```apex
// SOQL
List<Contact> contacts = [SELECT Id, Name FROM Contact WHERE Email != null];

// DML
insert newRecord;
update existingRecord;
delete oldRecord;
upsert records externalIdField;

// Collections
List<String> myList = new List<String>();
Set<Id> mySet = new Set<Id>();
Map<Id, Contact> myMap = new Map<Id, Contact>();

// Error handling
try {
    // code
} catch (Exception e) {
    throw new AuraHandledException(e.getMessage());
}

// Testing
@isTest
private class MyTest {
    @TestSetup
    static void setup() { }
    
    @isTest
    static void testMethod() {
        Test.startTest();
        // test code
        Test.stopTest();
    }
}
```
