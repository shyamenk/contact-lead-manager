@isTest
private class RestServiceTest {
    
    @TestSetup
    static void setupTestData() {
        Contact testContact = new Contact(
            FirstName = 'Rest',
            LastName = 'Contact',
            Email = 'rest@example.com'
        );
        insert testContact;
        
        Lead testLead = new Lead(
            FirstName = 'Rest',
            LastName = 'Lead',
            Company = 'Rest Company',
            Email = 'restlead@example.com'
        );
        insert testLead;
    }
    
    @isTest
    static void testContactRestGetAll() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/contacts';
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        ContactRestService.ContactResponse result = ContactRestService.getContact();
        Test.stopTest();
        
        System.assertEquals(true, result.success, 'Should succeed');
        System.assert(result.data.size() > 0, 'Should return contacts');
    }
    
    @isTest
    static void testContactRestGetById() {
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/contacts/' + testContact.Id;
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        ContactRestService.ContactResponse result = ContactRestService.getContact();
        Test.stopTest();
        
        System.assertEquals(true, result.success, 'Should succeed');
        System.assertEquals(1, result.data.size(), 'Should return one contact');
    }
    
    @isTest
    static void testContactRestCreate() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/contacts';
        req.httpMethod = 'POST';
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        ContactRestService.ContactResponse result = ContactRestService.createContact(
            'New', 'RestContact', 'new@example.com', '555-1234', 'Manager', 'Sales'
        );
        Test.stopTest();
        
        System.assertEquals(true, result.success, 'Should succeed');
        System.assertEquals(201, res.statusCode, 'Status should be 201');
    }
    
    @isTest
    static void testContactRestCreateMissingLastName() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        ContactRestService.ContactResponse result = ContactRestService.createContact(
            'New', '', 'new@example.com', null, null, null
        );
        Test.stopTest();
        
        System.assertEquals(false, result.success, 'Should fail');
        System.assertEquals(400, res.statusCode, 'Status should be 400');
    }
    
    @isTest
    static void testContactRestUpdate() {
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        ContactRestService.ContactResponse result = ContactRestService.updateContact(
            testContact.Id, 'Updated', 'Contact', 'updated@example.com', null, null, null
        );
        Test.stopTest();
        
        System.assertEquals(true, result.success, 'Should succeed');
    }
    
    @isTest
    static void testContactRestDelete() {
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/contacts/' + testContact.Id;
        req.httpMethod = 'DELETE';
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        ContactRestService.ContactResponse result = ContactRestService.deleteContact();
        Test.stopTest();
        
        System.assertEquals(true, result.success, 'Should succeed');
    }
    
    @isTest
    static void testLeadRestGetAll() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads';
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadRestService.LeadResponse result = LeadRestService.getLead();
        Test.stopTest();
        
        System.assertEquals(true, result.success, 'Should succeed');
    }
    
    @isTest
    static void testLeadRestGetById() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads/' + testLead.Id;
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadRestService.LeadResponse result = LeadRestService.getLead();
        Test.stopTest();
        
        System.assertEquals(true, result.success, 'Should succeed');
    }
    
    @isTest
    static void testLeadRestCreate() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadRestService.LeadResponse result = LeadRestService.createLead(
            'New', 'RestLead', 'New Company', 'newlead@example.com', 
            '555-5678', 'Web', null, 'Test description'
        );
        Test.stopTest();
        
        System.assertEquals(true, result.success, 'Should succeed');
        System.assertEquals(201, res.statusCode, 'Status should be 201');
    }
    
    @isTest
    static void testLeadRestCreateMissingCompany() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadRestService.LeadResponse result = LeadRestService.createLead(
            'New', 'Lead', '', 'new@example.com', null, null, null, null
        );
        Test.stopTest();
        
        System.assertEquals(false, result.success, 'Should fail');
        System.assertEquals(400, res.statusCode, 'Status should be 400');
    }
    
    @isTest
    static void testLeadRestUpdate() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadRestService.LeadResponse result = LeadRestService.updateLead(
            testLead.Id, 'Updated', 'Lead', 'Updated Company', 
            'updated@example.com', null, null, 'Hot'
        );
        Test.stopTest();
        
        System.assertEquals(true, result.success, 'Should succeed');
    }
    
    @isTest
    static void testLeadRestDelete() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/leads/' + testLead.Id;
        req.httpMethod = 'DELETE';
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        LeadRestService.LeadResponse result = LeadRestService.deleteLead();
        Test.stopTest();
        
        System.assertEquals(true, result.success, 'Should succeed');
    }
}
