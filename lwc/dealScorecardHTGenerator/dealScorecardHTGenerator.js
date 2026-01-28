import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecordNotifyChange } from 'lightning/uiRecordApi';
import generateScore from '@salesforce/apex/DealScoringHTService.generateScore';
import saveScore from '@salesforce/apex/DealScoringHTService.saveScore';

export default class DealScorecardHTGenerator extends LightningElement {
    @api recordId;
    @track isLoading = false;
    @track showModal = false;
    @track scoreData = null;
    @track error = null;

    handleGenerate() {
        this.isLoading = true;
        this.error = null;
        this.showModal = true;

        generateScore({ opportunityId: this.recordId })
            .then(result => {
                console.log('Score generated successfully:', result);
                this.scoreData = result;
                this.isLoading = false;
            })
            .catch(error => {
                console.error('Error generating score:', error);
                this.isLoading = false;
                this.error = error.body ? error.body.message : error.message || 'Unknown error occurred';
                this.showToast('Error', this.error, 'error');
            });
    }

    handleSave() {
        if (!this.scoreData) {
            return;
        }

        this.isLoading = true;
        saveScore({
            opportunityId: this.recordId,
            technicalFit: this.scoreData.domains.technicalFit,
            scalability: this.scoreData.domains.scalability,
            budget: this.scoreData.domains.budget,
            decisionVelocity: this.scoreData.domains.decisionVelocity,
            competitive: this.scoreData.domains.competitive,
            technicalFitEvidence: this.scoreData.evidence.technicalFitEvidence,
            scalabilityEvidence: this.scoreData.evidence.scalabilityEvidence,
            budgetEvidence: this.scoreData.evidence.budgetEvidence,
            decisionVelocityEvidence: this.scoreData.evidence.decisionVelocityEvidence,
            competitiveEvidence: this.scoreData.evidence.competitiveEvidence,
            compositeEvidence: this.scoreData.evidence.compositeEvidence,
            winLikelihoodScore: this.scoreData.winLikelihoodScore,
            winLikelihoodEvidence: this.scoreData.evidence.winLikelihoodEvidence,
            recommendation: this.scoreData.recommendation
        })
        .then(() => {
            this.showToast('Success', 'Deal scoring intelligence saved successfully!', 'success');
            this.handleCloseModal();
            // Notify all components to refresh their data
            const fieldsToNotify = [
                'Opportunity.Score_Technical_Fit__c',
                'Opportunity.Score_Scalability_Requirements__c',
                'Opportunity.Score_Budget_Availability__c',
                'Opportunity.Score_Decision_Velocity__c',
                'Opportunity.Score_Competitive_Landscape__c',
                'Opportunity.Score_Deal_Viability__c',
                'Opportunity.Score_Technical_Fit_Evidence__c',
                'Opportunity.Score_Scalability_Evidence__c',
                'Opportunity.Score_Budget_Evidence__c',
                'Opportunity.Score_Decision_Velocity_Evidence__c',
                'Opportunity.Score_Competitive_Evidence__c',
                'Opportunity.Score_Deal_Viability_Evidence__c',
                'Opportunity.Win_Likelihood_Score__c',
                'Opportunity.Win_Likelihood_Evidence__c',
                'Opportunity.AI_Score_Justification__c'
            ];
            getRecordNotifyChange([{ recordId: this.recordId, fields: fieldsToNotify }]);
            
            // Also refresh the view
            setTimeout(() => {
                window.location.reload();
            }, 1000);
        })
        .catch(error => {
            console.error('Error saving score:', error);
            this.error = error.body ? error.body.message : error.message || 'Unknown error occurred';
            this.showToast('Error', this.error, 'error');
            this.isLoading = false;
        });
    }

    handleCloseModal() {
        this.showModal = false;
        this.scoreData = null;
        this.error = null;
    }

    get hasScoreData() {
        return this.scoreData != null;
    }

    get compositeScoreFormatted() {
        if (!this.scoreData || this.scoreData.compositeScore == null) return '—';
        return this.scoreData.compositeScore.toFixed(1) + '/10';
    }

    get winLikelihoodFormatted() {
        if (!this.scoreData || this.scoreData.winLikelihoodScore == null) return '—';
        return this.scoreData.winLikelihoodScore.toFixed(1) + '/10';
    }

    get technicalFitFormatted() {
        if (!this.scoreData || !this.scoreData.domains || this.scoreData.domains.technicalFit == null) return '—';
        return this.scoreData.domains.technicalFit.toFixed(1) + '/10';
    }

    get scalabilityFormatted() {
        if (!this.scoreData || !this.scoreData.domains || this.scoreData.domains.scalability == null) return '—';
        return this.scoreData.domains.scalability.toFixed(1) + '/10';
    }

    get budgetFormatted() {
        if (!this.scoreData || !this.scoreData.domains || this.scoreData.domains.budget == null) return '—';
        return this.scoreData.domains.budget.toFixed(1) + '/10';
    }

    get decisionVelocityFormatted() {
        if (!this.scoreData || !this.scoreData.domains || this.scoreData.domains.decisionVelocity == null) return '—';
        return this.scoreData.domains.decisionVelocity.toFixed(1) + '/10';
    }

    get competitiveFormatted() {
        if (!this.scoreData || !this.scoreData.domains || this.scoreData.domains.competitive == null) return '—';
        return this.scoreData.domains.competitive.toFixed(1) + '/10';
    }

    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(evt);
    }
}
