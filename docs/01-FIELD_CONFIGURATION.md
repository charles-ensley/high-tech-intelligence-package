# Field Configuration Guide

This document provides complete field definitions, types, and configuration details for all custom fields used in the High-Tech Intelligence and Deal Scoring package.

## Account Object Fields

### Signal Fields (Data Source Integration)

These fields store raw data from external sources (Snowflake, AWS, GitHub, etc.). They are typically populated via MuleSoft integrations or Data Cloud.

#### Signal_Snowflake_Usage__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: Snowflake Product Usage Data
- **Description**: Product usage data from Snowflake data warehouse including API call volumes, model inference counts, GPU hours consumed, and feature adoption metrics.
- **Visible Lines**: 5
- **Example Content**:
  ```
  API Calls: 2.4M monthly
  GPU Hours: 12,500
  Model Inference: Llama-3-70B, Mixtral-8x7B
  Feature Adoption: High (API inference), Moderate (Fine-tuning)
  ```

#### Signal_AWS_Infrastructure__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: AWS Infrastructure Metrics
- **Description**: Cloud infrastructure metrics, compute costs, scaling patterns from AWS.
- **Visible Lines**: 5
- **Example Content**:
  ```
  Monthly Cost: $88,980
  Compute Utilization: 78%
  Scaling Pattern: Steady growth, +28% MoM
  Instance Types: g5.xlarge, p4d.24xlarge
  ```

#### Signal_Crunchbase_Intelligence__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: Crunchbase Company Intelligence
- **Description**: Funding rounds, valuation, investor information, growth metrics from Crunchbase.
- **Visible Lines**: 5
- **Example Content**:
  ```
  Latest Funding: Series B, $50M (2024)
  Valuation: $500M
  Investors: Sequoia Capital, Andreessen Horowitz
  Employee Count: 150-200
  ```

#### Signal_GitHub_Activity__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: GitHub Activity Intelligence
- **Description**: Code repository activity, commit frequency, technology stack indicators from GitHub.
- **Visible Lines**: 5
- **Example Content**:
  ```
  Active Repositories: 12
  Monthly Commits: 385
  Primary Languages: Python, TypeScript, Go
  Recent Activity: High (last 30 days)
  ```

#### Signal_TechCrunch_News__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: TechCrunch News & Intelligence
- **Description**: Recent news, product launches, partnerships, competitive moves from TechCrunch and news sources.
- **Visible Lines**: 5
- **Example Content**:
  ```
  Recent News: Launched new API tier (Jan 2025)
  Partnerships: Announced integration with Salesforce
  Competitive: Competitor X raised $100M Series C
  ```

#### Signal_Bombora_Surge_Topics__c (Optional)
- **Type**: Long Text Area (5,000 characters)
- **Label**: Bombora Surge Topics
- **Description**: Buyer intent signals and research topics from Bombora.
- **Visible Lines**: 3

#### Signal_Gong_Engagement_Risk__c (Optional)
- **Type**: Number (0-100)
- **Label**: Gong Engagement Risk
- **Description**: Engagement risk score from Gong based on call sentiment and activity.
- **Precision**: 0 (whole numbers)

### Intelligence Fields (AI-Generated)

These fields store AI-generated intelligence and analysis.

#### Account_Intelligence_Product_Usage__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: Product Usage & Expansion Analysis
- **Description**: AI-generated product usage analysis with expansion opportunities, feature adoption insights, and upsell recommendations.
- **Visible Lines**: 10
- **Content Structure**:
  - Current Product Usage Profile
  - Expansion Opportunities (with HIGH/MEDIUM PRIORITY items)
  - Feature Adoption Analysis
  - Usage Trends & Insights
  - Recommended Next Actions

#### Account_Intelligence_Technical_Stack__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: Technical Stack & Market Intelligence
- **Description**: Technical stack analysis including development activity, cloud infrastructure, competitive positioning.
- **Visible Lines**: 10
- **Content Structure**:
  - Executive Summary
  - Development Activity (GitHub)
  - Cloud Infrastructure (AWS/Snowflake)
  - Competitive Positioning
  - Technical Recommendations

#### Account_Intelligence_Growth_Strategy__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: Growth Strategy & Action Plan
- **Description**: 12-18 month growth strategy with phased plans and success metrics.
- **Visible Lines**: 10
- **Content Structure**:
  - Strategic Overview
  - Phase 1: Foundation (Months 1-6)
  - Phase 2: Expansion (Months 7-12)
  - Phase 3: Optimization (Months 13-18)
  - Success Metrics

#### Account_Intelligence_Relationship_Score__c
- **Type**: Number (3,1)
- **Label**: Relationship Strength Score
- **Description**: AI-calculated relationship strength score (0-10) based on contacts, activities, opportunity history, and engagement signals.
- **Precision**: 3
- **Scale**: 1
- **Range**: 0.0 - 10.0

#### Account_Intelligence_Growth_Potential__c
- **Type**: Number (3,1)
- **Label**: Growth Potential
- **Description**: Growth potential score (0-10) based on account signals, usage trends, and expansion opportunities.
- **Precision**: 3
- **Scale**: 1
- **Range**: 0.0 - 10.0

## Opportunity Object Fields

### Scoring Dimension Fields

These fields store individual dimension scores (0-10 scale).

#### Score_Technical_Fit__c
- **Type**: Number (2,1)
- **Label**: Technical Fit Score
- **Description**: Technical alignment score (0-10) assessing alignment between customer's technical requirements and TogetherAI's capabilities.
- **Precision**: 2
- **Scale**: 1
- **Range**: 0.0 - 9.9

#### Score_Scalability_Requirements__c
- **Type**: Number (2,1)
- **Label**: Scalability Requirements Score
- **Description**: Infrastructure scaling needs score (0-10) based on usage patterns and growth trajectory.
- **Precision**: 2
- **Scale**: 1
- **Range**: 0.0 - 9.9

#### Score_Budget_Availability__c
- **Type**: Number (2,1)
- **Label**: Budget Availability Score
- **Description**: Financial capacity score (0-10) based on funding data, revenue, and spending patterns.
- **Precision**: 2
- **Scale**: 1
- **Range**: 0.0 - 9.9

#### Score_Decision_Velocity__c
- **Type**: Number (2,1)
- **Label**: Decision Velocity Score
- **Description**: Buying process efficiency score (0-10) based on opportunity age, stage progression, and engagement.
- **Precision**: 2
- **Scale**: 1
- **Range**: 0.0 - 9.9

#### Score_Competitive_Landscape__c
- **Type**: Number (2,1)
- **Label**: Competitive Landscape Score
- **Description**: Competitive intensity score (0-10) assessing competitive positioning and alternatives.
- **Precision**: 2
- **Scale**: 1
- **Range**: 0.0 - 9.9

### Composite Score Fields

#### Score_Deal_Viability__c
- **Type**: Formula (Number)
- **Label**: Deal Viability Score
- **Description**: Composite deal viability score (0-10) calculated as average of all dimension scores.
- **Formula**: `(Score_Technical_Fit__c + Score_Scalability_Requirements__c + Score_Budget_Availability__c + Score_Decision_Velocity__c + Score_Competitive_Landscape__c) / 5`
- **Formula Treat Blanks As**: Zero
- **Precision**: 18
- **Scale**: 1

#### Win_Likelihood_Score__c (Optional)
- **Type**: Number (2,1)
- **Label**: Win Likelihood Score
- **Description**: Calculated win likelihood score (0-10) based on deal viability, stage, and historical patterns.
- **Precision**: 2
- **Scale**: 1

### Evidence Fields

These fields store detailed AI-generated analysis narratives.

#### Score_Technical_Fit_Evidence__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: Technical Fit Evidence
- **Description**: Detailed AI-generated technical fit analysis explaining the technical fit score.
- **Visible Lines**: 10

#### Score_Scalability_Evidence__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: Scalability Evidence
- **Description**: Detailed scalability requirements analysis.
- **Visible Lines**: 10

#### Score_Budget_Evidence__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: Budget Evidence
- **Description**: Detailed budget availability analysis.
- **Visible Lines**: 10

#### Score_Decision_Velocity_Evidence__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: Decision Velocity Evidence
- **Description**: Detailed decision velocity analysis.
- **Visible Lines**: 10

#### Score_Competitive_Evidence__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: Competitive Evidence
- **Description**: Detailed competitive landscape analysis.
- **Visible Lines**: 10

#### Score_Deal_Viability_Evidence__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: Deal Viability Evidence
- **Description**: Comprehensive deal viability analysis summarizing all dimensions.
- **Visible Lines**: 10

#### AI_Score_Justification__c (Optional)
- **Type**: Long Text Area (32,000 characters)
- **Label**: AI Score Justification
- **Description**: Overall AI-generated score justification and summary.
- **Visible Lines**: 10

## Case Object Fields

### Case Intelligence Fields

#### Case_Intelligence_Severity_Analysis__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: Severity Analysis
- **Description**: Technical severity analysis with classification and escalation recommendations.
- **Visible Lines**: 10

#### Case_Intelligence_Customer_Health__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: Customer Health Assessment
- **Description**: Customer health assessment with risk indicators and business context.
- **Visible Lines**: 10

#### Case_Intelligence_Resolution_Plan__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: Resolution Plan
- **Description**: Resolution plan with immediate actions, strategy, and proactive recommendations.
- **Visible Lines**: 10

#### Case_Intelligence_Score__c
- **Type**: Number (2,1)
- **Label**: Case Intelligence Score
- **Description**: Composite case intelligence score (0-10) based on severity, customer health, and resolution complexity.
- **Precision**: 2
- **Scale**: 1
- **Range**: 0.0 - 9.9

#### Case_Product_Usage_Correlation__c
- **Type**: Long Text Area (32,000 characters)
- **Label**: Product Usage Correlation
- **Description**: Product usage correlation data showing usage patterns around case creation.
- **Visible Lines**: 5

## Field-Level Security

### Recommended Permissions

Create a permission set (`High_Tech_Demo_Fields`) with:

**Account Object**:
- All Signal fields: Read, Edit
- All Intelligence fields: Read, Edit
- Relationship Score: Read
- Growth Potential: Read

**Opportunity Object**:
- All Score fields: Read (scores are calculated)
- All Evidence fields: Read, Edit
- Deal Viability: Read

**Case Object**:
- All Intelligence fields: Read, Edit
- Case Intelligence Score: Read

### Field Visibility

- **Signal Fields**: Visible to Sales, Customer Success, Support
- **Intelligence Fields**: Visible to Sales, Customer Success, Management
- **Scoring Fields**: Visible to Sales, Sales Management
- **Evidence Fields**: Visible to Sales, Sales Management

## Field Dependencies

### Account Intelligence Generation Requires:
- At least one Signal field populated (Snowflake, AWS, GitHub, Crunchbase, or TechCrunch)
- Account must have at least one Contact
- Account should have Opportunity history for Relationship Score calculation

### Deal Scoring Requires:
- Opportunity must have an Account
- Account should have Signal data populated
- Opportunity should have Stage, Amount, Close Date

### Case Intelligence Requires:
- Case must have an Account
- Account should have Signal data for product usage correlation
- Case should have Subject, Description, Status

## Field Values & Examples

### Score Ranges

**Excellent (8.0-9.9)**:
- Strong alignment, high confidence
- Low risk, high probability

**Good (6.0-7.9)**:
- Solid alignment, moderate confidence
- Moderate risk, good probability

**Fair (4.0-5.9)**:
- Some alignment, lower confidence
- Higher risk, lower probability

**Poor (0.0-3.9)**:
- Weak alignment, low confidence
- High risk, low probability

### Relationship Score Calculation Factors

1. **Contact Count**: More contacts = higher score
2. **Activity History**: Recent activities = higher score
3. **Opportunity History**: Closed-won opportunities = higher score
4. **Engagement Signals**: Gong risk, LinkedIn growth = impact score
5. **Signal Data**: Presence of signal data = higher score

### Growth Potential Calculation Factors

1. **Usage Trends**: Upward trends = higher score
2. **Expansion Opportunities**: More opportunities = higher score
3. **Funding Activity**: Recent funding = higher score
4. **News Activity**: Positive news = higher score
5. **Technical Activity**: High GitHub activity = higher score

## Next Steps

After reviewing field definitions:
1. Deploy fields using Salesforce CLI or Setup UI
2. Configure field-level security (see Permission Sets)
3. Add fields to page layouts (see Component Setup Guide)
4. Test field population with sample data
