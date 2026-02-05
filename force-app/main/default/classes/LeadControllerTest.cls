@isTest
private class LeadControllerTest {
    
    @TestSetup
    static void setupTestData() {
        List<Lead> leads = new List<Lead>();
        for (Integer i = 0; i < 5; i++) {
            leads.add(new Lead(
                FirstName = 'Test' + i,
                LastName = 'Lead' + i,
                Company = 'Company ' + i,
                Email = 'lead' + i + '@example.com',
                Status = 'Open - Not Contacted',
                LeadSource = 'Web'
            ));
        }
        insert leads;
    }
    
    @isTest
    static void testGetLeads() {
        Test.startTest();
        List<Lead> results = LeadController.getLeads('');
        Test.stopTest();
        
        System.assertEquals(5, results.size(), 'Should return 5 leads');
    }
    
    @isTest
    static void testGetLeadsWithSearch() {
        Test.startTest();
        List<Lead> results = LeadController.getLeads('Test0');
        Test.stopTest();
        
        System.assert(results.size() >= 1, 'Should find at least one lead');
    }
    
    @isTest
    static void testGetLeadsByStatus() {
        Test.startTest();
        List<Lead> results = LeadController.getLeadsByStatus('Open - Not Contacted');
        Test.stopTest();
        
        System.assertEquals(5, results.size(), 'Should return 5 leads');
    }
    
    @isTest
    static void testGetLeadsByStatusAll() {
        Test.startTest();
        List<Lead> results = LeadController.getLeadsByStatus('All');
        Test.stopTest();
        
        System.assertEquals(5, results.size(), 'Should return all leads');
    }
    
    @isTest
    static void testGetLeadsBySource() {
        Test.startTest();
        List<Lead> results = LeadController.getLeadsBySource('Web');
        Test.stopTest();
        
        System.assertEquals(5, results.size(), 'Should return 5 leads');
    }
    
    @isTest
    static void testGetLeadById() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        Test.startTest();
        Lead result = LeadController.getLeadById(testLead.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Should return a lead');
    }
    
    @isTest
    static void testCreateLead() {
        Lead newLead = new Lead(
            FirstName = 'New',
            LastName = 'Lead',
            Company = 'New Company'
        );
        
        Test.startTest();
        Lead result = LeadController.createLead(newLead);
        Test.stopTest();
        
        System.assertNotEquals(null, result.Id, 'Lead should be created');
    }
    
    @isTest
    static void testUpdateLead() {
        Lead testLead = [SELECT Id, FirstName FROM Lead LIMIT 1];
        testLead.FirstName = 'Updated';
        
        Test.startTest();
        Lead result = LeadController.updateLead(testLead);
        Test.stopTest();
        
        System.assertEquals('Updated', result.FirstName, 'Name should be updated');
    }
    
    @isTest
    static void testUpdateLeadStatus() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        Test.startTest();
        LeadController.updateLeadStatus(testLead.Id, 'Working - Contacted');
        Test.stopTest();
        
        Lead updated = [SELECT Status FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('Working - Contacted', updated.Status, 'Status should be updated');
    }
    
    @isTest
    static void testDeleteLead() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        Test.startTest();
        LeadController.deleteLead(testLead.Id);
        Test.stopTest();
        
        List<Lead> remaining = [SELECT Id FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals(0, remaining.size(), 'Lead should be deleted');
    }
    
    @isTest
    static void testGetLeadCountByStatus() {
        Test.startTest();
        Map<String, Integer> results = LeadController.getLeadCountByStatus();
        Test.stopTest();
        
        System.assert(results.containsKey('Open - Not Contacted'), 'Should have status count');
    }
    
    @isTest
    static void testGetLeadStatusOptions() {
        Test.startTest();
        List<Map<String, String>> results = LeadController.getLeadStatusOptions();
        Test.stopTest();
        
        System.assert(results.size() > 0, 'Should return status options');
    }
    
    @isTest
    static void testGetLeadSourceOptions() {
        Test.startTest();
        List<Map<String, String>> results = LeadController.getLeadSourceOptions();
        Test.stopTest();
        
        System.assert(results.size() > 0, 'Should return source options');
    }
}
