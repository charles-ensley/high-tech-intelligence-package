import { LightningElement, api, wire, track } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import calculateScore from '@salesforce/apex/DealScoringHTService.calculateScore';
import createTaskFromAction from '@salesforce/apex/DealScoringHTService.createTaskFromAction';

export default class DealScorecardHT extends LightningElement {
    @api recordId;
    @track score;
    @track activeTab = 1;
    @track error;
    @track expandedSections = {};
    @track completedActions = {}; // Track completed action step keys as object for reactivity
    wiredScoreResult;

    @wire(calculateScore, { opportunityId: '$recordId' })
    wiredScore(result) {
        this.wiredScoreResult = result;
        const { error, data } = result;
        if (data) {
            this.score = data;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.score = undefined;
            console.error('Error loading score data:', error);
        }
    }
    
    // Method to refresh the score data
    refreshScore() {
        if (this.wiredScoreResult) {
            return refreshApex(this.wiredScoreResult);
        }
        return Promise.resolve();
    }

    get gaugeStyle() {
        if (!this.score || this.score.compositeScore == null) return '--deg: 0deg';
        // Convert 0-10 scale to degrees (0-360)
        const deg = (this.score.compositeScore / 10) * 360;
        return `--deg: ${deg}deg`;
    }

    get winLikelihoodGaugeStyle() {
        if (!this.score || !this.score.winLikelihoodScore) return '--win-deg: 0deg';
        // Convert 0-10 scale to degrees (0-360)
        const deg = (this.score.winLikelihoodScore / 10) * 360;
        return `--win-deg: ${deg}deg`;
    }
    
    get hasScoresGenerated() {
        // Check if intelligence has been compiled by looking for evidence fields
        // Evidence fields are only populated when "Compile Deal Intelligence" is run
        if (!this.score || !this.score.evidence) return false;
        
        // If composite evidence exists, intelligence has been compiled
        if (this.score.evidence.compositeEvidence && this.score.evidence.compositeEvidence.trim().length > 0) {
            return true;
        }
        
        // If any dimension has evidence, intelligence has been compiled
        if ((this.score.evidence.technicalFitEvidence && this.score.evidence.technicalFitEvidence.trim().length > 0) ||
            (this.score.evidence.scalabilityEvidence && this.score.evidence.scalabilityEvidence.trim().length > 0) ||
            (this.score.evidence.budgetEvidence && this.score.evidence.budgetEvidence.trim().length > 0) ||
            (this.score.evidence.decisionVelocityEvidence && this.score.evidence.decisionVelocityEvidence.trim().length > 0) ||
            (this.score.evidence.competitiveEvidence && this.score.evidence.competitiveEvidence.trim().length > 0) ||
            (this.score.evidence.winLikelihoodEvidence && this.score.evidence.winLikelihoodEvidence.trim().length > 0)) {
            return true;
        }
        
        return false;
    }
    
    get displayScore() {
        if (!this.score || this.score.compositeScore == null) return '—';
        return this.score.compositeScore.toFixed(1);
    }

    get marketSignals() {
        if (!this.score || !this.score.signals) return [];
        const marketSources = ['Snowflake', 'AWS', 'Crunchbase', 'GitHub', 'TechCrunch', 'Bombora'];
        return this.score.signals.filter(s => marketSources.includes(s.source));
    }
    
    get scoringDimensions() {
        if (!this.score) return [];
        
        return [
            {
                key: 'technicalFit',
                label: 'Technical Fit',
                icon: 'utility:settings',
                score: this.score.domains.technicalFit != null ? this.score.domains.technicalFit.toFixed(1) : '0.0',
                evidence: this.score.evidence.technicalFitEvidence,
                parsedEvidence: this.parseEvidence(this.score.evidence.technicalFitEvidence),
                hasEvidence: !!this.score.evidence.technicalFitEvidence,
                isExpanded: !!this.expandedSections['technicalFit']
            },
            {
                key: 'scalability',
                label: 'Scalability Requirements',
                icon: 'utility:trending',
                score: this.score.domains.scalability != null ? this.score.domains.scalability.toFixed(1) : '0.0',
                evidence: this.score.evidence.scalabilityEvidence,
                parsedEvidence: this.parseEvidence(this.score.evidence.scalabilityEvidence),
                hasEvidence: !!this.score.evidence.scalabilityEvidence,
                isExpanded: !!this.expandedSections['scalability']
            },
            {
                key: 'budget',
                label: 'Budget Availability',
                icon: 'utility:money',
                score: this.score.domains.budget != null ? this.score.domains.budget.toFixed(1) : '0.0',
                evidence: this.score.evidence.budgetEvidence,
                parsedEvidence: this.parseEvidence(this.score.evidence.budgetEvidence),
                hasEvidence: !!this.score.evidence.budgetEvidence,
                isExpanded: !!this.expandedSections['budget']
            },
            {
                key: 'decisionVelocity',
                label: 'Decision Velocity',
                icon: 'utility:clock',
                score: this.score.domains.decisionVelocity != null ? this.score.domains.decisionVelocity.toFixed(1) : '0.0',
                evidence: this.score.evidence.decisionVelocityEvidence,
                parsedEvidence: this.parseEvidence(this.score.evidence.decisionVelocityEvidence),
                hasEvidence: !!this.score.evidence.decisionVelocityEvidence,
                isExpanded: !!this.expandedSections['decisionVelocity']
            },
            {
                key: 'competitive',
                label: 'Competitive Landscape',
                icon: 'utility:warning',
                score: this.score.domains.competitive != null ? this.score.domains.competitive.toFixed(1) : '0.0',
                evidence: this.score.evidence.competitiveEvidence,
                parsedEvidence: this.parseEvidence(this.score.evidence.competitiveEvidence),
                hasEvidence: !!this.score.evidence.competitiveEvidence,
                isExpanded: !!this.expandedSections['competitive']
            }
        ];
    }
    
    parseEvidence(evidenceText) {
        if (!evidenceText) return { sections: [], sources: [], actionPlan: [] };
        
        // Check if this is the recommendation field (contains ACTION PLAN)
        if (evidenceText.includes('RECOMMENDED ACTION PLAN') || evidenceText.includes('ACTION PLAN:')) {
            const actionPlanSteps = this.parseActionPlan(evidenceText);
            return { sections: [], sources: [], actionPlan: actionPlanSteps };
        }
        
        // Split by SOURCES section
        const parts = evidenceText.split(/\n\nSOURCES:\n/i);
        const mainText = parts[0] || '';
        const sourcesText = parts[1] || '';
        
        // Parse main sections (look for headers with emoji or ALL CAPS)
        const sections = [];
        let actionPlanSteps = [];
        
        // Split text by double newlines to get paragraphs/sections
        const paragraphs = mainText.split('\n\n').filter(p => p.trim());
        
        paragraphs.forEach((paragraph, index) => {
            const trimmed = paragraph.trim();
            if (!trimmed) return;
            
            // Check for emoji headers (e.g., "🔧 TECHNICAL FIT ANALYSIS")
            const emojiHeaderMatch = trimmed.match(/^([🔧📈💰⚡🏆✅⚠️🎯📊])\s*([A-Z][A-Z\s&-]+):\s*(.+)/s);
            
            // Check for ALL CAPS headers
            const capsHeaderMatch = trimmed.match(/^([A-Z][A-Z\s&-]+):\s*(.+)/s);
            
            if (emojiHeaderMatch) {
                const title = emojiHeaderMatch[2].trim();
                const content = emojiHeaderMatch[3].trim();
                
                if (title.includes('ACTION PLAN')) {
                    actionPlanSteps = this.parseActionPlan(content);
                    sections.push({
                        key: `section-${index}`,
                        title: title,
                        content: content,
                        isActionPlan: true
                    });
                } else {
                    const formattedContent = this.formatContent(content);
                    sections.push({
                        key: `section-${index}`,
                        title: title,
                        content: formattedContent,
                        isFormatted: Array.isArray(formattedContent),
                        isActionPlan: false
                    });
                }
            } else if (capsHeaderMatch) {
                const title = capsHeaderMatch[1].trim();
                const content = capsHeaderMatch[2].trim();
                
                // Only add if title is mostly uppercase (70%+ uppercase letters)
                const uppercaseRatio = title.replace(/\s/g, '').length > 0 ? 
                    (title.match(/[A-Z]/g) || []).length / title.replace(/\s/g, '').length : 0;
                
                if (uppercaseRatio > 0.7) {
                    if (title.includes('ACTION PLAN')) {
                        actionPlanSteps = this.parseActionPlan(content);
                        sections.push({
                            key: `section-${index}`,
                            title: title,
                            content: content,
                            isActionPlan: true
                        });
                    } else {
                        const formattedContent = this.formatContent(content);
                        sections.push({
                            key: `section-${index}`,
                            title: title,
                            content: formattedContent,
                            isFormatted: Array.isArray(formattedContent),
                            isActionPlan: false
                        });
                    }
                } else if (sections.length > 0) {
                    // Append to last section if no header match
                    const lastSection = sections[sections.length - 1];
                    if (lastSection.isFormatted) {
                        // Convert back to string for appending
                        const currentContent = lastSection.content.map(l => l.text).join('\n');
                        const newContent = this.formatContent(currentContent + '\n\n' + trimmed);
                        lastSection.content = newContent;
                        lastSection.isFormatted = Array.isArray(newContent);
                    } else {
                        lastSection.content += '\n\n' + trimmed;
                    }
                } else {
                    // No sections yet, create a default one
                    const formattedContent = this.formatContent(trimmed);
                    sections.push({
                        key: `section-${index}`,
                        title: 'Analysis',
                        content: formattedContent,
                        isFormatted: Array.isArray(formattedContent),
                        isActionPlan: false
                    });
                }
            } else if (sections.length > 0) {
                // If we already have sections and this doesn't have a header, 
                // append to the last section's content
                const lastSection = sections[sections.length - 1];
                if (lastSection.isFormatted) {
                    const currentContent = lastSection.content.map(l => l.text).join('\n');
                    const newContent = this.formatContent(currentContent + '\n\n' + trimmed);
                    lastSection.content = newContent;
                    lastSection.isFormatted = Array.isArray(newContent);
                } else {
                    lastSection.content += '\n\n' + trimmed;
                }
            } else {
                // No sections yet and no header, create a default section
                const formattedContent = this.formatContent(trimmed);
                sections.push({
                    key: `section-${index}`,
                    title: 'Analysis',
                    content: formattedContent,
                    isFormatted: Array.isArray(formattedContent),
                    isActionPlan: false
                });
            }
        });
        
        // Parse sources list
        const sources = [];
        if (sourcesText) {
            const sourceLines = sourcesText.trim().split('\n').filter(line => line.trim());
            sourceLines.forEach((line, index) => {
                const cleanLine = line.replace(/^\d+\.\s*/, '').replace(/^[-•]\s*/, '').trim();
                if (cleanLine) {
                    sources.push({
                        key: `source-${index}`,
                        text: cleanLine,
                        icon: this.getSourceIcon(cleanLine)
                    });
                }
            });
        }
        
        return { sections, sources, actionPlan: actionPlanSteps };
    }
    
    // Format content with better structure (bold headers, line breaks)
    formatContent(content) {
        if (!content) return [];
        
        // Split by newlines
        const lines = content.split('\n');
        const formattedLines = [];
        
        lines.forEach((line, index) => {
            const trimmed = line.trim();
            if (!trimmed) {
                formattedLines.push({ 
                    key: `line-${index}`, 
                    type: 'blank', 
                    text: '',
                    isHeader: false,
                    isBullet: false,
                    isNumbered: false,
                    isParagraph: false,
                    isBlank: true
                });
                return;
            }
            
            // Check for section headers (lines ending with colon, or lines that are ALL CAPS)
            if (trimmed.endsWith(':') && trimmed.length < 50) {
                formattedLines.push({ 
                    key: `line-${index}`, 
                    type: 'header', 
                    text: trimmed,
                    isHeader: true,
                    isBullet: false,
                    isNumbered: false,
                    isParagraph: false,
                    isBlank: false
                });
            } else if (trimmed.match(/^[A-Z\s]+$/) && trimmed.length < 50 && trimmed.length > 5) {
                // ALL CAPS short line = header
                formattedLines.push({ 
                    key: `line-${index}`, 
                    type: 'header', 
                    text: trimmed,
                    isHeader: true,
                    isBullet: false,
                    isNumbered: false,
                    isParagraph: false,
                    isBlank: false
                });
            } else if (trimmed.startsWith('•') || trimmed.startsWith('-')) {
                // Bullet point
                formattedLines.push({ 
                    key: `line-${index}`, 
                    type: 'bullet', 
                    text: trimmed,
                    isHeader: false,
                    isBullet: true,
                    isNumbered: false,
                    isParagraph: false,
                    isBlank: false
                });
            } else if (trimmed.match(/^\d+\./)) {
                // Numbered list
                formattedLines.push({ 
                    key: `line-${index}`, 
                    type: 'numbered', 
                    text: trimmed,
                    isHeader: false,
                    isBullet: false,
                    isNumbered: true,
                    isParagraph: false,
                    isBlank: false
                });
            } else {
                formattedLines.push({ 
                    key: `line-${index}`, 
                    type: 'paragraph', 
                    text: trimmed,
                    isHeader: false,
                    isBullet: false,
                    isNumbered: false,
                    isParagraph: true,
                    isBlank: false
                });
            }
        });
        
        return formattedLines;
    }
    
    parseActionPlan(content) {
        const steps = [];
        
        // Split by time periods (IMMEDIATE, NEAR-TERM, LONG-TERM)
        const immediateMatch = content.match(/IMMEDIATE ACTIONS[^:]*:\s*([\s\S]*?)(?=NEAR-TERM ACTIONS|LONG-TERM ACTIONS|$)/i);
        const nearTermMatch = content.match(/NEAR-TERM ACTIONS[^:]*:\s*([\s\S]*?)(?=LONG-TERM ACTIONS|$)/i);
        const longTermMatch = content.match(/LONG-TERM ACTIONS[^:]*:\s*([\s\S]*?)$/i);
        
        // Parse immediate actions
        if (immediateMatch) {
            const immediateContent = immediateMatch[1];
            const immediateSteps = this.parseNumberedSteps(immediateContent, 'IMMEDIATE');
            steps.push(...immediateSteps);
        }
        
        // Parse near-term actions
        if (nearTermMatch) {
            const nearTermContent = nearTermMatch[1];
            const nearTermSteps = this.parseNumberedSteps(nearTermContent, 'NEAR-TERM');
            steps.push(...nearTermSteps);
        }
        
        // Parse long-term actions
        if (longTermMatch) {
            const longTermContent = longTermMatch[1];
            const longTermSteps = this.parseNumberedSteps(longTermContent, 'LONG-TERM');
            steps.push(...longTermSteps);
        }
        
        // Fallback: if no time periods found, parse as numbered list
        if (steps.length === 0) {
            const stepRegex = /(\d+)\.\s*([A-Z-]+):\s*([^\d]+?)(?=\d+\.|$)/gs;
            let match;
            let stepNum = 1;
            while ((match = stepRegex.exec(content)) !== null) {
                const phase = match[2].trim();
                const description = match[3].trim();
                const stepKey = `step-${stepNum}`;
                steps.push({
                    key: stepKey,
                    number: stepNum,
                    phase: phase,
                    description: description,
                    timePeriod: 'GENERAL',
                    isCompleted: this.completedActions && this.completedActions[stepKey] === true
                });
                stepNum++;
            }
        }
        
        return steps;
    }
    
    parseNumberedSteps(content, timePeriod) {
        const steps = [];
        // Match numbered items (1. 2. 3. etc.) followed by text
        const stepRegex = /(\d+)\.\s*([A-Z][^:]*?):\s*([^\d]+?)(?=\d+\.|$)/gs;
        let match;
        let stepNum = 1;
        
        while ((match = stepRegex.exec(content)) !== null) {
            const phase = match[2].trim();
            const description = match[3].trim();
            const stepKey = `step-${timePeriod}-${stepNum}`;
            steps.push({
                key: stepKey,
                number: stepNum,
                phase: phase,
                description: description,
                timePeriod: timePeriod,
                isCompleted: this.completedActions && this.completedActions[stepKey] === true
            });
            stepNum++;
        }
        
        // Also match simple numbered items without phase labels
        if (steps.length === 0) {
            const simpleRegex = /(\d+)\.\s*([^\d]+?)(?=\d+\.|$)/gs;
            let simpleMatch;
            stepNum = 1;
            while ((simpleMatch = simpleRegex.exec(content)) !== null) {
                const description = simpleMatch[2].trim();
                const stepKey = `step-${timePeriod}-${stepNum}`;
                steps.push({
                    key: stepKey,
                    number: stepNum,
                    phase: '',
                    description: description,
                    timePeriod: timePeriod,
                    isCompleted: this.completedActions && this.completedActions[stepKey] === true
                });
                stepNum++;
            }
        }
        
        return steps;
    }
    
    getSourceIcon(sourceText) {
        const lowerText = sourceText.toLowerCase();
        if (lowerText.includes('snowflake') || lowerText.includes('aws') || lowerText.includes('github')) {
            return 'utility:database';
        } else if (lowerText.includes('crunchbase') || lowerText.includes('funding') || lowerText.includes('valuation')) {
            return 'utility:office';
        } else if (lowerText.includes('bombora') || lowerText.includes('linkedin') || lowerText.includes('zoominfo') || lowerText.includes('gong')) {
            return 'utility:connected_apps';
        } else if (lowerText.includes('techcrunch') || lowerText.includes('news') || lowerText.includes('article')) {
            return 'utility:favorite';
        } else if (lowerText.includes('report') || lowerText.includes('analysis') || lowerText.includes('study')) {
            return 'utility:file';
        } else {
            return 'utility:link';
        }
    }
    
    get compositeExpanded() {
        return !!this.expandedSections['composite'];
    }
    
    get compositeParsedEvidence() {
        if (!this.score || !this.score.evidence.compositeEvidence) {
            return { sections: [], sources: [], actionPlan: [] };
        }
        const parsed = this.parseEvidence(this.score.evidence.compositeEvidence);
        // Filter out the action plan section since it will be shown in the Action Plan tab
        const filteredSections = parsed.sections.filter(section => !section.isActionPlan);
        return { sections: filteredSections, sources: parsed.sources, actionPlan: parsed.actionPlan };
    }
    
    get actionPlanSteps() {
        if (!this.score || !this.score.recommendation) {
            return [];
        }
        // Parse action plan from recommendation field
        const parsed = this.parseEvidence(this.score.recommendation);
        const steps = parsed.actionPlan || [];
        // Update isCompleted status for each step based on current completedActions
        return steps.map(step => ({
            ...step,
            isCompleted: this.completedActions && this.completedActions[step.key] === true
        }));
    }
    
    get hasActionPlan() {
        return this.actionPlanSteps.length > 0;
    }
    
    get immediateActions() {
        return this.actionPlanSteps.filter(step => step.timePeriod === 'IMMEDIATE');
    }
    
    get nearTermActions() {
        return this.actionPlanSteps.filter(step => step.timePeriod === 'NEAR-TERM');
    }
    
    get longTermActions() {
        return this.actionPlanSteps.filter(step => step.timePeriod === 'LONG-TERM');
    }
    
    get hasImmediateActions() {
        return this.immediateActions.length > 0;
    }
    
    get hasNearTermActions() {
        return this.nearTermActions.length > 0;
    }
    
    get hasLongTermActions() {
        return this.longTermActions.length > 0;
    }
    
    // Helper to get time period for a step
    getStepTimePeriod(step) {
        if (step.timePeriod) {
            return step.timePeriod;
        }
        // Determine from step key if available
        if (step.key && step.key.includes('IMMEDIATE')) {
            return 'IMMEDIATE';
        } else if (step.key && step.key.includes('NEAR-TERM')) {
            return 'NEAR-TERM';
        } else if (step.key && step.key.includes('LONG-TERM')) {
            return 'LONG-TERM';
        }
        return 'GENERAL';
    }
    
    // Accordion state for action plan sections
    get immediateExpanded() {
        return this.expandedSections['action-immediate'] !== false;
    }
    
    get nearTermExpanded() {
        return this.expandedSections['action-nearterm'] !== false;
    }
    
    get longTermExpanded() {
        return this.expandedSections['action-longterm'] !== false;
    }
    
    get immediateExpandIcon() {
        return this.immediateExpanded ? 'utility:chevrondown' : 'utility:chevronright';
    }
    
    get nearTermExpandIcon() {
        return this.nearTermExpanded ? 'utility:chevrondown' : 'utility:chevronright';
    }
    
    get longTermExpandIcon() {
        return this.longTermExpanded ? 'utility:chevrondown' : 'utility:chevronright';
    }
    
    get immediateExpandedString() {
        return this.immediateExpanded ? 'true' : 'false';
    }
    
    get nearTermExpandedString() {
        return this.nearTermExpanded ? 'true' : 'false';
    }
    
    get longTermExpandedString() {
        return this.longTermExpanded ? 'true' : 'false';
    }
    
    toggleActionSection(event) {
        const key = event.currentTarget.dataset.key;
        this.expandedSections = {
            ...this.expandedSections,
            [key]: !this.expandedSections[key]
        };
    }

    get isLoading() {
        return !this.score && !this.error;
    }

    get isTab1() { return this.activeTab === 1; }
    get isTab2() { return this.activeTab === 2; }
    get isTab3() { return this.activeTab === 3; }
    get isTab4() { return this.activeTab === 4; }

    get tabClass1() { return `tab ${this.activeTab === 1 ? 'active' : ''}`; }
    get tabClass2() { return `tab ${this.activeTab === 2 ? 'active' : ''}`; }
    get tabClass3() { return `tab ${this.activeTab === 3 ? 'active' : ''}`; }
    get tabClass4() { return `tab ${this.activeTab === 4 ? 'active' : ''}`; }

    handleTab1() { this.activeTab = 1; }
    handleTab2() { this.activeTab = 2; }
    handleTab3() { this.activeTab = 3; }
    handleTab4() { this.activeTab = 4; }
    
    toggleEvidence(event) {
        const key = event.currentTarget.dataset.key;
        this.expandedSections = {
            ...this.expandedSections,
            [key]: !this.expandedSections[key]
        };
    }
    
    isExpanded(key) {
        return !!this.expandedSections[key];
    }

    get hasKnownContacts() {
        return this.score && 
               this.score.clientIntel && 
               this.score.clientIntel.knownContacts && 
               this.score.clientIntel.knownContacts.length > 0;
    }
    
    get hasMissingRoles() {
        return this.score && 
               this.score.clientIntel && 
               this.score.clientIntel.missingRoles && 
               this.score.clientIntel.missingRoles.length > 0;
    }

    handleDraftEmail() {
        console.log('Triggering Agentforce Email Draft...');
    }
    
    handleSourceClick(event) {
        event.preventDefault();
        // Sources are informational - could open a modal or navigate to source
        // For now, just prevent default navigation
    }
    
    // Helper to check line type
    isLineType(line, type) {
        return line && line.type === type;
    }
    
    handleCompleteAction(event) {
        const stepKey = event.currentTarget.dataset.stepKey;
        let timePeriod = event.currentTarget.dataset.timeperiod || 'General';
        
        // Find the step in the action plan steps
        let actionStep = null;
        if (this.actionPlanSteps && this.actionPlanSteps.length > 0) {
            actionStep = this.actionPlanSteps.find(step => step.key === stepKey);
        }
        
        if (!actionStep) {
            this.showToast('Error', 'Could not find action step details', 'error');
            return;
        }
        
        // Use timePeriod from step if available, otherwise use from data attribute
        if (actionStep.timePeriod) {
            timePeriod = actionStep.timePeriod;
        }
        
        // Build the title from phase and description
        const actionTitle = actionStep.phase ? 
            actionStep.phase + ': ' + actionStep.description : 
            actionStep.description;
        const actionDescription = actionStep.description;
        
        // Show loading state
        const button = event.currentTarget;
        const originalLabel = button.label;
        button.disabled = true;
        button.label = 'Creating...';
        
        createTaskFromAction({
            opportunityId: this.recordId,
            actionTitle: actionTitle,
            actionDescription: actionDescription,
            timePeriod: timePeriod
        })
        .then(taskId => {
            // Mark this action as completed
            this.completedActions = { ...this.completedActions, [stepKey]: true };
            // Force re-render by updating the score object reference
            if (this.score) {
                this.score = { ...this.score };
            }
            this.showToast('Success', 'Task created successfully: ' + actionTitle, 'success');
            // Refresh the score to update activity counts
            if (this.wiredScoreResult) {
                refreshApex(this.wiredScoreResult);
            }
        })
        .catch(error => {
            console.error('Error creating task:', error);
            const errorMessage = error.body ? error.body.message : error.message || 'Unknown error occurred';
            this.showToast('Error', 'Failed to create task: ' + errorMessage, 'error');
        })
        .finally(() => {
            button.disabled = false;
            button.label = originalLabel;
        });
    }
    
    // Get completion status for a step key (used in template)
    getStepCompletionStatus(stepKey) {
        return this.completedActions && this.completedActions[stepKey] === true;
    }
    
    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(evt);
    }
    
    get winLikelihoodFormatted() {
        if (!this.score || !this.score.winLikelihoodScore) return '—';
        return this.score.winLikelihoodScore.toFixed(1);
    }
    
    get scoringDimensions() {
        if (!this.score) return [];
        
        const dimensions = [
            {
                key: 'technicalFit',
                label: 'Technical Fit',
                icon: 'utility:settings',
                score: this.score.domains.technicalFit != null && this.hasScoresGenerated ? this.score.domains.technicalFit.toFixed(1) : '—',
                evidence: this.score.evidence.technicalFitEvidence,
                parsedEvidence: this.parseEvidence(this.score.evidence.technicalFitEvidence),
                hasEvidence: !!this.score.evidence.technicalFitEvidence,
                isExpanded: !!this.expandedSections['technicalFit']
            },
            {
                key: 'scalability',
                label: 'Scalability Requirements',
                icon: 'utility:trending',
                score: this.score.domains.scalability != null && this.hasScoresGenerated ? this.score.domains.scalability.toFixed(1) : '—',
                evidence: this.score.evidence.scalabilityEvidence,
                parsedEvidence: this.parseEvidence(this.score.evidence.scalabilityEvidence),
                hasEvidence: !!this.score.evidence.scalabilityEvidence,
                isExpanded: !!this.expandedSections['scalability']
            },
            {
                key: 'budget',
                label: 'Budget Availability',
                icon: 'utility:money',
                score: this.score.domains.budget != null && this.hasScoresGenerated ? this.score.domains.budget.toFixed(1) : '—',
                evidence: this.score.evidence.budgetEvidence,
                parsedEvidence: this.parseEvidence(this.score.evidence.budgetEvidence),
                hasEvidence: !!this.score.evidence.budgetEvidence,
                isExpanded: !!this.expandedSections['budget']
            },
            {
                key: 'decisionVelocity',
                label: 'Decision Velocity',
                icon: 'utility:clock',
                score: this.score.domains.decisionVelocity != null && this.hasScoresGenerated ? this.score.domains.decisionVelocity.toFixed(1) : '—',
                evidence: this.score.evidence.decisionVelocityEvidence,
                parsedEvidence: this.parseEvidence(this.score.evidence.decisionVelocityEvidence),
                hasEvidence: !!this.score.evidence.decisionVelocityEvidence,
                isExpanded: !!this.expandedSections['decisionVelocity']
            },
            {
                key: 'competitive',
                label: 'Competitive Landscape',
                icon: 'utility:warning',
                score: this.score.domains.competitive != null && this.hasScoresGenerated ? this.score.domains.competitive.toFixed(1) : '—',
                evidence: this.score.evidence.competitiveEvidence,
                parsedEvidence: this.parseEvidence(this.score.evidence.competitiveEvidence),
                hasEvidence: !!this.score.evidence.competitiveEvidence,
                isExpanded: !!this.expandedSections['competitive']
            }
        ];
        
        return dimensions;
    }
    
    get hasWinLikelihoodEvidence() {
        return this.score && 
               this.score.evidence && 
               this.score.evidence.winLikelihoodEvidence;
    }
    
    get winLikelihoodParsed() {
        if (!this.hasWinLikelihoodEvidence) {
            return { sections: [], sources: [] };
        }
        return this.parseEvidence(this.score.evidence.winLikelihoodEvidence);
    }
}
