public class LeadTriggerHandler {
    
    public static void handleAfterInsert(List<Lead> newLeads) {
        createLeadScores(newLeads);
    }
    
    public static void handleAfterUpdate(List<Lead> newLeads, Map<Id, Lead> oldLeadMap) {
        checkForStatusChange(newLeads, oldLeadMap);
        checkForRatingChange(newLeads, oldLeadMap);
    }
    
    private static void createLeadScores(List<Lead> leads) {
        List<Lead_Score__c> scoresToInsert = new List<Lead_Score__c>();
        
        for (Lead lead : leads) {
            Integer initialScore = calculateInitialScore(lead);
            
            Lead_Score__c newScore = new Lead_Score__c(
                Lead__c = lead.Id,
                Score__c = initialScore,
                Email_Opened__c = false,
                Website_Visited__c = false,
                Form_Submitted__c = (lead.LeadSource == 'Web'),
                Last_Activity_Date__c = Date.today()
            );
            scoresToInsert.add(newScore);
        }
        
        if (!scoresToInsert.isEmpty()) {
            try {
                insert scoresToInsert;
            } catch (DmlException e) {
                System.debug('Error creating lead scores: ' + e.getMessage());
            }
        }
    }
    
    private static Integer calculateInitialScore(Lead lead) {
        Integer score = 0;
        
        if (lead.LeadSource == 'Web') {
            score += 30;
        } else if (lead.LeadSource == 'Phone Inquiry') {
            score += 25;
        } else if (lead.LeadSource == 'Partner Referral') {
            score += 20;
        }
        
        if (lead.Rating == 'Hot') {
            score += 25;
        } else if (lead.Rating == 'Warm') {
            score += 15;
        }
        
        if (String.isNotBlank(lead.Email)) {
            score += 10;
        }
        
        if (String.isNotBlank(lead.Phone)) {
            score += 10;
        }
        
        return Math.min(score, 100);
    }
    
    private static void checkForStatusChange(List<Lead> newLeads, Map<Id, Lead> oldLeadMap) {
        Set<Id> leadsWithStatusChange = new Set<Id>();
        Map<Id, String> newStatusMap = new Map<Id, String>();
        
        for (Lead newLead : newLeads) {
            Lead oldLead = oldLeadMap.get(newLead.Id);
            
            if (oldLead.Status != newLead.Status) {
                leadsWithStatusChange.add(newLead.Id);
                newStatusMap.put(newLead.Id, newLead.Status);
            }
        }
        
        if (!leadsWithStatusChange.isEmpty()) {
            updateScoresForStatusChange(leadsWithStatusChange, newStatusMap);
        }
    }
    
    private static void updateScoresForStatusChange(Set<Id> leadIds, Map<Id, String> newStatusMap) {
        List<Lead_Score__c> scoresToUpdate = [
            SELECT Id, Lead__c, Score__c, Last_Activity_Date__c
            FROM Lead_Score__c
            WHERE Lead__c IN :leadIds
        ];
        
        for (Lead_Score__c score : scoresToUpdate) {
            String newStatus = newStatusMap.get(score.Lead__c);
            
            if (newStatus == 'Working - Contacted') {
                score.Score__c = Math.min(score.Score__c + 10, 100);
            } else if (newStatus == 'Closed - Converted') {
                score.Score__c = 100;
            } else if (newStatus == 'Closed - Not Converted') {
                score.Score__c = 0;
            }
            
            score.Last_Activity_Date__c = Date.today();
        }
        
        if (!scoresToUpdate.isEmpty()) {
            update scoresToUpdate;
        }
    }
    
    private static void checkForRatingChange(List<Lead> newLeads, Map<Id, Lead> oldLeadMap) {
        Set<Id> leadsWithRatingChange = new Set<Id>();
        Map<Id, String> newRatingMap = new Map<Id, String>();
        
        for (Lead newLead : newLeads) {
            Lead oldLead = oldLeadMap.get(newLead.Id);
            
            if (oldLead.Rating != newLead.Rating) {
                leadsWithRatingChange.add(newLead.Id);
                newRatingMap.put(newLead.Id, newLead.Rating);
            }
        }
        
        if (!leadsWithRatingChange.isEmpty()) {
            updateScoresForRatingChange(leadsWithRatingChange, newRatingMap);
        }
    }
    
    private static void updateScoresForRatingChange(Set<Id> leadIds, Map<Id, String> newRatingMap) {
        List<Lead_Score__c> scoresToUpdate = [
            SELECT Id, Lead__c, Score__c
            FROM Lead_Score__c
            WHERE Lead__c IN :leadIds
        ];
        
        for (Lead_Score__c score : scoresToUpdate) {
            String newRating = newRatingMap.get(score.Lead__c);
            
            if (newRating == 'Hot') {
                score.Score__c = Math.min(score.Score__c + 20, 100);
            } else if (newRating == 'Warm') {
                score.Score__c = Math.min(score.Score__c + 10, 100);
            } else if (newRating == 'Cold') {
                score.Score__c = Math.max(score.Score__c - 15, 0);
            }
        }
        
        if (!scoresToUpdate.isEmpty()) {
            update scoresToUpdate;
        }
    }
}
