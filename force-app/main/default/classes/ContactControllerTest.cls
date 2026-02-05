@isTest
private class ContactControllerTest {
    
    @TestSetup
    static void setupTestData() {
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < 5; i++) {
            contacts.add(new Contact(
                FirstName = 'Test' + i,
                LastName = 'Contact' + i,
                Email = 'test' + i + '@example.com',
                Phone = '555-000' + i,
                AccountId = testAccount.Id
            ));
        }
        insert contacts;
    }
    
    @isTest
    static void testGetContacts() {
        Test.startTest();
        List<Contact> results = ContactController.getContacts('');
        Test.stopTest();
        
        System.assertEquals(5, results.size(), 'Should return 5 contacts');
    }
    
    @isTest
    static void testGetContactsWithSearch() {
        Test.startTest();
        List<Contact> results = ContactController.getContacts('Test0');
        Test.stopTest();
        
        System.assert(results.size() >= 1, 'Should find at least one contact');
    }
    
    @isTest
    static void testGetContactById() {
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        
        Test.startTest();
        Contact result = ContactController.getContactById(testContact.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Should return a contact');
    }
    
    @isTest
    static void testCreateContact() {
        Contact newContact = new Contact(
            FirstName = 'New',
            LastName = 'Contact',
            Email = 'new@example.com'
        );
        
        Test.startTest();
        Contact result = ContactController.createContact(newContact);
        Test.stopTest();
        
        System.assertNotEquals(null, result.Id, 'Contact should be created');
    }
    
    @isTest
    static void testUpdateContact() {
        Contact testContact = [SELECT Id, FirstName FROM Contact LIMIT 1];
        testContact.FirstName = 'Updated';
        
        Test.startTest();
        Contact result = ContactController.updateContact(testContact);
        Test.stopTest();
        
        System.assertEquals('Updated', result.FirstName, 'Name should be updated');
    }
    
    @isTest
    static void testDeleteContact() {
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        
        Test.startTest();
        ContactController.deleteContact(testContact.Id);
        Test.stopTest();
        
        List<Contact> remaining = [SELECT Id FROM Contact WHERE Id = :testContact.Id];
        System.assertEquals(0, remaining.size(), 'Contact should be deleted');
    }
    
    @isTest
    static void testGetContactsByAccount() {
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        
        Test.startTest();
        List<Contact> results = ContactController.getContactsByAccount(testAccount.Id);
        Test.stopTest();
        
        System.assertEquals(5, results.size(), 'Should return 5 contacts');
    }
    
    @isTest
    static void testGetContactCount() {
        Test.startTest();
        Integer count = ContactController.getContactCount();
        Test.stopTest();
        
        System.assertEquals(5, count, 'Should return 5');
    }
}
