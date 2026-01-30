# Architecture & Workflow Diagram

## System Architecture and Data Flow

```mermaid
graph TB
    subgraph "External Data Sources"
        SNOW[Snowflake<br/>Product Usage Data]
        AWS[AWS<br/>Infrastructure Metrics]
        GH[GitHub<br/>Repository Activity]
        CB[Crunchbase<br/>Company Intelligence]
        TC[TechCrunch<br/>News & Press]
        BOM[Bombora<br/>Intent Signals]
    end

    subgraph "Integration Layer"
        DC[Data Cloud<br/>Data Unification]
        MS[MuleSoft<br/>API Integration]
    end

    subgraph "Salesforce Platform"
        subgraph "Account Object"
            ACC[Account Record]
            SIG[Signal Fields<br/>Snowflake, AWS, GitHub,<br/>Crunchbase, TechCrunch]
            INT[Intelligence Fields<br/>Product Usage, Technical Stack,<br/>Growth Strategy, Scores]
        end

        subgraph "Opportunity Object"
            OPP[Opportunity Record]
            SCORE[Scoring Fields<br/>Technical Fit, Scalability,<br/>Budget, Decision Velocity,<br/>Competitive Landscape]
            EVID[Evidence Fields<br/>Detailed Analysis Narratives]
        end

        subgraph "Case Object"
            CASE[Case Record]
            CASE_INT[Case Intelligence Fields<br/>Severity, Health, Resolution]
        end
    end

    subgraph "Apex Controllers"
        ACC_CTRL[AccountIntelligenceHTController<br/>Generates Account Intelligence]
        DEAL_CTRL[DealScoringHTService<br/>Calculates Deal Scores]
        CASE_CTRL[CaseIntelligenceController<br/>Generates Case Intelligence]
        VIZ_CTRL[AccountSignalVisualizationController<br/>Provides Visualization Data]
    end

    subgraph "Lightning Web Components"
        ACC_LWC[Account Intelligence HT<br/>Displays Intelligence]
        ACC_GEN[Account Intelligence Generator<br/>Triggers Generation]
        DEAL_LWC[Deal Scorecard HT<br/>Displays Scoring]
        DEAL_GEN[Deal Scorecard Generator<br/>Triggers Scoring]
        CASE_LWC[Case Intelligence<br/>Displays Case Analysis]
        VIZ_LWC[Account Signal Visualization<br/>Tableau-style Charts]
    end

    subgraph "User Actions"
        USER[Sales User]
        SUPPORT[Support User]
    end

    %% Data Flow
    SNOW --> DC
    AWS --> DC
    GH --> DC
    CB --> DC
    TC --> DC
    BOM --> DC

    DC --> MS
    MS --> SIG

    %% Account Intelligence Workflow
    USER --> ACC_GEN
    ACC_GEN --> ACC_CTRL
    ACC_CTRL --> SIG
    ACC_CTRL --> INT
    INT --> ACC_LWC
    ACC_LWC --> USER

    %% Opportunity Scoring Workflow
    USER --> DEAL_GEN
    DEAL_GEN --> DEAL_CTRL
    DEAL_CTRL --> SIG
    DEAL_CTRL --> SCORE
    DEAL_CTRL --> EVID
    SCORE --> DEAL_LWC
    EVID --> DEAL_LWC
    DEAL_LWC --> USER

    %% Case Intelligence Workflow
    SUPPORT --> CASE
    CASE --> CASE_CTRL
    CASE_CTRL --> SIG
    CASE_CTRL --> CASE_INT
    CASE_INT --> CASE_LWC
    CASE_LWC --> SUPPORT

    %% Visualization
    ACC_LWC --> VIZ_CTRL
    VIZ_CTRL --> SIG
    VIZ_CTRL --> VIZ_LWC
    VIZ_LWC --> USER

    %% Opportunity Creation
    ACC_LWC -->|Create Opportunity| OPP

    %% Task Creation
    DEAL_LWC -->|Complete Action| TASK[Task Record]

    style SNOW fill:#29B5E8
    style AWS fill:#FF9900
    style GH fill:#24292e,color:#fff
    style CB fill:#0288D1
    style TC fill:#FF5722
    style BOM fill:#6B46C1,color:#fff
    style DC fill:#00A1E0,color:#fff
    style MS fill:#00AEEF,color:#fff
    style ACC_CTRL fill:#0176D3,color:#fff
    style DEAL_CTRL fill:#0176D3,color:#fff
    style CASE_CTRL fill:#0176D3,color:#fff
    style VIZ_CTRL fill:#0176D3,color:#fff
```

## Account Intelligence Workflow

```mermaid
sequenceDiagram
    participant User
    participant Generator as Account Intelligence Generator
    participant Controller as AccountIntelligenceHTController
    participant Account as Account Record
    participant Signals as Signal Fields
    participant Intelligence as Intelligence Fields
    participant Component as Account Intelligence HT

    User->>Generator: Click "Compile Account Intelligence"
    Generator->>Controller: generateIntelligence(accountId)
    
    Controller->>Account: Query Account with Signals & History
    Account-->>Controller: Account Data
    
    Controller->>Signals: Read Signal Data<br/>(Snowflake, AWS, GitHub, etc.)
    Signals-->>Controller: Signal Values
    
    Controller->>Controller: Generate Product Usage Analysis
    Controller->>Controller: Generate Technical Stack Analysis
    Controller->>Controller: Generate Growth Strategy
    Controller->>Controller: Calculate Relationship Score
    Controller->>Controller: Calculate Growth Potential
    Controller->>Controller: Calculate Historical Metrics
    
    Controller-->>Generator: IntelligenceResult
    
    Generator->>User: Display Preview Modal
    User->>Generator: Click "Save to Account"
    Generator->>Controller: saveIntelligence(...)
    
    Controller->>Intelligence: Update Intelligence Fields
    Intelligence-->>Controller: Success
    
    Controller-->>Generator: Success
    Generator->>Component: Refresh Page
    
    Component->>Intelligence: Read Intelligence Fields
    Intelligence-->>Component: Intelligence Data
    Component->>User: Display Intelligence<br/>(Scores, Tabs, Sections)
```

## Opportunity Scoring Workflow

```mermaid
sequenceDiagram
    participant User
    participant Generator as Deal Scorecard Generator
    participant Service as DealScoringHTService
    participant Opportunity as Opportunity Record
    participant Account as Account Record
    participant Signals as Account Signal Fields
    participant Scores as Scoring Fields
    participant Evidence as Evidence Fields
    participant Component as Deal Scorecard HT

    User->>Generator: Click "Compile Deal Intelligence"
    Generator->>Service: calculateScore(opportunityId)
    
    Service->>Opportunity: Query Opportunity with Account
    Opportunity-->>Service: Opportunity Data
    
    Service->>Account: Query Account Signals
    Account->>Signals: Read Signal Data
    Signals-->>Service: Signal Values
    
    Service->>Service: Calculate Technical Fit Score
    Service->>Service: Calculate Scalability Score
    Service->>Service: Calculate Budget Score
    Service->>Service: Calculate Decision Velocity Score
    Service->>Service: Calculate Competitive Score
    Service->>Service: Calculate Deal Viability (Average)
    Service->>Service: Calculate Win Likelihood
    
    Service->>Service: Generate Technical Fit Evidence
    Service->>Service: Generate Scalability Evidence
    Service->>Service: Generate Budget Evidence
    Service->>Service: Generate Decision Velocity Evidence
    Service->>Service: Generate Competitive Evidence
    Service->>Service: Generate Deal Viability Evidence
    Service->>Service: Generate Market Signals
    
    Service->>Scores: Update Score Fields
    Service->>Evidence: Update Evidence Fields
    
    Service-->>Generator: ScorecardData
    
    Generator->>User: Display Preview Modal
    User->>Generator: Click "Save to Opportunity"
    Generator->>Opportunity: Update Opportunity Fields
    
    Opportunity-->>Generator: Success
    Generator->>Component: Refresh Page
    
    Component->>Service: calculateScore(opportunityId)
    Service-->>Component: ScorecardData
    
    Component->>Scores: Read Score Fields
    Scores-->>Component: Score Values
    
    Component->>Evidence: Read Evidence Fields
    Evidence-->>Component: Evidence Narratives
    
    Component->>User: Display Scorecard<br/>(Gauges, Tabs, Evidence, Signals)
    
    User->>Component: Click "Complete" on Action Item
    Component->>Service: createTaskFromAction(...)
    Service->>TASK: Create Completed Task
    TASK-->>Service: Task Created
    Service-->>Component: Success
    Component->>User: Show Success Toast
```

## Data Flow and Integration

```mermaid
flowchart LR
    subgraph "Data Ingestion"
        A[Snowflake<br/>API Calls, GPU Hours]
        B[AWS<br/>Costs, Utilization]
        C[GitHub<br/>Commits, Repos]
        D[Crunchbase<br/>Funding, Valuation]
        E[TechCrunch<br/>News, Launches]
        F[Bombora<br/>Intent Signals]
    end

    subgraph "Data Processing"
        G[Data Cloud<br/>Unify & Enrich]
        H[MuleSoft<br/>Transform & Route]
    end

    subgraph "Salesforce Storage"
        I[Account Signal Fields<br/>Long Text Areas]
    end

    subgraph "Intelligence Generation"
        J[Apex Controllers<br/>Analyze & Generate]
        K[Intelligence Fields<br/>Structured Analysis]
    end

    subgraph "User Interface"
        L[Lightning Components<br/>Display & Interact]
    end

    A --> G
    B --> G
    C --> G
    D --> G
    E --> G
    F --> G

    G --> H
    H --> I

    I --> J
    J --> K
    K --> L

    style A fill:#29B5E8
    style B fill:#FF9900
    style C fill:#24292e,color:#fff
    style D fill:#0288D1
    style E fill:#FF5722
    style F fill:#6B46C1,color:#fff
    style G fill:#00A1E0,color:#fff
    style H fill:#00AEEF,color:#fff
    style J fill:#0176D3,color:#fff
```

## Component Interaction Flow

```mermaid
graph TD
    START[User Opens Account Record Page]
    
    START --> CHECK{Intelligence<br/>Exists?}
    
    CHECK -->|No| GEN[Show Generator Component<br/>Compile Account Intelligence]
    CHECK -->|Yes| DISP[Show Intelligence Component]
    
    GEN --> CLICK[User Clicks Button]
    CLICK --> GEN_INT[Generate Intelligence]
    GEN_INT --> SAVE[Save to Account Fields]
    SAVE --> DISP
    
    DISP --> TABS[Display Tabs:<br/>Product Usage, Technical Stack, Growth Strategy]
    
    TABS --> EXPAND[User Expands Sections]
    EXPAND --> EXP_OPP[Expansion Opportunities Section]
    
    EXP_OPP --> CREATE_OPP[User Clicks Create Opportunity]
    CREATE_OPP --> PARSE[Parse Expansion Content]
    PARSE --> NEW_OPP[Create Opportunity Record<br/>Subject, Amount, Close Date]
    NEW_OPP --> NAV[Navigate to Opportunity]
    
    DISP --> VIZ[Show Signal Visualization]
    VIZ --> CHARTS[Display Charts:<br/>Snowflake, API, AWS, GitHub]
    
    START2[User Opens Opportunity Record Page]
    START2 --> CHECK2{Deal Intelligence<br/>Exists?}
    
    CHECK2 -->|No| GEN2[Show Generator Component<br/>Compile Deal Intelligence]
    CHECK2 -->|Yes| DISP2[Show Scorecard Component]
    
    GEN2 --> CLICK2[User Clicks Button]
    CLICK2 --> CALC[Calculate Scores]
    CALC --> EVID_GEN[Generate Evidence]
    EVID_GEN --> SAVE2[Save to Opportunity Fields]
    SAVE2 --> DISP2
    
    DISP2 --> GAUGES[Display Gauges:<br/>Deal Viability, Win Likelihood]
    DISP2 --> TABS2[Display Tabs:<br/>Scoring Evidence, Market Signals,<br/>Client Intel, Action Plan]
    
    TABS2 --> ACTIONS[Action Plan Tab]
    ACTIONS --> COMPLETE[User Clicks Complete]
    COMPLETE --> TASK[Create Completed Task]
    TASK --> REFRESH[Refresh Activities]
```

## Scoring Calculation Flow

```mermaid
flowchart TD
    START[Opportunity Scoring Request]
    
    START --> LOAD[Load Opportunity & Account Data]
    
    LOAD --> SIG_DATA[Read Account Signal Data]
    
    SIG_DATA --> TECH[Calculate Technical Fit<br/>Based on: Infrastructure needs,<br/>Model requirements, API patterns]
    
    SIG_DATA --> SCALE[Calculate Scalability<br/>Based on: Usage trends,<br/>Growth patterns, Capacity needs]
    
    SIG_DATA --> BUDGET[Calculate Budget<br/>Based on: Funding data,<br/>Revenue, Spending patterns]
    
    LOAD --> OPP_DATA[Read Opportunity Data]
    OPP_DATA --> VEL[Calculate Decision Velocity<br/>Based on: Opportunity age,<br/>Stage progression, Engagement]
    
    SIG_DATA --> COMP[Calculate Competitive<br/>Based on: Competitor mentions,<br/>Alternatives, Market signals]
    
    TECH --> COMPOSITE[Calculate Deal Viability<br/>Average of 5 dimensions]
    SCALE --> COMPOSITE
    BUDGET --> COMPOSITE
    VEL --> COMPOSITE
    COMP --> COMPOSITE
    
    COMPOSITE --> WIN[Calculate Win Likelihood<br/>Based on: Deal Viability,<br/>Stage, Historical patterns]
    
    TECH --> EVID_TECH[Generate Technical Fit Evidence]
    SCALE --> EVID_SCALE[Generate Scalability Evidence]
    BUDGET --> EVID_BUDGET[Generate Budget Evidence]
    VEL --> EVID_VEL[Generate Decision Velocity Evidence]
    COMP --> EVID_COMP[Generate Competitive Evidence]
    COMPOSITE --> EVID_COMPOSITE[Generate Deal Viability Evidence]
    
    SIG_DATA --> SIGNALS[Generate Market Signals<br/>From: Snowflake, AWS, GitHub,<br/>Crunchbase, TechCrunch, Bombora]
    
    EVID_TECH --> RETURN[Return ScorecardData]
    EVID_SCALE --> RETURN
    EVID_BUDGET --> RETURN
    EVID_VEL --> RETURN
    EVID_COMP --> RETURN
    EVID_COMPOSITE --> RETURN
    SIGNALS --> RETURN
    WIN --> RETURN
    
    RETURN --> SAVE[Save to Opportunity Fields]
    SAVE --> DISPLAY[Display in Component]
```
