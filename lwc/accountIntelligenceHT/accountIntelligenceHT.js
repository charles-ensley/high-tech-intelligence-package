import { LightningElement, api, wire, track } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import generateIntelligence from '@salesforce/apex/AccountIntelligenceHTController.generateIntelligence';
import createOpportunityFromExpansion from '@salesforce/apex/AccountIntelligenceHTController.createOpportunityFromExpansion';

const FIELDS = [
    'Account.Name',
    'Account.Account_Intelligence_Product_Usage__c',
    'Account.Account_Intelligence_Technical_Stack__c',
    'Account.Account_Intelligence_Growth_Strategy__c',
    'Account.Account_Intelligence_Relationship_Score__c',
    'Account.Account_Intelligence_Growth_Potential__c',
    'Account.AnnualRevenue'
];

export default class AccountIntelligenceHT extends NavigationMixin(LightningElement) {
    @api recordId;
    accountData;
    error;
    isLoading = true;
    historicalMetrics = null;
    
    @track expandedSections = {
        productUsage: new Set(),
        technicalStack: new Set(),
        growthStrategy: new Set()
    };

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredAccount({ error, data }) {
        this.isLoading = false;
        if (data) {
            this.accountData = data;
            this.error = undefined;
            // Always fetch historical metrics (they don't require intelligence to be generated)
            this.fetchHistoricalMetrics();
        } else if (error) {
            this.error = error;
            this.accountData = undefined;
            console.error('Error loading account data:', error);
        }
    }
    
    fetchHistoricalMetrics() {
        generateIntelligence({ accountId: this.recordId })
            .then(result => {
                if (result && result.historicalMetrics) {
                    this.historicalMetrics = result.historicalMetrics;
                }
            })
            .catch(error => {
                console.error('Error fetching historical metrics:', error);
            });
    }

    activeTab = 1;

    get hasData() {
        return this.accountData && 
               this.accountData.fields.Account_Intelligence_Relationship_Score__c &&
               this.accountData.fields.Account_Intelligence_Relationship_Score__c.value != null;
    }

    get relationshipScore() {
        if (!this.hasData) return '—';
        return this.accountData.fields.Account_Intelligence_Relationship_Score__c.value.toFixed(1);
    }

    get growthPotential() {
        if (!this.hasData) return '—';
        return this.accountData.fields.Account_Intelligence_Growth_Potential__c.value.toFixed(1);
    }

    get gaugeStyle() {
        if (!this.hasData) return '--deg: 0deg';
        const score = this.accountData.fields.Account_Intelligence_Relationship_Score__c.value;
        const deg = (score / 10) * 360;
        return `--deg: ${deg}deg`;
    }

    get gaugeColor() {
        if (!this.hasData) return 'var(--ht-blue)';
        const score = this.accountData.fields.Account_Intelligence_Relationship_Score__c.value;
        if (score >= 8) return 'var(--ht-green)';
        if (score >= 6) return 'var(--ht-blue)';
        if (score >= 4) return 'var(--ht-orange)';
        return 'var(--ht-red)';
    }

    get productUsageSections() {
        if (!this.hasData || !this.accountData.fields.Account_Intelligence_Product_Usage__c.value) {
            return [];
        }
        const content = this.accountData.fields.Account_Intelligence_Product_Usage__c.value;
        return this.parseIntelligenceContent(content, 'productUsage');
    }

    get technicalStackSections() {
        if (!this.hasData || !this.accountData.fields.Account_Intelligence_Technical_Stack__c.value) {
            return [];
        }
        const content = this.accountData.fields.Account_Intelligence_Technical_Stack__c.value;
        return this.parseIntelligenceContent(content, 'technicalStack');
    }

    get growthStrategySections() {
        if (!this.hasData || !this.accountData.fields.Account_Intelligence_Growth_Strategy__c.value) {
            return [];
        }
        const content = this.accountData.fields.Account_Intelligence_Growth_Strategy__c.value;
        return this.parseIntelligenceContent(content, 'growthStrategy');
    }

    parseIntelligenceContent(content, tabName) {
        const sections = [];
        const sectionPattern = /([🎯💻🚀💰📊⚠️📋📅🤝👔✅🔍📈⚡🔧🌐]+[^\n]+)\n\n([\s\S]*?)(?=\n\n[🎯💻🚀💰📊⚠️📋📅🤝👔✅🔍📈⚡🔧🌐]+[^\n]|\n\n$|$)/g;
        
        let match;
        let lastIndex = 0;
        
        while ((match = sectionPattern.exec(content)) !== null) {
            const header = match[1].trim();
            const body = match[2].trim();
            const sectionId = sections.length;
            
            sections.push({
                id: sectionId,
                header: header,
                body: this.formatBody(body),
                rawBody: body, // Store raw body for opportunity creation
                isExpanded: this.expandedSections[tabName].has(sectionId),
                isExpansionOpportunities: header.includes('EXPANSION OPPORTUNITIES') || header.includes('🚀')
            });
            lastIndex = match.index + match[0].length;
        }
        
        // If no emoji sections found, look for ALL CAPS headers
        if (sections.length === 0) {
            const capsPattern = /([A-Z][A-Z\s&\/\(\)]+[A-Z])\n\n([\s\S]*?)(?=\n\n[A-Z][A-Z\s&\/\(\)]+[A-Z]\n|$)/g;
            while ((match = capsPattern.exec(content)) !== null) {
                const header = match[1].trim();
                const body = match[2].trim();
                
                if (header.length > 3 && header.length < 100) {
                    const sectionId = sections.length;
                    sections.push({
                        id: sectionId,
                        header: header,
                        body: this.formatBody(body),
                        rawBody: body, // Store raw body for opportunity creation
                        isExpanded: this.expandedSections[tabName].has(sectionId),
                        isExpansionOpportunities: header.includes('EXPANSION OPPORTUNITIES') || header.includes('🚀')
                    });
                }
            }
        }
        
        return sections;
    }

    formatBody(body) {
        // Format the body text with proper line breaks and styling
        let formatted = body;
        
        // Bold text that appears after colons (like "Rationale:", "Timing:", etc.)
        formatted = formatted.replace(/^([A-Z][^:\n]+:)/gm, '<strong>$1</strong>');
        
        // Bold standalone lines that are labels/headers (short all-caps or title case)
        formatted = formatted.replace(/^([A-Z][A-Z\s&\/\(\)]{2,50}:?)$/gm, '<strong>$1</strong>');
        
        // Format bullet points (lines starting with •, -, *, or numbers)
        formatted = formatted.replace(/^([\•\-\*])\s+(.+)$/gm, '<li>$2</li>');
        formatted = formatted.replace(/^(\d+[\.\)])\s+(.+)$/gm, '<li><strong>$1</strong> $2</li>');
        
        // Wrap consecutive <li> items in <ul>
        formatted = formatted.replace(/(<li>.*?<\/li>\n?)+/gs, (match) => {
            return '<ul>' + match + '</ul>';
        });
        
        // Double line breaks become paragraph breaks
        formatted = formatted.replace(/\n\n/g, '</p><p>');
        
        // Single line breaks become <br/>
        formatted = formatted.replace(/\n/g, '<br/>');
        
        // Wrap in paragraph tags if not already wrapped
        if (!formatted.startsWith('<p>') && !formatted.startsWith('<ul>')) {
            formatted = '<p>' + formatted + '</p>';
        }
        
        // Clean up empty paragraphs
        formatted = formatted.replace(/<p><\/p>/g, '');
        formatted = formatted.replace(/<p>\s*<br\/>\s*<\/p>/g, '');
        
        return formatted;
    }

    toggleSection(event) {
        const sectionId = parseInt(event.currentTarget.dataset.id);
        const tab = event.currentTarget.dataset.tab;
        
        // Toggle the section in the Set
        if (this.expandedSections[tab].has(sectionId)) {
            this.expandedSections[tab].delete(sectionId);
        } else {
            this.expandedSections[tab].add(sectionId);
        }
        
        // Create a new object to trigger reactivity
        this.expandedSections = { ...this.expandedSections };
    }

    get isTab1() {
        return this.activeTab === 1;
    }

    get isTab2() {
        return this.activeTab === 2;
    }

    get isTab3() {
        return this.activeTab === 3;
    }

    get tabClass1() {
        return `tab ${this.activeTab === 1 ? 'active' : ''}`;
    }

    get tabClass2() {
        return `tab ${this.activeTab === 2 ? 'active' : ''}`;
    }

    get tabClass3() {
        return `tab ${this.activeTab === 3 ? 'active' : ''}`;
    }

    handleTab1() {
        this.activeTab = 1;
    }

    handleTab2() {
        this.activeTab = 2;
    }

    handleTab3() {
        this.activeTab = 3;
    }
    
    get hasHistoricalMetrics() {
        return this.historicalMetrics != null;
    }
    
    get avgDealValueFormatted() {
        if (!this.historicalMetrics || !this.historicalMetrics.averageDealValue) return '$0';
        return '$' + this.formatCurrency(this.historicalMetrics.averageDealValue);
    }
    
    get totalPipelineFormatted() {
        if (!this.historicalMetrics || !this.historicalMetrics.totalPipelineValue) return '$0';
        return '$' + this.formatCurrency(this.historicalMetrics.totalPipelineValue);
    }
    
    get conversionRateFormatted() {
        if (!this.historicalMetrics || !this.historicalMetrics.conversionRate) return '0%';
        return this.historicalMetrics.conversionRate.toFixed(1) + '%';
    }
    
    get recentWinsFormatted() {
        if (!this.historicalMetrics) return '0';
        return this.historicalMetrics.recentWins.toString();
    }
    
    get recentContactsFormatted() {
        if (!this.historicalMetrics) return '0';
        return this.historicalMetrics.recentContactsAdded.toString();
    }
    
    formatCurrency(value) {
        if (value >= 1000000) {
            return (value / 1000000).toFixed(1) + 'M';
        } else if (value >= 1000) {
            return (value / 1000).toFixed(0) + 'K';
        }
        return value.toFixed(0);
    }
    
    handleCreateOpportunity(event) {
        const button = event.target;
        const sectionId = button.dataset.sectionId;
        const sectionBody = button.dataset.sectionBody;
        
        if (!sectionBody) {
            this.showToast('Error', 'Unable to extract expansion opportunity details.', 'error');
            return;
        }
        
        // Disable button and show loading state
        const originalLabel = button.label;
        button.disabled = true;
        button.label = 'Creating...';
        
        createOpportunityFromExpansion({
            accountId: this.recordId,
            expansionContent: sectionBody
        })
        .then(opportunityId => {
            this.showToast('Success', 'Opportunity created successfully!', 'success');
            // Navigate to the opportunity
            this.navigateToRecord(opportunityId);
        })
        .catch(error => {
            console.error('Error creating opportunity:', error);
            const errorMessage = error.body ? error.body.message : error.message || 'Unknown error occurred';
            this.showToast('Error', 'Failed to create opportunity: ' + errorMessage, 'error');
        })
        .finally(() => {
            button.disabled = false;
            button.label = originalLabel;
        });
    }
    
    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(evt);
    }
    
    navigateToRecord(recordId) {
        // Use NavigationMixin to navigate to the record
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                actionName: 'view'
            }
        });
    }
}
