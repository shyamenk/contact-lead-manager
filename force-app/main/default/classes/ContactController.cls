public with sharing class ContactController {
    
    @AuraEnabled(cacheable=true)
    public static List<Contact> getContacts(String searchTerm) {
        String searchKey = '%' + String.escapeSingleQuotes(searchTerm) + '%';
        
        if (String.isBlank(searchTerm)) {
            return [
                SELECT Id, FirstName, LastName, Name, Email, Phone, Title, 
                       Department, AccountId, Account.Name, MailingCity, MailingState
                FROM Contact
                ORDER BY LastName, FirstName
                LIMIT 200
            ];
        }
        
        return [
            SELECT Id, FirstName, LastName, Name, Email, Phone, Title, 
                   Department, AccountId, Account.Name, MailingCity, MailingState
            FROM Contact
            WHERE Name LIKE :searchKey 
               OR Email LIKE :searchKey
               OR Phone LIKE :searchKey
            ORDER BY LastName, FirstName
            LIMIT 200
        ];
    }
    
    @AuraEnabled(cacheable=true)
    public static Contact getContactById(Id contactId) {
        return [
            SELECT Id, FirstName, LastName, Name, Email, Phone, Title, 
                   Department, AccountId, Account.Name, MailingStreet, 
                   MailingCity, MailingState, MailingPostalCode, MailingCountry
            FROM Contact
            WHERE Id = :contactId
            LIMIT 1
        ];
    }
    
    @AuraEnabled
    public static Contact createContact(Contact newContact) {
        try {
            insert newContact;
            return [
                SELECT Id, FirstName, LastName, Name, Email, Phone, Title, Department
                FROM Contact 
                WHERE Id = :newContact.Id
            ];
        } catch (DmlException e) {
            throw new AuraHandledException('Error creating contact: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Contact updateContact(Contact contactToUpdate) {
        try {
            update contactToUpdate;
            return [
                SELECT Id, FirstName, LastName, Name, Email, Phone, Title, Department
                FROM Contact 
                WHERE Id = :contactToUpdate.Id
            ];
        } catch (DmlException e) {
            throw new AuraHandledException('Error updating contact: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void deleteContact(Id contactId) {
        try {
            Contact contactToDelete = [SELECT Id FROM Contact WHERE Id = :contactId LIMIT 1];
            delete contactToDelete;
        } catch (DmlException e) {
            throw new AuraHandledException('Error deleting contact: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Contact> getContactsByAccount(Id accountId) {
        return [
            SELECT Id, FirstName, LastName, Name, Email, Phone, Title, Department
            FROM Contact
            WHERE AccountId = :accountId
            ORDER BY LastName, FirstName
        ];
    }
    
    @AuraEnabled(cacheable=true)
    public static Integer getContactCount() {
        return [SELECT COUNT() FROM Contact];
    }
}
