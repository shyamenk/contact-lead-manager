# Contact Lead Manager

A full-stack Salesforce application for managing Contacts and Leads with modern Lightning Web Components (LWC), Apex backend, REST APIs, and automated scoring.

## 🎯 Features

### Contact Management
- **Contact List** - Searchable, sortable data table with inline actions (View, Edit, Delete)
- **Contact Creator** - Form with validation and account lookup
- **Auto-Categorization** - Contacts are automatically categorized on creation via triggers

### Lead Management
- **Lead Capture** - Quick lead entry form for sales reps
- **Lead Scoring** - Automatic scoring based on engagement criteria:
  - Email Opened (+20 points)
  - Website Visited (+25 points)
  - Form Submitted (+30 points)
  - Recency bonus (up to +25 points)
- **Score Visualization** - Visual score display with Hot/Warm/Cold ratings

### REST APIs
- **Contact API** - Full CRUD operations at `/services/apexrest/contacts`
- **Lead API** - Full CRUD operations at `/services/apexrest/leads`

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    SALESFORCE PLATFORM                       │
├─────────────────────────────────────────────────────────────┤
│  FRONTEND (LWC)           │  BACKEND (Apex)                 │
│  ├── contactList          │  ├── ContactController          │
│  ├── contactCreator       │  ├── LeadController             │
│  ├── leadCapture          │  ├── LeadScoringService         │
│  └── leadScorer           │  ├── ContactRestService         │
│                           │  └── LeadRestService            │
├─────────────────────────────────────────────────────────────┤
│  TRIGGERS                 │  CUSTOM OBJECTS                 │
│  ├── ContactTrigger       │  ├── Lead_Score__c              │
│  └── LeadTrigger          │  └── Contact_Category__c        │
└─────────────────────────────────────────────────────────────┘
```

## 📁 Project Structure

```
contact-lead-manager/
├── force-app/main/default/
│   ├── applications/        # Lightning App definition
│   ├── classes/             # Apex classes & tests
│   ├── flexipages/          # Lightning App Pages
│   ├── lwc/                 # Lightning Web Components
│   │   ├── contactList/
│   │   ├── contactCreator/
│   │   ├── leadCapture/
│   │   └── leadScorer/
│   ├── objects/             # Custom objects & fields
│   │   ├── Lead_Score__c/
│   │   └── Contact_Category__c/
│   ├── tabs/                # Custom tabs
│   └── triggers/            # Apex triggers
├── scripts/apex/            # Sample data scripts
└── config/                  # Project configuration
```

## 🚀 Getting Started

### Prerequisites
- [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli)
- [Node.js](https://nodejs.org/) v18+
- [VS Code](https://code.visualstudio.com/) with Salesforce Extension Pack
- Salesforce Developer Edition org ([Sign up free](https://developer.salesforce.com/signup))

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/shyamenk/contact-lead-manager.git
   cd contact-lead-manager
   ```

2. **Authorize your Salesforce org**
   ```bash
   sf org login web --set-default --alias DevOrg
   ```

3. **Deploy to your org**
   ```bash
   sf project deploy start --source-dir force-app
   ```

4. **Load sample data (optional)**
   ```bash
   sf apex run --file scripts/apex/create-sample-data.apex
   ```

5. **Open the org**
   ```bash
   sf org open
   ```

6. **Access the app**
   - Click the App Launcher (9-dot grid icon)
   - Search for "Contact Lead Manager"
   - Click to open the app

## 🧪 Running Tests

```bash
sf apex run test --test-level RunLocalTests --result-format human
```

## 📊 Lead Scoring Algorithm

| Criteria | Points |
|----------|--------|
| Email Opened | +20 |
| Website Visited | +25 |
| Form Submitted | +30 |
| Activity within 1 day | +25 |
| Activity within 7 days | +20 |
| Activity within 14 days | +15 |
| Activity within 30 days | +10 |
| **Maximum Score** | **100** |

### Score Ratings
- **Hot** (80-100): High priority lead
- **Warm** (50-79): Engaged lead
- **Cold** (0-49): Needs nurturing

## 🔌 REST API Endpoints

### Contacts
```
GET    /services/apexrest/contacts          # List all contacts
GET    /services/apexrest/contacts/{id}     # Get contact by ID
POST   /services/apexrest/contacts          # Create contact
PUT    /services/apexrest/contacts          # Update contact
DELETE /services/apexrest/contacts/{id}     # Delete contact
```

### Leads
```
GET    /services/apexrest/leads             # List all leads
GET    /services/apexrest/leads/{id}        # Get lead by ID
POST   /services/apexrest/leads             # Create lead
PUT    /services/apexrest/leads             # Update lead
DELETE /services/apexrest/leads/{id}        # Delete lead
```

## 🛠️ Technologies Used

- **Frontend**: Lightning Web Components (LWC)
- **Backend**: Apex
- **Database**: Salesforce Objects (SOQL/DML)
- **APIs**: Custom REST Services
- **Testing**: Apex Test Framework
- **Tooling**: Salesforce CLI, VS Code

## 📚 Learning Resources

- [Salesforce Developer Documentation](https://developer.salesforce.com/docs)
- [LWC Developer Guide](https://developer.salesforce.com/docs/component-library/documentation/en/lwc)
- [Apex Developer Guide](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/)
- [Trailhead](https://trailhead.salesforce.com)

## 📄 License

MIT License - feel free to use this project for learning and development.

## 👤 Author

Built as a learning project for Salesforce full-stack development.
