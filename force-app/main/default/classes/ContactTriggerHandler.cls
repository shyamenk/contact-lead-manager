public class ContactTriggerHandler {
    
    public static void handleAfterInsert(List<Contact> newContacts) {
        createDefaultCategories(newContacts);
    }
    
    public static void handleAfterUpdate(List<Contact> newContacts, Map<Id, Contact> oldContactMap) {
        checkForSignificantChanges(newContacts, oldContactMap);
    }
    
    private static void createDefaultCategories(List<Contact> contacts) {
        List<Contact_Category__c> categoriesToInsert = new List<Contact_Category__c>();
        
        for (Contact contact : contacts) {
            Contact_Category__c newCategory = new Contact_Category__c(
                Contact__c = contact.Id,
                Category__c = 'Prospect',
                Priority__c = 3,
                Notes__c = 'Auto-created on contact creation: ' + DateTime.now().format()
            );
            categoriesToInsert.add(newCategory);
        }
        
        if (!categoriesToInsert.isEmpty()) {
            try {
                insert categoriesToInsert;
            } catch (DmlException e) {
                System.debug('Error creating default categories: ' + e.getMessage());
            }
        }
    }
    
    private static void checkForSignificantChanges(List<Contact> newContacts, Map<Id, Contact> oldContactMap) {
        Set<Id> contactsWithEmailChange = new Set<Id>();
        Set<Id> contactsWithAccountChange = new Set<Id>();
        
        for (Contact newContact : newContacts) {
            Contact oldContact = oldContactMap.get(newContact.Id);
            
            if (oldContact.Email != newContact.Email) {
                contactsWithEmailChange.add(newContact.Id);
            }
            
            if (oldContact.AccountId != newContact.AccountId) {
                contactsWithAccountChange.add(newContact.Id);
            }
        }
        
        if (!contactsWithEmailChange.isEmpty()) {
            updateCategoryNotesForEmailChange(contactsWithEmailChange);
        }
        
        if (!contactsWithAccountChange.isEmpty()) {
            updateCategoryNotesForAccountChange(contactsWithAccountChange);
        }
    }
    
    private static void updateCategoryNotesForEmailChange(Set<Id> contactIds) {
        List<Contact_Category__c> categoriesToUpdate = [
            SELECT Id, Notes__c
            FROM Contact_Category__c
            WHERE Contact__c IN :contactIds
        ];
        
        for (Contact_Category__c category : categoriesToUpdate) {
            String existingNotes = category.Notes__c != null ? category.Notes__c : '';
            category.Notes__c = existingNotes + '\nEmail updated: ' + DateTime.now().format();
        }
        
        if (!categoriesToUpdate.isEmpty()) {
            update categoriesToUpdate;
        }
    }
    
    private static void updateCategoryNotesForAccountChange(Set<Id> contactIds) {
        List<Contact_Category__c> categoriesToUpdate = [
            SELECT Id, Notes__c
            FROM Contact_Category__c
            WHERE Contact__c IN :contactIds
        ];
        
        for (Contact_Category__c category : categoriesToUpdate) {
            String existingNotes = category.Notes__c != null ? category.Notes__c : '';
            category.Notes__c = existingNotes + '\nAccount changed: ' + DateTime.now().format();
        }
        
        if (!categoriesToUpdate.isEmpty()) {
            update categoriesToUpdate;
        }
    }
}
