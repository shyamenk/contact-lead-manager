# 07 - Sample Data Scripts
## Populating Your Org with Test Data

Learn how to create realistic sample data for testing and development.

## 🎯 What You'll Learn

- Creating custom objects
- Anonymous Apex scripts
- Bulk data creation
- Data relationships
- Realistic test scenarios

**Estimated Time**: 1-2 hours

---

## Part 1: Create Custom Objects First

Before creating data, we need the custom objects.

### Create Lead_Score__c Object

1. In Setup, search for "Object Manager"
2. Click "Create" → "Custom Object"
3. Fill in:
   - **Label**: Lead Score
   - **Plural Label**: Lead Scores
   - **Object Name**: Lead_Score
4. Save

### Add Fields to Lead_Score__c

Create these custom fields:

1. **Lead__c** (Master-Detail Relationship)
   - Related To: Lead
   - Relationship Name: Lead_Scores

2. **Score__c** (Number)
   - Length: 18, Decimal Places: 0
   - Default Value: 0

3. **Email_Opened__c** (Checkbox)
   - Default: Unchecked

4. **Website_Visited__c** (Checkbox)
   - Default: Unchecked

5. **Form_Submitted__c** (Checkbox)
   - Default: Unchecked

6. **Last_Activity_Date__c** (Date)

### Create Contact_Category__c Object

1. Create Custom Object:
   - **Label**: Contact Category
   - **Plural Label**: Contact Categories
   - **Object Name**: Contact_Category

2. Add Fields:

**Contact__c** (Lookup Relationship)
- Related To: Contact
- Relationship Name: Contact_Categories

**Category__c** (Picklist)
- Values: VIP, Partner, Customer, Prospect

**Priority__c** (Number)
- Length: 18, Decimal Places: 0

**Notes__c** (Long Text Area)
- Length: 32,768

---

## Part 2: Anonymous Apex Scripts

### Script 1: Create Sample Contacts

Create file: `scripts/apex/01-create-contacts.apex`

```apex
// Create 20 sample contacts with varied data
List<Contact> contacts = new List<Contact>();

String[] firstNames = new String[]{
    'John', 'Jane', 'Michael', 'Sarah', 'David',
    'Emily', 'Robert', 'Lisa', 'James', 'Mary',
    'William', 'Patricia', 'Richard', 'Jennifer', 'Charles',
    'Linda', 'Joseph', 'Barbara', 'Thomas', 'Susan'
};

String[] lastNames = new String[]{
    'Smith', 'Johnson', 'Williams', 'Brown', 'Jones',
    'Garcia', 'Miller', 'Davis', 'Rodriguez', 'Martinez',
    'Hernandez', 'Lopez', 'Gonzalez', 'Wilson', 'Anderson',
    'Thomas', 'Taylor', 'Moore', 'Jackson', 'Martin'
};

String[] departments = new String[]{
    'Sales', 'Marketing', 'Engineering', 'Support', 'Operations'
};

String[] titles = new String[]{
    'Manager', 'Director', 'VP', 'Analyst', 'Specialist',
    'Coordinator', 'Associate', 'Senior Manager', 'Lead', 'Executive'
};

for (Integer i = 0; i < 20; i++) {
    Contact c = new Contact(
        FirstName = firstNames[Math.mod(i, firstNames.size())],
        LastName = lastNames[i],
        Email = firstNames[Math.mod(i, firstNames.size())].toLowerCase() + 
                '.' + lastNames[i].toLowerCase() + '@example.com',
        Phone = '555-' + String.valueOf(1000 + i).leftPad(4, '0'),
        Department = departments[Math.mod(i, departments.size())],
        Title = titles[Math.mod(i, titles.size())],
        MailingStreet = (100 + i * 10) + ' Main Street',
        MailingCity = 'San Francisco',
        MailingState = 'CA',
        MailingPostalCode = '9410' + Math.mod(i, 10)
    );
    contacts.add(c);
}

try {
    insert contacts;
    System.debug('Successfully created ' + contacts.size() + ' contacts');
    
    for (Contact c : contacts) {
        System.debug('Created: ' + c.FirstName + ' ' + c.LastName + ' - ' + c.Email);
    }
} catch (DmlException e) {
    System.debug('Error creating contacts: ' + e.getMessage());
}
```

### Run the Script

**In VSCode:**
1. Open the file
2. Press `Ctrl+Shift+P` / `Cmd+Shift+P`
3. Select: **SFDX: Execute Anonymous Apex with Editor Contents**

**Or in CLI:**
```bash
sf apex run --file scripts/apex/01-create-contacts.apex
```

---

### Script 2: Create Contact Categories

Create file: `scripts/apex/02-create-contact-categories.apex`

```apex
// Create categories for existing contacts
List<Contact> contacts = [SELECT Id FROM Contact LIMIT 20];
List<Contact_Category__c> categories = new List<Contact_Category__c>();

String[] categoryValues = new String[]{ 'VIP', 'Partner', 'Customer', 'Prospect' };
String[] notes = new String[]{
    'High value client, priority support',
    'Strategic partnership opportunity',
    'Active customer, good relationship',
    'New prospect, needs follow-up',
    'Potential for upsell',
    'Requires attention',
    'Long-term relationship',
    'Recent inquiry'
};

for (Integer i = 0; i < contacts.size(); i++) {
    Contact_Category__c cat = new Contact_Category__c(
        Contact__c = contacts[i].Id,
        Category__c = categoryValues[Math.mod(i, categoryValues.size())],
        Priority__c = Math.mod(i, 5) + 1,
        Notes__c = notes[Math.mod(i, notes.size())]
    );
    categories.add(cat);
}

try {
    insert categories;
    System.debug('Successfully created ' + categories.size() + ' contact categories');
} catch (DmlException e) {
    System.debug('Error creating categories: ' + e.getMessage());
}
```

---

### Script 3: Create Sample Leads

Create file: `scripts/apex/03-create-leads.apex`

```apex
// Create 30 sample leads with varied statuses and sources
List<Lead> leads = new List<Lead>();

String[] firstNames = new String[]{
    'Alice', 'Bob', 'Carol', 'Dan', 'Eve',
    'Frank', 'Grace', 'Henry', 'Ivy', 'Jack',
    'Kelly', 'Leo', 'Mona', 'Ned', 'Olivia',
    'Paul', 'Quinn', 'Rachel', 'Steve', 'Tina',
    'Uma', 'Victor', 'Wendy', 'Xavier', 'Yolanda',
    'Zach', 'Amy', 'Brian', 'Cathy', 'Derek'
};

String[] companies = new String[]{
    'Acme Corp', 'TechStart Inc', 'Global Solutions', 'Innovation Labs',
    'Digital Dynamics', 'Future Tech', 'Smart Systems', 'Cloud Nine',
    'Data Driven Co', 'AI Innovations', 'Quantum Leap', 'Bright Ideas',
    'Swift Solutions', 'Agile Apps', 'Rapid Response', 'Peak Performance'
};

String[] statuses = new String[]{
    'Open - Not Contacted', 'Working - Contacted', 'Closed - Converted', 'Closed - Not Converted'
};

String[] sources = new String[]{
    'Web', 'Phone Inquiry', 'Partner Referral', 'Purchased List', 'Other'
};

String[] ratings = new String[]{ 'Hot', 'Warm', 'Cold' };

for (Integer i = 0; i < 30; i++) {
    Lead lead = new Lead(
        FirstName = firstNames[i],
        LastName = 'Lead-' + String.valueOf(i).leftPad(3, '0'),
        Company = companies[Math.mod(i, companies.size())],
        Email = firstNames[i].toLowerCase() + '.lead' + i + '@example.com',
        Phone = '555-' + String.valueOf(2000 + i).leftPad(4, '0'),
        Status = statuses[Math.mod(i, statuses.size())],
        LeadSource = sources[Math.mod(i, sources.size())],
        Rating = ratings[Math.mod(i, ratings.size())],
        Industry = 'Technology',
        NumberOfEmployees = (i + 1) * 10,
        AnnualRevenue = (i + 1) * 100000
    );
    leads.add(lead);
}

try {
    insert leads;
    System.debug('Successfully created ' + leads.size() + ' leads');
    
    // Count by status
    Map<String, Integer> statusCounts = new Map<String, Integer>();
    for (Lead l : leads) {
        Integer count = statusCounts.get(l.Status);
        statusCounts.put(l.Status, count == null ? 1 : count + 1);
    }
    
    System.debug('Leads by status:');
    for (String status : statusCounts.keySet()) {
        System.debug('  ' + status + ': ' + statusCounts.get(status));
    }
} catch (DmlException e) {
    System.debug('Error creating leads: ' + e.getMessage());
}
```

---

### Script 4: Create Lead Scores

Create file: `scripts/apex/04-create-lead-scores.apex`

```apex
// Create lead score records for existing leads
List<Lead> leads = [SELECT Id, Rating, LeadSource FROM Lead];
List<Lead_Score__c> scores = new List<Lead_Score__c>();

for (Lead lead : leads) {
    // Randomize scoring criteria
    Integer randomSeed = Math.mod(Integer.valueOf(Math.random() * 1000), 10);
    
    Lead_Score__c score = new Lead_Score__c(
        Lead__c = lead.Id,
        Score__c = 0, // Will be calculated by trigger
        Email_Opened__c = randomSeed > 5,
        Website_Visited__c = randomSeed > 3,
        Form_Submitted__c = randomSeed > 7,
        Last_Activity_Date__c = Date.today().addDays(-randomSeed)
    );
    scores.add(score);
}

try {
    insert scores;
    System.debug('Successfully created ' + scores.size() + ' lead scores');
    
    // Trigger will calculate actual scores
    System.debug('Scores created - triggers will calculate final values');
} catch (DmlException e) {
    System.debug('Error creating lead scores: ' + e.getMessage());
}
```

---

### Script 5: Update Lead Scores (Manual Calculation)

Create file: `scripts/apex/05-calculate-lead-scores.apex`

```apex
// Manually calculate and update lead scores
// (In case trigger doesn't run automatically)

List<Lead_Score__c> scores = [
    SELECT Id, Lead__c, Lead__r.Rating, Lead__r.LeadSource,
           Email_Opened__c, Website_Visited__c, Form_Submitted__c, Score__c
    FROM Lead_Score__c
];

for (Lead_Score__c score : scores) {
    Integer totalScore = 0;
    
    // Activity scoring
    if (score.Email_Opened__c) totalScore += 10;
    if (score.Website_Visited__c) totalScore += 15;
    if (score.Form_Submitted__c) totalScore += 20;
    
    // Rating bonus
    if (score.Lead__r.Rating == 'Hot') totalScore += 25;
    else if (score.Lead__r.Rating == 'Warm') totalScore += 15;
    
    // Source bonus
    if (score.Lead__r.LeadSource == 'Web') totalScore += 10;
    else if (score.Lead__r.LeadSource == 'Partner Referral') totalScore += 20;
    
    score.Score__c = totalScore;
}

try {
    update scores;
    System.debug('Successfully updated ' + scores.size() + ' lead scores');
    
    // Show score distribution
    Integer highScores = 0;
    Integer mediumScores = 0;
    Integer lowScores = 0;
    
    for (Lead_Score__c score : scores) {
        if (score.Score__c >= 50) highScores++;
        else if (score.Score__c >= 30) mediumScores++;
        else lowScores++;
    }
    
    System.debug('Score Distribution:');
    System.debug('  High (50+): ' + highScores);
    System.debug('  Medium (30-49): ' + mediumScores);
    System.debug('  Low (<30): ' + lowScores);
    
} catch (DmlException e) {
    System.debug('Error updating scores: ' + e.getMessage());
}
```

---

## Part 3: Verification Scripts

### Verify Data Creation

Create file: `scripts/apex/06-verify-data.apex`

```apex
// Verify all sample data was created correctly

System.debug('=== DATA VERIFICATION ===');
System.debug('');

// Contacts
Integer contactCount = [SELECT COUNT() FROM Contact];
System.debug('Contacts: ' + contactCount);

// Contact Categories
Integer categoryCount = [SELECT COUNT() FROM Contact_Category__c];
System.debug('Contact Categories: ' + categoryCount);

// Leads
Integer leadCount = [SELECT COUNT() FROM Lead];
System.debug('Leads: ' + leadCount);

// Lead Scores
Integer scoreCount = [SELECT COUNT() FROM Lead_Score__c];
System.debug('Lead Scores: ' + scoreCount);

System.debug('');
System.debug('=== DETAILED BREAKDOWN ===');
System.debug('');

// Contacts by Department
System.debug('Contacts by Department:');
AggregateResult[] deptResults = [
    SELECT Department, COUNT(Id) total
    FROM Contact
    WHERE Department != null
    GROUP BY Department
];
for (AggregateResult result : deptResults) {
    System.debug('  ' + result.get('Department') + ': ' + result.get('total'));
}

System.debug('');

// Leads by Status
System.debug('Leads by Status:');
AggregateResult[] statusResults = [
    SELECT Status, COUNT(Id) total
    FROM Lead
    GROUP BY Status
];
for (AggregateResult result : statusResults) {
    System.debug('  ' + result.get('Status') + ': ' + result.get('total'));
}

System.debug('');

// Lead Score Distribution
System.debug('Lead Score Distribution:');
List<Lead_Score__c> scores = [SELECT Score__c FROM Lead_Score__c];
Integer highScores = 0;
Integer mediumScores = 0;
Integer lowScores = 0;

for (Lead_Score__c score : scores) {
    if (score.Score__c >= 50) highScores++;
    else if (score.Score__c >= 30) mediumScores++;
    else lowScores++;
}

System.debug('  High (50+): ' + highScores);
System.debug('  Medium (30-49): ' + mediumScores);
System.debug('  Low (<30): ' + lowScores);
```

---

## Part 4: Cleanup Scripts

### Delete All Sample Data

Create file: `scripts/apex/99-cleanup-data.apex`

```apex
// WARNING: This will delete ALL data!
// Use only in development orgs

System.debug('=== CLEANUP STARTING ===');

try {
    // Delete Lead Scores (must be first due to master-detail)
    List<Lead_Score__c> scores = [SELECT Id FROM Lead_Score__c];
    delete scores;
    System.debug('Deleted ' + scores.size() + ' Lead Scores');
    
    // Delete Contact Categories
    List<Contact_Category__c> categories = [SELECT Id FROM Contact_Category__c];
    delete categories;
    System.debug('Deleted ' + categories.size() + ' Contact Categories');
    
    // Delete Leads
    List<Lead> leads = [SELECT Id FROM Lead];
    delete leads;
    System.debug('Deleted ' + leads.size() + ' Leads');
    
    // Delete Contacts
    List<Contact> contacts = [SELECT Id FROM Contact];
    delete contacts;
    System.debug('Deleted ' + contacts.size() + ' Contacts');
    
    System.debug('=== CLEANUP COMPLETE ===');
    
} catch (DmlException e) {
    System.debug('Error during cleanup: ' + e.getMessage());
}
```

---

## Part 5: Running All Scripts in Order

### Complete Setup Script

Create file: `scripts/apex/00-complete-setup.apex`

```apex
// Complete data setup - runs all creation scripts in order
// Make sure custom objects are created first!

System.debug('=== STARTING COMPLETE DATA SETUP ===');
System.debug('');

try {
    // Step 1: Create Contacts
    System.debug('Step 1: Creating Contacts...');
    // [Insert content from 01-create-contacts.apex here]
    System.debug('✓ Contacts created');
    System.debug('');
    
    // Step 2: Create Contact Categories
    System.debug('Step 2: Creating Contact Categories...');
    // [Insert content from 02-create-contact-categories.apex here]
    System.debug('✓ Contact Categories created');
    System.debug('');
    
    // Step 3: Create Leads
    System.debug('Step 3: Creating Leads...');
    // [Insert content from 03-create-leads.apex here]
    System.debug('✓ Leads created');
    System.debug('');
    
    // Step 4: Create Lead Scores
    System.debug('Step 4: Creating Lead Scores...');
    // [Insert content from 04-create-lead-scores.apex here]
    System.debug('✓ Lead Scores created');
    System.debug('');
    
    // Step 5: Calculate Scores
    System.debug('Step 5: Calculating Lead Scores...');
    // [Insert content from 05-calculate-lead-scores.apex here]
    System.debug('✓ Scores calculated');
    System.debug('');
    
    System.debug('=== SETUP COMPLETE ===');
    System.debug('Run script 06-verify-data.apex to verify creation');
    
} catch (Exception e) {
    System.debug('ERROR: ' + e.getMessage());
    System.debug('Stack Trace: ' + e.getStackTraceString());
}
```

---

## Part 6: Best Practices

### 1. Data Quality
- Use realistic data
- Vary values for better testing
- Include edge cases
- Match production patterns

### 2. Relationships
- Create parent records first
- Verify lookups exist
- Handle master-detail carefully

### 3. Error Handling
- Use try-catch blocks
- Log errors clearly
- Verify after creation
- Provide rollback scripts

### 4. Organization
- Number scripts in execution order
- Comment each section
- Make scripts reusable
- Keep cleanup scripts separate

---

## Summary

✅ You now have:
- Custom objects created
- Sample contacts with categories
- Sample leads with scores
- Verification scripts
- Cleanup scripts

### Next Steps

1. Run scripts in order (01-06)
2. Verify data with script 06
3. Test your LWC components with real data
4. Test REST APIs with sample data

**Next Guide**: `08-Deployment-Guide.md` - Deploy everything to your org!

---

## Quick Reference

### Execute Script
```bash
# CLI
sf apex run --file scripts/apex/script-name.apex

# VSCode
# Open file → Cmd+Shift+P → SFDX: Execute Anonymous Apex with Editor Contents
```

### Query Data
```apex
// Quick data check in Developer Console
SELECT COUNT() FROM Contact;
SELECT COUNT() FROM Lead;
SELECT COUNT() FROM Lead_Score__c;
SELECT COUNT() FROM Contact_Category__c;
```
