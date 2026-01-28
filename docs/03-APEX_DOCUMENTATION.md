# Apex Classes Documentation

This document provides API reference and implementation details for all Apex classes in the High-Tech Intelligence package.

## AccountIntelligenceHTController

**Location**: `classes/AccountIntelligenceHTController.cls`  
**Purpose**: Generates comprehensive account intelligence including product usage analysis, technical stack insights, growth strategy, and historical metrics.

### Public Methods

#### generateIntelligence(Id accountId)

Generates all account intelligence components and returns an `IntelligenceResult` object.

**Parameters**:
- `accountId` (Id, required): The Account ID to generate intelligence for

**Returns**: `IntelligenceResult` object containing:
- `productUsageAnalysis` (String): Product usage & expansion analysis
- `technicalStackAnalysis` (String): Technical stack & market intelligence
- `growthStrategy` (String): 12-18 month growth strategy
- `relationshipScore` (Decimal): Relationship strength score (0-10)
- `growthPotential` (Decimal): Growth potential score (0-10)
- `historicalMetrics` (HistoricalMetrics): Historical performance data

**Usage**:
```apex
IntelligenceResult result = AccountIntelligenceHTController.generateIntelligence(accountId);
```

**Intelligence Generation Logic**:

1. **Product Usage Analysis**:
   - Analyzes Snowflake usage data (API calls, GPU hours)
   - Identifies expansion opportunities (GPU clusters, API tier upgrades, fine-tuning)
   - Assesses feature adoption (API inference, GPU rentals, fine-tuning)
   - Provides usage trends and insights
   - Recommends next actions

2. **Technical Stack Analysis**:
   - Executive summary of technical profile
   - Development activity analysis (GitHub commits, repositories)
   - Cloud infrastructure assessment (AWS costs, Snowflake queries)
   - Competitive positioning (TechCrunch news, Crunchbase data)
   - Technical recommendations

3. **Growth Strategy**:
   - 3-phase plan (Foundation, Expansion, Optimization)
   - 12-18 month timeline
   - Success metrics for each phase
   - Strategic recommendations

4. **Relationship Score** (0-10):
   - Contact count and quality
   - Activity history (recent activities boost score)
   - Opportunity history (closed-won opportunities)
   - Engagement signals (Gong risk, LinkedIn growth)

5. **Growth Potential** (0-10):
   - Usage trends (upward trends = higher score)
   - Expansion opportunities count
   - Funding activity (recent funding = higher score)
   - News activity (positive news = higher score)
   - Technical activity (GitHub commits)

#### createOpportunityFromExpansion(Id accountId, String expansionContent)

Creates an Opportunity record from expansion opportunity content in the Account Intelligence.

**Parameters**:
- `accountId` (Id, required): The Account ID
- `expansionContent` (String, required): The raw expansion opportunity text content

**Returns**: Opportunity ID (String)

**Usage**:
```apex
String oppId = AccountIntelligenceHTController.createOpportunityFromExpansion(accountId, expansionText);
```

**Parsing Logic**:
- Extracts subject from "HIGH PRIORITY:" or "MEDIUM PRIORITY:" line
- Extracts close date from "Timing:" line (e.g., "30-60 days" → 45 days from today)
- Extracts amount from "Estimated Opportunity:" line (e.g., "$30K - $80K" → $55K average)
- Creates Opportunity with:
  - Record Type: Simple Opportunity
  - Stage: Qualification
  - Name: Extracted subject
  - Close Date: Calculated from timing
  - Amount: Calculated from estimated range

### Helper Methods

#### calculateHistoricalMetrics(Account acc)

Calculates historical performance metrics for an account.

**Returns**: `HistoricalMetrics` object:
- `averageDealValue` (Decimal): Average closed-won opportunity amount
- `totalPipelineValue` (Decimal): Sum of open opportunity amounts
- `conversionRate` (Decimal): Percentage of closed-won vs total opportunities
- `recentWins` (Integer): Closed-won opportunities in last 90 days
- `recentContactsAdded` (Integer): Contacts created in last 90 days

## DealScoringHTService

**Location**: `classes/DealScoringHTService.cls`  
**Purpose**: Calculates opportunity scores across 5 dimensions and generates evidence narratives.

### Public Methods

#### calculateScore(Id opportunityId)

Calculates opportunity scores and generates comprehensive deal intelligence.

**Parameters**:
- `opportunityId` (Id, required): The Opportunity ID to score

**Returns**: `ScorecardData` object containing:
- `compositeScore` (Decimal): Deal Viability score (0-10)
- `winLikelihoodScore` (Decimal): Win Likelihood score (0-10)
- `domains` (DomainScores): Individual dimension scores
- `evidence` (EvidenceData): Evidence narratives for each dimension
- `signals` (List<Signal>): Market signals from external sources
- `recommendation` (String): Overall recommendation

**Usage**:
```apex
ScorecardData scorecard = DealScoringHTService.calculateScore(opportunityId);
```

**Scoring Dimensions**:

1. **Technical Fit** (0-10):
   - Assesses alignment with TogetherAI capabilities
   - Factors: Infrastructure needs, model requirements, API usage patterns
   - Higher score = better technical alignment

2. **Scalability Requirements** (0-10):
   - Evaluates infrastructure scaling needs
   - Factors: Usage growth trends, capacity planning, scaling patterns
   - Higher score = stronger scalability needs

3. **Budget Availability** (0-10):
   - Assesses financial capacity
   - Factors: Crunchbase funding data, revenue, spending patterns
   - Higher score = stronger budget availability

4. **Decision Velocity** (0-10):
   - Evaluates buying process efficiency
   - Factors: Opportunity age, stage progression, engagement levels
   - Higher score = faster decision-making

5. **Competitive Landscape** (0-10):
   - Assesses competitive positioning
   - Factors: Competitor mentions, alternatives, competitive intensity
   - Higher score = less competitive pressure

**Composite Score Calculation**:
```
Deal Viability = (Technical Fit + Scalability + Budget + Decision Velocity + Competitive) / 5
```

**Win Likelihood Calculation**:
- Based on Deal Viability score
- Adjusted by opportunity stage
- Historical win rates by stage
- Formula: `Win Likelihood = Deal Viability * Stage Multiplier`

#### createTaskFromAction(Id opportunityId, String actionTitle, String actionDescription, String timePeriod)

Creates a completed Task record from an action plan item.

**Parameters**:
- `opportunityId` (Id, required): The Opportunity ID
- `actionTitle` (String, required): Task subject
- `actionDescription` (String): Task description
- `timePeriod` (String): Time period (IMMEDIATE, LONG-TERM, GENERAL)

**Returns**: Task ID (String)

**Usage**:
```apex
String taskId = DealScoringHTService.createTaskFromAction(oppId, "Schedule Technical Deep-Dive", "Conduct technical evaluation...", "IMMEDIATE");
```

### Helper Methods

#### generateSignalsAndIntel(Opportunity opp, ScorecardData data)

Generates market signals from account signal data.

**Signal Sources**:
- Snowflake: Usage trends, query patterns
- AWS: Infrastructure costs, scaling patterns
- Crunchbase: Funding rounds, valuation
- GitHub: Repository activity, commit frequency
- TechCrunch: Recent news, product launches
- Bombora: Buyer intent signals

Each signal includes:
- Source name
- Signal type (Positive, Warning, Neutral)
- Narrative explanation
- Icon (utility:data_cloud, utility:cloud, standard:code, etc.)

## AccountSignalVisualizationController

**Location**: `classes/AccountSignalVisualizationController.cls`  
**Purpose**: Provides data for Tableau-style visualizations of account signals.

### Public Methods

#### getSignalVisualizationData(Id accountId)

Returns time-series data and metric cards for visualization.

**Parameters**:
- `accountId` (Id, required): The Account ID

**Returns**: `SignalVisualizationData` object:
- `accountName` (String): Account name
- `snowflakeUsage` (List<TimeSeriesData>): Last 6 months Snowflake query data
- `apiCalls` (List<TimeSeriesData>): Last 6 months API call data
- `awsCosts` (List<TimeSeriesData>): Last 6 months AWS cost data
- `githubActivity` (List<TimeSeriesData>): Last 6 months GitHub commit data
- `metricCards` (List<MetricCard>): Current metrics with MoM change

**Usage**:
```apex
SignalVisualizationData data = AccountSignalVisualizationController.getSignalVisualizationData(accountId);
```

**Data Generation**:
- Uses account ID hash for deterministic but varied data
- Generates realistic growth trends (3-8% MoM)
- Includes month-to-month variation (92-108%)
- Formats numbers with commas
- Calculates MoM percentage changes

## CaseIntelligenceController

**Location**: `classes/CaseIntelligenceController.cls`  
**Purpose**: Generates case intelligence including severity analysis, customer health, and resolution plans.

### Public Methods

#### generateIntelligence(Id caseId)

Generates comprehensive case intelligence.

**Parameters**:
- `caseId` (Id, required): The Case ID

**Returns**: `CaseIntelligenceResult` object:
- `severityAnalysis` (String): Technical severity classification
- `customerHealth` (String): Customer health assessment
- `resolutionPlan` (String): Resolution plan with actions
- `caseScore` (Decimal): Case Intelligence score (0-10)
- `productUsageCorrelation` (String): Product usage correlation data

**Usage**:
```apex
CaseIntelligenceResult result = CaseIntelligenceController.generateIntelligence(caseId);
```

**Intelligence Generation**:

1. **Severity Analysis**:
   - Technical issue classification
   - Escalation recommendations
   - Root cause analysis
   - Impact assessment

2. **Customer Health**:
   - Account risk indicators
   - Case history analysis
   - Business context
   - Relationship strength

3. **Resolution Plan**:
   - Immediate actions
   - Resolution strategy
   - Proactive recommendations
   - Success criteria

4. **Case Intelligence Score** (0-10):
   - Based on severity, customer health, resolution complexity
   - Higher score = lower risk, easier resolution

## Data Classes

### IntelligenceResult
- `productUsageAnalysis` (String)
- `technicalStackAnalysis` (String)
- `growthStrategy` (String)
- `relationshipScore` (Decimal)
- `growthPotential` (Decimal)
- `historicalMetrics` (HistoricalMetrics)

### HistoricalMetrics
- `averageDealValue` (Decimal)
- `totalPipelineValue` (Decimal)
- `conversionRate` (Decimal)
- `recentWins` (Integer)
- `recentContactsAdded` (Integer)

### ScorecardData
- `compositeScore` (Decimal)
- `winLikelihoodScore` (Decimal)
- `domains` (DomainScores)
- `evidence` (EvidenceData)
- `signals` (List<Signal>)
- `recommendation` (String)

### DomainScores
- `technicalFit` (Decimal)
- `scalability` (Decimal)
- `budget` (Decimal)
- `decisionVelocity` (Decimal)
- `competitive` (Decimal)

### EvidenceData
- `technicalFitEvidence` (String)
- `scalabilityEvidence` (String)
- `budgetEvidence` (String)
- `decisionVelocityEvidence` (String)
- `competitiveEvidence` (String)
- `dealViabilityEvidence` (String)

### Signal
- `source` (String): Source name (Snowflake, AWS, etc.)
- `type` (String): Signal type (Positive, Warning, Neutral)
- `narrative` (String): Explanation
- `icon` (String): Lightning icon name

## Error Handling

All methods use `AuraHandledException` for error handling:
```apex
if (accountId == null) {
    throw new AuraHandledException('Account ID is required');
}
```

## Testing

### Test Coverage Requirements
- Minimum 75% code coverage
- Test all public methods
- Test error conditions
- Test edge cases (null values, empty data)

### Example Test Structure
```apex
@isTest
private class AccountIntelligenceHTControllerTest {
    @testSetup
    static void setup() {
        // Create test data
    }
    
    @isTest
    static void testGenerateIntelligence() {
        // Test intelligence generation
    }
    
    @isTest
    static void testCreateOpportunityFromExpansion() {
        // Test opportunity creation
    }
}
```

## Performance Considerations

- **Caching**: Methods use `@AuraEnabled(cacheable=true)` where appropriate
- **Bulk Operations**: All methods handle single records (not bulk)
- **Query Optimization**: Uses selective WHERE clauses
- **Governor Limits**: Methods designed to stay within limits

## Security

- All classes use `with sharing` keyword
- Field-level security is enforced
- User permissions are checked
- No sensitive data exposure

## Next Steps

After reviewing Apex documentation:
1. Deploy classes to your org
2. Review test coverage
3. Customize scoring algorithms as needed
4. Adjust intelligence generation logic for your use case
