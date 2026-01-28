import { LightningElement, api, wire, track } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import generateCaseIntelligence from '@salesforce/apex/CaseIntelligenceController.generateIntelligence';

const FIELDS = [
    'Case.CaseNumber',
    'Case.Subject',
    'Case.Status',
    'Case.Priority',
    'Case.Case_Intelligence_Severity_Analysis__c',
    'Case.Case_Intelligence_Customer_Health__c',
    'Case.Case_Intelligence_Resolution_Plan__c',
    'Case.Case_Intelligence_Score__c',
    'Case.Case_Product_Usage_Correlation__c'
];

export default class CaseIntelligence extends LightningElement {
    @api recordId;
    caseData;
    error;
    isLoading = true;
    caseIntelligence = null;
    
    @track expandedSections = {
        severity: new Set(),
        customerHealth: new Set(),
        resolutionPlan: new Set()
    };

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredCase({ error, data }) {
        this.isLoading = false;
        if (data) {
            this.caseData = data;
            this.error = undefined;
            this.fetchCaseIntelligence();
        } else if (error) {
            this.error = error;
            this.caseData = undefined;
            console.error('Error loading case data:', error);
        }
    }
    
    fetchCaseIntelligence() {
        generateCaseIntelligence({ caseId: this.recordId })
            .then(result => {
                if (result) {
                    this.caseIntelligence = result;
                }
            })
            .catch(error => {
                console.error('Error fetching case intelligence:', error);
            });
    }

    activeTab = 1;

    get hasData() {
        return this.caseData && 
               this.caseData.fields.Case_Intelligence_Score__c &&
               this.caseData.fields.Case_Intelligence_Score__c.value != null;
    }

    get caseIntelligenceScore() {
        if (!this.hasData) return '—';
        return this.caseData.fields.Case_Intelligence_Score__c.value.toFixed(1);
    }

    get gaugeStyle() {
        if (!this.hasData) return '--deg: 0deg';
        const score = this.caseData.fields.Case_Intelligence_Score__c.value;
        const deg = (score / 10) * 360;
        return `--deg: ${deg}deg`;
    }

    get severitySections() {
        if (!this.hasData || !this.caseData.fields.Case_Intelligence_Severity_Analysis__c.value) {
            return [];
        }
        const content = this.caseData.fields.Case_Intelligence_Severity_Analysis__c.value;
        return this.parseIntelligenceContent(content, 'severity');
    }

    get customerHealthSections() {
        if (!this.hasData || !this.caseData.fields.Case_Intelligence_Customer_Health__c.value) {
            return [];
        }
        const content = this.caseData.fields.Case_Intelligence_Customer_Health__c.value;
        return this.parseIntelligenceContent(content, 'customerHealth');
    }

    get resolutionPlanSections() {
        if (!this.hasData || !this.caseData.fields.Case_Intelligence_Resolution_Plan__c.value) {
            return [];
        }
        const content = this.caseData.fields.Case_Intelligence_Resolution_Plan__c.value;
        return this.parseIntelligenceContent(content, 'resolutionPlan');
    }

    get productUsageCorrelation() {
        if (!this.caseData || !this.caseData.fields.Case_Product_Usage_Correlation__c.value) {
            return null;
        }
        return this.caseData.fields.Case_Product_Usage_Correlation__c.value;
    }

    parseIntelligenceContent(content, tabName) {
        const sections = [];
        const sectionPattern = /([🔧⚠️📊💡✅🔍📈⚡🚨]+[^\n]+)\n\n([\s\S]*?)(?=\n\n[🔧⚠️📊💡✅🔍📈⚡🚨]+[^\n]|\n\n$|$)/g;
        
        let match;
        
        while ((match = sectionPattern.exec(content)) !== null) {
            const header = match[1].trim();
            const body = match[2].trim();
            const sectionId = sections.length;
            
            sections.push({
                id: sectionId,
                header: header,
                body: this.formatBody(body),
                isExpanded: this.expandedSections[tabName].has(sectionId)
            });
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
                        isExpanded: this.expandedSections[tabName].has(sectionId)
                    });
                }
            }
        }
        
        return sections;
    }

    formatBody(body) {
        let formatted = body;
        formatted = formatted.replace(/^([A-Z][^:\n]+:)/gm, '<strong>$1</strong>');
        formatted = formatted.replace(/^([A-Z][A-Z\s&\/\(\)]{2,50}:?)$/gm, '<strong>$1</strong>');
        formatted = formatted.replace(/^([\•\-\*])\s+(.+)$/gm, '<li>$2</li>');
        formatted = formatted.replace(/^(\d+[\.\)])\s+(.+)$/gm, '<li><strong>$1</strong> $2</li>');
        formatted = formatted.replace(/(<li>.*?<\/li>\n?)+/gs, (match) => {
            return '<ul>' + match + '</ul>';
        });
        formatted = formatted.replace(/\n\n/g, '</p><p>');
        formatted = formatted.replace(/\n/g, '<br/>');
        if (!formatted.startsWith('<p>') && !formatted.startsWith('<ul>')) {
            formatted = '<p>' + formatted + '</p>';
        }
        formatted = formatted.replace(/<p><\/p>/g, '');
        formatted = formatted.replace(/<p>\s*<br\/>\s*<\/p>/g, '');
        return formatted;
    }

    toggleSection(event) {
        const sectionId = parseInt(event.currentTarget.dataset.id);
        const tab = event.currentTarget.dataset.tab;
        
        if (this.expandedSections[tab].has(sectionId)) {
            this.expandedSections[tab].delete(sectionId);
        } else {
            this.expandedSections[tab].add(sectionId);
        }
        
        this.expandedSections = { ...this.expandedSections };
    }

    get isTab1() { return this.activeTab === 1; }
    get isTab2() { return this.activeTab === 2; }
    get isTab3() { return this.activeTab === 3; }

    get tabClass1() { return `tab ${this.activeTab === 1 ? 'active' : ''}`; }
    get tabClass2() { return `tab ${this.activeTab === 2 ? 'active' : ''}`; }
    get tabClass3() { return `tab ${this.activeTab === 3 ? 'active' : ''}`; }

    handleTab1() { this.activeTab = 1; }
    handleTab2() { this.activeTab = 2; }
    handleTab3() { this.activeTab = 3; }
}
