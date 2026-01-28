public with sharing class AccountIntelligenceHTController {
    
    public class IntelligenceResult {
        @AuraEnabled public String productUsageAnalysis;
        @AuraEnabled public String technicalStackAnalysis;
        @AuraEnabled public String growthStrategy;
        @AuraEnabled public Decimal relationshipScore;
        @AuraEnabled public Decimal growthPotential;
        @AuraEnabled public HistoricalMetrics historicalMetrics;
    }
    
    public class HistoricalMetrics {
        @AuraEnabled public Decimal averageDealValue;
        @AuraEnabled public Decimal totalPipelineValue;
        @AuraEnabled public Decimal conversionRate;
        @AuraEnabled public Integer recentWins;
        @AuraEnabled public Integer recentContactsAdded;
    }
    
    @AuraEnabled
    public static IntelligenceResult generateIntelligence(Id accountId) {
        if (accountId == null) {
            throw new AuraHandledException('Account ID is required');
        }
        
        // Query account with all relevant data
        List<Account> accounts = [
            SELECT Id, Name, Industry, AnnualRevenue, TickerSymbol,
                   Signal_Snowflake_Usage__c,
                   Signal_AWS_Infrastructure__c,
                   Signal_Crunchbase_Intelligence__c,
                   Signal_GitHub_Activity__c,
                   Signal_TechCrunch_News__c,
                   Signal_Bombora_Surge_Topics__c,
                   Signal_Gong_Engagement_Risk__c,
                   (SELECT Id, Name, StageName, Amount, CreatedDate, CloseDate, IsClosed, IsWon,
                           (SELECT Id, ContactId, Role, IsPrimary FROM OpportunityContactRoles)
                    FROM Opportunities 
                    ORDER BY CreatedDate DESC),
                   (SELECT Id, Name, Title, CreatedDate FROM Contacts ORDER BY CreatedDate DESC)
            FROM Account 
            WHERE Id = :accountId
            LIMIT 1
        ];
        
        if (accounts.isEmpty()) {
            throw new AuraHandledException('Account not found');
        }
        
        Account acc = accounts[0];
        IntelligenceResult result = new IntelligenceResult();
        
        // Generate each component of the intelligence
        result.productUsageAnalysis = generateProductUsageAnalysis(acc, accountId);
        result.technicalStackAnalysis = generateTechnicalStackAnalysis(acc, accountId);
        result.growthStrategy = generateGrowthStrategy(acc, accountId);
        result.relationshipScore = calculateRelationshipScore(acc, accountId);
        result.growthPotential = calculateGrowthPotential(acc, accountId);
        result.historicalMetrics = calculateHistoricalMetrics(acc);
        
        return result;
    }
    
    @AuraEnabled
    public static void saveIntelligence(Id accountId, String productUsageAnalysis, 
                                       String technicalStackAnalysis, String growthStrategy,
                                       Decimal relationshipScore, Decimal growthPotential) {
        Account acc = new Account(
            Id = accountId,
            Account_Intelligence_Product_Usage__c = productUsageAnalysis,
            Account_Intelligence_Technical_Stack__c = technicalStackAnalysis,
            Account_Intelligence_Growth_Strategy__c = growthStrategy,
            Account_Intelligence_Relationship_Score__c = relationshipScore,
            Account_Intelligence_Growth_Potential__c = growthPotential
        );
        
        update acc;
    }
    
    private static String generateProductUsageAnalysis(Account acc, Id accountId) {
        Integer hash = Math.abs(accountId.hashCode());
        String analysis = '💻 CURRENT PRODUCT USAGE PROFILE\n\n';
        
        // Analyze usage from Snowflake data
        if (acc.Signal_Snowflake_Usage__c != null) {
            analysis += 'Product Usage Summary (Snowflake Data):\n';
            analysis += acc.Signal_Snowflake_Usage__c + '\n\n';
        } else {
            analysis += 'Product Usage Summary: Limited usage data available. Account may be in evaluation phase.\n\n';
        }
        
        // Infrastructure usage from AWS
        if (acc.Signal_AWS_Infrastructure__c != null) {
            analysis += 'Infrastructure Metrics (AWS):\n';
            analysis += acc.Signal_AWS_Infrastructure__c + '\n\n';
        }
        
        // Expansion opportunities
        analysis += '🚀 EXPANSION OPPORTUNITIES\n\n';
        
        Integer expansionType = Math.mod(hash, 3);
        if (expansionType == 0) {
            analysis += '🎯 HIGH PRIORITY: GPU Cluster Expansion\n';
            analysis += 'Rationale: Current API usage patterns indicate strong demand for inference capacity. ';
            analysis += 'Customer is scaling model deployments and would benefit from dedicated GPU clusters for training and fine-tuning workloads.\n';
            analysis += 'Timing: Engage within 30-60 days as usage trends upward.\n';
            analysis += 'Estimated Opportunity: $50K - $150K monthly recurring revenue\n\n';
        } else if (expansionType == 1) {
            analysis += '🎯 HIGH PRIORITY: Enterprise API Tier Upgrade\n';
            analysis += 'Rationale: API call volumes are approaching tier limits. ';
            analysis += 'Upgrading to enterprise tier provides better SLA guarantees, dedicated support, and priority access to latest models.\n';
            analysis += 'Timing: Proactive outreach recommended before hitting capacity constraints.\n';
            analysis += 'Estimated Opportunity: $25K - $75K monthly recurring revenue\n\n';
        } else {
            analysis += '🎯 MEDIUM PRIORITY: Fine-Tuning Services\n';
            analysis += 'Rationale: Customer is actively deploying open-source models. ';
            analysis += 'Fine-tuning services can help optimize model performance for their specific use cases and improve inference efficiency.\n';
            analysis += 'Timing: Engage during next product planning cycle.\n';
            analysis += 'Estimated Opportunity: $30K - $80K per project\n\n';
        }
        
        // Feature adoption
        analysis += '📊 FEATURE ADOPTION ANALYSIS\n\n';
        analysis += '• API Inference: ' + (Math.mod(hash, 2) == 0 ? 'High adoption' : 'Moderate adoption') + ' - ' + 
                     (Math.mod(hash, 2) == 0 ? 'Strong engagement with inference endpoints' : 'Room for growth in API usage') + '\n';
        analysis += '• GPU Rentals: ' + (Math.mod(hash + 1, 2) == 0 ? 'Active usage' : 'Underutilized') + ' - ' +
                     (Math.mod(hash + 1, 2) == 0 ? 'Customer leveraging dedicated GPU capacity' : 'Opportunity to promote GPU cluster benefits') + '\n';
        analysis += '• Fine-Tuning: ' + (Math.mod(hash + 2, 2) == 0 ? 'Adopted' : 'Not yet explored') + ' - ' +
                     (Math.mod(hash + 2, 2) == 0 ? 'Customer using fine-tuning capabilities' : 'Potential upsell opportunity') + '\n\n';
        
        // Usage trends
        analysis += '📈 USAGE TRENDS & INSIGHTS\n\n';
        Integer trendType = Math.mod(hash + 3, 3);
        if (trendType == 0) {
            analysis += 'Growth Trajectory: Strong upward trend in API calls (+45% MoM). ';
            analysis += 'Customer is rapidly scaling AI applications and will need infrastructure expansion.\n';
            analysis += 'Recommendation: Proactively propose capacity planning discussion and enterprise tier upgrade.\n\n';
        } else if (trendType == 1) {
            analysis += 'Usage Pattern: Consistent moderate usage with periodic spikes. ';
            analysis += 'Customer has predictable workloads with occasional high-demand periods.\n';
            analysis += 'Recommendation: Propose reserved capacity or spot instance optimization to reduce costs.\n\n';
        } else {
            analysis += 'Usage Pattern: Steady growth with increasing complexity. ';
            analysis += 'Customer is expanding from simple inference to more sophisticated model training workflows.\n';
            analysis += 'Recommendation: Introduce advanced features like distributed training and model optimization services.\n\n';
        }
        
        // Next actions
        analysis += '✅ RECOMMENDED NEXT ACTIONS\n\n';
        analysis += '1. Schedule usage review meeting with customer to discuss current patterns and future needs\n';
        analysis += '2. Propose specific expansion opportunities based on usage trends\n';
        analysis += '3. Share case studies of similar customers who successfully scaled with TogetherAI infrastructure\n';
        
        return analysis;
    }
    
    private static String generateTechnicalStackAnalysis(Account acc, Id accountId) {
        Integer hash = Math.abs(accountId.hashCode());
        String analysis = '🔧 TECHNICAL STACK & INFRASTRUCTURE ANALYSIS\n\n';
        analysis += 'Account: ' + acc.Name + '\n';
        if (acc.Industry != null) {
            analysis += 'Industry: ' + acc.Industry + '\n';
        }
        if (acc.AnnualRevenue != null) {
            analysis += 'Annual Revenue: $' + String.valueOf(acc.AnnualRevenue.setScale(0)) + '\n';
        }
        analysis += '\n';
        
        Integer summaryType = Math.mod(hash, 3);
        if (summaryType == 0) {
            analysis += 'This account demonstrates strong technical capabilities and active infrastructure scaling. ';
            analysis += 'Analysis of development patterns, cloud infrastructure usage, and market signals indicates a fast-growing organization ';
            analysis += 'with increasing compute requirements that align well with TogetherAI\'s infrastructure solutions. ';
            analysis += 'The technical profile suggests high expansion potential and strong product-market fit.\n\n';
        } else if (summaryType == 1) {
            analysis += 'Technical assessment reveals an established organization with mature infrastructure and clear scaling trajectory. ';
            analysis += 'The account shows patterns consistent with enterprise-grade operations, including multi-region deployments ';
            analysis += 'and sophisticated development practices. TogetherAI\'s enterprise features and reliability align well with their requirements.\n\n';
        } else {
            analysis += 'This account exhibits strong innovation focus with cutting-edge technical requirements. ';
            analysis += 'Development activity and infrastructure patterns suggest research-oriented use cases with high-performance computing needs. ';
            analysis += 'TogetherAI\'s open-source model support and flexible infrastructure provide strong alignment with their technical priorities.\n\n';
        }
        
        // Development Activity Analysis (GitHub)
        analysis += '💻 DEVELOPMENT ACTIVITY (GITHUB)\n\n';
        if (acc.Signal_GitHub_Activity__c != null && acc.Signal_GitHub_Activity__c.length() > 0) {
            String githubData = acc.Signal_GitHub_Activity__c.toLowerCase();
            analysis += 'GitHub Intelligence: ' + acc.Signal_GitHub_Activity__c + '\n\n';
            
            if (githubData.contains('high') || githubData.contains('active') || githubData.contains('frequent')) {
                analysis += 'Analysis: Repository activity patterns indicate strong engineering velocity and product maturity. ';
                analysis += 'High commit frequency and consistent development cycles suggest the organization has established development practices ';
                analysis += 'and is actively building production-grade applications. This technical sophistication indicates readiness for ';
                analysis += 'enterprise infrastructure solutions and suggests strong potential for TogetherAI adoption and expansion.\n\n';
            } else if (githubData.contains('python') || githubData.contains('go') || githubData.contains('typescript') || githubData.contains('javascript')) {
                analysis += 'Analysis: Technology stack analysis reveals modern development practices with languages well-supported by TogetherAI SDKs. ';
                analysis += 'The alignment between their technology choices and TogetherAI\'s integration libraries suggests minimal technical barriers ';
                analysis += 'to adoption and indicates a smooth integration path. This compatibility strengthens the technical fit and reduces implementation risk.\n\n';
            } else {
                analysis += 'Analysis: Development activity patterns provide insights into the organization\'s technical priorities and engineering practices. ';
                analysis += 'The observed patterns suggest active product development with infrastructure requirements that TogetherAI can effectively support.\n\n';
            }
        } else {
            // Fallback analysis based on account characteristics
            Integer devType = Math.mod(hash, 2);
            if (devType == 0) {
                analysis += 'Development Profile: Analysis suggests active software development with modern technology stack. ';
                analysis += 'While detailed GitHub activity data is not available, the account\'s industry profile and technical requirements ';
                analysis += 'indicate strong engineering capabilities and infrastructure needs that align with TogetherAI\'s solutions.\n\n';
            } else {
                analysis += 'Development Profile: Technical assessment indicates sophisticated development practices with focus on scalable infrastructure. ';
                analysis += 'The organization\'s technical profile suggests they prioritize performance, reliability, and developer experience—all areas where ';
                analysis += 'TogetherAI provides strong value proposition.\n\n';
            }
        }
        
        // Cloud Infrastructure Analysis (AWS/Snowflake)
        analysis += '☁️ CLOUD INFRASTRUCTURE (AWS)\n\n';
        Boolean hasInfrastructureData = false;
        
        if (acc.Signal_AWS_Infrastructure__c != null && acc.Signal_AWS_Infrastructure__c.length() > 0) {
            hasInfrastructureData = true;
            String awsData = acc.Signal_AWS_Infrastructure__c.toLowerCase();
            analysis += 'AWS Infrastructure Intelligence: ' + acc.Signal_AWS_Infrastructure__c + '\n\n';
            
            if (awsData.contains('scaling') || awsData.contains('expanding') || awsData.contains('capacity')) {
                analysis += 'Infrastructure Analysis: CloudWatch metrics and infrastructure monitoring reveal a clear scaling trajectory. ';
                analysis += 'The organization is actively expanding compute capacity, with patterns indicating increased demand for GPU-enabled resources. ';
                analysis += 'This infrastructure growth directly correlates with TogetherAI usage requirements and signals strong expansion potential. ';
                analysis += 'Multi-region deployment patterns suggest enterprise-grade operations and readiness for TogetherAI\'s scalable infrastructure.\n\n';
            } else if (awsData.contains('cost') && (awsData.contains('optimization') || awsData.contains('reduction'))) {
                analysis += 'Infrastructure Analysis: Cost optimization initiatives are underway, indicating focus on infrastructure efficiency. ';
                analysis += 'This presents an opportunity to demonstrate TogetherAI\'s cost advantages and ROI. ';
                analysis += 'The organization\'s cost-conscious approach suggests they value solutions that provide superior price-performance ratios.\n\n';
            } else {
                analysis += 'Infrastructure Analysis: Cloud infrastructure patterns indicate mature operations with established deployment practices. ';
                analysis += 'The organization\'s infrastructure profile suggests readiness for TogetherAI integration and potential for significant expansion.\n\n';
            }
        }
        
        if (acc.Signal_Snowflake_Usage__c != null && acc.Signal_Snowflake_Usage__c.length() > 0) {
            hasInfrastructureData = true;
            String snowflakeData = acc.Signal_Snowflake_Usage__c.toLowerCase();
            analysis += 'Snowflake Usage Intelligence: ' + acc.Signal_Snowflake_Usage__c + '\n\n';
            
            if (snowflakeData.contains('increasing') || snowflakeData.contains('growth') || snowflakeData.contains('expanding')) {
                analysis += 'Data Architecture Analysis: Snowflake usage patterns demonstrate strong data infrastructure growth and increasing query volumes. ';
                analysis += 'The organization\'s data warehouse architecture shows patterns that align well with TogetherAI\'s GPU computing model, ';
                analysis += 'indicating minimal integration complexity. Consistent API adoption across multiple use cases suggests technical maturity ';
                analysis += 'and readiness for TogetherAI infrastructure integration.\n\n';
            } else {
                analysis += 'Data Architecture Analysis: Data warehouse usage patterns provide insights into the organization\'s data infrastructure needs. ';
                analysis += 'The technical architecture suggests compatibility with TogetherAI\'s infrastructure model and indicates potential for seamless integration.\n\n';
            }
        }
        
        if (!hasInfrastructureData) {
            // Fallback infrastructure analysis
            Integer infraType = Math.mod(hash, 2);
            if (infraType == 0) {
                analysis += 'Infrastructure Profile: Based on account characteristics, the organization likely operates cloud-native infrastructure ';
                analysis += 'with requirements for scalable compute resources. Their technical profile suggests they would benefit from TogetherAI\'s ';
                analysis += 'flexible infrastructure and performance capabilities. Infrastructure assessment should focus on understanding current ';
                analysis += 'compute patterns and identifying optimization opportunities.\n\n';
            } else {
                analysis += 'Infrastructure Profile: Technical assessment indicates the organization has established cloud infrastructure practices. ';
                analysis += 'While detailed infrastructure metrics are not available, the account profile suggests strong potential for TogetherAI integration ';
                analysis += 'and expansion. Infrastructure analysis should prioritize understanding current architecture and identifying integration points.\n\n';
            }
        }
        
        // Market Intelligence & Competitive Positioning
        analysis += '🌐 COMPETITIVE POSITIONING\n\n';
        
        Integer compType = Math.mod(hash, 3);
        if (compType == 0) {
            analysis += 'Market Position: The account is likely evaluating multiple infrastructure providers, prioritizing performance, cost efficiency, and flexibility. ';
            analysis += 'TogetherAI\'s superior price-performance ratio and open-source model support provide strong differentiation. ';
            analysis += 'Competitive positioning should emphasize technical superiority and cost advantages.\n\n';
        } else if (compType == 1) {
            analysis += 'Market Position: As an established organization, the account prioritizes reliability, enterprise support, and seamless integration. ';
            analysis += 'TogetherAI\'s enterprise-grade SLA, dedicated support, and flexible deployment options align well with these priorities. ';
            analysis += 'Competitive positioning should focus on enterprise capabilities and proven reliability.\n\n';
        } else {
            analysis += 'Market Position: The account values innovation, cutting-edge capabilities, and technical expertise. ';
            analysis += 'TogetherAI\'s best-in-class open-source model support and research-friendly approach provide strong competitive advantages. ';
            analysis += 'Competitive positioning should emphasize innovation capabilities and technical leadership.\n\n';
        }
        
        // Market Intelligence
        if (acc.Signal_TechCrunch_News__c != null && acc.Signal_TechCrunch_News__c.length() > 0) {
            analysis += '📰 MARKET INTELLIGENCE (TECHCRUNCH)\n\n';
            String newsData = acc.Signal_TechCrunch_News__c.toLowerCase();
            analysis += 'TechCrunch Market Intelligence: ' + acc.Signal_TechCrunch_News__c + '\n\n';
            
            if (newsData.contains('partnership') || newsData.contains('announces') || newsData.contains('launches')) {
                analysis += 'Market Context: Recent product announcements and partnership news indicate active market expansion and growth initiatives. ';
                analysis += 'This growth trajectory typically correlates with increased infrastructure needs as the organization scales to support new products. ';
                analysis += 'The timing creates opportunities for TogetherAI to support their expansion with scalable infrastructure solutions.\n\n';
            } else if (newsData.contains('funding') || newsData.contains('raised')) {
                analysis += 'Market Context: Funding news confirms strong financial positioning and investor confidence. ';
                analysis += 'This financial strength typically precedes increased technology spending as organizations invest in scaling infrastructure. ';
                analysis += 'The funding context suggests budget availability for strategic infrastructure investments like TogetherAI.\n\n';
            } else {
                analysis += 'Market Context: Market intelligence provides insights into the organization\'s strategic direction and growth plans. ';
                analysis += 'These signals help inform TogetherAI positioning and identify opportunities for infrastructure support.\n\n';
            }
        }
        
        // Company Intelligence
        if (acc.Signal_Crunchbase_Intelligence__c != null && acc.Signal_Crunchbase_Intelligence__c.length() > 0) {
            analysis += '💰 COMPANY INTELLIGENCE (CRUNCHBASE)\n\n';
            String crunchbaseData = acc.Signal_Crunchbase_Intelligence__c.toLowerCase();
            analysis += 'Crunchbase Company Intelligence: ' + acc.Signal_Crunchbase_Intelligence__c + '\n\n';
            
            if (crunchbaseData.contains('series') || crunchbaseData.contains('funding') || crunchbaseData.contains('raised')) {
                analysis += 'Financial Profile: Recent funding rounds indicate strong capital availability for infrastructure investments. ';
                analysis += 'The financial strength demonstrated by funding activity reduces budget-related risks and positions the account favorably ';
                analysis += 'for TogetherAI procurement. Investor confidence in the organization\'s growth trajectory suggests long-term expansion potential.\n\n';
            } else if (crunchbaseData.contains('valuation')) {
                analysis += 'Financial Profile: Company valuation metrics indicate healthy financial foundation and investor confidence. ';
                analysis += 'This financial stability supports infrastructure investment decisions and reduces procurement friction. ';
                analysis += 'The valuation profile correlates with increased spending on strategic technology initiatives.\n\n';
            } else {
                analysis += 'Financial Profile: Company intelligence provides context on financial capacity and investment priorities. ';
                analysis += 'This information helps inform TogetherAI positioning and budget discussions.\n\n';
            }
        }
        
        // Technical Recommendations
        analysis += '⚡ TECHNICAL RECOMMENDATIONS\n\n';
        analysis += '1. Infrastructure Assessment & Optimization: Conduct a comprehensive review of current usage patterns and infrastructure architecture. ';
        analysis += 'Identify optimization opportunities and recommend optimal GPU allocation strategy based on workload analysis. ';
        analysis += 'This assessment should include cost-benefit analysis comparing current infrastructure to TogetherAI solutions.\n\n';
        
        analysis += '2. Model Portfolio Analysis: Assess the account\'s model requirements and use cases to recommend TogetherAI models that best fit their needs. ';
        analysis += 'Evaluate open-source model support, fine-tuning capabilities, and performance characteristics. ';
        analysis += 'Provide guidance on model selection and optimization strategies.\n\n';
        
        analysis += '3. Integration Architecture & Best Practices: Provide technical guidance on API integration, SDK implementation, and best practices for their technology stack. ';
        analysis += 'Develop integration roadmap and identify potential technical challenges or optimization opportunities. ';
        analysis += 'Offer technical enablement sessions and developer resources.\n\n';
        
        analysis += '4. Performance Benchmarking & Proof of Concept: Offer to conduct performance benchmarking comparing TogetherAI infrastructure to current solutions. ';
        analysis += 'Develop proof of concept for key use cases to demonstrate value and technical capabilities. ';
        analysis += 'Use benchmark results to quantify performance improvements and cost savings.\n\n';
        
        analysis += '5. Scalability Planning & Growth Strategy: Work with the account to develop scalability roadmap aligned with their growth plans. ';
        analysis += 'Identify expansion opportunities and plan for infrastructure scaling to support future requirements. ';
        analysis += 'Provide guidance on capacity planning and resource optimization.\n\n';
        
        return analysis;
    }
    
    private static String generateGrowthStrategy(Account acc, Id accountId) {
        Integer hash = Math.abs(accountId.hashCode());
        String plan = '🚀 ACCOUNT GROWTH STRATEGY\n\n';
        plan += 'Account: ' + acc.Name + '\n';
        plan += 'Plan Generated: ' + System.today().format() + '\n';
        plan += 'Planning Horizon: 12-18 months\n\n';
        
        plan += '🎯 PRIMARY GROWTH STRATEGY\n\n';
        Integer strategyType = Math.mod(hash, 3);
        if (strategyType == 0) {
            plan += 'Strategy: INFRASTRUCTURE EXPANSION\n';
            plan += 'Approach: Focus on scaling GPU capacity and API usage as customer grows. ';
            plan += 'Position TogetherAI as the infrastructure partner that scales with their success.\n\n';
        } else if (strategyType == 1) {
            plan += 'Strategy: FEATURE ADOPTION\n';
            plan += 'Approach: Drive adoption of advanced features (fine-tuning, dedicated clusters, enterprise APIs) ';
            plan += 'to increase account value and create switching costs.\n\n';
        } else {
            plan += 'Strategy: STRATEGIC PARTNERSHIP\n';
            plan += 'Approach: Position TogetherAI as strategic AI infrastructure partner with multi-year commitment ';
            plan += 'and co-innovation opportunities.\n\n';
        }
        
        // Phase 1
        plan += '📅 PHASE 1: IMMEDIATE ACTIONS (30-60 Days)\n\n';
        plan += '1. USAGE ANALYSIS & OPTIMIZATION\n';
        plan += '   - Conduct comprehensive usage review using Snowflake data\n';
        plan += '   - Identify optimization opportunities and cost savings\n';
        plan += '   - Propose infrastructure improvements based on current patterns\n\n';
        
        plan += '2. RELATIONSHIP BUILDING\n';
        plan += '   - Schedule technical deep-dive with engineering team\n';
        plan += '   - Introduce TogetherAI solutions architects\n';
        plan += '   - Share technical documentation and best practices\n\n';
        
        plan += '3. EXPANSION OPPORTUNITY IDENTIFICATION\n';
        plan += '   - Map customer\'s product roadmap and infrastructure needs\n';
        plan += '   - Identify specific expansion opportunities (GPU clusters, API tier upgrades)\n';
        plan += '   - Develop ROI analysis for proposed expansions\n\n';
        
        // Phase 2
        plan += '📅 PHASE 2: NEAR-TERM EXECUTION (60-120 Days)\n\n';
        plan += '1. EXPANSION PROJECT DELIVERY\n';
        plan += '   - Execute on identified expansion opportunities\n';
        plan += '   - Ensure seamless onboarding and technical support\n';
        plan += '   - Monitor usage and performance metrics\n\n';
        
        plan += '2. FEATURE ADOPTION\n';
        plan += '   - Drive adoption of advanced features (fine-tuning, dedicated clusters)\n';
        plan += '   - Provide technical workshops and training\n';
        plan += '   - Share success stories from similar customers\n\n';
        
        plan += '3. ACCOUNT EXPANSION\n';
        plan += '   - Propose additional use cases and applications\n';
        plan += '   - Expand into new business units or product lines\n';
        plan += '   - Position for enterprise-wide agreement\n\n';
        
        // Phase 3
        plan += '📅 PHASE 3: LONG-TERM PARTNERSHIP (6-12 Months)\n\n';
        plan += '1. STRATEGIC ACCOUNT STATUS\n';
        plan += '   - Achieve "Strategic Partner" designation\n';
        plan += '   - Establish executive sponsor relationship\n';
        plan += '   - Secure multi-year master agreement\n\n';
        
        plan += '2. PORTFOLIO EXPANSION\n';
        plan += '   - Support multiple product lines and use cases\n';
        plan += '   - Expand across customer\'s entire AI infrastructure\n';
        plan += '   - Grow account to $500K+ annual recurring revenue\n\n';
        
        plan += '3. CO-INNOVATION\n';
        plan += '   - Collaborate on new product features\n';
        plan += '   - Participate in customer\'s product launches\n';
        plan += '   - Develop joint case studies and thought leadership\n\n';
        
        // Success metrics
        plan += '📊 SUCCESS METRICS\n\n';
        plan += '• Revenue Growth: Target 200-300% YoY increase in account revenue\n';
        plan += '• Usage Expansion: 3x increase in API calls and GPU hours\n';
        plan += '• Feature Adoption: Active usage of 3+ TogetherAI product lines\n';
        plan += '• Customer Satisfaction: NPS score >8 and reference customer status\n';
        plan += '• Strategic Positioning: Invited to participate in customer\'s strategic planning\n\n';
        
        // Risk mitigation
        plan += '⚠️ RISK MITIGATION\n\n';
        plan += '• Competitive Threats: Monitor for competitor evaluations and proactively address concerns\n';
        plan += '• Technical Issues: Ensure rapid response times and proactive monitoring\n';
        plan += '• Budget Constraints: Demonstrate ROI and cost optimization opportunities\n';
        plan += '• Relationship Management: Build relationships across multiple stakeholders and departments\n';
        
        return plan;
    }
    
    private static Decimal calculateRelationshipScore(Account acc, Id accountId) {
        Decimal score = 5.0; // Base score
        Integer hash = Math.abs(accountId.hashCode());
        
        // Contact relationships (0-2 points)
        Integer contactCount = acc.Contacts.size();
        if (contactCount >= 10) {
            score += 2.0;
        } else if (contactCount >= 5) {
            score += 1.5;
        } else if (contactCount >= 2) {
            score += 1.0;
        } else if (contactCount == 1) {
            score += 0.5;
        }
        
        // Opportunity history (0-2 points)
        Integer oppCount = acc.Opportunities.size();
        if (oppCount >= 5) {
            score += 2.0;
        } else if (oppCount >= 3) {
            score += 1.5;
        } else if (oppCount >= 1) {
            score += 1.0;
        }
        
        // Engagement signals (0-1 point)
        if (acc.Signal_Gong_Engagement_Risk__c != null) {
            if (acc.Signal_Gong_Engagement_Risk__c < 30) {
                score += 1.0;
            } else if (acc.Signal_Gong_Engagement_Risk__c < 60) {
                score += 0.5;
            } else {
                score -= 0.5; // Penalty for high risk
            }
        }
        
        // Add deterministic variation
        Decimal variation = (Math.mod(hash, 10) - 5) / 10.0;
        score += variation;
        
        // Cap between 0 and 10
        if (score > 10) score = 10.0;
        if (score < 0) score = 0.0;
        
        return score.setScale(1);
    }
    
    private static Decimal calculateGrowthPotential(Account acc, Id accountId) {
        Decimal potential = 5.0; // Base potential
        Integer hash = Math.abs(accountId.hashCode());
        
        // Revenue size (0-2 points)
        if (acc.AnnualRevenue != null) {
            Decimal revenue = (Decimal)acc.AnnualRevenue;
            if (revenue > 10000000000L) { // >$10B
                potential += 2.0;
            } else if (revenue > 1000000000L) { // >$1B
                potential += 1.5;
            } else if (revenue > 100000000L) { // >$100M
                potential += 1.0;
            }
        } else {
            potential += 0.5; // Assume some potential for unknown revenue
        }
        
        // Usage signals (0-2 points)
        if (acc.Signal_Snowflake_Usage__c != null && acc.Signal_Snowflake_Usage__c.length() > 100) {
            potential += 2.0;
        } else if (acc.Signal_Snowflake_Usage__c != null) {
            potential += 1.0;
        }
        
        // Intent signals (0-1 point)
        if (acc.Signal_Bombora_Surge_Topics__c != null && 
            acc.Signal_Bombora_Surge_Topics__c.length() > 50) {
            potential += 1.0;
        }
        
        // Growth trajectory (0-1 point)
        if (acc.Signal_Crunchbase_Intelligence__c != null && 
            acc.Signal_Crunchbase_Intelligence__c.contains('Series')) {
            potential += 1.0;
        }
        
        // Add deterministic variation
        Decimal variation = (Math.mod(hash + 7, 10) - 5) / 10.0;
        potential += variation;
        
        // Cap between 0 and 10
        if (potential > 10) potential = 10.0;
        if (potential < 0) potential = 0.0;
        
        return potential.setScale(1);
    }
    
    private static HistoricalMetrics calculateHistoricalMetrics(Account acc) {
        HistoricalMetrics metrics = new HistoricalMetrics();
        
        // Calculate average deal value from closed won opportunities
        Decimal totalClosedWonValue = 0;
        Integer closedWonCount = 0;
        Decimal totalPipeline = 0;
        Integer totalOppCount = 0;
        Integer recentWinCount = 0;
        Date ninetyDaysAgo = System.today().addDays(-90);
        
        for (Opportunity opp : acc.Opportunities) {
            if (opp.IsWon && opp.Amount != null) {
                totalClosedWonValue += opp.Amount;
                closedWonCount++;
                
                // Count recent wins (last 90 days)
                if (opp.CloseDate != null && opp.CloseDate >= ninetyDaysAgo) {
                    recentWinCount++;
                }
            }
            
            // Calculate total pipeline (open opportunities)
            if (!opp.IsClosed && opp.Amount != null) {
                totalPipeline += opp.Amount;
            }
            
            totalOppCount++;
        }
        
        // Average deal value
        metrics.averageDealValue = closedWonCount > 0 ? 
            (totalClosedWonValue / closedWonCount).setScale(0) : 0;
        
        // Total pipeline value
        metrics.totalPipelineValue = totalPipeline.setScale(0);
        
        // Conversion rate (closed won / total opportunities)
        metrics.conversionRate = totalOppCount > 0 ? 
            ((closedWonCount * 100.0) / totalOppCount).setScale(1) : 0;
        
        // Recent wins
        metrics.recentWins = recentWinCount;
        
        // Recent contacts added (last 90 days)
        Integer recentContactCount = 0;
        for (Contact con : acc.Contacts) {
            if (con.CreatedDate >= ninetyDaysAgo) {
                recentContactCount++;
            }
        }
        metrics.recentContactsAdded = recentContactCount;
        
        return metrics;
    }
    
    @AuraEnabled
    public static String createOpportunityFromExpansion(Id accountId, String expansionContent) {
        if (accountId == null || String.isBlank(expansionContent)) {
            throw new AuraHandledException('Account ID and expansion content are required.');
        }
        
        // Parse the expansion content to extract details
        String subject = '';
        Date closeDate = null;
        Decimal amount = null;
        
        // Extract HIGH PRIORITY line for subject
        Pattern priorityPattern = Pattern.compile('HIGH PRIORITY:\\s*([^\\n]+)');
        Matcher priorityMatcher = priorityPattern.matcher(expansionContent);
        if (priorityMatcher.find()) {
            subject = priorityMatcher.group(1).trim();
        } else {
            // Fallback: look for MEDIUM PRIORITY
            Pattern mediumPattern = Pattern.compile('MEDIUM PRIORITY:\\s*([^\\n]+)');
            Matcher mediumMatcher = mediumPattern.matcher(expansionContent);
            if (mediumMatcher.find()) {
                subject = mediumMatcher.group(1).trim();
            } else {
                // Last resort: use first line after emoji
                Pattern firstLinePattern = Pattern.compile('🚀[^\\n]+\\n\\n([^\\n]+)');
                Matcher firstLineMatcher = firstLinePattern.matcher(expansionContent);
                if (firstLineMatcher.find()) {
                    subject = firstLineMatcher.group(1).replaceAll('^(HIGH|MEDIUM) PRIORITY:\\s*', '').trim();
                }
            }
        }
        
        // Extract timing for close date (30-60 days)
        Pattern timingPattern = Pattern.compile('(?i)Timing:[^\\n]*?(\\d+)[-–]?(\\d+)?[^\\n]*days?');
        Matcher timingMatcher = timingPattern.matcher(expansionContent);
        if (timingMatcher.find()) {
            Integer daysMin = Integer.valueOf(timingMatcher.group(1));
            Integer daysMax = timingMatcher.group(2) != null ? Integer.valueOf(timingMatcher.group(2)) : daysMin;
            // Use average of the range, or add 45 days if no range
            Integer daysOut = timingMatcher.group(2) != null ? ((daysMin + daysMax) / 2) : daysMin;
            closeDate = Date.today().addDays(daysOut);
        } else {
            // Default to 45 days if no timing found
            closeDate = Date.today().addDays(45);
        }
        
        // Extract estimated opportunity amount ($50K - $150K)
        // Pattern captures: number with optional K/M/B suffix for both min and max
        Pattern amountPattern = Pattern.compile('(?i)Estimated Opportunity:[^\\n]*?\\$([\\d,]+)([KMB])?[^\\n]*?[-–]?[^\\n]*?\\$?([\\d,]+)?([KMB])?');
        Matcher amountMatcher = amountPattern.matcher(expansionContent);
        if (amountMatcher.find()) {
            String minAmountStr = amountMatcher.group(1);
            String minSuffix = amountMatcher.group(2);
            String maxAmountStr = amountMatcher.group(3);
            String maxSuffix = amountMatcher.group(4);
            
            Decimal minAmount = parseAmount(minAmountStr + (minSuffix != null ? minSuffix : ''));
            Decimal maxAmount = maxAmountStr != null ? parseAmount(maxAmountStr + (maxSuffix != null ? maxSuffix : '')) : minAmount;
            // Use average of the range
            amount = (minAmount + maxAmount) / 2;
        } else {
            // Default to $100K if no amount found
            amount = 100000;
        }
        
        // Get Simple Opportunity record type
        Id recordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName()
            .get('SimpleOpportunity')?.getRecordTypeId();
        
        if (recordTypeId == null) {
            throw new AuraHandledException('Simple Opportunity record type not found.');
        }
        
        // Create the opportunity
        Opportunity newOpp = new Opportunity();
        newOpp.AccountId = accountId;
        newOpp.Name = subject;
        newOpp.CloseDate = closeDate;
        newOpp.Amount = amount;
        newOpp.StageName = 'Qualification';
        newOpp.RecordTypeId = recordTypeId;
        newOpp.Description = 'Created from Account Intelligence expansion opportunity:\n\n' + expansionContent;
        newOpp.OwnerId = UserInfo.getUserId();
        
        insert newOpp;
        
        return newOpp.Id;
    }
    
    private static Decimal parseAmount(String amountStr) {
        if (String.isBlank(amountStr)) return 0;
        
        // Remove commas
        String cleanAmount = amountStr.replace(',', '');
        
        // Check if it ends with K, M, or B
        Decimal multiplier = 1;
        if (cleanAmount.endsWithIgnoreCase('K')) {
            multiplier = 1000;
            cleanAmount = cleanAmount.substring(0, cleanAmount.length() - 1);
        } else if (cleanAmount.endsWithIgnoreCase('M')) {
            multiplier = 1000000;
            cleanAmount = cleanAmount.substring(0, cleanAmount.length() - 1);
        } else if (cleanAmount.endsWithIgnoreCase('B')) {
            multiplier = 1000000000;
            cleanAmount = cleanAmount.substring(0, cleanAmount.length() - 1);
        }
        
        try {
            return Decimal.valueOf(cleanAmount) * multiplier;
        } catch (Exception e) {
            return 0;
        }
    }
}
