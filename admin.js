// ========================================
// MOOV GYM - Admin Dashboard
// ========================================

document.addEventListener('DOMContentLoaded', function() {
    
    loadReceipts();
    updateStats();
    
    // ========================================
    // Filter Functionality
    // ========================================
    
    const filterBtns = document.querySelectorAll('.filter-btn');
    
    filterBtns.forEach(btn => {
        btn.addEventListener('click', function() {
            // Update active state
            filterBtns.forEach(b => b.classList.remove('active'));
            this.classList.add('active');
            
            // Filter receipts
            const filter = this.dataset.filter;
            loadReceipts(filter);
        });
    });
    
    // ========================================
    // Load Receipts
    // ========================================
    
    function loadReceipts(filter = 'all') {
        const payments = JSON.parse(localStorage.getItem('moov_payments')) || [];
        const container = document.getElementById('receiptsContainer');
        
        // Filter payments
        let filteredPayments = payments;
        if (filter !== 'all') {
            filteredPayments = payments.filter(p => p.status === filter);
        }
        
        // Sort by timestamp (newest first)
        filteredPayments.sort((a, b) => b.timestamp.localeCompare(a.timestamp));
        
        if (filteredPayments.length === 0) {
            container.innerHTML = `
                <div class="empty-state">
                    <h3>No ${filter === 'all' ? '' : filter} receipts found</h3>
                    <p>Payment receipts will appear here once customers submit them</p>
                </div>
            `;
            return;
        }
        
        // Generate receipt cards
        container.innerHTML = filteredPayments.map(payment => `
            <div class="receipt-card" data-id="${payment.id}">
                <div class="receipt-header">
                    <div class="receipt-info">
                        <h3>${payment.name}</h3>
                        <div class="receipt-meta">
                            <span>📅 ${formatDate(payment.timestamp)}</span>
                            <span>📞 ${payment.phone}</span>
                            <span>📧 ${payment.email}</span>
                        </div>
                    </div>
                    <div>
                        <span class="receipt-status status-${payment.status}">
                            ${payment.status.toUpperCase()}
                        </span>
                    </div>
                </div>
                
                <div class="receipt-body">
                    <div class="receipt-details">
                        <div class="detail-row">
                            <span class="detail-label">Membership Plan:</span>
                            <span class="detail-value">${payment.plan.charAt(0).toUpperCase() + payment.plan.slice(1)}</span>
                        </div>
                        <div class="detail-row">
                            <span class="detail-label">Amount Paid:</span>
                            <span class="detail-value" style="color: var(--magenta-primary);">$${payment.amount}</span>
                        </div>
                        <div class="detail-row">
                            <span class="detail-label">Payment ID:</span>
                            <span class="detail-value">#${payment.id}</span>
                        </div>
                    </div>
                    
                    <div class="receipt-image-container">
                        <h4 style="color: var(--magenta-primary); margin-bottom: 1rem;">Payment Receipt</h4>
                        <img src="${payment.receipt}" alt="Receipt" class="receipt-image" onclick="viewImage('${payment.receipt}')">
                        <p style="color: var(--light-gray); font-size: 0.9rem; margin-top: 0.5rem;">Click to enlarge</p>
                    </div>
                </div>
                
                <div class="receipt-actions">
                    ${payment.status === 'pending' ? `
                        <button class="action-btn btn-approve" onclick="updateStatus(${payment.id}, 'approved')">
                            ✓ Approve
                        </button>
                        <button class="action-btn btn-reject" onclick="updateStatus(${payment.id}, 'rejected')">
                            ✗ Reject
                        </button>
                    ` : ''}
                    <button class="action-btn btn-delete" onclick="deleteReceipt(${payment.id})">
                        🗑️ Delete
                    </button>
                </div>
            </div>
        `).join('');
    }
    
    // ========================================
    // Update Statistics
    // ========================================
    
    function updateStats() {
        const payments = JSON.parse(localStorage.getItem('moov_payments')) || [];
        
        const total = payments.length;
        const pending = payments.filter(p => p.status === 'pending').length;
        const approved = payments.filter(p => p.status === 'approved').length;
        const revenue = payments.filter(p => p.status === 'approved')
            .reduce((sum, p) => sum + parseFloat(p.amount), 0);
        
        document.getElementById('totalReceipts').textContent = total;
        document.getElementById('pendingReceipts').textContent = pending;
        document.getElementById('approvedReceipts').textContent = approved;
        document.getElementById('totalRevenue').textContent = '$' + revenue.toFixed(0);
    }
    
    // ========================================
    // Receipt Actions
    // ========================================
    
    window.updateStatus = function(id, newStatus) {
        const payments = JSON.parse(localStorage.getItem('moov_payments')) || [];
        const paymentIndex = payments.findIndex(p => p.id === id);
        
        if (paymentIndex !== -1) {
            payments[paymentIndex].status = newStatus;
            localStorage.setItem('moov_payments', JSON.stringify(payments));
            
            showNotification(`Receipt ${newStatus}!`, 'success');
            loadReceipts();
            updateStats();
        }
    };
    
    window.deleteReceipt = function(id) {
        if (confirm('Are you sure you want to delete this receipt? This action cannot be undone.')) {
            let payments = JSON.parse(localStorage.getItem('moov_payments')) || [];
            payments = payments.filter(p => p.id !== id);
            localStorage.setItem('moov_payments', JSON.stringify(payments));
            
            showNotification('Receipt deleted', 'success');
            loadReceipts();
            updateStats();
        }
    };
    
    window.viewImage = function(imageSrc) {
        const modal = document.getElementById('imageModal');
        const modalImage = document.getElementById('modalImage');
        
        modalImage.src = imageSrc;
        modal.classList.add('active');
    };
    
    window.closeImageModal = function() {
        document.getElementById('imageModal').classList.remove('active');
    };
    
    window.exportReceipts = function() {
        const payments = JSON.parse(localStorage.getItem('moov_payments')) || [];
        
        if (payments.length === 0) {
            showNotification('No receipts to export', 'error');
            return;
        }
        
        // Prepare data for export (without image data for CSV)
        const exportData = payments.map(p => ({
            ID: p.id,
            Date: formatDate(p.timestamp),
            Name: p.name,
            Email: p.email,
            Phone: p.phone,
            Plan: p.plan,
            Amount: '$' + p.amount,
            Status: p.status
        }));
        
        // Convert to CSV
        const csv = convertToCSV(exportData);
        
        // Download
        const blob = new Blob([csv], { type: 'text/csv' });
        const url = window.URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = `moov-gym-receipts-${new Date().toISOString().split('T')[0]}.csv`;
        a.click();
        
        showNotification('Data exported successfully!', 'success');
    };
    
    // ========================================
    // Utility Functions
    // ========================================
    
    function formatDate(timestamp) {
        const date = new Date(timestamp);
        return date.toLocaleDateString('en-US', {
            year: 'numeric',
            month: 'short',
            day: 'numeric',
            hour: '2-digit',
            minute: '2-digit'
        });
    }
    
    function convertToCSV(data) {
        if (data.length === 0) return '';
        
        const headers = Object.keys(data[0]);
        const csvRows = [];
        
        // Add headers
        csvRows.push(headers.join(','));
        
        // Add data
        data.forEach(row => {
            const values = headers.map(header => {
                const value = row[header];
                return `"${value}"`;
            });
            csvRows.push(values.join(','));
        });
        
        return csvRows.join('\n');
    }
    
    function showNotification(message, type = 'success') {
        const notification = document.createElement('div');
        notification.className = `notification ${type}`;
        notification.textContent = message;
        
        notification.style.cssText = `
            position: fixed;
            top: 100px;
            right: 20px;
            background: ${type === 'success' ? '#E91E8C' : '#ff4444'};
            color: white;
            padding: 1rem 2rem;
            border-radius: 10px;
            font-weight: 600;
            z-index: 3000;
            animation: slideInRight 0.3s ease;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.3);
        `;
        
        document.body.appendChild(notification);
        
        setTimeout(() => {
            notification.style.animation = 'slideOutRight 0.3s ease';
            setTimeout(() => {
                notification.remove();
            }, 300);
        }, 3000);
    }
    
    // ========================================
    // Navigation
    // ========================================
    
    const navToggle = document.getElementById('navToggle');
    const navMenu = document.getElementById('navMenu');
    
    if (navToggle) {
        navToggle.addEventListener('click', () => {
            navMenu.classList.toggle('active');
        });
    }
    
    // Close image modal on click outside
    document.getElementById('imageModal').addEventListener('click', function(e) {
        if (e.target === this) {
            closeImageModal();
        }
    });
});

// Add CSS for animations
const style = document.createElement('style');
style.textContent = `
    @keyframes slideInRight {
        from {
            transform: translateX(400px);
            opacity: 0;
        }
        to {
            transform: translateX(0);
            opacity: 1;
        }
    }
    
    @keyframes slideOutRight {
        from {
            transform: translateX(0);
            opacity: 1;
        }
        to {
            transform: translateX(400px);
            opacity: 0;
        }
    }
`;
document.head.appendChild(style);

