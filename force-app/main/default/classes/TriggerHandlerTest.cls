@isTest
private class TriggerHandlerTest {
    
    @isTest
    static void testContactTriggerAfterInsert() {
        Test.startTest();
        Contact newContact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'test@example.com'
        );
        insert newContact;
        Test.stopTest();
        
        List<Contact_Category__c> categories = [
            SELECT Id, Contact__c, Category__c 
            FROM Contact_Category__c 
            WHERE Contact__c = :newContact.Id
        ];
        
        System.assertEquals(1, categories.size(), 'Should create one category');
        System.assertEquals('Prospect', categories[0].Category__c, 'Default category should be Prospect');
    }
    
    @isTest
    static void testContactTriggerAfterUpdate() {
        Contact newContact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'test@example.com'
        );
        insert newContact;
        
        Test.startTest();
        newContact.Email = 'updated@example.com';
        update newContact;
        Test.stopTest();
        
        Contact_Category__c category = [
            SELECT Notes__c 
            FROM Contact_Category__c 
            WHERE Contact__c = :newContact.Id
            LIMIT 1
        ];
        
        System.assert(category.Notes__c.contains('Email updated'), 'Should note email change');
    }
    
    @isTest
    static void testLeadTriggerAfterInsert() {
        Test.startTest();
        Lead newLead = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Company = 'Test Company',
            LeadSource = 'Web',
            Rating = 'Hot'
        );
        insert newLead;
        Test.stopTest();
        
        List<Lead_Score__c> scores = [
            SELECT Id, Score__c, Lead__c 
            FROM Lead_Score__c 
            WHERE Lead__c = :newLead.Id
        ];
        
        System.assertEquals(1, scores.size(), 'Should create one score');
        System.assert(scores[0].Score__c > 0, 'Score should be greater than 0');
    }
    
    @isTest
    static void testLeadTriggerAfterUpdateStatus() {
        Lead newLead = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Company = 'Test Company',
            Status = 'Open - Not Contacted'
        );
        insert newLead;
        
        Lead_Score__c initialScore = [
            SELECT Score__c FROM Lead_Score__c WHERE Lead__c = :newLead.Id
        ];
        
        Test.startTest();
        newLead.Status = 'Working - Contacted';
        update newLead;
        Test.stopTest();
        
        Lead_Score__c updatedScore = [
            SELECT Score__c FROM Lead_Score__c WHERE Lead__c = :newLead.Id
        ];
        
        System.assert(updatedScore.Score__c >= initialScore.Score__c, 'Score should increase or stay same');
    }
    
    @isTest
    static void testLeadTriggerAfterUpdateRating() {
        Lead newLead = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Company = 'Test Company',
            Rating = 'Cold'
        );
        insert newLead;
        
        Test.startTest();
        newLead.Rating = 'Hot';
        update newLead;
        Test.stopTest();
        
        Lead_Score__c score = [
            SELECT Score__c FROM Lead_Score__c WHERE Lead__c = :newLead.Id
        ];
        
        System.assert(score.Score__c > 0, 'Score should be positive after Hot rating');
    }
    
    @isTest
    static void testBulkContactInsert() {
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < 200; i++) {
            contacts.add(new Contact(
                FirstName = 'Bulk' + i,
                LastName = 'Contact' + i
            ));
        }
        
        Test.startTest();
        insert contacts;
        Test.stopTest();
        
        List<Contact_Category__c> categories = [
            SELECT Id FROM Contact_Category__c
        ];
        
        System.assertEquals(200, categories.size(), 'Should create 200 categories');
    }
    
    @isTest
    static void testBulkLeadInsert() {
        List<Lead> leads = new List<Lead>();
        for (Integer i = 0; i < 200; i++) {
            leads.add(new Lead(
                FirstName = 'Bulk' + i,
                LastName = 'Lead' + i,
                Company = 'Company ' + i
            ));
        }
        
        Test.startTest();
        insert leads;
        Test.stopTest();
        
        List<Lead_Score__c> scores = [SELECT Id FROM Lead_Score__c];
        System.assertEquals(200, scores.size(), 'Should create 200 scores');
    }
}
