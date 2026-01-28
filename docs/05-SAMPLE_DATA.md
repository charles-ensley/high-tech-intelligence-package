# Sample Data Guide

This guide provides instructions for creating sample data to demonstrate the High-Tech Intelligence and Deal Scoring capabilities.

## Overview

Sample data includes:
- High-tech accounts (TogetherAI, Anthropic, Cohere, etc.)
- Contacts with relevant titles
- Opportunities with scoring data
- Signal data (Snowflake, AWS, GitHub, Crunchbase, TechCrunch)
- Cases with intelligence data

## Quick Start: Using HighTechDataFactory

### Step 1: Deploy HighTechDataFactory Class

The `HighTechDataFactory` class provides methods to create sample data programmatically.

**Note**: This class is not included in the package but can be created based on the examples below.

### Step 2: Execute Anonymous Apex

In Developer Console or VS Code:

```apex
// Create sample accounts with signal data
HighTechDataFactory.createSampleAccounts();

// Create opportunities with scoring
HighTechDataFactory.createSampleOpportunities();

// Create cases with intelligence
HighTechDataFactory.createSampleCases();
```

## Manual Data Creation

### Account Setup

#### 1. Create High-Tech Accounts

Create accounts with these names:
- TogetherAI
- Anthropic
- Cohere
- Pika Labs
- ElevenLabs
- Cognition
- Zoho

#### 2. Populate Signal Fields

For each account, populate Signal fields with realistic data:

**Signal_Snowflake_Usage__c** (Example for TogetherAI):
```
API Calls: 2.4M monthly
GPU Hours: 12,500
Model Inference: Llama-3-70B, Mixtral-8x7B, GPT-4
Feature Adoption: High (API inference), Moderate (Fine-tuning)
Query Volume: 7M+ queries/month
Usage Trend: +35% MoM growth
```

**Signal_AWS_Infrastructure__c**:
```
Monthly Cost: $88,980
Compute Utilization: 78%
Scaling Pattern: Steady growth, +28% MoM
Instance Types: g5.xlarge, p4d.24xlarge
Storage: 500TB S3, 50TB EBS
```

**Signal_Crunchbase_Intelligence__c**:
```
Latest Funding: Series B, $50M (2024)
Valuation: $500M
Investors: Sequoia Capital, Andreessen Horowitz, NEA
Employee Count: 150-200
Growth Rate: 200% YoY
```

**Signal_GitHub_Activity__c**:
```
Active Repositories: 12
Monthly Commits: 385
Primary Languages: Python, TypeScript, Go
Recent Activity: High (last 30 days)
Contributors: 45
Stars: 2,500+
```

**Signal_TechCrunch_News__c**:
```
Recent News: Launched new API tier (Jan 2025)
Partnerships: Announced integration with Salesforce
Competitive: Competitor X raised $100M Series C
Product Launches: New fine-tuning API (Dec 2024)
```

#### 3. Create Contacts

For each account, create contacts with relevant titles:
- VP of Engineering
- Head of Infrastructure
- CTO
- Director of AI/ML
- Engineering Manager
- DevOps Lead

### Opportunity Setup

#### 1. Create Opportunities

Create opportunities with:
- **Account**: Link to high-tech accounts
- **Name**: Descriptive names like:
  - "Enterprise API Infrastructure"
  - "GPU Cluster Expansion"
  - "Fine-Tuning Services"
  - "API Tier Upgrade"
- **Stage**: Various stages (Prospecting, Qualification, Discovery, Proposal)
- **Amount**: $50K - $500K range
- **Close Date**: 30-90 days in future
- **Record Type**: Simple Opportunity

#### 2. Generate Deal Intelligence

After creating opportunities:
1. Navigate to Opportunity record
2. Click "Compile Deal Intelligence"
3. Review generated scores
4. Verify evidence narratives populate

### Case Setup

#### 1. Create Cases

Create cases with:
- **Account**: Link to high-tech accounts
- **Subject**: Technical issues like:
  - "API Rate Limiting Issue"
  - "GPU Instance Performance"
  - "Model Inference Latency"
- **Status**: New, In Progress, Escalated
- **Priority**: High, Medium, Low
- **Description**: Detailed technical description

#### 2. Generate Case Intelligence

After creating cases:
1. Navigate to Case record
2. Case Intelligence component auto-generates
3. Review severity analysis
4. Check resolution plan

## Sample Data Templates

### Account: TogetherAI

**Signal_Snowflake_Usage__c**:
```
Product Usage Summary:
- API Calls: 2,400,000 monthly
- GPU Hours: 12,500
- Model Inference: Llama-3-70B (40%), Mixtral-8x7B (35%), GPT-4 (25%)
- Feature Adoption: High (API inference), Moderate (Fine-tuning), Low (GPU rentals)
- Query Volume: 7,081,148 queries/month
- Usage Trend: +34.1% MoM growth
- Peak Usage: Weekdays 9am-5pm PST
```

**Signal_AWS_Infrastructure__c**:
```
Infrastructure Metrics:
- Monthly Cost: $88,980
- Compute Utilization: 78%
- Scaling Pattern: Steady growth, +28.6% MoM
- Instance Types: g5.xlarge (60%), p4d.24xlarge (40%)
- Storage: 500TB S3, 50TB EBS
- Network: 10TB/month data transfer
- Regions: us-east-1 (primary), us-west-2 (secondary)
```

**Signal_Crunchbase_Intelligence__c**:
```
Company Intelligence:
- Latest Funding: Series B, $50M (Q3 2024)
- Total Funding: $102M
- Valuation: $500M
- Investors: Sequoia Capital, Andreessen Horowitz, NEA, Elad Gil
- Employee Count: 150-200
- Growth Rate: 200% YoY revenue growth
- Headquarters: San Francisco, CA
- Founded: 2022
```

**Signal_GitHub_Activity__c**:
```
Development Activity:
- Active Repositories: 12
- Monthly Commits: 385
- Primary Languages: Python (60%), TypeScript (25%), Go (15%)
- Recent Activity: High (last 30 days)
- Contributors: 45
- Stars: 2,500+
- Forks: 180
- Recent Projects: API client libraries, model fine-tuning tools
```

**Signal_TechCrunch_News__c**:
```
Recent News & Intelligence:
- Jan 2025: Launched new Enterprise API tier with SLA guarantees
- Dec 2024: Announced integration partnership with Salesforce
- Nov 2024: Competitor X raised $100M Series C
- Oct 2024: Launched new fine-tuning API for custom models
- Sep 2024: Featured in TechCrunch article on AI infrastructure
```

### Opportunity Examples

**Opportunity 1: Enterprise API Infrastructure**
- Account: TogetherAI
- Amount: $250,000
- Stage: Discovery
- Close Date: 60 days out
- Description: Enterprise API tier upgrade with dedicated support

**Opportunity 2: GPU Cluster Expansion**
- Account: Anthropic
- Amount: $500,000
- Stage: Qualification
- Close Date: 45 days out
- Description: Dedicated GPU clusters for training workloads

**Opportunity 3: Fine-Tuning Services**
- Account: Pika Labs
- Amount: $75,000
- Stage: Proposal
- Close Date: 30 days out
- Description: Custom model fine-tuning project

## Data Seeding Scripts

### Anonymous Apex: Create Accounts with Signals

```apex
// Create TogetherAI account
Account acc = new Account(
    Name = 'TogetherAI',
    Industry = 'Technology',
    AnnualRevenue = 50000000,
    Signal_Snowflake_Usage__c = 'API Calls: 2.4M monthly\nGPU Hours: 12,500\nModel Inference: Llama-3-70B, Mixtral-8x7B',
    Signal_AWS_Infrastructure__c = 'Monthly Cost: $88,980\nCompute Utilization: 78%\nScaling Pattern: Steady growth',
    Signal_Crunchbase_Intelligence__c = 'Latest Funding: Series B, $50M (2024)\nValuation: $500M\nInvestors: Sequoia Capital',
    Signal_GitHub_Activity__c = 'Active Repositories: 12\nMonthly Commits: 385\nPrimary Languages: Python, TypeScript',
    Signal_TechCrunch_News__c = 'Recent News: Launched new API tier\nPartnerships: Salesforce integration'
);
insert acc;

// Create contacts
Contact con1 = new Contact(
    FirstName = 'John',
    LastName = 'Smith',
    Title = 'VP of Engineering',
    AccountId = acc.Id,
    Email = 'john.smith@togetherai.com'
);
insert con1;

Contact con2 = new Contact(
    FirstName = 'Sarah',
    LastName = 'Johnson',
    Title = 'Head of Infrastructure',
    AccountId = acc.Id,
    Email = 'sarah.johnson@togetherai.com'
);
insert con2;
```

### Anonymous Apex: Create Opportunities

```apex
// Get account
Account acc = [SELECT Id FROM Account WHERE Name = 'TogetherAI' LIMIT 1];

// Get record type
Id recordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName()
    .get('SimpleOpportunity')?.getRecordTypeId();

// Create opportunity
Opportunity opp = new Opportunity(
    Name = 'Enterprise API Infrastructure',
    AccountId = acc.Id,
    StageName = 'Discovery',
    Amount = 250000,
    CloseDate = Date.today().addDays(60),
    RecordTypeId = recordTypeId
);
insert opp;
```

## Testing Intelligence Generation

### Test Account Intelligence

1. **Navigate to Account** (e.g., TogetherAI)
2. **Click "Compile Account Intelligence"**
3. **Verify**:
   - Relationship Score calculates (0-10)
   - Growth Potential calculates (0-10)
   - Product Usage Analysis generates
   - Technical Stack Analysis generates
   - Growth Strategy generates
   - Historical Metrics display

### Test Deal Scoring

1. **Navigate to Opportunity**
2. **Click "Compile Deal Intelligence"**
3. **Verify**:
   - Deal Viability score calculates
   - Win Likelihood score calculates
   - All 5 dimension scores populate
   - Evidence narratives generate
   - Market Signals display
   - Action Plan generates

### Test Case Intelligence

1. **Navigate to Case**
2. **Verify**:
   - Case Intelligence Score calculates
   - Severity Analysis generates
   - Customer Health Assessment generates
   - Resolution Plan generates
   - Product Usage Correlation displays

## Data Maintenance

### Updating Signal Data

Signal data should be updated regularly (weekly/monthly) to reflect:
- Latest usage metrics
- Recent funding rounds
- New GitHub activity
- Latest news articles

### Refreshing Intelligence

Intelligence can be regenerated:
- When signal data is updated
- Before important meetings
- Monthly for account reviews
- When opportunities progress stages

## Best Practices

1. **Realistic Data**: Use realistic numbers and trends
2. **Consistent Formatting**: Keep signal data formatting consistent
3. **Regular Updates**: Update signal data regularly for demo freshness
4. **Variety**: Create accounts in different stages (prospect, customer, expansion)
5. **Complete Data**: Populate all signal fields for best intelligence quality

## Next Steps

After creating sample data:
1. Generate intelligence for all accounts
2. Score all opportunities
3. Review intelligence quality
4. Customize data for your demo scenario
5. Practice demo flow (see Demo Script)
