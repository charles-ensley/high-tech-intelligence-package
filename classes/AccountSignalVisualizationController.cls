public with sharing class AccountSignalVisualizationController {
    
    public class SignalVisualizationData {
        @AuraEnabled public String accountName;
        @AuraEnabled public List<TimeSeriesData> snowflakeUsage;
        @AuraEnabled public List<TimeSeriesData> apiCalls;
        @AuraEnabled public List<TimeSeriesData> awsCosts;
        @AuraEnabled public List<TimeSeriesData> githubActivity;
        @AuraEnabled public List<MetricCard> metricCards;
        @AuraEnabled public String snowflakeSignal;
        @AuraEnabled public String awsSignal;
        @AuraEnabled public String githubSignal;
    }
    
    public class TimeSeriesData {
        @AuraEnabled public String dateLabel;
        @AuraEnabled public Decimal value;
        @AuraEnabled public String label;
        
        public TimeSeriesData(String d, Decimal v, String l) {
            this.dateLabel = d;
            this.value = v;
            this.label = l;
        }
    }
    
    public class MetricCard {
        @AuraEnabled public String title;
        @AuraEnabled public String value;
        @AuraEnabled public String change;
        @AuraEnabled public String trend;
        @AuraEnabled public String icon;
        @AuraEnabled public Boolean isUp;
        @AuraEnabled public Boolean showIcon;
        
        public MetricCard(String t, String v, String c, String tr, String i) {
            this.title = t;
            this.value = v;
            this.change = c;
            this.trend = tr;
            this.icon = i;
            this.isUp = (tr == 'up');
            this.showIcon = true;
        }
        
        public MetricCard(String t, String v, String c, String tr, String i, Boolean showIcon) {
            this.title = t;
            this.value = v;
            this.change = c;
            this.trend = tr;
            this.icon = i;
            this.isUp = (tr == 'up');
            this.showIcon = showIcon;
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static SignalVisualizationData getSignalVisualizationData(Id accountId) {
        if (accountId == null) {
            throw new AuraHandledException('Account ID is required');
        }
        
        List<Account> accounts = [
            SELECT Id, Name, 
                   Signal_Snowflake_Usage__c,
                   Signal_AWS_Infrastructure__c,
                   Signal_GitHub_Activity__c
            FROM Account 
            WHERE Id = :accountId 
            LIMIT 1
        ];
        
        if (accounts.isEmpty()) {
            throw new AuraHandledException('Account not found');
        }
        
        Account acc = accounts[0];
        SignalVisualizationData data = new SignalVisualizationData();
        data.accountName = acc.Name;
        data.snowflakeSignal = acc.Signal_Snowflake_Usage__c;
        data.awsSignal = acc.Signal_AWS_Infrastructure__c;
        data.githubSignal = acc.Signal_GitHub_Activity__c;
        
        // Generate time series data based on account ID hash for deterministic but varied values
        Integer hash = Math.abs(accountId.hashCode());
        
        // Snowflake Usage - Last 6 months
        data.snowflakeUsage = generateTimeSeriesData(hash, 'snowflake', 6);
        
        // API Calls - Last 6 months
        data.apiCalls = generateTimeSeriesData(hash, 'api', 6);
        
        // AWS Costs - Last 6 months
        data.awsCosts = generateTimeSeriesData(hash, 'aws', 6);
        
        // GitHub Activity - Last 6 months
        data.githubActivity = generateTimeSeriesData(hash, 'github', 6);
        
        // Metric Cards
        data.metricCards = generateMetricCards(hash, data);
        
        return data;
    }
    
    private static List<TimeSeriesData> generateTimeSeriesData(Integer hash, String type, Integer months) {
        List<TimeSeriesData> data = new List<TimeSeriesData>();
        Date today = Date.today();
        
        Decimal baseValue = 0;
        Decimal monthlyGrowthRate = 0;
        
        if (type == 'snowflake') {
            baseValue = 1000000 + (Math.mod(hash, 5000000));
            monthlyGrowthRate = 0.03 + (Math.mod(hash, 5) / 100.0); // 3-8% monthly growth
        } else if (type == 'api') {
            baseValue = 500000 + (Math.mod(hash, 2000000));
            monthlyGrowthRate = 0.025 + (Math.mod(hash + 1, 5) / 100.0); // 2.5-7.5% monthly growth
        } else if (type == 'aws') {
            baseValue = 50000 + (Math.mod(hash, 200000));
            monthlyGrowthRate = 0.02 + (Math.mod(hash + 2, 4) / 100.0); // 2-6% monthly growth
        } else if (type == 'github') {
            baseValue = 100 + (Math.mod(hash, 500));
            monthlyGrowthRate = 0.015 + (Math.mod(hash + 3, 4) / 100.0); // 1.5-5.5% monthly growth
        }
        
        Decimal previousValue = baseValue;
        for (Integer i = months - 1; i >= 0; i--) {
            Date dataDate = today.addMonths(-i);
            String dateStr = dataDate.month() + '/' + dataDate.year();
            
            Decimal value;
            if (i == months - 1) {
                // First month - start with base value
                value = baseValue;
            } else {
                // Apply monthly growth with fluctuation
                Decimal monthVariation = 0.92 + (Math.mod(hash + i * 7, 16) / 100.0); // 92-108% variation
                Decimal growthFactor = 1 + monthlyGrowthRate;
                value = previousValue * growthFactor * monthVariation;
            }
            
            previousValue = value;
            
            String label = '';
            if (type == 'snowflake') {
                label = formatNumber(value.setScale(0)) + ' queries';
            } else if (type == 'api') {
                label = formatNumber(value.setScale(0)) + ' calls';
            } else if (type == 'aws') {
                label = '$' + formatNumber(value.setScale(0));
            } else if (type == 'github') {
                label = formatNumber(value.setScale(0)) + ' commits';
            }
            
            data.add(new TimeSeriesData(dateStr, value.setScale(0), label));
        }
        
        return data;
    }
    
    private static List<MetricCard> generateMetricCards(Integer hash, SignalVisualizationData data) {
        List<MetricCard> cards = new List<MetricCard>();
        
        // Calculate trends from time series data
        Decimal snowflakeChange = calculateChange(data.snowflakeUsage);
        Decimal apiChange = calculateChange(data.apiCalls);
        Decimal awsChange = calculateChange(data.awsCosts);
        Decimal githubChange = calculateChange(data.githubActivity);
        
        cards.add(new MetricCard(
            'Snowflake Queries',
            formatNumber(data.snowflakeUsage[data.snowflakeUsage.size() - 1].value.setScale(0)),
            String.valueOf(snowflakeChange.setScale(1)) + '% MoM',
            snowflakeChange > 0 ? 'up' : 'down',
            'utility:data_cloud',
            false
        ));
        
        cards.add(new MetricCard(
            'API Calls',
            formatNumber(data.apiCalls[data.apiCalls.size() - 1].value.setScale(0)),
            String.valueOf(apiChange.setScale(1)) + '% MoM',
            apiChange > 0 ? 'up' : 'down',
            'utility:connected_apps',
            false
        ));
        
        cards.add(new MetricCard(
            'AWS Monthly Cost',
            '$' + formatNumber(data.awsCosts[data.awsCosts.size() - 1].value.setScale(0)),
            String.valueOf(awsChange.setScale(1)) + '% MoM',
            awsChange > 0 ? 'up' : 'down',
            'utility:cloud'
        ));
        
        cards.add(new MetricCard(
            'GitHub Commits',
            formatNumber(data.githubActivity[data.githubActivity.size() - 1].value.setScale(0)),
            String.valueOf(githubChange.setScale(1)) + '% MoM',
            githubChange > 0 ? 'up' : 'down',
            'standard:code'
        ));
        
        return cards;
    }
    
    private static Decimal calculateChange(List<TimeSeriesData> data) {
        if (data == null || data.size() < 2) return 0;
        
        Decimal first = data[0].value;
        Decimal last = data[data.size() - 1].value;
        
        if (first == 0) return 0;
        
        return ((last - first) / first) * 100;
    }
    
    private static String formatNumber(Decimal num) {
        String numStr = String.valueOf(num);
        // Remove decimal if it's .0
        if (numStr.contains('.')) {
            String[] parts = numStr.split('\\.');
            if (parts.size() == 2 && parts[1] == '0') {
                numStr = parts[0];
            }
        }
        
        // Add commas for thousands
        String result = '';
        Integer len = numStr.length();
        for (Integer i = 0; i < len; i++) {
            if (i > 0 && Math.mod(len - i, 3) == 0) {
                result += ',';
            }
            result += numStr.substring(i, i + 1);
        }
        
        return result;
    }
}
