public with sharing class LeadController {
    
    @AuraEnabled(cacheable=true)
    public static List<Lead> getLeads(String searchTerm) {
        String searchKey = '%' + String.escapeSingleQuotes(searchTerm) + '%';
        
        if (String.isBlank(searchTerm)) {
            return [
                SELECT Id, FirstName, LastName, Name, Company, Email, Phone, 
                       Status, LeadSource, Rating, Title, Industry
                FROM Lead
                WHERE IsConverted = false
                ORDER BY CreatedDate DESC
                LIMIT 200
            ];
        }
        
        return [
            SELECT Id, FirstName, LastName, Name, Company, Email, Phone, 
                   Status, LeadSource, Rating, Title, Industry
            FROM Lead
            WHERE IsConverted = false
              AND (Name LIKE :searchKey 
                   OR Email LIKE :searchKey
                   OR Company LIKE :searchKey)
            ORDER BY CreatedDate DESC
            LIMIT 200
        ];
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Lead> getLeadsByStatus(String status) {
        if (String.isBlank(status) || status == 'All') {
            return [
                SELECT Id, FirstName, LastName, Name, Company, Email, Phone, 
                       Status, LeadSource, Rating, Title
                FROM Lead
                WHERE IsConverted = false
                ORDER BY CreatedDate DESC
                LIMIT 200
            ];
        }
        
        return [
            SELECT Id, FirstName, LastName, Name, Company, Email, Phone, 
                   Status, LeadSource, Rating, Title
            FROM Lead
            WHERE Status = :status AND IsConverted = false
            ORDER BY CreatedDate DESC
            LIMIT 200
        ];
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Lead> getLeadsBySource(String source) {
        return [
            SELECT Id, FirstName, LastName, Name, Company, Email, Phone, 
                   Status, LeadSource, Rating
            FROM Lead
            WHERE LeadSource = :source AND IsConverted = false
            ORDER BY CreatedDate DESC
            LIMIT 200
        ];
    }
    
    @AuraEnabled(cacheable=true)
    public static Lead getLeadById(Id leadId) {
        return [
            SELECT Id, FirstName, LastName, Name, Company, Email, Phone, 
                   Status, LeadSource, Rating, Title, Industry, 
                   Street, City, State, PostalCode, Country, Description
            FROM Lead
            WHERE Id = :leadId
            LIMIT 1
        ];
    }
    
    @AuraEnabled
    public static Lead createLead(Lead newLead) {
        try {
            if (String.isBlank(newLead.Status)) {
                newLead.Status = 'Open - Not Contacted';
            }
            insert newLead;
            return [
                SELECT Id, FirstName, LastName, Name, Company, Email, Phone, 
                       Status, LeadSource, Rating
                FROM Lead 
                WHERE Id = :newLead.Id
            ];
        } catch (DmlException e) {
            throw new AuraHandledException('Error creating lead: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Lead updateLead(Lead leadToUpdate) {
        try {
            update leadToUpdate;
            return [
                SELECT Id, FirstName, LastName, Name, Company, Email, Phone, 
                       Status, LeadSource, Rating
                FROM Lead 
                WHERE Id = :leadToUpdate.Id
            ];
        } catch (DmlException e) {
            throw new AuraHandledException('Error updating lead: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void updateLeadStatus(Id leadId, String newStatus) {
        try {
            Lead leadToUpdate = new Lead(Id = leadId, Status = newStatus);
            update leadToUpdate;
        } catch (DmlException e) {
            throw new AuraHandledException('Error updating lead status: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void deleteLead(Id leadId) {
        try {
            Lead leadToDelete = [SELECT Id FROM Lead WHERE Id = :leadId LIMIT 1];
            delete leadToDelete;
        } catch (DmlException e) {
            throw new AuraHandledException('Error deleting lead: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static Map<String, Integer> getLeadCountByStatus() {
        Map<String, Integer> statusCounts = new Map<String, Integer>();
        
        List<AggregateResult> results = [
            SELECT Status, COUNT(Id) cnt
            FROM Lead
            WHERE IsConverted = false
            GROUP BY Status
        ];
        
        for (AggregateResult ar : results) {
            statusCounts.put((String)ar.get('Status'), (Integer)ar.get('cnt'));
        }
        
        return statusCounts;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Map<String, String>> getLeadStatusOptions() {
        List<Map<String, String>> options = new List<Map<String, String>>();
        Schema.DescribeFieldResult fieldResult = Lead.Status.getDescribe();
        List<Schema.PicklistEntry> entries = fieldResult.getPicklistValues();
        
        for (Schema.PicklistEntry entry : entries) {
            if (entry.isActive()) {
                options.add(new Map<String, String>{
                    'label' => entry.getLabel(),
                    'value' => entry.getValue()
                });
            }
        }
        return options;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Map<String, String>> getLeadSourceOptions() {
        List<Map<String, String>> options = new List<Map<String, String>>();
        Schema.DescribeFieldResult fieldResult = Lead.LeadSource.getDescribe();
        List<Schema.PicklistEntry> entries = fieldResult.getPicklistValues();
        
        for (Schema.PicklistEntry entry : entries) {
            if (entry.isActive()) {
                options.add(new Map<String, String>{
                    'label' => entry.getLabel(),
                    'value' => entry.getValue()
                });
            }
        }
        return options;
    }
}
