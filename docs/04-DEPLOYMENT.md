# Deployment Guide

This guide provides step-by-step instructions for deploying the High-Tech Intelligence and Deal Scoring package to your Salesforce org.

## Prerequisites

- Salesforce CLI (sf CLI) installed and configured
- Access to a Salesforce org (Developer, Sandbox, or Production)
- Appropriate permissions (System Administrator or equivalent)
- Git (optional, for version control)

## Deployment Methods

### Method 1: Salesforce CLI (Recommended)

#### Step 1: Authenticate to Your Org

```bash
sf org login web --alias my-org
```

Or use an existing authenticated org:
```bash
sf org list
```

#### Step 2: Deploy Fields

Deploy Account fields:
```bash
sf project deploy start --source-dir fields/Account --target-org my-org
```

Deploy Opportunity fields:
```bash
sf project deploy start --source-dir fields/Opportunity --target-org my-org
```

Deploy Case fields:
```bash
sf project deploy start --source-dir fields/Case --target-org my-org
```

#### Step 3: Deploy Apex Classes

```bash
sf project deploy start --source-dir classes --target-org my-org
```

#### Step 4: Deploy Lightning Web Components

```bash
sf project deploy start --source-dir lwc --target-org my-org
```

#### Step 5: Deploy Permission Set

```bash
sf project deploy start --source-dir permissionsets --target-org my-org
```

#### Step 6: Deploy All at Once (Alternative)

```bash
sf project deploy start --source-dir . --target-org my-org
```

### Method 2: VS Code with Salesforce Extensions

1. **Open VS Code** with Salesforce Extensions installed
2. **Open the package folder** in VS Code
3. **Right-click** on each folder (fields, classes, lwc, permissionsets)
4. **Select**: "SFDX: Deploy Source to Org"
5. **Choose** your target org

### Method 3: Change Sets (Production Orgs)

1. **Create Outbound Change Set**:
   - Setup → Deployment → Outbound Change Set
   - Create new change set
   - Add components:
     - Custom Fields (Account, Opportunity, Case)
     - Apex Classes
     - Lightning Web Components
     - Permission Sets

2. **Upload Change Set**:
   - Upload to target org
   - Deploy in target org

## Post-Deployment Configuration

### Step 1: Assign Permission Set

1. **Navigate to Permission Sets**:
   - Setup → Permission Sets
   - Find "High Tech Demo Fields"
   - Click **Manage Assignments**

2. **Assign to Users**:
   - Click **Add Assignments**
   - Select users or profiles
   - Click **Assign**

### Step 2: Configure Page Layouts

Follow the Component Setup Guide (`docs/02-COMPONENT_SETUP.md`) to:
- Add Lightning Web Components to record pages
- Add custom fields to page layouts
- Organize sections

### Step 3: Set Field-Level Security

1. **Navigate to Field-Level Security**:
   - Setup → Object Manager → Account → Fields & Relationships
   - Click on a field (e.g., `Signal_Snowflake_Usage__c`)
   - Click **Set Field-Level Security**

2. **Configure Access**:
   - Enable **Read** and **Edit** for appropriate profiles
   - Or use the permission set (recommended)

### Step 4: Test Deployment

1. **Create Test Account**:
   - Navigate to Accounts
   - Create new Account
   - Populate Signal fields with sample data

2. **Generate Intelligence**:
   - Open Account record
   - Click "Compile Account Intelligence"
   - Verify intelligence generates successfully

3. **Create Test Opportunity**:
   - Create Opportunity on test Account
   - Click "Compile Deal Intelligence"
   - Verify scores calculate correctly

## Deployment Verification Checklist

- [ ] All fields deployed successfully
- [ ] All Apex classes deployed successfully
- [ ] All Lightning Web Components deployed successfully
- [ ] Permission set deployed and assigned
- [ ] Components visible on record pages
- [ ] Fields visible on page layouts
- [ ] Intelligence generation works
- [ ] Deal scoring works
- [ ] No errors in debug logs

## Troubleshooting

### Deployment Errors

**Issue**: Field deployment fails with "duplicate field" error

**Solution**:
- Fields may already exist in org
- Check if fields are already deployed
- Use `sf project retrieve start` to check existing fields

**Issue**: Apex class deployment fails with compilation errors

**Solution**:
- Check for missing dependencies
- Verify all referenced classes are deployed
- Check API version compatibility

**Issue**: Component deployment fails

**Solution**:
- Verify component metadata files are correct
- Check for missing dependencies (Apex classes)
- Ensure API version matches org version

### Runtime Errors

**Issue**: "Insufficient privileges" error when generating intelligence

**Solution**:
- Assign permission set to user
- Check field-level security
- Verify Apex class permissions

**Issue**: Component shows "Unable to load" error

**Solution**:
- Check browser console for errors
- Verify Apex classes are deployed
- Check record ID is present
- Verify component is added to page layout

**Issue**: Scores not calculating

**Solution**:
- Verify Opportunity has Account relationship
- Check Account has Signal data populated
- Review debug logs for Apex errors
- Verify formula fields are calculating

## Rollback Procedures

### Rollback Fields

If you need to remove fields:

1. **Remove from Page Layouts**:
   - Edit page layouts
   - Remove fields from sections

2. **Delete Fields** (if not in use):
   - Setup → Object Manager → [Object] → Fields & Relationships
   - Click field → Delete
   - **Warning**: This permanently deletes field data

### Rollback Components

1. **Remove from Page Layouts**:
   - Edit Lightning Record Pages
   - Remove components

2. **Delete Components** (if needed):
   - Use VS Code: Right-click → "SFDX: Delete from Project and Org"
   - Or use Setup → Custom Code → Lightning Components

### Rollback Apex Classes

1. **Deactivate Classes**:
   - Setup → Apex Classes
   - Click class → Deactivate

2. **Delete Classes** (if not in use):
   - Setup → Apex Classes
   - Click class → Delete
   - **Warning**: This permanently deletes code

## Production Deployment Best Practices

1. **Deploy to Sandbox First**:
   - Test all functionality in sandbox
   - Verify no errors
   - Get user acceptance

2. **Use Change Sets**:
   - Create outbound change set
   - Upload to production
   - Deploy during maintenance window

3. **Backup Data**:
   - Export existing data before deployment
   - Document current configurations

4. **Communicate Changes**:
   - Notify users of new features
   - Provide training materials
   - Document new processes

5. **Monitor Post-Deployment**:
   - Check debug logs
   - Monitor user feedback
   - Track adoption metrics

## Environment-Specific Considerations

### Developer Orgs
- Full deployment flexibility
- Can delete and recreate components
- Good for initial testing

### Sandboxes
- Mirror production structure
- Test with production-like data
- Validate before production deployment

### Production
- Use change sets
- Deploy during maintenance windows
- Have rollback plan ready
- Monitor closely after deployment

## Next Steps

After successful deployment:
1. Configure page layouts (see Component Setup Guide)
2. Seed sample data (see Sample Data Guide)
3. Test all functionality
4. Train users
5. Monitor adoption

## Support

If you encounter deployment issues:
1. Check Salesforce CLI documentation
2. Review debug logs
3. Consult Salesforce Trailblazer Community
4. Review component-specific documentation
