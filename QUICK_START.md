# Quick Start Guide

Get up and running with the High-Tech Intelligence & Deal Scoring package in 5 steps.

## Step 1: Review Documentation (5 minutes)

Read these key documents:
- **README.md**: Package overview and features
- **docs/01-FIELD_CONFIGURATION.md**: Understand what fields are created
- **docs/04-DEPLOYMENT.md**: Deployment instructions

## Step 2: Deploy Metadata (15 minutes)

### Deploy Fields
```bash
sf project deploy start --source-dir fields --target-org your-org-alias
```

### Deploy Apex Classes
```bash
sf project deploy start --source-dir classes --target-org your-org-alias
```

### Deploy Lightning Web Components
```bash
sf project deploy start --source-dir lwc --target-org your-org-alias
```

### Deploy Permission Set
```bash
sf project deploy start --source-dir permissionsets --target-org your-org-alias
```

## Step 3: Configure Page Layouts (10 minutes)

Follow **docs/02-COMPONENT_SETUP.md** to:
1. Add `accountIntelligenceHT` component to Account page
2. Add `dealScorecardHT` component to Opportunity page
3. Add `caseIntelligence` component to Case page
4. Add custom fields to page layouts

## Step 4: Assign Permissions (5 minutes)

1. Setup → Permission Sets → High Tech Demo Fields
2. Click "Manage Assignments"
3. Assign to your user or profile

## Step 5: Create Sample Data (10 minutes)

Follow **docs/05-SAMPLE_DATA.md** to:
1. Create test Account (e.g., TogetherAI)
2. Populate Signal fields with sample data
3. Create Opportunity
4. Generate intelligence

## Test It Out

1. **Account Intelligence**:
   - Navigate to Account
   - Click "Compile Account Intelligence"
   - Review generated intelligence

2. **Deal Scoring**:
   - Navigate to Opportunity
   - Click "Compile Deal Intelligence"
   - Review scores and evidence

3. **Create Opportunity**:
   - Expand "Expansion Opportunities" section
   - Click "Create Opportunity"
   - Verify opportunity is created correctly

## Next Steps

- Review **docs/06-DEMO_SCRIPT.md** for demo flow
- Customize scoring algorithms if needed
- Integrate with your data sources
- Train your team

## Need Help?

- Check **docs/** directory for detailed guides
- Review **docs/03-APEX_DOCUMENTATION.md** for API reference
- Consult **docs/04-DEPLOYMENT.md** for troubleshooting

---

**Total Setup Time**: ~45 minutes  
**Ready to Demo**: After Step 5
