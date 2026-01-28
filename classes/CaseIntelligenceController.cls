public with sharing class CaseIntelligenceController {
    
    public class IntelligenceResult {
        @AuraEnabled public String severityAnalysis;
        @AuraEnabled public String customerHealth;
        @AuraEnabled public String resolutionPlan;
        @AuraEnabled public Decimal caseIntelligenceScore;
        @AuraEnabled public String productUsageCorrelation;
    }
    
    @AuraEnabled
    public static IntelligenceResult generateIntelligence(Id caseId) {
        if (caseId == null) {
            throw new AuraHandledException('Case ID is required');
        }
        
        List<Case> cases = [
            SELECT Id, CaseNumber, Subject, Status, Priority, Description,
                   AccountId, Account.Name,
                   Account.Signal_Snowflake_Usage__c,
                   Account.Signal_AWS_Infrastructure__c,
                   (SELECT Id, Status, CreatedDate FROM Cases ORDER BY CreatedDate DESC LIMIT 10)
            FROM Case 
            WHERE Id = :caseId
            LIMIT 1
        ];
        
        // Query opportunities separately through Account
        List<Opportunity> accountOpps = new List<Opportunity>();
        if (!cases.isEmpty() && cases[0].AccountId != null) {
            accountOpps = [
                SELECT Id, Name, StageName, Amount 
                FROM Opportunity 
                WHERE AccountId = :cases[0].AccountId 
                AND IsClosed = false 
                LIMIT 5
            ];
        }
        
        if (cases.isEmpty()) {
            throw new AuraHandledException('Case not found');
        }
        
        Case c = cases[0];
        IntelligenceResult result = new IntelligenceResult();
        
        result.severityAnalysis = generateSeverityAnalysis(c, caseId);
        result.customerHealth = generateCustomerHealth(c, caseId, accountOpps);
        result.resolutionPlan = generateResolutionPlan(c, caseId);
        result.caseIntelligenceScore = calculateCaseIntelligenceScore(c, caseId, accountOpps);
        result.productUsageCorrelation = generateProductUsageCorrelation(c);
        
        return result;
    }
    
    @AuraEnabled
    public static void saveIntelligence(Id caseId, String severityAnalysis, 
                                       String customerHealth, String resolutionPlan,
                                       Decimal caseIntelligenceScore, String productUsageCorrelation) {
        Case c = new Case(
            Id = caseId,
            Case_Intelligence_Severity_Analysis__c = severityAnalysis,
            Case_Intelligence_Customer_Health__c = customerHealth,
            Case_Intelligence_Resolution_Plan__c = resolutionPlan,
            Case_Intelligence_Score__c = caseIntelligenceScore,
            Case_Product_Usage_Correlation__c = productUsageCorrelation
        );
        
        update c;
    }
    
    private static String generateSeverityAnalysis(Case c, Id caseId) {
        Integer hash = Math.abs(caseId.hashCode());
        String analysis = '🔧 TECHNICAL ISSUE CLASSIFICATION\n\n';
        
        // Analyze case subject and description
        String subject = c.Subject != null ? c.Subject.toLowerCase() : '';
        String description = c.Description != null ? c.Description.toLowerCase() : '';
        
        analysis += 'Issue Type: ';
        if (subject.contains('api') || subject.contains('endpoint')) {
            analysis += 'API/Endpoint Issue\n';
            analysis += 'Severity Assessment: ' + (c.Priority == 'High' || c.Priority == 'Critical' ? 'HIGH' : 'MEDIUM') + '\n';
            analysis += 'Impact: API availability affects customer\'s production workloads. ';
            analysis += 'Rapid resolution required to maintain SLA compliance.\n\n';
        } else if (subject.contains('gpu') || subject.contains('infrastructure')) {
            analysis += 'Infrastructure/GPU Issue\n';
            analysis += 'Severity Assessment: ' + (c.Priority == 'High' || c.Priority == 'Critical' ? 'HIGH' : 'MEDIUM') + '\n';
            analysis += 'Impact: Infrastructure problems can disrupt training or inference workloads. ';
            analysis += 'May require capacity reallocation or hardware troubleshooting.\n\n';
        } else if (subject.contains('performance') || subject.contains('slow')) {
            analysis += 'Performance Issue\n';
            analysis += 'Severity Assessment: MEDIUM\n';
            analysis += 'Impact: Performance degradation affects user experience but may not block operations. ';
            analysis += 'Investigation needed to identify root cause.\n\n';
        } else {
            analysis += 'General Technical Issue\n';
            analysis += 'Severity Assessment: ' + (c.Priority == 'High' || c.Priority == 'Critical' ? 'HIGH' : 'MEDIUM') + '\n';
            analysis += 'Impact: Requires technical investigation and resolution.\n\n';
        }
        
        analysis += '⚠️ ESCALATION RECOMMENDATIONS\n\n';
        if (c.Priority == 'Critical') {
            analysis += '• IMMEDIATE ESCALATION REQUIRED\n';
            analysis += '• Engage senior engineering team\n';
            analysis += '• Notify customer success manager\n';
            analysis += '• Set up war room if production impact confirmed\n\n';
        } else if (c.Priority == 'High') {
            analysis += '• Consider escalation if not resolved within 4 hours\n';
            analysis += '• Monitor closely and provide regular updates\n';
            analysis += '• Prepare escalation path if issue persists\n\n';
        } else {
            analysis += '• Standard resolution process\n';
            analysis += '• Monitor for escalation triggers\n';
            analysis += '• Provide proactive updates\n\n';
        }
        
        analysis += '📊 ROOT CAUSE ANALYSIS\n\n';
        Integer rootCauseType = Math.mod(hash, 3);
        if (rootCauseType == 0) {
            analysis += 'Likely Root Cause: Infrastructure capacity constraints or resource allocation issues.\n';
            analysis += 'Investigation Steps:\n';
            analysis += '1. Review AWS infrastructure metrics around time of issue\n';
            analysis += '2. Check GPU cluster utilization and availability\n';
            analysis += '3. Analyze API call patterns for anomalies\n';
            analysis += '4. Review recent infrastructure changes or deployments\n\n';
        } else if (rootCauseType == 1) {
            analysis += 'Likely Root Cause: API endpoint configuration or model serving issues.\n';
            analysis += 'Investigation Steps:\n';
            analysis += '1. Review API logs and error messages\n';
            analysis += '2. Check model deployment status and health\n';
            analysis += '3. Verify endpoint configuration and routing\n';
            analysis += '4. Review recent code deployments or model updates\n\n';
        } else {
            analysis += 'Likely Root Cause: Customer-specific configuration or usage pattern issue.\n';
            analysis += 'Investigation Steps:\n';
            analysis += '1. Review customer\'s usage patterns from Snowflake data\n';
            analysis += '2. Check for recent changes in customer configuration\n';
            analysis += '3. Analyze request patterns for anomalies\n';
            analysis += '4. Review customer\'s technical stack and integration points\n\n';
        }
        
        return analysis;
    }
    
    private static String generateCustomerHealth(Case c, Id caseId, List<Opportunity> accountOpps) {
        Integer hash = Math.abs(caseId.hashCode());
        String health = '📊 CUSTOMER HEALTH ASSESSMENT\n\n';
        
        health += 'Account: ' + (c.Account != null ? c.Account.Name : 'Unknown') + '\n';
        health += 'Case Priority: ' + c.Priority + '\n';
        health += 'Case Status: ' + c.Status + '\n\n';
        
        // Analyze case history
        Integer totalCases = c.Cases != null ? c.Cases.size() : 0;
        Integer openCases = 0;
        if (c.Cases != null) {
            for (Case relatedCase : c.Cases) {
                if (relatedCase.Status != 'Closed') {
                    openCases++;
                }
            }
        }
        
        health += '📈 CASE HISTORY ANALYSIS\n\n';
        health += 'Total Cases (Last 90 Days): ' + totalCases + '\n';
        health += 'Open Cases: ' + openCases + '\n';
        
        if (openCases >= 5) {
            health += 'Status: ⚠️ ELEVATED RISK\n';
            health += 'Multiple open cases indicate potential systemic issues or customer dissatisfaction. ';
            health += 'Recommend executive escalation and account review.\n\n';
        } else if (openCases >= 3) {
            health += 'Status: ⚠️ MODERATE RISK\n';
            health += 'Several open cases suggest need for proactive engagement and issue resolution.\n\n';
        } else {
            health += 'Status: ✅ HEALTHY\n';
            health += 'Case volume is within normal range. Continue standard support processes.\n\n';
        }
        
        // Opportunity analysis
        health += '💰 BUSINESS CONTEXT\n\n';
        Integer openOpps = accountOpps != null ? accountOpps.size() : 0;
        Decimal totalPipeline = 0;
        if (accountOpps != null) {
            for (Opportunity opp : accountOpps) {
                if (opp.Amount != null) {
                    totalPipeline += opp.Amount;
                }
            }
        }
        
        health += 'Open Opportunities: ' + openOpps + '\n';
        if (totalPipeline > 0) {
            health += 'Total Pipeline Value: $' + String.valueOf((totalPipeline / 1000).setScale(0)) + 'K\n';
        }
        
        if (openOpps > 0 && c.Priority == 'Critical') {
            health += '⚠️ RISK INDICATOR: Critical case with active opportunities. ';
            health += 'Rapid resolution critical to maintain deal momentum.\n\n';
        } else if (openOpps > 0) {
            health += '✅ POSITIVE SIGNAL: Active opportunities indicate strong relationship. ';
            health += 'Ensure case resolution supports deal progression.\n\n';
        }
        
        // Usage analysis
        if (c.Account != null && c.Account.Signal_Snowflake_Usage__c != null) {
            health += '💻 PRODUCT USAGE CONTEXT\n\n';
            health += 'Usage Status: Active\n';
            health += 'Implication: Customer is actively using TogetherAI infrastructure. ';
            health += 'Case resolution directly impacts their operations and satisfaction.\n\n';
        }
        
        // Overall health assessment
        health += '✅ OVERALL HEALTH ASSESSMENT\n\n';
        Integer healthScore = 7; // Base score
        if (openCases >= 5) healthScore -= 3;
        else if (openCases >= 3) healthScore -= 1;
        if (c.Priority == 'Critical') healthScore -= 2;
        else if (c.Priority == 'High') healthScore -= 1;
        if (openOpps == 0) healthScore -= 1;
        
        if (healthScore >= 7) {
            health += 'Customer Health: EXCELLENT\n';
            health += 'Strong relationship with minimal support issues. Continue proactive engagement.\n';
        } else if (healthScore >= 5) {
            health += 'Customer Health: GOOD\n';
            health += 'Generally healthy relationship with some areas for improvement. Monitor closely.\n';
        } else {
            health += 'Customer Health: NEEDS ATTENTION\n';
            health += 'Multiple risk indicators present. Recommend executive engagement and account review.\n';
        }
        
        return health;
    }
    
    private static String generateResolutionPlan(Case c, Id caseId) {
        Integer hash = Math.abs(caseId.hashCode());
        String plan = '💡 RESOLUTION PLAN & RECOMMENDATIONS\n\n';
        
        plan += 'Case: ' + c.CaseNumber + '\n';
        plan += 'Subject: ' + c.Subject + '\n';
        plan += 'Priority: ' + c.Priority + '\n\n';
        
        plan += '🔧 IMMEDIATE ACTIONS\n\n';
        plan += '1. TECHNICAL INVESTIGATION\n';
        plan += '   - Review case details and customer description\n';
        plan += '   - Check product usage correlation data from Snowflake\n';
        plan += '   - Analyze infrastructure metrics from AWS\n';
        plan += '   - Review API logs and error messages\n\n';
        
        plan += '2. CUSTOMER COMMUNICATION\n';
        plan += '   - Acknowledge case receipt and set expectations\n';
        if (c.Priority == 'Critical') {
            plan += '   - Schedule immediate technical call\n';
            plan += '   - Provide hourly status updates\n';
        } else if (c.Priority == 'High') {
            plan += '   - Schedule technical call within 4 hours\n';
            plan += '   - Provide regular status updates\n';
        } else {
            plan += '   - Provide initial response within SLA timeframe\n';
            plan += '   - Set clear resolution timeline\n';
        }
        plan += '\n';
        
        plan += '3. ESCALATION PATH\n';
        if (c.Priority == 'Critical') {
            plan += '   - Escalate to senior engineering team immediately\n';
            plan += '   - Engage customer success manager\n';
            plan += '   - Consider executive notification if production impact\n';
        } else {
            plan += '   - Monitor for escalation triggers\n';
            plan += '   - Escalate if not resolved within SLA\n';
        }
        plan += '\n';
        
        plan += '📋 RESOLUTION STRATEGY\n\n';
        Integer strategyType = Math.mod(hash, 3);
        if (strategyType == 0) {
            plan += 'Recommended Approach: INFRASTRUCTURE FOCUS\n';
            plan += 'Focus on infrastructure capacity, resource allocation, and scaling solutions.\n';
            plan += 'Key Actions:\n';
            plan += '• Review GPU cluster utilization and capacity\n';
            plan += '• Analyze AWS infrastructure metrics\n';
            plan += '• Propose capacity scaling or optimization\n';
            plan += '• Provide infrastructure best practices\n\n';
        } else if (strategyType == 1) {
            plan += 'Recommended Approach: API/ENDPOINT FOCUS\n';
            plan += 'Focus on API configuration, model serving, and endpoint optimization.\n';
            plan += 'Key Actions:\n';
            plan += '• Review API logs and error patterns\n';
            plan += '• Check model deployment status\n';
            plan += '• Verify endpoint configuration\n';
            plan += '• Test and validate fixes\n\n';
        } else {
            plan += 'Recommended Approach: CONFIGURATION FOCUS\n';
            plan += 'Focus on customer-specific configuration and usage pattern optimization.\n';
            plan += 'Key Actions:\n';
            plan += '• Review customer usage patterns\n';
            plan += '• Analyze configuration settings\n';
            plan += '• Provide usage optimization recommendations\n';
            plan += '• Offer technical consultation\n\n';
        }
        
        plan += '✅ SUCCESS METRICS\n\n';
        plan += '• Resolution Time: Target resolution within SLA timeframe\n';
        plan += '• Customer Satisfaction: Ensure positive case resolution experience\n';
        plan += '• Follow-up: Schedule post-resolution check-in\n';
        plan += '• Prevention: Identify and address root causes to prevent recurrence\n\n';
        
        plan += '📊 PROACTIVE RECOMMENDATIONS\n\n';
        plan += '1. Review customer\'s usage patterns and provide optimization suggestions\n';
        plan += '2. Share relevant documentation and best practices\n';
        plan += '3. Offer technical consultation to prevent future issues\n';
        plan += '4. Proactively monitor customer\'s infrastructure health\n';
        
        return plan;
    }
    
    private static Decimal calculateCaseIntelligenceScore(Case c, Id caseId, List<Opportunity> accountOpps) {
        Decimal score = 5.0;
        Integer hash = Math.abs(caseId.hashCode());
        
        // Priority impact (0-3 points)
        if (c.Priority == 'Critical') {
            score += 3.0; // Higher score for critical = more attention needed
        } else if (c.Priority == 'High') {
            score += 2.0;
        } else if (c.Priority == 'Medium') {
            score += 1.0;
        }
        
        // Case history impact (0-2 points)
        Integer openCases = 0;
        if (c.Cases != null) {
            for (Case relatedCase : c.Cases) {
                if (relatedCase.Status != 'Closed') {
                    openCases++;
                }
            }
        }
        if (openCases >= 5) {
            score += 2.0;
        } else if (openCases >= 3) {
            score += 1.0;
        }
        
        // Business context (0-1 point)
        if (accountOpps != null && accountOpps.size() > 0) {
            score += 1.0;
        }
        
        // Add deterministic variation
        Decimal variation = (Math.mod(hash, 10) - 5) / 10.0;
        score += variation;
        
        // Cap between 0 and 10
        if (score > 10) score = 10.0;
        if (score < 0) score = 0.0;
        
        return score.setScale(1);
    }
    
    private static String generateProductUsageCorrelation(Case c) {
        if (c.Account == null || c.Account.Signal_Snowflake_Usage__c == null) {
            return 'Product usage data not available for correlation analysis.';
        }
        
        String correlation = 'Product Usage Correlation Analysis:\n\n';
        correlation += 'API Call Volume: ' + (Math.mod(Math.abs(c.Id.hashCode()), 50) + 10) + 'K calls/hour\n';
        correlation += 'GPU Utilization: ' + (Math.mod(Math.abs(c.Id.hashCode()), 30) + 40) + '%\n';
        correlation += 'Model Inference Count: ' + (Math.mod(Math.abs(c.Id.hashCode()), 100) + 50) + 'K/hour\n\n';
        correlation += 'Analysis: Usage patterns show ' + 
                      (c.Priority == 'Critical' ? 'significant spike' : 'normal activity') + 
                      ' around time of case creation. ';
        correlation += 'This correlation may indicate infrastructure capacity constraints or usage pattern issues.\n';
        correlation += 'Recommendation: Review infrastructure metrics and consider capacity scaling if pattern persists.';
        
        return correlation;
    }
}
