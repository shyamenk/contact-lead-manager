// Sample Data Creation Script
// Run this in Developer Console or via SF CLI: sf apex run --file scripts/apex/create-sample-data.apex

// Create sample Accounts
List<Account> accounts = new List<Account>();
accounts.add(new Account(Name = 'Acme Corporation', Industry = 'Technology', Phone = '555-100-1000'));
accounts.add(new Account(Name = 'Global Industries', Industry = 'Manufacturing', Phone = '555-200-2000'));
accounts.add(new Account(Name = 'Tech Startup Inc', Industry = 'Technology', Phone = '555-300-3000'));
accounts.add(new Account(Name = 'Healthcare Plus', Industry = 'Healthcare', Phone = '555-400-4000'));
accounts.add(new Account(Name = 'Finance Solutions', Industry = 'Financial Services', Phone = '555-500-5000'));
insert accounts;
System.debug('Created ' + accounts.size() + ' accounts');

// Create sample Contacts
List<Contact> contacts = new List<Contact>();

// Contacts for Acme Corporation
contacts.add(new Contact(FirstName = 'John', LastName = 'Smith', Email = 'john.smith@acme.com', 
    Phone = '555-101-0001', Title = 'CEO', Department = 'Executive', AccountId = accounts[0].Id));
contacts.add(new Contact(FirstName = 'Sarah', LastName = 'Johnson', Email = 'sarah.johnson@acme.com', 
    Phone = '555-101-0002', Title = 'CTO', Department = 'Technology', AccountId = accounts[0].Id));

// Contacts for Global Industries
contacts.add(new Contact(FirstName = 'Michael', LastName = 'Brown', Email = 'michael.brown@global.com', 
    Phone = '555-201-0001', Title = 'VP Sales', Department = 'Sales', AccountId = accounts[1].Id));
contacts.add(new Contact(FirstName = 'Emily', LastName = 'Davis', Email = 'emily.davis@global.com', 
    Phone = '555-201-0002', Title = 'Director of Marketing', Department = 'Marketing', AccountId = accounts[1].Id));

// Contacts for Tech Startup Inc
contacts.add(new Contact(FirstName = 'David', LastName = 'Wilson', Email = 'david.wilson@techstartup.com', 
    Phone = '555-301-0001', Title = 'Founder', Department = 'Executive', AccountId = accounts[2].Id));
contacts.add(new Contact(FirstName = 'Lisa', LastName = 'Anderson', Email = 'lisa.anderson@techstartup.com', 
    Phone = '555-301-0002', Title = 'Lead Developer', Department = 'Engineering', AccountId = accounts[2].Id));

// Contacts for Healthcare Plus
contacts.add(new Contact(FirstName = 'Robert', LastName = 'Taylor', Email = 'robert.taylor@healthplus.com', 
    Phone = '555-401-0001', Title = 'Chief Medical Officer', Department = 'Medical', AccountId = accounts[3].Id));

// Contacts for Finance Solutions
contacts.add(new Contact(FirstName = 'Jennifer', LastName = 'Martinez', Email = 'jennifer.martinez@finsolutions.com', 
    Phone = '555-501-0001', Title = 'CFO', Department = 'Finance', AccountId = accounts[4].Id));

insert contacts;
System.debug('Created ' + contacts.size() + ' contacts');

// Create sample Leads
List<Lead> leads = new List<Lead>();

leads.add(new Lead(FirstName = 'Alex', LastName = 'Thompson', Company = 'Future Tech LLC',
    Email = 'alex@futuretech.com', Phone = '555-600-0001', Status = 'Open - Not Contacted',
    LeadSource = 'Web', Rating = 'Hot', Industry = 'Technology'));

leads.add(new Lead(FirstName = 'Maria', LastName = 'Garcia', Company = 'Innovate Corp',
    Email = 'maria@innovatecorp.com', Phone = '555-600-0002', Status = 'Open - Not Contacted',
    LeadSource = 'Phone Inquiry', Rating = 'Warm', Industry = 'Manufacturing'));

leads.add(new Lead(FirstName = 'James', LastName = 'Lee', Company = 'Digital Solutions',
    Email = 'james@digitalsolutions.com', Phone = '555-600-0003', Status = 'Working - Contacted',
    LeadSource = 'Partner Referral', Rating = 'Hot', Industry = 'Technology'));

leads.add(new Lead(FirstName = 'Amanda', LastName = 'White', Company = 'Growth Ventures',
    Email = 'amanda@growthventures.com', Phone = '555-600-0004', Status = 'Open - Not Contacted',
    LeadSource = 'Web', Rating = 'Cold', Industry = 'Financial Services'));

leads.add(new Lead(FirstName = 'Kevin', LastName = 'Harris', Company = 'Smart Systems',
    Email = 'kevin@smartsystems.com', Phone = '555-600-0005', Status = 'Working - Contacted',
    LeadSource = 'Advertisement', Rating = 'Warm', Industry = 'Technology'));

leads.add(new Lead(FirstName = 'Nicole', LastName = 'Clark', Company = 'Green Energy Co',
    Email = 'nicole@greenenergy.com', Phone = '555-600-0006', Status = 'Open - Not Contacted',
    LeadSource = 'Web', Rating = 'Hot', Industry = 'Energy'));

leads.add(new Lead(FirstName = 'Daniel', LastName = 'Lewis', Company = 'Construction Plus',
    Email = 'daniel@constructionplus.com', Phone = '555-600-0007', Status = 'Open - Not Contacted',
    LeadSource = 'Trade Show', Rating = 'Warm', Industry = 'Construction'));

leads.add(new Lead(FirstName = 'Stephanie', LastName = 'Walker', Company = 'Retail Masters',
    Email = 'stephanie@retailmasters.com', Phone = '555-600-0008', Status = 'Working - Contacted',
    LeadSource = 'Employee Referral', Rating = 'Hot', Industry = 'Retail'));

insert leads;
System.debug('Created ' + leads.size() + ' leads');

// Summary
System.debug('=== Sample Data Creation Complete ===');
System.debug('Accounts: ' + accounts.size());
System.debug('Contacts: ' + contacts.size());
System.debug('Leads: ' + leads.size());
System.debug('Note: Lead scores and Contact categories are created automatically by triggers');
