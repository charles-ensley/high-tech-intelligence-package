import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import generateIntelligence from '@salesforce/apex/AccountIntelligenceHTController.generateIntelligence';
import saveIntelligence from '@salesforce/apex/AccountIntelligenceHTController.saveIntelligence';

export default class AccountIntelligenceHTGenerator extends LightningElement {
    @api recordId;
    @track isLoading = false;
    @track showModal = false;
    @track intelligenceData = null;
    @track error = null;

    handleGenerate() {
        this.isLoading = true;
        this.error = null;
        this.showModal = true;

        generateIntelligence({ accountId: this.recordId })
            .then(result => {
                console.log('Intelligence generated successfully:', result);
                this.intelligenceData = result;
                this.isLoading = false;
            })
            .catch(error => {
                console.error('Error generating intelligence:', error);
                this.isLoading = false;
                this.error = error.body ? error.body.message : error.message || 'Unknown error occurred';
                this.showToast('Error', this.error, 'error');
            });
    }

    handleSave() {
        if (!this.intelligenceData) {
            return;
        }

        this.isLoading = true;
        saveIntelligence({
            accountId: this.recordId,
            productUsageAnalysis: this.intelligenceData.productUsageAnalysis,
            technicalStackAnalysis: this.intelligenceData.technicalStackAnalysis,
            growthStrategy: this.intelligenceData.growthStrategy,
            relationshipScore: this.intelligenceData.relationshipScore,
            growthPotential: this.intelligenceData.growthPotential
        })
        .then(() => {
            this.showToast('Success', 'Account intelligence saved successfully!', 'success');
            this.handleCloseModal();
            // Refresh the page to show updated intelligence
            setTimeout(() => {
                window.location.reload();
            }, 500);
        })
        .catch(error => {
            console.error('Error saving intelligence:', error);
            this.error = error.body ? error.body.message : error.message || 'Unknown error occurred';
            this.showToast('Error', this.error, 'error');
            this.isLoading = false;
        });
    }

    handleCloseModal() {
        this.showModal = false;
        this.intelligenceData = null;
        this.error = null;
    }

    get hasIntelligence() {
        return this.intelligenceData != null;
    }

    get relationshipScoreFormatted() {
        if (!this.intelligenceData || this.intelligenceData.relationshipScore == null) return '—';
        return this.intelligenceData.relationshipScore.toFixed(1) + '/10';
    }

    get growthPotentialFormatted() {
        if (!this.intelligenceData || this.intelligenceData.growthPotential == null) return '—';
        return this.intelligenceData.growthPotential.toFixed(1) + '/10';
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
