@isTest
private class LeadScoringServiceTest {
    
    @TestSetup
    static void setupTestData() {
        Lead testLead = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Company = 'Test Company',
            Email = 'test@example.com',
            Status = 'Open - Not Contacted',
            LeadSource = 'Web'
        );
        insert testLead;
    }
    
    @isTest
    static void testCalculateScore() {
        Lead_Score__c score = new Lead_Score__c(
            Email_Opened__c = true,
            Website_Visited__c = true,
            Form_Submitted__c = true,
            Last_Activity_Date__c = Date.today()
        );
        
        Test.startTest();
        Integer result = LeadScoringService.calculateScore(score);
        Test.stopTest();
        
        System.assertEquals(100, result, 'Score should be 100');
    }
    
    @isTest
    static void testCalculateScoreNoActivity() {
        Lead_Score__c score = new Lead_Score__c(
            Email_Opened__c = false,
            Website_Visited__c = false,
            Form_Submitted__c = false,
            Last_Activity_Date__c = null
        );
        
        Test.startTest();
        Integer result = LeadScoringService.calculateScore(score);
        Test.stopTest();
        
        System.assertEquals(0, result, 'Score should be 0');
    }
    
    @isTest
    static void testCreateLeadScores() {
        // Create a new lead without trigger (using Test.startTest to isolate)
        Lead newLead = new Lead(
            FirstName = 'Manual',
            LastName = 'Lead',
            Company = 'Manual Company'
        );
        
        Test.startTest();
        // Delete existing scores first to test manual creation
        delete [SELECT Id FROM Lead_Score__c];
        List<Lead> leads = [SELECT Id FROM Lead];
        LeadScoringService.createLeadScores(leads);
        Test.stopTest();
        
        List<Lead_Score__c> scores = [SELECT Id FROM Lead_Score__c];
        System.assert(scores.size() >= leads.size(), 'Should have scores for leads');
    }
    
    @isTest
    static void testUpdateLeadScores() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        Lead_Score__c score = new Lead_Score__c(
            Lead__c = testLead.Id,
            Score__c = 0,
            Email_Opened__c = true,
            Website_Visited__c = true,
            Form_Submitted__c = false,
            Last_Activity_Date__c = Date.today()
        );
        insert score;
        
        Set<Id> leadIds = new Set<Id>{ testLead.Id };
        
        Test.startTest();
        LeadScoringService.updateLeadScores(leadIds);
        Test.stopTest();
        
        Lead_Score__c updatedScore = [SELECT Score__c FROM Lead_Score__c WHERE Id = :score.Id];
        System.assert(updatedScore.Score__c > 0, 'Score should be updated');
    }
    
    @isTest
    static void testGetLeadScore() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        // Get existing score created by trigger
        Test.startTest();
        Lead_Score__c result = LeadScoringService.getLeadScore(testLead.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Should return score');
        System.assert(result.Score__c >= 0, 'Score should be non-negative');
    }
    
    @isTest
    static void testUpdateScoreCriteria() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        Test.startTest();
        Lead_Score__c result = LeadScoringService.updateScoreCriteria(
            testLead.Id, true, true, false
        );
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Should return score');
        System.assertEquals(true, result.Email_Opened__c, 'Email should be marked');
    }
    
    @isTest
    static void testRecordActivity() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        // Get existing score created by trigger
        Lead_Score__c score = [SELECT Id FROM Lead_Score__c WHERE Lead__c = :testLead.Id LIMIT 1];
        
        Test.startTest();
        LeadScoringService.recordActivity(testLead.Id, 'email');
        Test.stopTest();
        
        Lead_Score__c updated = [SELECT Email_Opened__c FROM Lead_Score__c WHERE Id = :score.Id];
        System.assertEquals(true, updated.Email_Opened__c, 'Email should be marked');
    }
    
    @isTest
    static void testGetTopScoredLeads() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        Lead_Score__c score = new Lead_Score__c(
            Lead__c = testLead.Id,
            Score__c = 80
        );
        insert score;
        
        Test.startTest();
        List<Map<String, Object>> results = LeadScoringService.getTopScoredLeads(10);
        Test.stopTest();
        
        System.assert(results.size() > 0, 'Should return scored leads');
    }
    
    @isTest
    static void testGetScoreRating() {
        System.assertEquals('Hot', LeadScoringService.getScoreRating(80), 'Should be Hot');
        System.assertEquals('Warm', LeadScoringService.getScoreRating(50), 'Should be Warm');
        System.assertEquals('Cold', LeadScoringService.getScoreRating(20), 'Should be Cold');
    }
}
