# 05 - REST API Guide
## External Integration with Salesforce

Learn how to expose Salesforce data to external systems via custom REST APIs.

## 🎯 What You'll Learn

- REST API fundamentals
- Creating custom REST endpoints
- Authentication and security
- Request/Response handling
- Testing with Postman
- Best practices

**Estimated Time**: 2-3 hours

---

## Part 1: REST API Basics

### What are REST APIs in Salesforce?

Salesforce provides REST APIs for:
1. **Standard REST API** - Access standard Salesforce objects
2. **Custom REST API** - Create your own endpoints with Apex

We'll focus on **Custom REST APIs** using Apex.

### HTTP Methods

- **GET** - Retrieve data
- **POST** - Create data
- **PUT** - Update data (full)
- **PATCH** - Update data (partial)
- **DELETE** - Delete data

---

## Part 2: ContactRestService

### Create the REST Service

Create: `force-app/main/default/classes/ContactRestService.cls`

```apex
/**
 * REST API for Contact operations
 * Base URL: /services/apexrest/api/contacts
 */
@RestResource(urlMapping='/api/contacts/*')
global with sharing class ContactRestService {
    
    /**
     * GET - Retrieve contacts
     * URL: GET /services/apexrest/api/contacts
     * Query params: ?searchTerm=john&limit=10
     */
    @HttpGet
    global static List<ContactResponse> getContacts() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        
        try {
            // Get query parameters
            String searchTerm = req.params.get('searchTerm');
            String limitStr = req.params.get('limit');
            Integer limitValue = String.isNotBlank(limitStr) ? 
                                 Integer.valueOf(limitStr) : 100;
            
            // Build query
            String query = 'SELECT Id, FirstName, LastName, Email, Phone, Department ' +
                          'FROM Contact ';
            
            if (String.isNotBlank(searchTerm)) {
                String searchPattern = '%' + searchTerm + '%';
                query += 'WHERE Name LIKE :searchPattern OR Email LIKE :searchPattern ';
            }
            
            query += 'ORDER BY LastName LIMIT :limitValue';
            
            List<Contact> contacts = Database.query(query);
            
            // Transform to response objects
            List<ContactResponse> responses = new List<ContactResponse>();
            for (Contact c : contacts) {
                responses.add(new ContactResponse(c));
            }
            
            res.statusCode = 200;
            return responses;
            
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf(JSON.serialize(
                new ErrorResponse('Internal server error', e.getMessage())
            ));
            return null;
        }
    }
    
    /**
     * POST - Create a contact
     * URL: POST /services/apexrest/api/contacts
     * Body: { "firstName": "John", "lastName": "Doe", "email": "john@example.com" }
     */
    @HttpPost
    global static ContactResponse createContact() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        
        try {
            // Parse request body
            String requestBody = req.requestBody.toString();
            ContactRequest contactReq = (ContactRequest)JSON.deserialize(
                requestBody, ContactRequest.class
            );
            
            // Validate
            if (String.isBlank(contactReq.lastName)) {
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    new ErrorResponse('Validation failed', 'Last name is required')
                ));
                return null;
            }
            
            // Check for duplicates
            List<Contact> existingContacts = [
                SELECT Id FROM Contact 
                WHERE Email = :contactReq.email 
                AND Email != null 
                LIMIT 1
            ];
            
            if (!existingContacts.isEmpty()) {
                res.statusCode = 409;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    new ErrorResponse('Duplicate', 'Contact with this email already exists')
                ));
                return null;
            }
            
            // Create contact
            Contact newContact = new Contact(
                FirstName = contactReq.firstName,
                LastName = contactReq.lastName,
                Email = contactReq.email,
                Phone = contactReq.phone,
                Department = contactReq.department
            );
            
            insert newContact;
            
            // Return created contact
            Contact created = [
                SELECT Id, FirstName, LastName, Email, Phone, Department
                FROM Contact
                WHERE Id = :newContact.Id
            ];
            
            res.statusCode = 201;
            return new ContactResponse(created);
            
        } catch (JSONException e) {
            res.statusCode = 400;
            res.responseBody = Blob.valueOf(JSON.serialize(
                new ErrorResponse('Invalid JSON', e.getMessage())
            ));
            return null;
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf(JSON.serialize(
                new ErrorResponse('Internal server error', e.getMessage())
            ));
            return null;
        }
    }
    
    /**
     * PATCH - Update a contact
     * URL: PATCH /services/apexrest/api/contacts/{contactId}
     */
    @HttpPatch
    global static ContactResponse updateContact() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        
        try {
            // Get contact ID from URL
            String requestUri = req.requestURI;
            String contactId = requestUri.substring(requestUri.lastIndexOf('/') + 1);
            
            // Parse request body
            String requestBody = req.requestBody.toString();
            ContactRequest contactReq = (ContactRequest)JSON.deserialize(
                requestBody, ContactRequest.class
            );
            
            // Verify contact exists
            List<Contact> contacts = [
                SELECT Id FROM Contact WHERE Id = :contactId LIMIT 1
            ];
            
            if (contacts.isEmpty()) {
                res.statusCode = 404;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    new ErrorResponse('Not found', 'Contact not found')
                ));
                return null;
            }
            
            // Update contact
            Contact contactToUpdate = new Contact(Id = contactId);
            
            if (contactReq.firstName != null) {
                contactToUpdate.FirstName = contactReq.firstName;
            }
            if (contactReq.lastName != null) {
                contactToUpdate.LastName = contactReq.lastName;
            }
            if (contactReq.email != null) {
                contactToUpdate.Email = contactReq.email;
            }
            if (contactReq.phone != null) {
                contactToUpdate.Phone = contactReq.phone;
            }
            if (contactReq.department != null) {
                contactToUpdate.Department = contactReq.department;
            }
            
            update contactToUpdate;
            
            // Return updated contact
            Contact updated = [
                SELECT Id, FirstName, LastName, Email, Phone, Department
                FROM Contact
                WHERE Id = :contactId
            ];
            
            res.statusCode = 200;
            return new ContactResponse(updated);
            
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf(JSON.serialize(
                new ErrorResponse('Internal server error', e.getMessage())
            ));
            return null;
        }
    }
    
    /**
     * DELETE - Delete a contact
     * URL: DELETE /services/apexrest/api/contacts/{contactId}
     */
    @HttpDelete
    global static void deleteContact() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        
        try {
            // Get contact ID from URL
            String requestUri = req.requestURI;
            String contactId = requestUri.substring(requestUri.lastIndexOf('/') + 1);
            
            // Verify contact exists
            List<Contact> contacts = [
                SELECT Id FROM Contact WHERE Id = :contactId LIMIT 1
            ];
            
            if (contacts.isEmpty()) {
                res.statusCode = 404;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    new ErrorResponse('Not found', 'Contact not found')
                ));
                return;
            }
            
            // Delete contact
            delete contacts[0];
            
            res.statusCode = 204; // No content
            
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf(JSON.serialize(
                new ErrorResponse('Internal server error', e.getMessage())
            ));
        }
    }
    
    // Inner classes for request/response
    global class ContactRequest {
        global String firstName;
        global String lastName;
        global String email;
        global String phone;
        global String department;
    }
    
    global class ContactResponse {
        global String id;
        global String firstName;
        global String lastName;
        global String email;
        global String phone;
        global String department;
        
        global ContactResponse(Contact c) {
            this.id = c.Id;
            this.firstName = c.FirstName;
            this.lastName = c.LastName;
            this.email = c.Email;
            this.phone = c.Phone;
            this.department = c.Department;
        }
    }
    
    global class ErrorResponse {
        global String error;
        global String message;
        
        global ErrorResponse(String error, String message) {
            this.error = error;
            this.message = message;
        }
    }
}
```

---

## Part 3: LeadRestService

Create: `force-app/main/default/classes/LeadRestService.cls`

```apex
/**
 * REST API for Lead operations
 * Base URL: /services/apexrest/api/leads
 */
@RestResource(urlMapping='/api/leads/*')
global with sharing class LeadRestService {
    
    /**
     * POST - Create a lead (for web forms)
     * URL: POST /services/apexrest/api/leads
     */
    @HttpPost
    global static LeadResponse createLead() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        
        try {
            // Parse request
            String requestBody = req.requestBody.toString();
            LeadRequest leadReq = (LeadRequest)JSON.deserialize(
                requestBody, LeadRequest.class
            );
            
            // Validate required fields
            if (String.isBlank(leadReq.lastName)) {
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    new ErrorResponse('Validation failed', 'Last name is required')
                ));
                return null;
            }
            
            if (String.isBlank(leadReq.company)) {
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    new ErrorResponse('Validation failed', 'Company is required')
                ));
                return null;
            }
            
            // Create lead
            Lead newLead = new Lead(
                FirstName = leadReq.firstName,
                LastName = leadReq.lastName,
                Company = leadReq.company,
                Email = leadReq.email,
                Phone = leadReq.phone,
                Status = 'Open - Not Contacted',
                LeadSource = leadReq.leadSource != null ? leadReq.leadSource : 'Web'
            );
            
            insert newLead;
            
            // Lead trigger will create score record automatically
            
            // Return created lead
            Lead created = [
                SELECT Id, Name, Company, Email, Phone, Status, LeadSource
                FROM Lead
                WHERE Id = :newLead.Id
            ];
            
            res.statusCode = 201;
            return new LeadResponse(created);
            
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf(JSON.serialize(
                new ErrorResponse('Internal server error', e.getMessage())
            ));
            return null;
        }
    }
    
    /**
     * GET - Get leads by status
     * URL: GET /services/apexrest/api/leads?status=Open
     */
    @HttpGet
    global static List<LeadResponse> getLeads() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        
        try {
            String status = req.params.get('status');
            
            String query = 'SELECT Id, Name, Company, Email, Phone, Status, LeadSource ' +
                          'FROM Lead ';
            
            if (String.isNotBlank(status)) {
                query += 'WHERE Status = :status ';
            }
            
            query += 'ORDER BY CreatedDate DESC LIMIT 100';
            
            List<Lead> leads = Database.query(query);
            
            List<LeadResponse> responses = new List<LeadResponse>();
            for (Lead l : leads) {
                responses.add(new LeadResponse(l));
            }
            
            res.statusCode = 200;
            return responses;
            
        } catch (Exception e) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf(JSON.serialize(
                new ErrorResponse('Internal server error', e.getMessage())
            ));
            return null;
        }
    }
    
    // Inner classes
    global class LeadRequest {
        global String firstName;
        global String lastName;
        global String company;
        global String email;
        global String phone;
        global String leadSource;
    }
    
    global class LeadResponse {
        global String id;
        global String name;
        global String company;
        global String email;
        global String phone;
        global String status;
        global String leadSource;
        
        global LeadResponse(Lead l) {
            this.id = l.Id;
            this.name = l.Name;
            this.company = l.Company;
            this.email = l.Email;
            this.phone = l.Phone;
            this.status = l.Status;
            this.leadSource = l.LeadSource;
        }
    }
    
    global class ErrorResponse {
        global String error;
        global String message;
        
        global ErrorResponse(String error, String message) {
            this.error = error;
            this.message = message;
        }
    }
}
```

---

## Part 4: Authentication

### Connected App Setup

1. In Salesforce Setup, search for "App Manager"
2. Click "New Connected App"
3. Fill in:
   - **Connected App Name**: Contact Lead API
   - **API Name**: Contact_Lead_API
   - **Contact Email**: your email
4. Enable OAuth Settings:
   - **Callback URL**: https://login.salesforce.com/services/oauth2/callback
   - **Selected OAuth Scopes**: 
     - Full access (full)
     - Perform requests at any time (refresh_token, offline_access)
5. Save

### OAuth 2.0 Flow

**Get Access Token:**
```bash
curl -X POST https://login.salesforce.com/services/oauth2/token \
  -d "grant_type=password" \
  -d "client_id=YOUR_CLIENT_ID" \
  -d "client_secret=YOUR_CLIENT_SECRET" \
  -d "username=YOUR_USERNAME" \
  -d "password=YOUR_PASSWORD_AND_SECURITY_TOKEN"
```

Response:
```json
{
  "access_token": "00D...",
  "instance_url": "https://yourinstance.salesforce.com",
  "id": "https://login.salesforce.com/id/00D.../005...",
  "token_type": "Bearer",
  "issued_at": "1234567890",
  "signature": "..."
}
```

---

## Part 5: Testing with Postman

### Setup Postman

1. Download Postman: https://www.postman.com/downloads/
2. Create a new collection: "Salesforce Contact Lead API"

### GET Contacts

**Request:**
```
GET {{instanceUrl}}/services/apexrest/api/contacts?searchTerm=john&limit=10
Authorization: Bearer {{accessToken}}
```

**Headers:**
```
Authorization: Bearer YOUR_ACCESS_TOKEN
Content-Type: application/json
```

### POST Create Contact

**Request:**
```
POST {{instanceUrl}}/services/apexrest/api/contacts
Authorization: Bearer {{accessToken}}
Content-Type: application/json
```

**Body (JSON):**
```json
{
  "firstName": "John",
  "lastName": "Doe",
  "email": "john.doe@example.com",
  "phone": "555-0123",
  "department": "Sales"
}
```

**Expected Response (201 Created):**
```json
{
  "id": "003XXXXXXXXXXXXXXX",
  "firstName": "John",
  "lastName": "Doe",
  "email": "john.doe@example.com",
  "phone": "555-0123",
  "department": "Sales"
}
```

### PATCH Update Contact

**Request:**
```
PATCH {{instanceUrl}}/services/apexrest/api/contacts/003XXXXXXXXXXXXXXX
Authorization: Bearer {{accessToken}}
Content-Type: application/json
```

**Body (JSON):**
```json
{
  "phone": "555-9999",
  "department": "Marketing"
}
```

### POST Create Lead

**Request:**
```
POST {{instanceUrl}}/services/apexrest/api/leads
Authorization: Bearer {{accessToken}}
Content-Type: application/json
```

**Body (JSON):**
```json
{
  "firstName": "Jane",
  "lastName": "Smith",
  "company": "Acme Corp",
  "email": "jane@acme.com",
  "phone": "555-0456",
  "leadSource": "Web"
}
```

---

## Part 6: Testing REST APIs with Apex

Create: `force-app/main/default/classes/ContactRestServiceTest.cls`

```apex
@isTest
private class ContactRestServiceTest {
    
    @TestSetup
    static void setupTestData() {
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < 5; i++) {
            contacts.add(new Contact(
                FirstName = 'Test',
                LastName = 'Contact ' + i,
                Email = 'test' + i + '@example.com'
            ));
        }
        insert contacts;
    }
    
    @isTest
    static void testGetContacts() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/api/contacts';
        req.httpMethod = 'GET';
        req.addParameter('searchTerm', 'Test');
        
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        List<ContactRestService.ContactResponse> results = 
            ContactRestService.getContacts();
        Test.stopTest();
        
        System.assertEquals(5, results.size());
        System.assertEquals(200, res.statusCode);
    }
    
    @isTest
    static void testCreateContact() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/api/contacts';
        req.httpMethod = 'POST';
        
        ContactRestService.ContactRequest contactReq = 
            new ContactRestService.ContactRequest();
        contactReq.firstName = 'New';
        contactReq.lastName = 'Contact';
        contactReq.email = 'new@example.com';
        
        req.requestBody = Blob.valueOf(JSON.serialize(contactReq));
        
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        ContactRestService.ContactResponse result = 
            ContactRestService.createContact();
        Test.stopTest();
        
        System.assertNotEquals(null, result.id);
        System.assertEquals(201, res.statusCode);
        System.assertEquals('New', result.firstName);
    }
    
    @isTest
    static void testCreateContactDuplicate() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/api/contacts';
        req.httpMethod = 'POST';
        
        ContactRestService.ContactRequest contactReq = 
            new ContactRestService.ContactRequest();
        contactReq.lastName = 'Duplicate';
        contactReq.email = 'test0@example.com'; // Exists from setup
        
        req.requestBody = Blob.valueOf(JSON.serialize(contactReq));
        
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        ContactRestService.ContactResponse result = 
            ContactRestService.createContact();
        Test.stopTest();
        
        System.assertEquals(null, result);
        System.assertEquals(409, res.statusCode);
    }
}
```

---

## Part 7: Real-World Integration Example

### Website Form to Lead

**HTML Form (on your website):**
```html
<form id="leadForm">
  <input type="text" name="firstName" placeholder="First Name">
  <input type="text" name="lastName" placeholder="Last Name" required>
  <input type="text" name="company" placeholder="Company" required>
  <input type="email" name="email" placeholder="Email">
  <input type="tel" name="phone" placeholder="Phone">
  <button type="submit">Submit</button>
</form>

<script>
document.getElementById('leadForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  
  const formData = {
    firstName: e.target.firstName.value,
    lastName: e.target.lastName.value,
    company: e.target.company.value,
    email: e.target.email.value,
    phone: e.target.phone.value,
    leadSource: 'Web'
  };
  
  try {
    const response = await fetch('YOUR_SALESFORCE_URL/services/apexrest/api/leads', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer YOUR_ACCESS_TOKEN'
      },
      body: JSON.stringify(formData)
    });
    
    if (response.ok) {
      alert('Thank you! We will contact you soon.');
      e.target.reset();
    } else {
      alert('Error submitting form. Please try again.');
    }
  } catch (error) {
    console.error('Error:', error);
    alert('Error submitting form. Please try again.');
  }
});
</script>
```

---

## Best Practices

### 1. Security
- Always use `with sharing` for REST classes
- Validate all input data
- Never expose sensitive data
- Use proper authentication

### 2. Error Handling
- Return appropriate HTTP status codes
- Provide meaningful error messages
- Log errors for debugging
- Handle exceptions gracefully

### 3. Performance
- Limit query results
- Use efficient SOQL queries
- Bulkify operations
- Consider caching when appropriate

### 4. API Design
- Use RESTful conventions
- Version your APIs
- Document endpoints
- Provide examples

### 5. Testing
- Test all HTTP methods
- Test error scenarios
- Test with invalid data
- Test authentication

---

## HTTP Status Codes

- **200 OK** - Successful GET/PATCH
- **201 Created** - Successful POST
- **204 No Content** - Successful DELETE
- **400 Bad Request** - Invalid input
- **401 Unauthorized** - Authentication failed
- **404 Not Found** - Resource not found
- **409 Conflict** - Duplicate resource
- **500 Internal Server Error** - Server error

---

## Deployment

```bash
# Deploy REST classes
sf project deploy start --source-dir force-app/main/default/classes
```

---

## Next Steps

✅ You've learned:
- Creating custom REST APIs
- Handling requests and responses
- Authentication with OAuth
- Testing with Postman and Apex
- Real-world integration

**Next Guide**: `06-Aura-Guide.md` - Understanding the legacy framework

---

## Quick Reference

```apex
// REST Resource
@RestResource(urlMapping='/api/resource/*')
global class MyRestService {
    
    @HttpGet
    global static List<Object> getRecords() { }
    
    @HttpPost
    global static Object createRecord() { }
    
    @HttpPatch
    global static Object updateRecord() { }
    
    @HttpDelete
    global static void deleteRecord() { }
}

// Access request/response
RestRequest req = RestContext.request;
RestResponse res = RestContext.response;
res.statusCode = 200;
```
