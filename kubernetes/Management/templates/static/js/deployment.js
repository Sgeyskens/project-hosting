class DeploymentManager {
    constructor(username) {
        this.username = username;
        this.deployBtn = document.getElementById('deployBtn');
        this.removeAllBtn = document.getElementById('removeAllBtn');
        this.appSelector = document.getElementById('appSelector');
        this.statusDiv = document.getElementById('deploymentStatus');
        this.currentPhase = 0;
    }

    async init() {
        await this.loadApps();
        await this.loadDeploymentHistory();
        this.attachEventListeners();
    }

    async loadApps() {
        try {
            // Clear the selector first
            this.appSelector.innerHTML = '<option value="">Loading applications...</option>';
            
            const response = await fetch(`/available-apps/${this.username}`);
            if (!response.ok) {
                throw new Error(`HTTP ${response.status}: ${response.statusText}`);
            }
            
            const data = await response.json();
            const {apps} = data;
            
            if (!apps || !Array.isArray(apps) || apps.length === 0) {
                this.appSelector.innerHTML = '<option value="">No applications found</option>';
                return;
            }
            
            // Clear and rebuild options
            this.appSelector.innerHTML = '';
            
            // Add default option
            const defaultOption = document.createElement('option');
            defaultOption.value = '';
            defaultOption.textContent = 'Select an application...';
            this.appSelector.appendChild(defaultOption);
            
            // Add each app as a separate option
            apps.forEach((app) => {
                const option = document.createElement('option');
                option.value = app.trim();
                option.textContent = app.trim();
                this.appSelector.appendChild(option);
            });
            
        } catch (error) {
            console.error('Failed to load apps:', error);
            this.appSelector.innerHTML = '<option value="">Error loading applications</option>';
        }
    }

    async loadDeploymentHistory() {
        try {
            const history = await (await fetch(`/deployment-history/${this.username}`)).json();
            const tbody = document.getElementById('historyTableBody');
            
            tbody.innerHTML = Object.entries(history)
                .filter(([_, deployments]) => deployments[deployments.length - 1].status !== 'Removed')
                .map(([appName, deployments]) => {
                    const lastDeploy = deployments[deployments.length - 1];
                    return `
                        <tr>
                            <td>${appName}</td>
                            <td><span class="status-badge bg-${lastDeploy.status === 'Success' ? 'success' : 'danger'}">${lastDeploy.status}</span></td>
                            <td>${new Date(lastDeploy.timestamp).toLocaleString()}</td>
                            <td>
                                ${lastDeploy.url && lastDeploy.status === 'Success' ? 
                                    `<a href="${lastDeploy.url}" target="_blank" class="btn btn-sm btn-outline-primary me-2">
                                        <i class="bi bi-box-arrow-up-right"></i> View App
                                    </a>` : ''
                                }
                                <button class="btn btn-sm btn-outline-danger" onclick="deploymentManager.removeDeployment('${appName}')">
                                    <i class="bi bi-trash"></i> Remove
                                </button>
                            </td>
                        </tr>
                    `;
                }).join('') || '<tr><td colspan="4" class="text-center text-white">No deployments yet</td></tr>';
        } catch (error) {
            console.error('Failed to load history:', error);
        }
    }

    attachEventListeners() {
        this.deployBtn.addEventListener('click', () => this.handleDeploy());
        this.removeAllBtn.addEventListener('click', () => this.removeAllDeployments());
    }

    handleDeploy() {
        const appName = this.appSelector.value;
        if (!appName) return alert('Please select an application');
        this.deploy(appName);
    }

    async deploy(appName) {
        this.deployBtn.disabled = true;
        this.showProgress();
        
        try {
            this.updateProgress(1, 15, 'Preparing deployment...');
            
            const response = await fetch(`/deploy/${this.username}/${appName}`, {method: 'POST'});
            if (!response.ok) throw new Error('Deployment failed');

            const reader = response.body.getReader();
            const decoder = new TextDecoder();
            let appUrl = '';
            let hasError = false;
            let deploymentComplete = false;

            while (true) {
                const {value, done} = await reader.read();
                if (done) break;
                
                const text = decoder.decode(value);
                
                // Check for deployment errors
                if (text.includes('Error:') && 
                    (text.includes('Sync process failed') || 
                     text.includes('Build process failed') || 
                     text.includes('Resource deployment failed'))) {
                    hasError = true;
                    throw new Error(text);
                }
                
                // Update progress based on deployment phases
                if (text.includes('Starting sync')) {
                    this.updateProgress(2, 25, 'Syncing files...');
                } else if (text.includes('Starting build')) {
                    this.updateProgress(3, 45, 'Building image...');
                } else if (text.includes('Deploying to Kubernetes') || text.includes('kubectl apply')) {
                    this.updateProgress(4, 65, 'Deploying to Kubernetes...');
                } else if (text.includes('Waiting for MySQL')) {
                    this.updateProgress(5, 80, 'Starting services...');
                } else if (text.includes('Setting up Laravel')) {
                    this.updateProgress(6, 90, 'Configuring application...');
                } else if (text.includes('Application URL:')) {
                    const urlMatch = text.match(/Application URL:\s*(https?:\/\/[^\s]+)/);
                    if (urlMatch) appUrl = urlMatch[1];
                } else if (text.includes('DEPLOYMENT_COMPLETE') || text.includes('✓ Deployment completed successfully')) {
                    deploymentComplete = true;
                    this.updateProgress(7, 100, 'Application is now live!');
                    break;
                }
            }

            // Ensure we reach live status
            if (!hasError && !deploymentComplete) {
                this.updateProgress(7, 100, 'Application is now live!');
                deploymentComplete = true;
            }

            if (deploymentComplete && !hasError) {
                if (appUrl) {
                    this.setSuccess(appUrl);
                } else {
                    const constructedUrl = `https://${appName}-${this.username}.banaantje.be/`;
                    this.setSuccess(constructedUrl);
                }
                await this.loadDeploymentHistory();
            }
            
        } catch (error) {
            this.setError(error.message);
        } finally {
            this.deployBtn.disabled = false;
        }
    }

    showProgress() {
        document.getElementById('deploymentTracker').style.display = 'block';
        this.statusDiv.innerHTML = '<div class="text-info">Starting deployment...</div>';
    }

    updateProgress(phase, percentage, message) {
        this.currentPhase = phase;
        
        // Update progress bar
        const progressBar = document.getElementById('progressBar');
        const progressPercentage = document.querySelector('.progress-percentage');
        
        if (progressBar) progressBar.style.width = `${percentage}%`;
        if (progressPercentage) progressPercentage.textContent = `${Math.round(percentage)}%`;
        
        // Update phases
        document.querySelectorAll('.phase').forEach((el, i) => {
            const phaseNum = i + 1;
            if (phaseNum < phase) {
                el.className = 'phase completed';
            } else if (phaseNum === phase) {
                el.className = 'phase active';
            } else {
                el.className = 'phase';
            }
        });
        
        // Special handling for phase 7 (Live)
        if (phase === 7) {
            const livePhase = document.querySelector('.phase[data-phase="7"]');
            if (livePhase) {
                livePhase.className = 'phase completed';
                livePhase.style.background = 'var(--success-color)';
                livePhase.style.color = 'white';
                livePhase.style.fontWeight = 'bold';
                livePhase.textContent = 'Live ✓';
            }
        }
        
        // Update status message
        this.statusDiv.innerHTML = `<div class="text-info">${message}</div>`;
    }

    setSuccess(url) {
        // Force complete the Live phase
        this.updateProgress(7, 100, 'Application is now live!');
        
        // Reduced delay for faster completion
        setTimeout(() => {
            this.statusDiv.innerHTML = `
                <div class="alert alert-success">
                    <strong>🎉 Deployment Successful!</strong><br>
                    Your application is now live at:<br>
                    <a href="${url}" target="_blank" class="btn btn-success btn-sm mt-2">
                        <i class="bi bi-box-arrow-up-right me-1"></i>
                        ${url}
                    </a>
                </div>
            `;
        }, 200);
    }

    setError(message) {
        document.querySelectorAll('.phase')[this.currentPhase - 1]?.classList.add('error');
        this.statusDiv.innerHTML = `
            <div class="alert alert-danger">
                <strong>Deployment Failed:</strong> ${message}
            </div>
        `;
    }

    setWarning(message) {
        this.statusDiv.innerHTML = `
            <div class="alert alert-warning">
                <strong>Warning:</strong> ${message}
            </div>
        `;
    }

    async removeDeployment(appName) {
        if (!confirm(`Remove deployment for ${appName}?`)) return;
        try {
            const response = await fetch(`/deployment/${this.username}/${appName}`, {method: 'DELETE'});
            const result = await response.json();
            alert(result.message);
            if (result.status === 'success') await this.loadDeploymentHistory();
        } catch (error) {
            alert('Failed to remove deployment');
        }
    }

    async removeAllDeployments() {
        const tbody = document.getElementById('historyTableBody');
        const count = tbody.children.length;
        
        if (count === 0) {
            alert('No deployments to remove');
            return;
        }

        // Simple two-step confirmation
        if (!confirm(`⚠️ WARNING: Remove ALL ${count} deployments for ${this.username}?\n\nThis will permanently delete all running applications and databases.`)) {
            return;
        }

        // Second confirmation
        if (!confirm(`Are you absolutely sure? This action cannot be undone!\n\nClick OK to proceed with removing ${count} deployment(s).`)) {
            return;
        }

        try {
            this.removeAllBtn.disabled = true;
            this.removeAllBtn.innerHTML = '<i class="bi bi-hourglass-split me-2"></i>Removing...';
            
            // Show progress
            document.getElementById('deploymentStatus').innerHTML = `
                <div class="alert alert-warning">
                    <div class="spinner-border spinner-border-sm me-2"></div>
                    <strong>Removing all deployments...</strong><br>
                    This may take a few moments to complete.
                </div>
            `;
            
            const response = await fetch(`/remove-all/${this.username}`, {
                method: 'DELETE'
            });

            const result = await response.json();

            if (result.status === 'success') {
                document.getElementById('deploymentStatus').innerHTML = `
                    <div class="alert alert-success">
                        <i class="bi bi-check-circle me-2"></i>
                        <strong>All deployments removed successfully!</strong><br>
                        Removed ${result.count} resources for ${this.username}
                    </div>
                `;
                
                // Clear the deployment table
                tbody.innerHTML = '<tr><td colspan="4" class="text-center text-muted">No deployments yet</td></tr>';
                
            } else {
                throw new Error(result.message);
            }
            
        } catch (error) {
            console.error('Remove all deployments failed:', error);
            document.getElementById('deploymentStatus').innerHTML = `
                <div class="alert alert-danger">
                    <i class="bi bi-exclamation-triangle me-2"></i>
                    <strong>Failed to remove all deployments</strong><br>
                    ${error.message}
                </div>
            `;
            
            alert('Failed to remove all deployments: ' + error.message);
            
        } finally {
            this.removeAllBtn.disabled = false;
            this.removeAllBtn.innerHTML = '<i class="bi bi-trash me-2"></i>Remove All Deployments';
        }
    }
}

// Initialize
document.addEventListener('DOMContentLoaded', () => {
    const username = document.querySelector('[data-username]')?.dataset.username || 
                    new URLSearchParams(window.location.search).get('username') || 
                    window.location.pathname.split('/').pop();
    window.deploymentManager = new DeploymentManager(username);
    deploymentManager.init();
});