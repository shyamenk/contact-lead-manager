@RestResource(urlMapping='/leads/*')
global with sharing class LeadRestService {
    
    @HttpGet
    global static LeadResponse getLead() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        
        String leadId = req.requestURI.substring(req.requestURI.lastIndexOf('/') + 1);
        
        try {
            if (String.isBlank(leadId) || leadId == 'leads') {
                List<Lead> leads = [
                    SELECT Id, FirstName, LastName, Name, Company, Email, Phone, 
                           Status, LeadSource, Rating
                    FROM Lead
                    WHERE IsConverted = false
                    ORDER BY CreatedDate DESC
                    LIMIT 100
                ];
                return new LeadResponse(true, 'Leads retrieved successfully', leads);
            }
            
            List<Lead> leads = [
                SELECT Id, FirstName, LastName, Name, Company, Email, Phone, 
                       Status, LeadSource, Rating, Title, Industry, 
                       Street, City, State, PostalCode, Country, Description
                FROM Lead
                WHERE Id = :leadId
                LIMIT 1
            ];
            
            if (leads.isEmpty()) {
                res.statusCode = 404;
                return new LeadResponse(false, 'Lead not found', null);
            }
            
            return new LeadResponse(true, 'Lead retrieved successfully', leads);
        } catch (Exception e) {
            res.statusCode = 500;
            return new LeadResponse(false, 'Error: ' + e.getMessage(), null);
        }
    }
    
    @HttpPost
    global static LeadResponse createLead(
        String firstName,
        String lastName,
        String company,
        String email,
        String phone,
        String leadSource,
        String status,
        String description
    ) {
        RestResponse res = RestContext.response;
        
        try {
            if (String.isBlank(lastName)) {
                res.statusCode = 400;
                return new LeadResponse(false, 'Last name is required', null);
            }
            
            if (String.isBlank(company)) {
                res.statusCode = 400;
                return new LeadResponse(false, 'Company is required', null);
            }
            
            Lead newLead = new Lead(
                FirstName = firstName,
                LastName = lastName,
                Company = company,
                Email = email,
                Phone = phone,
                LeadSource = String.isNotBlank(leadSource) ? leadSource : 'Web',
                Status = String.isNotBlank(status) ? status : 'Open - Not Contacted',
                Description = description
            );
            
            insert newLead;
            
            Lead createdLead = [
                SELECT Id, FirstName, LastName, Name, Company, Email, Phone, 
                       Status, LeadSource, Rating
                FROM Lead
                WHERE Id = :newLead.Id
            ];
            
            res.statusCode = 201;
            return new LeadResponse(true, 'Lead created successfully', new List<Lead>{ createdLead });
        } catch (DmlException e) {
            res.statusCode = 400;
            return new LeadResponse(false, 'Error creating lead: ' + e.getMessage(), null);
        } catch (Exception e) {
            res.statusCode = 500;
            return new LeadResponse(false, 'Error: ' + e.getMessage(), null);
        }
    }
    
    @HttpPut
    global static LeadResponse updateLead(
        String leadId,
        String firstName,
        String lastName,
        String company,
        String email,
        String phone,
        String status,
        String rating
    ) {
        RestResponse res = RestContext.response;
        
        try {
            if (String.isBlank(leadId)) {
                res.statusCode = 400;
                return new LeadResponse(false, 'Lead ID is required', null);
            }
            
            List<Lead> existingLeads = [
                SELECT Id FROM Lead WHERE Id = :leadId LIMIT 1
            ];
            
            if (existingLeads.isEmpty()) {
                res.statusCode = 404;
                return new LeadResponse(false, 'Lead not found', null);
            }
            
            Lead leadToUpdate = new Lead(Id = leadId);
            
            if (String.isNotBlank(firstName)) leadToUpdate.FirstName = firstName;
            if (String.isNotBlank(lastName)) leadToUpdate.LastName = lastName;
            if (String.isNotBlank(company)) leadToUpdate.Company = company;
            if (String.isNotBlank(email)) leadToUpdate.Email = email;
            if (String.isNotBlank(phone)) leadToUpdate.Phone = phone;
            if (String.isNotBlank(status)) leadToUpdate.Status = status;
            if (String.isNotBlank(rating)) leadToUpdate.Rating = rating;
            
            update leadToUpdate;
            
            Lead updatedLead = [
                SELECT Id, FirstName, LastName, Name, Company, Email, Phone, 
                       Status, LeadSource, Rating
                FROM Lead
                WHERE Id = :leadId
            ];
            
            return new LeadResponse(true, 'Lead updated successfully', new List<Lead>{ updatedLead });
        } catch (DmlException e) {
            res.statusCode = 400;
            return new LeadResponse(false, 'Error updating lead: ' + e.getMessage(), null);
        } catch (Exception e) {
            res.statusCode = 500;
            return new LeadResponse(false, 'Error: ' + e.getMessage(), null);
        }
    }
    
    @HttpDelete
    global static LeadResponse deleteLead() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        
        String leadId = req.requestURI.substring(req.requestURI.lastIndexOf('/') + 1);
        
        try {
            if (String.isBlank(leadId) || leadId == 'leads') {
                res.statusCode = 400;
                return new LeadResponse(false, 'Lead ID is required', null);
            }
            
            List<Lead> leadsToDelete = [
                SELECT Id, Name FROM Lead WHERE Id = :leadId LIMIT 1
            ];
            
            if (leadsToDelete.isEmpty()) {
                res.statusCode = 404;
                return new LeadResponse(false, 'Lead not found', null);
            }
            
            String deletedName = leadsToDelete[0].Name;
            delete leadsToDelete;
            
            return new LeadResponse(true, 'Lead "' + deletedName + '" deleted successfully', null);
        } catch (DmlException e) {
            res.statusCode = 400;
            return new LeadResponse(false, 'Error deleting lead: ' + e.getMessage(), null);
        } catch (Exception e) {
            res.statusCode = 500;
            return new LeadResponse(false, 'Error: ' + e.getMessage(), null);
        }
    }
    
    global class LeadResponse {
        public Boolean success;
        public String message;
        public List<Lead> data;
        
        public LeadResponse(Boolean success, String message, List<Lead> data) {
            this.success = success;
            this.message = message;
            this.data = data;
        }
    }
}
