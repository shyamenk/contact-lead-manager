@RestResource(urlMapping='/contacts/*')
global with sharing class ContactRestService {
    
    @HttpGet
    global static ContactResponse getContact() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        
        String contactId = req.requestURI.substring(req.requestURI.lastIndexOf('/') + 1);
        
        try {
            if (String.isBlank(contactId) || contactId == 'contacts') {
                List<Contact> contacts = [
                    SELECT Id, FirstName, LastName, Name, Email, Phone, Title, Department
                    FROM Contact
                    ORDER BY LastName, FirstName
                    LIMIT 100
                ];
                return new ContactResponse(true, 'Contacts retrieved successfully', contacts);
            }
            
            List<Contact> contacts = [
                SELECT Id, FirstName, LastName, Name, Email, Phone, Title, 
                       Department, AccountId, MailingStreet, MailingCity, 
                       MailingState, MailingPostalCode, MailingCountry
                FROM Contact
                WHERE Id = :contactId
                LIMIT 1
            ];
            
            if (contacts.isEmpty()) {
                res.statusCode = 404;
                return new ContactResponse(false, 'Contact not found', null);
            }
            
            return new ContactResponse(true, 'Contact retrieved successfully', contacts);
        } catch (Exception e) {
            res.statusCode = 500;
            return new ContactResponse(false, 'Error: ' + e.getMessage(), null);
        }
    }
    
    @HttpPost
    global static ContactResponse createContact(
        String firstName,
        String lastName,
        String email,
        String phone,
        String title,
        String department
    ) {
        RestResponse res = RestContext.response;
        
        try {
            if (String.isBlank(lastName)) {
                res.statusCode = 400;
                return new ContactResponse(false, 'Last name is required', null);
            }
            
            Contact newContact = new Contact(
                FirstName = firstName,
                LastName = lastName,
                Email = email,
                Phone = phone,
                Title = title,
                Department = department
            );
            
            insert newContact;
            
            Contact createdContact = [
                SELECT Id, FirstName, LastName, Name, Email, Phone, Title, Department
                FROM Contact
                WHERE Id = :newContact.Id
            ];
            
            res.statusCode = 201;
            return new ContactResponse(true, 'Contact created successfully', new List<Contact>{ createdContact });
        } catch (DmlException e) {
            res.statusCode = 400;
            return new ContactResponse(false, 'Error creating contact: ' + e.getMessage(), null);
        } catch (Exception e) {
            res.statusCode = 500;
            return new ContactResponse(false, 'Error: ' + e.getMessage(), null);
        }
    }
    
    @HttpPut
    global static ContactResponse updateContact(
        String contactId,
        String firstName,
        String lastName,
        String email,
        String phone,
        String title,
        String department
    ) {
        RestResponse res = RestContext.response;
        
        try {
            if (String.isBlank(contactId)) {
                res.statusCode = 400;
                return new ContactResponse(false, 'Contact ID is required', null);
            }
            
            List<Contact> existingContacts = [
                SELECT Id FROM Contact WHERE Id = :contactId LIMIT 1
            ];
            
            if (existingContacts.isEmpty()) {
                res.statusCode = 404;
                return new ContactResponse(false, 'Contact not found', null);
            }
            
            Contact contactToUpdate = new Contact(
                Id = contactId,
                FirstName = firstName,
                LastName = lastName,
                Email = email,
                Phone = phone,
                Title = title,
                Department = department
            );
            
            update contactToUpdate;
            
            Contact updatedContact = [
                SELECT Id, FirstName, LastName, Name, Email, Phone, Title, Department
                FROM Contact
                WHERE Id = :contactId
            ];
            
            return new ContactResponse(true, 'Contact updated successfully', new List<Contact>{ updatedContact });
        } catch (DmlException e) {
            res.statusCode = 400;
            return new ContactResponse(false, 'Error updating contact: ' + e.getMessage(), null);
        } catch (Exception e) {
            res.statusCode = 500;
            return new ContactResponse(false, 'Error: ' + e.getMessage(), null);
        }
    }
    
    @HttpDelete
    global static ContactResponse deleteContact() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        
        String contactId = req.requestURI.substring(req.requestURI.lastIndexOf('/') + 1);
        
        try {
            if (String.isBlank(contactId) || contactId == 'contacts') {
                res.statusCode = 400;
                return new ContactResponse(false, 'Contact ID is required', null);
            }
            
            List<Contact> contactsToDelete = [
                SELECT Id, Name FROM Contact WHERE Id = :contactId LIMIT 1
            ];
            
            if (contactsToDelete.isEmpty()) {
                res.statusCode = 404;
                return new ContactResponse(false, 'Contact not found', null);
            }
            
            String deletedName = contactsToDelete[0].Name;
            delete contactsToDelete;
            
            return new ContactResponse(true, 'Contact "' + deletedName + '" deleted successfully', null);
        } catch (DmlException e) {
            res.statusCode = 400;
            return new ContactResponse(false, 'Error deleting contact: ' + e.getMessage(), null);
        } catch (Exception e) {
            res.statusCode = 500;
            return new ContactResponse(false, 'Error: ' + e.getMessage(), null);
        }
    }
    
    global class ContactResponse {
        public Boolean success;
        public String message;
        public List<Contact> data;
        
        public ContactResponse(Boolean success, String message, List<Contact> data) {
            this.success = success;
            this.message = message;
            this.data = data;
        }
    }
}
