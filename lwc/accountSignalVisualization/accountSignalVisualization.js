import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import getSignalVisualizationData from '@salesforce/apex/AccountSignalVisualizationController.getSignalVisualizationData';

const FIELDS = ['Account.Name'];

export default class AccountSignalVisualization extends LightningElement {
    @api recordId;
    visualizationData;
    error;
    isLoading = true;
    
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredAccount({ error, data }) {
        if (data) {
            this.loadVisualizationData();
        } else if (error) {
            this.error = error;
            this.isLoading = false;
        }
    }
    
    loadVisualizationData() {
        this.isLoading = true;
        getSignalVisualizationData({ accountId: this.recordId })
            .then(result => {
                this.visualizationData = result;
                this.error = undefined;
                this.isLoading = false;
            })
            .catch(error => {
                this.error = error;
                this.isLoading = false;
                console.error('Error loading visualization data:', error);
            });
    }
    
    get hasData() {
        return this.visualizationData != null;
    }
    
    get maxSnowflakeValue() {
        if (!this.visualizationData || !this.visualizationData.snowflakeUsage) return 1;
        return Math.max(...this.visualizationData.snowflakeUsage.map(d => d.value));
    }
    
    get maxApiValue() {
        if (!this.visualizationData || !this.visualizationData.apiCalls) return 1;
        return Math.max(...this.visualizationData.apiCalls.map(d => d.value));
    }
    
    get maxAwsValue() {
        if (!this.visualizationData || !this.visualizationData.awsCosts) return 1;
        return Math.max(...this.visualizationData.awsCosts.map(d => d.value));
    }
    
    get maxGithubValue() {
        if (!this.visualizationData || !this.visualizationData.githubActivity) return 1;
        return Math.max(...this.visualizationData.githubActivity.map(d => d.value));
    }
    
    get areaPath() {
        if (!this.visualizationData || !this.visualizationData.awsCosts) return '';
        return this.getAreaPath(this.visualizationData.awsCosts, this.maxAwsValue);
    }
    
    get linePath() {
        if (!this.visualizationData || !this.visualizationData.githubActivity) return '';
        return this.getLinePath(this.visualizationData.githubActivity, this.maxGithubValue);
    }
    
    get snowflakeLinePath() {
        if (!this.visualizationData || !this.visualizationData.snowflakeUsage) return '';
        return this.getLinePath(this.visualizationData.snowflakeUsage, this.maxSnowflakeValue);
    }
    
    get apiLinePath() {
        if (!this.visualizationData || !this.visualizationData.apiCalls) return '';
        return this.getLinePath(this.visualizationData.apiCalls, this.maxApiValue);
    }
    
    get awsLinePath() {
        if (!this.visualizationData || !this.visualizationData.awsCosts) return '';
        return this.getLinePath(this.visualizationData.awsCosts, this.maxAwsValue);
    }
    
    get snowflakeChartData() {
        if (!this.visualizationData || !this.visualizationData.snowflakeUsage) return [];
        return this.visualizationData.snowflakeUsage.map((d, i) => ({
            ...d,
            x: i * 100 + 40,
            y: 250 - (d.value / this.maxSnowflakeValue) * 200,
            textY: 250 - (d.value / this.maxSnowflakeValue) * 200 - 10
        }));
    }
    
    get apiChartData() {
        if (!this.visualizationData || !this.visualizationData.apiCalls) return [];
        return this.visualizationData.apiCalls.map((d, i) => ({
            ...d,
            x: i * 100 + 40,
            y: 250 - (d.value / this.maxApiValue) * 200,
            textY: 250 - (d.value / this.maxApiValue) * 200 - 10
        }));
    }
    
    get awsChartData() {
        if (!this.visualizationData || !this.visualizationData.awsCosts) return [];
        return this.visualizationData.awsCosts.map((d, i) => ({
            ...d,
            x: i * 100 + 40,
            y: 250 - (d.value / this.maxAwsValue) * 200,
            textY: 250 - (d.value / this.maxAwsValue) * 200 - 10
        }));
    }
    
    get githubChartData() {
        if (!this.visualizationData || !this.visualizationData.githubActivity) return [];
        return this.visualizationData.githubActivity.map((d, i) => ({
            ...d,
            x: i * 100 + 40,
            y: 250 - (d.value / this.maxGithubValue) * 200,
            textY: 250 - (d.value / this.maxGithubValue) * 200 - 10
        }));
    }
    
    getChartHeight(data, maxValue) {
        if (!data || data.length === 0) return 0;
        return (data.value / maxValue) * 200;
    }
    
    getBarWidth() {
        return 100 / 6; // 6 months
    }
    
    formatNumber(num) {
        return num.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ',');
    }
    
    getAreaPath(data, maxValue) {
        if (!data || data.length === 0) return '';
        
        let path = `M 40 ${250 - (data[0].value / maxValue) * 200}`;
        
        for (let i = 1; i < data.length; i++) {
            const x = i * 100 + 40;
            const y = 250 - (data[i].value / maxValue) * 200;
            path += ` L ${x} ${y}`;
        }
        
        // Close the path for area fill
        const lastX = (data.length - 1) * 100 + 40;
        path += ` L ${lastX} 250 L 40 250 Z`;
        
        return path;
    }
    
    getLinePath(data, maxValue) {
        if (!data || data.length === 0) return '';
        
        let points = [];
        for (let i = 0; i < data.length; i++) {
            const x = i * 100 + 40;
            const y = 250 - (data[i].value / maxValue) * 200;
            points.push(`${x},${y}`);
        }
        
        return points.join(' ');
    }
}
