public class LeadScoringService {
    
    private static final Integer EMAIL_OPENED_POINTS = 20;
    private static final Integer WEBSITE_VISITED_POINTS = 25;
    private static final Integer FORM_SUBMITTED_POINTS = 30;
    private static final Integer MAX_RECENCY_POINTS = 25;
    private static final Integer MAX_SCORE = 100;
    
    public static Integer calculateScore(Lead_Score__c leadScore) {
        Integer score = 0;
        
        if (leadScore.Email_Opened__c) {
            score += EMAIL_OPENED_POINTS;
        }
        
        if (leadScore.Website_Visited__c) {
            score += WEBSITE_VISITED_POINTS;
        }
        
        if (leadScore.Form_Submitted__c) {
            score += FORM_SUBMITTED_POINTS;
        }
        
        score += calculateRecencyScore(leadScore.Last_Activity_Date__c);
        
        return Math.min(score, MAX_SCORE);
    }
    
    private static Integer calculateRecencyScore(Date lastActivityDate) {
        if (lastActivityDate == null) {
            return 0;
        }
        
        Integer daysSinceActivity = lastActivityDate.daysBetween(Date.today());
        
        if (daysSinceActivity <= 1) {
            return 25;
        } else if (daysSinceActivity <= 7) {
            return 20;
        } else if (daysSinceActivity <= 14) {
            return 15;
        } else if (daysSinceActivity <= 30) {
            return 10;
        } else if (daysSinceActivity <= 60) {
            return 5;
        }
        
        return 0;
    }
    
    public static void createLeadScores(List<Lead> newLeads) {
        List<Lead_Score__c> scoresToInsert = new List<Lead_Score__c>();
        
        for (Lead lead : newLeads) {
            Lead_Score__c newScore = new Lead_Score__c(
                Lead__c = lead.Id,
                Score__c = 0,
                Email_Opened__c = false,
                Website_Visited__c = false,
                Form_Submitted__c = false,
                Last_Activity_Date__c = Date.today()
            );
            scoresToInsert.add(newScore);
        }
        
        if (!scoresToInsert.isEmpty()) {
            insert scoresToInsert;
        }
    }
    
    public static void updateLeadScores(Set<Id> leadIds) {
        if (leadIds == null || leadIds.isEmpty()) {
            return;
        }
        
        List<Lead_Score__c> scoresToUpdate = [
            SELECT Id, Lead__c, Score__c, Email_Opened__c, 
                   Website_Visited__c, Form_Submitted__c, Last_Activity_Date__c
            FROM Lead_Score__c
            WHERE Lead__c IN :leadIds
        ];
        
        for (Lead_Score__c score : scoresToUpdate) {
            score.Score__c = calculateScore(score);
        }
        
        if (!scoresToUpdate.isEmpty()) {
            update scoresToUpdate;
        }
    }
    
    @AuraEnabled
    public static Lead_Score__c getLeadScore(Id leadId) {
        List<Lead_Score__c> scores = [
            SELECT Id, Lead__c, Score__c, Email_Opened__c, 
                   Website_Visited__c, Form_Submitted__c, Last_Activity_Date__c
            FROM Lead_Score__c
            WHERE Lead__c = :leadId
            LIMIT 1
        ];
        
        if (scores.isEmpty()) {
            return null;
        }
        
        return scores[0];
    }
    
    @AuraEnabled
    public static Lead_Score__c updateScoreCriteria(Id leadId, Boolean emailOpened, 
                                                     Boolean websiteVisited, Boolean formSubmitted) {
        List<Lead_Score__c> scores = [
            SELECT Id, Lead__c, Score__c, Email_Opened__c, 
                   Website_Visited__c, Form_Submitted__c, Last_Activity_Date__c
            FROM Lead_Score__c
            WHERE Lead__c = :leadId
            LIMIT 1
        ];
        
        Lead_Score__c score;
        
        if (scores.isEmpty()) {
            score = new Lead_Score__c(
                Lead__c = leadId,
                Email_Opened__c = emailOpened,
                Website_Visited__c = websiteVisited,
                Form_Submitted__c = formSubmitted,
                Last_Activity_Date__c = Date.today()
            );
        } else {
            score = scores[0];
            score.Email_Opened__c = emailOpened;
            score.Website_Visited__c = websiteVisited;
            score.Form_Submitted__c = formSubmitted;
            score.Last_Activity_Date__c = Date.today();
        }
        
        score.Score__c = calculateScore(score);
        
        upsert score;
        
        return score;
    }
    
    @AuraEnabled
    public static void recordActivity(Id leadId, String activityType) {
        List<Lead_Score__c> scores = [
            SELECT Id, Lead__c, Score__c, Email_Opened__c, 
                   Website_Visited__c, Form_Submitted__c, Last_Activity_Date__c
            FROM Lead_Score__c
            WHERE Lead__c = :leadId
            LIMIT 1
        ];
        
        if (scores.isEmpty()) {
            return;
        }
        
        Lead_Score__c score = scores[0];
        score.Last_Activity_Date__c = Date.today();
        
        if (activityType == 'email') {
            score.Email_Opened__c = true;
        } else if (activityType == 'website') {
            score.Website_Visited__c = true;
        } else if (activityType == 'form') {
            score.Form_Submitted__c = true;
        }
        
        score.Score__c = calculateScore(score);
        update score;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Map<String, Object>> getTopScoredLeads(Integer limitCount) {
        List<Map<String, Object>> results = new List<Map<String, Object>>();
        
        List<Lead_Score__c> topScores = [
            SELECT Id, Lead__c, Lead__r.Name, Lead__r.Company, Lead__r.Email,
                   Lead__r.Status, Score__c, Last_Activity_Date__c
            FROM Lead_Score__c
            WHERE Lead__r.IsConverted = false
            ORDER BY Score__c DESC
            LIMIT :limitCount
        ];
        
        for (Lead_Score__c ls : topScores) {
            results.add(new Map<String, Object>{
                'id' => ls.Lead__c,
                'name' => ls.Lead__r.Name,
                'company' => ls.Lead__r.Company,
                'email' => ls.Lead__r.Email,
                'status' => ls.Lead__r.Status,
                'score' => ls.Score__c,
                'lastActivity' => ls.Last_Activity_Date__c
            });
        }
        
        return results;
    }
    
    public static String getScoreRating(Integer score) {
        if (score >= 80) {
            return 'Hot';
        } else if (score >= 50) {
            return 'Warm';
        } else {
            return 'Cold';
        }
    }
}
