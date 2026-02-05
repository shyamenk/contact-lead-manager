# 08 - Deployment Guide
## Deploying and Testing Your Application

Learn how to deploy your Contact/Lead Management System and test everything works.

## 🎯 What You'll Learn

- Deploying code to Salesforce
- Running tests
- Creating Lightning pages
- Troubleshooting common issues
- Best practices for deployment

**Estimated Time**: 2-3 hours

---

## Part 1: Pre-Deployment Checklist

### ✅ Verify Your Code is Ready

Before deploying, ensure:

1. **All Apex classes created:**
   - ContactController
   - LeadController
   - LeadScoringService
   - ContactRestService
   - LeadRestService
   - ContactTriggerHandler
   - LeadTriggerHandler

2. **All triggers created:**
   - ContactTrigger
   - LeadTrigger

3. **All LWC components created:**
   - contactList
   - contactCreator
   - leadScorer
   - leadCapture

4. **All test classes written:**
   - ContactControllerTest
   - LeadControllerTest
   - ContactRestServiceTest

5. **Custom objects created:**
   - Lead_Score__c
   - Contact_Category__c

---

## Part 2: Deploy in the Correct Order

### Step 1: Deploy Custom Objects

```bash
# Deploy custom objects and fields
sf project deploy start --source-dir force-app/main/default/objects
```

Verify deployment:
```bash
sf project deploy report
```

### Step 2: Deploy Apex Classes

```bash
# Deploy all Apex classes (including test classes)
sf project deploy start --source-dir force-app/main/default/classes
```

**Note**: Classes without test coverage will NOT deploy to production!

### Step 3: Deploy Triggers

```bash
# Deploy all triggers
sf project deploy start --source-dir force-app/main/default/triggers
```

### Step 4: Deploy LWC Components

```bash
# Deploy all Lightning Web Components
sf project deploy start --source-dir force-app/main/default/lwc
```

### Alternative: Deploy Everything at Once

```bash
# Deploy all source code
sf project deploy start --source-dir force-app
```

---

## Part 3: Running Tests

### Run All Tests

```bash
# Run all Apex tests in org
sf apex run test --test-level RunLocalTests --result-format human --code-coverage
```

### Run Specific Test Class

```bash
# Run specific test class
sf apex run test --class-names ContactControllerTest --result-format human
```

### Required Test Coverage

- **Minimum**: 75% code coverage for deployment
- **Best Practice**: Aim for 85%+ coverage
- **Required for Production**: ALL code must have tests

### View Test Results

```bash
# Get detailed test results
sf apex get test --test-run-id 707XXXXXXXXXXXXXXX
```

---

## Part 4: Create Lightning App Page

### Option 1: Lightning App Builder (GUI)

1. **Open Setup**
   - Go to: Setup → User Interface → Lightning App Builder

2. **Create New Page**
   - Click "New"
   - Select "App Page"
   - Choose "Three Regions" layout
   - Name: "Contact Lead Manager"
   - Click "Next" then "Finish"

3. **Add Components**
   - **Left Region**: Drag `contactList` component
   - **Main Region**: Drag `leadScorer` component
   - **Right Region**: Drag `contactCreator` component

4. **Save and Activate**
   - Click "Save"
   - Click "Activate"
   - Choose "Add to Navigation Menu"
   - Select navigation menu to add to
   - Click "Save"

5. **Test the Page**
   - Click "Back" to return to Setup
   - Navigate to your new page via App Launcher

### Option 2: Create via Metadata (Advanced)

Create file: `force-app/main/default/flexipages/Contact_Lead_Manager.flexipage-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<FlexiPage xmlns="http://soap.sforce.com/2006/04/metadata">
    <flexiPageRegions>
        <name>region1</name>
        <type>Region</type>
        <itemInstances>
            <componentInstance>
                <componentName>contactList</componentName>
            </componentInstance>
        </itemInstances>
    </flexiPageRegions>
    <flexiPageRegions>
        <name>region2</name>
        <type>Region</type>
        <itemInstances>
            <componentInstance>
                <componentName>leadScorer</componentName>
            </componentInstance>
        </itemInstances>
    </flexiPageRegions>
    <flexiPageRegions>
        <name>region3</name>
        <type>Region</type>
        <itemInstances>
            <componentInstance>
                <componentName>contactCreator</componentName>
            </componentInstance>
        </itemInstances>
    </flexiPageRegions>
    <masterLabel>Contact Lead Manager</masterLabel>
    <template>
        <name>flexipage:appHomeTemplateThreeColumnsWide</name>
    </template>
    <type>AppPage</type>
</FlexiPage>
```

Deploy:
```bash
sf project deploy start --source-dir force-app/main/default/flexipages
```

---

## Part 5: Load Sample Data

### Execute Data Scripts

Run scripts in order:

```bash
# 1. Create contacts
sf apex run --file scripts/apex/01-create-contacts.apex

# 2. Create contact categories
sf apex run --file scripts/apex/02-create-contact-categories.apex

# 3. Create leads
sf apex run --file scripts/apex/03-create-leads.apex

# 4. Create lead scores
sf apex run --file scripts/apex/04-create-lead-scores.apex

# 5. Calculate scores
sf apex run --file scripts/apex/05-calculate-lead-scores.apex

# 6. Verify data
sf apex run --file scripts/apex/06-verify-data.apex
```

---

## Part 6: End-to-End Testing

### Test 1: Contact List Component

1. Navigate to Contact Lead Manager page
2. Verify contactList shows data
3. Test search functionality
4. Try sorting columns
5. Test row actions (if implemented)

### Test 2: Contact Creator

1. Fill out contact form
2. Click "Save"
3. Verify success message
4. Check contact appears in list
5. Try creating duplicate (should fail)

### Test 3: Lead Scorer

1. Select a lead from dropdown
2. Verify score displays
3. Toggle scoring criteria
4. Click "Update Score"
5. Verify score changes

### Test 4: REST APIs

**Using Postman:**

1. **Get OAuth Token** (see REST API Guide)

2. **Test GET Contacts:**
```
GET {{instanceUrl}}/services/apexrest/api/contacts
Authorization: Bearer {{token}}
```

3. **Test POST Contact:**
```
POST {{instanceUrl}}/services/apexrest/api/contacts
Authorization: Bearer {{token}}
Content-Type: application/json

{
  "firstName": "Test",
  "lastName": "API User",
  "email": "testapi@example.com"
}
```

4. **Test POST Lead:**
```
POST {{instanceUrl}}/services/apexrest/api/leads
Authorization: Bearer {{token}}
Content-Type: application/json

{
  "firstName": "Test",
  "lastName": "Lead",
  "company": "Test Company",
  "email": "testlead@example.com"
}
```

---

## Part 7: Common Issues and Solutions

### Issue 1: "Component not found in page"

**Problem:** LWC component doesn't appear in Lightning App Builder

**Solutions:**
1. Check `js-meta.xml` file has correct targets:
```xml
<targets>
    <target>lightning__AppPage</target>
    <target>lightning__RecordPage</target>
    <target>lightning__HomePage</target>
</targets>
```

2. Verify component deployed:
```bash
sf project deploy start --source-dir force-app/main/default/lwc/componentName
```

3. Refresh Lightning App Builder page

### Issue 2: "Insufficient Privileges"

**Problem:** Apex class or object not accessible

**Solutions:**
1. Check sharing settings in Apex class:
```apex
public with sharing class MyClass {  // Correct
```

2. Verify field-level security:
   - Setup → Object Manager → Select Object → Fields → Check field visibility

3. Check profile permissions:
   - Setup → Profiles → Select Profile → Object Settings

### Issue 3: "Apex Test Failures"

**Problem:** Tests fail during deployment

**Solutions:**
1. Run tests locally first:
```bash
sf apex run test --test-level RunLocalTests
```

2. Check test coverage:
```bash
sf apex get test --test-run-id YOUR_TEST_RUN_ID --code-coverage
```

3. Fix failing tests before deploying

4. Ensure @TestSetup data is correct

### Issue 4: "No data in components"

**Problem:** LWC components load but show no data

**Solutions:**
1. Verify sample data exists:
```apex
SELECT COUNT() FROM Contact;
SELECT COUNT() FROM Lead;
```

2. Check browser console for errors:
   - Open Developer Tools (F12)
   - Check Console tab

3. Verify Apex method is @AuraEnabled:
```apex
@AuraEnabled(cacheable=true)
public static List<Contact> getContacts() {
```

4. Check import statement in LWC:
```javascript
import getContacts from '@salesforce/apex/ContactController.getContacts';
```

### Issue 5: "REST API Authentication Failed"

**Problem:** 401 Unauthorized error

**Solutions:**
1. Verify access token is valid:
   - Tokens expire after session timeout
   - Get new token if expired

2. Check Connected App settings:
   - Setup → App Manager → Find your Connected App
   - Verify OAuth settings

3. Ensure correct instance URL:
```
https://[YOUR-INSTANCE].salesforce.com
NOT https://login.salesforce.com
```

### Issue 6: "Trigger not firing"

**Problem:** Trigger doesn't execute

**Solutions:**
1. Verify trigger is deployed:
```bash
sf project deploy start --source-dir force-app/main/default/triggers
```

2. Check trigger is active (in Setup → Apex Triggers)

3. Verify trigger events are correct:
```apex
trigger MyTrigger on Contact (after insert) {
    // Make sure event matches your use case
}
```

4. Add debug logs:
```apex
System.debug('Trigger fired!');
```

### Issue 7: "Changes not appearing"

**Problem:** Code changes don't reflect in org

**Solutions:**
1. Clear browser cache:
   - Hard refresh: Ctrl+Shift+R (Windows) or Cmd+Shift+R (Mac)

2. Verify deployment succeeded:
```bash
sf project deploy report
```

3. Check you're in the correct org:
```bash
sf org display
```

4. Redeploy:
```bash
sf project deploy start --source-dir force-app
```

---

## Part 8: Performance Optimization

### 1. Enable Caching

For read-only Apex methods:
```apex
@AuraEnabled(cacheable=true)  // Enables client-side caching
public static List<Contact> getContacts() {
```

### 2. Lazy Loading

Load data only when needed:
```javascript
connectedCallback() {
    // Don't load data here
}

handleTabChange() {
    if (!this.dataLoaded) {
        this.loadData();
        this.dataLoaded = true;
    }
}
```

### 3. Pagination

For large data sets:
```apex
public static List<Contact> getContacts(Integer pageNumber, Integer pageSize) {
    Integer offset = (pageNumber - 1) * pageSize;
    return [SELECT Id, Name FROM Contact LIMIT :pageSize OFFSET :offset];
}
```

### 4. Efficient SOQL

```apex
// BAD - N+1 queries
for (Contact c : contacts) {
    Account acc = [SELECT Id FROM Account WHERE Id = :c.AccountId];
}

// GOOD - Single query
Map<Id, Account> accounts = new Map<Id, Account>(
    [SELECT Id FROM Account WHERE Id IN :accountIds]
);
```

---

## Part 9: Monitoring and Debugging

### Enable Debug Logs

1. Setup → Debug Logs
2. Click "New"
3. Select your user
4. Set debug level to "FINEST"
5. Save

### View Debug Logs

```bash
# Tail logs in CLI
sf apex tail log

# Or in Setup → Debug Logs → View
```

### Monitor API Usage

Setup → System Overview → API Usage

### Check Governor Limits

```apex
System.debug('SOQL Queries: ' + Limits.getQueries() + ' / ' + Limits.getLimitQueries());
System.debug('DML Statements: ' + Limits.getDmlStatements() + ' / ' + Limits.getLimitDmlStatements());
```

---

## Part 10: Deployment Best Practices

### 1. Version Control
- Always use Git
- Commit before deploying
- Create branches for features
- Tag releases

### 2. Testing Strategy
- Write tests first (TDD)
- Aim for 85%+ coverage
- Test positive and negative cases
- Test bulk operations

### 3. Deployment Process
1. Develop in sandbox
2. Test thoroughly
3. Deploy to sandbox
4. User acceptance testing
5. Deploy to production
6. Monitor for issues

### 4. Rollback Plan
- Keep previous version in Git
- Know how to retrieve from org
- Document manual steps
- Have rollback scripts ready

### 5. Documentation
- Comment complex logic
- Document API endpoints
- Create user guides
- Maintain changelog

---

## Part 11: Production Deployment

### Differences from Sandbox

1. **Test Coverage Required**
   - 75% minimum for all code
   - All triggers must have tests

2. **Validation Before Deploy**
```bash
# Validate without deploying
sf project deploy start --source-dir force-app --test-level RunLocalTests --dry-run
```

3. **Deploy to Production**
```bash
# Deploy with tests
sf project deploy start --source-dir force-app --test-level RunLocalTests --target-org production
```

4. **Quick Deploy**
If validation succeeds:
```bash
# Deploy previously validated deployment
sf project deploy quick --job-id VALIDATION_JOB_ID --target-org production
```

---

## Deployment Checklist

### Pre-Deployment
- [ ] All code reviewed
- [ ] All tests passing (75%+ coverage)
- [ ] Sample data scripts tested
- [ ] Components work in sandbox
- [ ] REST APIs tested with Postman
- [ ] User acceptance testing complete
- [ ] Rollback plan documented

### Deployment
- [ ] Deploy custom objects
- [ ] Deploy Apex classes
- [ ] Deploy triggers
- [ ] Deploy LWC components
- [ ] Run all tests
- [ ] Create Lightning pages
- [ ] Load sample data
- [ ] End-to-end testing

### Post-Deployment
- [ ] Verify all components visible
- [ ] Test user workflows
- [ ] Check debug logs for errors
- [ ] Monitor performance
- [ ] Document any issues
- [ ] Update team

---

## Summary

✅ You've learned:
- How to deploy Salesforce code
- Running and managing tests
- Creating Lightning pages
- Troubleshooting common issues
- Best practices for deployment

### Your Application is Now Live! 🎉

You've successfully built and deployed a complete Salesforce full-stack application including:
- Backend (Apex)
- Frontend (LWC)
- REST APIs
- Database (Custom Objects)
- Sample Data
- Tests

---

## Quick Reference

### Common Commands

```bash
# Deploy all code
sf project deploy start --source-dir force-app

# Run all tests
sf apex run test --test-level RunLocalTests

# Open org
sf org open

# View logs
sf apex tail log

# Check deployment status
sf project deploy report

# Validate before deploy
sf project deploy start --source-dir force-app --dry-run

# Get org info
sf org display
```

---

## Next Steps

### Continue Learning

1. **Certifications**
   - Salesforce Platform Developer I
   - Salesforce Platform Developer II
   - Salesforce JavaScript Developer I

2. **Advanced Topics**
   - Asynchronous Apex (Batch, Queueable, Future)
   - Platform Events
   - Change Data Capture
   - Integration patterns

3. **Build More Projects**
   - Extend this application
   - Create portfolio projects
   - Contribute to open source

### Resources

- [Trailhead](https://trailhead.salesforce.com) - Free learning platform
- [Developer Forums](https://developer.salesforce.com/forums) - Community support
- [Stack Exchange](https://salesforce.stackexchange.com) - Q&A
- [Salesforce DX Guide](https://developer.salesforce.com/docs/atlas.en-us.sfdx_dev.meta/sfdx_dev/)

---

**Congratulations! You're now a Salesforce Full Stack Developer!** 🚀
