# 01 - Setup Guide

## Getting Your Salesforce Development Environment Ready

This guide will walk you through setting up everything you need to start Salesforce development.

## 🎯 What You'll Set Up

1. Salesforce Developer Edition Org (your free Salesforce instance)
2. Salesforce CLI (command-line tools)
3. VSCode with Salesforce Extensions
4. Your first Salesforce project

**Estimated Time**: 45-60 minutes

---

## Step 1: Create Salesforce Developer Edition Org

A Developer Edition org is a free, full-featured Salesforce environment for learning and development.

### 1.1 Sign Up for Developer Org

1. Go to: https://developer.salesforce.com/signup
2. Fill out the form:
   - **First Name**: Your first name
   - **Last Name**: Your last name
   - **Email**: Use your personal email (you'll verify this)
   - **Role**: Developer
   - **Company**: Can be your name or "Learning"
   - **Country**: Your country
   - **Username**: Must be in email format and unique across ALL Salesforce orgs
     - Example: `yourname.dev@yourdomain.com`
     - Tip: Use something like `yourname.learning@gmail.com`
   - **Postal Code**: Your postal code

3. Check the agreement checkbox
4. Click **Sign me up**
5. Check your email and verify your account
6. Set your password (save this - you'll need it!)

### 1.2 What You Get

- Full Salesforce instance (same as Enterprise Edition)
- Unlimited development time
- Limited data storage (adequate for learning)
- Access to all development tools
- Ability to build and test apps

### 1.3 First Login

1. After verification, go to: https://login.salesforce.com
2. Enter your username and password
3. You'll see the Salesforce home screen
4. Explore the App Launcher (grid icon, top left) - this shows all available apps

---

## Step 2: Install Salesforce CLI

The Salesforce CLI (Command Line Interface) is your main tool for development.

### 2.1 Installation by Operating System

#### **macOS**

**Option 1: Using Homebrew (Recommended)**

```bash
brew install salesforce-cli
```

**Option 2: Download Installer**

1. Go to: https://developer.salesforce.com/tools/salesforcecli
2. Download the `.pkg` installer
3. Run the installer and follow prompts

#### **Windows**

1. Go to: https://developer.salesforce.com/tools/salesforcecli
2. Download the `.exe` installer (64-bit)
3. Run the installer
4. Follow the installation wizard
5. Restart your terminal/command prompt

#### **Linux (Ubuntu/Debian)**

```bash
# Download and install
wget https://developer.salesforce.com/media/salesforce-cli/sf/channels/stable/sf-linux-x64.tar.xz
mkdir ~/salesforce-cli
tar xJf sf-linux-x64.tar.xz -C ~/salesforce-cli --strip-components 1

# Add to PATH
echo 'export PATH=~/salesforce-cli/bin:$PATH' >> ~/.bashrc
source ~/.bashrc
```

### 2.2 Verify Installation

Open a new terminal/command prompt and run:

```bash
sf --version
```

You should see output like:

```
@salesforce/cli/2.x.x
```

Also verify Node.js (required by Salesforce CLI):

```bash
node --version
```

Should show v18.x.x or higher. If not installed, download from https://nodejs.org

### 2.3 Update CLI (Optional but Recommended)

```bash
sf update
```

---

## Step 3: Install and Configure VSCode

VSCode is the recommended IDE for Salesforce development.

### 3.1 Install VSCode

1. Download from: https://code.visualstudio.com/
2. Install for your operating system
3. Launch VSCode

### 3.2 Install Salesforce Extensions Pack

1. In VSCode, click the Extensions icon (left sidebar) or press `Ctrl+Shift+X` (Windows/Linux) or `Cmd+Shift+X` (Mac)
2. Search for: **SSalesforce Extension Packalesforce Extension Pack**
3. Click **Install** on the official pack by Salesforce
4. This installs multiple extensions:
   - Salesforce CLI Integration
   - Apex language support
   - Lightning Web Components support
   - Visualforce support
   - Aura Components support

### 3.3 Additional Recommended Extensions

Search and install these in the Extensions marketplace:

1. **SSalesforce Package.xml Generator**Salesforce Package.xml Generator**alesforce Package.xml Generator**
   - Helps create deployment manifests

2. **ESLint**
   - JavaScript linting (code quality)

3. **Prettier - Code formatter**
   - Consistent code formatting

4. **GitLens** (Optional)
   - Enhanced Git features

### 3.4 Configure VSCode Settings

1. Open Settings: `Ctrl+,` (Windows/Linux) or `Cmd+,` (Mac)
2. Search for "salesforce"
3. Recommended settings:
   - **Enable Apex Semantic Errors**: On
   - **Retrieve Test Code Coverage**: On

---

## Step 4: Create Your First Salesforce Project

Now let's create the Contact/Lead Management System project.

### 4.1 Create Project Directory

Open terminal/command prompt:

```bash
# Navigate to where you want your projects
cd ~/Documents  # or C:\Users\YourName\Documents on Windows

# Create a dedicated folder for Salesforce projects
mkdir salesforce-projects
cd salesforce-projects
```

### 4.2 Create SFDX Project

```bash
# Create the project
sf project generate --name contact-lead-manager

# Navigate into the project
cd contact-lead-manager
```

This creates a folder structure:

```
contact-lead-manager/
├── config/
│   └── project-scratch-def.json
├── force-app/
│   └── main/
│       └── default/
│           ├── aura/
│           ├── classes/
│           ├── lwc/
│           └── ...
├── scripts/
│   └── apex/
├── .gitignore
├── .forceignore
├── sfdx-project.json
└── README.md
```

### 4.3 Open Project in VSCode

```bash
code .
```

Or open VSCode and use `File > Open Folder` to open `contact-lead-manager`

### 4.4 Authorize Your Developer Org

Now connect your project to your Developer Edition org:

1. In VSCode, press `Ctrl+Shift+P` (Windows/Linux) or `Cmd+Shift+P` (Mac) to open Command Palette
2. Type: **SFDX: Authorize an Org**
3. Select: **Project Default**
4. Press Enter (uses default login URL)
5. Give it an alias: `DevOrg` (or any name you prefer)
6. Your browser will open - log in with your Developer Edition credentials
7. Click **Allow** to authorize
8. You should see success message in VSCode

**Or use CLI**:

```bash
sf org login web --set-default --alias DevOrg
```

### 4.5 Verify Connection

```bash
sf org list
```

You should see your org listed with a (U) marker indicating it's the default.

---

## Step 5: Test Your Setup

Let's verify everything works by creating a simple Apex class.

### 5.1 Create a Test Apex Class

In VSCode:

1. Press `Ctrl+Shift+P` / `Cmd+Shift+P`
2. Type: **SFDX: Create Apex Class**
3. Name it: `HelloWorld`
4. Select location: `force-app/main/default/classes`

This creates two files:

- `HelloWorld.cls` (the class)
- `HelloWorld.cls-meta.xml` (metadata)

### 5.2 Add Code to the Class

Open `HelloWorld.cls` and replace content with:

```apex
public class HelloWorld {
    public static String sayHello(String name) {
        return 'Hello, ' + name + '! Welcome to Salesforce development.';
    }
}
```

### 5.3 Deploy to Your Org

1. Right-click on `HelloWorld.cls`
2. Select **SFDX: Deploy This Source to Org**
3. Wait for success message in Output panel

### 5.4 Test in Anonymous Apex

1. Press `Ctrl+Shift+P` / `Cmd+Shift+P`
2. Type: **SFDX: Execute Anonymous Apex with Currently Selected Text**
3. In the window that opens, type:

```apex
String message = HelloWorld.sayHello('Developer');
System.debug(message);
```

4. Press `Ctrl+Shift+P` / `Cmd+Shift+P` again
5. Select: **SFDX: Execute Anonymous Apex with Editor Contents**
6. Check the output panel - you should see: `Hello, Developer! Welcome to Salesforce development.`

---

## Step 6: Understanding Your Workspace

### 6.1 Important Files

**`sfdx-project.json`**

- Project configuration
- Defines package directories
- Namespace settings

**`.forceignore`**

- Like `.gitignore` for Salesforce
- Specifies files to ignore during deployment

**`project-scratch-def.json`**

- Configuration for scratch orgs (temporary orgs for development)
- We'll use Developer Edition for now, but this is useful later

### 6.2 Key Directories

**`force-app/main/default/`**

- Your source code lives here
- Organized by metadata type:
  - `classes/` - Apex classes
  - `triggers/` - Apex triggers
  - `lwc/` - Lightning Web Components
  - `aura/` - Aura components
  - `objects/` - Custom objects
  - `tabs/` - Custom tabs
  - `staticresources/` - Static files (CSS, JS, images)

### 6.3 VSCode Bottom Bar

Look at the bottom of VSCode:

- **Org name**: Shows which org you're connected to
- **User**: Your username
- Click these to switch orgs or view info

---

## Common Setup Issues & Solutions

### Issue 1: "sf: command not found"

**Solution**:

- Restart your terminal
- Check PATH installation
- Reinstall Salesforce CLI

### Issue 2: "Authorization failed"

**Solution**:

- Check internet connection
- Verify username/password
- Try: `sf org login web --alias DevOrg` again
- Make sure you're using correct login URL (login.salesforce.com for Developer Edition)

### Issue 3: "Deploy failed - Invalid username/password"

**Solution**:

- Your session may have expired
- Re-authorize: `sf org login web --alias DevOrg`

### Issue 4: VSCode Extensions Not Working

**Solution**:

- Reload VSCode: `Ctrl+Shift+P` → **Developer: Reload Window**
- Check Java is installed (required for Apex): `java --version`
- Install Java if missing: https://www.oracle.com/java/technologies/downloads/

### Issue 5: "Node.js version not supported"

**Solution**:

- Install Node.js v18 or higher from https://nodejs.org
- Use LTS (Long Term Support) version

---

## Next Steps

✅ You now have:

- A Salesforce Developer Edition org
- Salesforce CLI installed
- VSCode configured with Salesforce extensions
- Your first project created and connected

**What's Next**: Proceed to `02-Project-Architecture.md` to understand what you'll be building!

---

## Quick Reference Commands

```bash
# Check CLI version
sf --version

# List connected orgs
sf org list

# Authorize a new org
sf org login web --alias MyOrg

# Create new project
sf project generate --name my-project

# Deploy source to org
sf project deploy start --source-dir force-app

# Retrieve source from org
sf project retrieve start --source-dir force-app

# Open org in browser
sf org open

# Run Apex tests
sf apex run test --test-level RunLocalTests

# View org details
sf org display
```

---

## Additional Resources

- [Salesforce CLI Setup Guide](https://developer.salesforce.com/docs/atlas.en-us.sfdx_setup.meta/sfdx_setup/)
- [VSCode Salesforce Extensions Docs](https://developer.salesforce.com/tools/vscode/)
- [Salesforce DX Developer Guide](https://developer.salesforce.com/docs/atlas.en-us.sfdx_dev.meta/sfdx_dev/)
- [Trailhead: Quick Start Salesforce DX](https://trailhead.salesforce.com/content/learn/projects/quick-start-salesforce-dx)

---

**Ready for the next step?** → Continue to `02-Project-Architecture.md`
