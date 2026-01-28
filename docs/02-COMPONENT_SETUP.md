# Component Setup Guide

This guide walks you through setting up Lightning Web Components on Account, Opportunity, and Case record pages.

## Overview

You'll be configuring:
- **Account Page**: Account Intelligence HT component + Generator
- **Opportunity Page**: Deal Scorecard HT component + Generator
- **Case Page**: Case Intelligence component

## Account Page Setup

### Step 1: Add Components to Account Record Page

1. **Navigate to Account Record Page Setup**
   - Go to **Setup** → **Object Manager** → **Account**
   - Click **Lightning Record Pages**
   - Find your Account record page (usually "Account Record Page")
   - Click dropdown → **Edit**

2. **Add Account Intelligence Generator Component**
   - In Lightning App Builder, Components panel (left)
   - Search for `accountIntelligenceHTGenerator`
   - Drag onto page (recommended: near top, above intelligence component)
   - This provides "Compile Account Intelligence" button

3. **Add Account Intelligence HT Component**
   - Search for `accountIntelligenceHT` in Components panel
   - Drag onto page (below generator component)
   - This displays intelligence once generated

4. **Add Account Signal Visualization Component** (Optional)
   - Search for `accountSignalVisualization`
   - Drag onto page (below intelligence component)
   - This shows Tableau-style data visualizations

5. **Save and Activate**
   - Click **Save** (top right)
   - Click **Activate** to make default
   - Assign to appropriate app(s) and profiles

### Step 2: Add Custom Fields to Account Page Layout

1. **Navigate to Account Page Layout**
   - **Setup** → **Object Manager** → **Account** → **Page Layouts**
   - Click **Edit** on your Account page layout

2. **Create Section: "AI Market Intelligence Signals"**
   - Click **Sections** in palette
   - Drag new section onto layout
   - Name: `AI Market Intelligence Signals`
   - Columns: `2`
   - Add fields:
     - `Snowflake Product Usage Data` (Signal_Snowflake_Usage__c)
     - `AWS Infrastructure Metrics` (Signal_AWS_Infrastructure__c)
     - `Crunchbase Company Intelligence` (Signal_Crunchbase_Intelligence__c)
     - `GitHub Activity Intelligence` (Signal_GitHub_Activity__c)
     - `TechCrunch News & Intelligence` (Signal_TechCrunch_News__c)

3. **Create Section: "Account Intelligence"**
   - Add another new section
   - Name: `Account Intelligence`
   - Columns: `1`
   - Add fields:
     - `Product Usage & Expansion Analysis` (Account_Intelligence_Product_Usage__c)
     - `Technical Stack & Market Intelligence` (Account_Intelligence_Technical_Stack__c)
     - `Growth Strategy & Action Plan` (Account_Intelligence_Growth_Strategy__c)
     - `Relationship Strength` (Account_Intelligence_Relationship_Score__c)
     - `Growth Potential` (Account_Intelligence_Growth_Potential__c)

4. **Save Layout**

### Recommended Account Page Structure

```
┌─────────────────────────────────────────┐
│ Account Record Header (Standard)        │
├─────────────────────────────────────────┤
│ [Compile Account Intelligence Button]   │ ← accountIntelligenceHTGenerator
├─────────────────────────────────────────┤
│ Account Intelligence HT Component       │ ← accountIntelligenceHT
│ (Scores, metrics, tabs)                 │
├─────────────────────────────────────────┤
│ Account Signal Visualization            │ ← accountSignalVisualization (optional)
│ (Tableau-style charts)                  │
├─────────────────────────────────────────┤
│ Account Details (Standard Fields)       │
├─────────────────────────────────────────┤
│ AI Market Intelligence Signals         │ ← Custom Fields
├─────────────────────────────────────────┤
│ Account Intelligence                    │ ← Custom Fields
├─────────────────────────────────────────┤
│ Related Lists (Contacts, Opportunities) │
└─────────────────────────────────────────┘
```

## Opportunity Page Setup

### Step 1: Add Deal Scorecard Component

1. **Navigate to Opportunity Record Page**
   - **Setup** → **Object Manager** → **Opportunity** → **Lightning Record Pages**
   - Click dropdown → **Edit** on your Opportunity page

2. **Add Deal Scorecard Generator Component**
   - Search for `dealScorecardHTGenerator`
   - Drag onto page (near top)
   - This provides "Compile Deal Intelligence" button

3. **Add Deal Scorecard HT Component**
   - Search for `dealScorecardHT`
   - Drag onto page (below generator, full-width recommended)
   - This displays deal scoring and analysis

4. **Save and Activate**

### Step 2: Add Scoring Fields to Opportunity Page Layout

1. **Navigate to Opportunity Page Layout**
   - **Setup** → **Object Manager** → **Opportunity** → **Page Layouts**
   - Click **Edit**

2. **Create Section: "Deal Scoring Dimensions"**
   - Add new section
   - Name: `Deal Scoring Dimensions`
   - Columns: `2`
   - Add fields (in order):
     - `Deal Viability Score` (Score_Deal_Viability__c) - Formula field, place prominently
     - `Technical Fit Score` (Score_Technical_Fit__c)
     - `Scalability Requirements Score` (Score_Scalability_Requirements__c)
     - `Budget Availability Score` (Score_Budget_Availability__c)
     - `Decision Velocity Score` (Score_Decision_Velocity__c)
     - `Competitive Landscape Score` (Score_Competitive_Landscape__c)

3. **Create Section: "Scoring Evidence"** (Optional - Collapsible)
   - Add new section
   - Name: `Scoring Evidence`
   - Columns: `1`
   - Add fields:
     - `Technical Fit Evidence` (Score_Technical_Fit_Evidence__c)
     - `Scalability Evidence` (Score_Scalability_Evidence__c)
     - `Budget Evidence` (Score_Budget_Evidence__c)
     - `Decision Velocity Evidence` (Score_Decision_Velocity_Evidence__c)
     - `Competitive Evidence` (Score_Competitive_Evidence__c)
     - `Deal Viability Evidence` (Score_Deal_Viability_Evidence__c)

4. **Save Layout**

### Recommended Opportunity Page Structure

```
┌─────────────────────────────────────┐
│ Standard Opportunity Fields         │
│ (Name, Account, Amount, Stage)     │
├─────────────────────────────────────┤
│ [Compile Deal Intelligence Button] │ ← dealScorecardHTGenerator
├─────────────────────────────────────┤
│ Deal Scorecard HT Component         │ ← dealScorecardHT
│ (Gauges, tabs, evidence)           │
├─────────────────────────────────────┤
│ Deal Scoring Dimensions             │ ← Custom Fields
│ (All score fields)                  │
├─────────────────────────────────────┤
│ Scoring Evidence (Collapsible)      │ ← Custom Fields (optional)
│ (Evidence narratives)               │
└─────────────────────────────────────┘
```

## Case Page Setup

### Step 1: Add Case Intelligence Component

1. **Navigate to Case Record Page**
   - **Setup** → **Object Manager** → **Case** → **Lightning Record Pages**
   - Click dropdown → **Edit**

2. **Add Case Intelligence Component**
   - Search for `caseIntelligence`
   - Drag onto page (near top, full-width)
   - This displays case intelligence and resolution plan

3. **Save and Activate**

### Step 2: Add Case Intelligence Fields to Page Layout

1. **Navigate to Case Page Layout**
   - **Setup** → **Object Manager** → **Case** → **Page Layouts**
   - Click **Edit**

2. **Create Section: "Case Intelligence"**
   - Add new section
   - Name: `Case Intelligence`
   - Columns: `1`
   - Add fields:
     - `Case Intelligence Score` (Case_Intelligence_Score__c)
     - `Severity Analysis` (Case_Intelligence_Severity_Analysis__c)
     - `Customer Health Assessment` (Case_Intelligence_Customer_Health__c)
     - `Resolution Plan` (Case_Intelligence_Resolution_Plan__c)
     - `Product Usage Correlation` (Case_Product_Usage_Correlation__c)

3. **Save Layout**

## Component Properties

### Account Intelligence HT Component

**Properties**:
- `recordId` (required): Current Account ID (auto-populated)
- No additional configuration needed

**Features**:
- Relationship Strength gauge (0-10)
- Growth Potential indicator
- Historical performance metrics
- Three tabs: Product Usage, Technical Stack, Growth Strategy
- Expandable sections with rich text formatting
- "Create Opportunity" button in Expansion Opportunities section

### Deal Scorecard HT Component

**Properties**:
- `recordId` (required): Current Opportunity ID (auto-populated)
- No additional configuration needed

**Features**:
- Deal Viability gauge (0-10)
- Win Likelihood gauge (0-10)
- Four tabs: Scoring Evidence, Market Signals, Client Intel, Action Plan
- Expandable evidence sections
- Market signal indicators with icons
- "Complete" buttons for action plan items (creates Tasks)

### Case Intelligence Component

**Properties**:
- `recordId` (required): Current Case ID (auto-populated)
- No additional configuration needed

**Features**:
- Case Intelligence Score gauge (0-10)
- Three tabs: Severity Analysis, Customer Health, Resolution Plan
- Expandable intelligence sections
- Product usage correlation analysis

## Troubleshooting

### Component Not Showing

**Issue**: Component doesn't appear on page

**Solutions**:
- Verify component is added to Lightning Record Page
- Check page is activated
- Ensure profile has access to component
- Verify Apex classes are deployed
- Check browser console for JavaScript errors

### Button Doesn't Work

**Issue**: "Compile Intelligence" button doesn't do anything

**Solutions**:
- Check browser console for errors
- Verify Apex controllers are deployed
- Ensure user has permission to execute Apex
- Check field-level security permissions
- Verify record has required data (Account for Opportunity, etc.)

### Fields Not Visible

**Issue**: Custom fields don't show on page layout

**Solutions**:
- Verify fields are added to page layout
- Check field-level security permissions
- Ensure permission set is assigned
- Verify fields are in correct section
- Check page layout assignment to profile

### Intelligence Not Generating

**Issue**: Clicking generate shows error

**Solutions**:
- Check debug logs (Setup → Debug Logs)
- Verify account/opportunity has signal data populated
- Ensure Apex classes are active
- Check for required fields (Account ID, etc.)
- Verify user has edit permissions on fields

### Scores Not Calculating

**Issue**: Scores show as blank or zero

**Solutions**:
- Verify Opportunity has Account relationship
- Check Account has Signal data populated
- Ensure DealScoringHTService is deployed
- Check browser console for Apex call errors
- Verify formula fields are calculating correctly

## Component Dependencies

### Account Intelligence HT Requires:
- `AccountIntelligenceHTController` Apex class
- Account record with at least one Contact
- Signal fields populated (optional but recommended)

### Deal Scorecard HT Requires:
- `DealScoringHTService` Apex class
- Opportunity with Account relationship
- Account Signal data (for market signals)

### Case Intelligence Requires:
- `CaseIntelligenceController` Apex class
- Case with Account relationship
- Account Signal data (for product usage correlation)

## Next Steps

After component setup:
1. Test intelligence generation on sample records
2. Verify all fields are visible and populated
3. Test "Create Opportunity" functionality
4. Test "Complete" button for action plan items
5. Review demo script for usage examples
