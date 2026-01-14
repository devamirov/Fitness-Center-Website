// ========================================
// MOOV GYM - Payment System
// ========================================

document.addEventListener('DOMContentLoaded', function() {
    
    // Elements
    const planCards = document.querySelectorAll('.plan-card');
    const continueToPaymentBtn = document.getElementById('continueToPayment');
    const continueToReceiptBtn = document.getElementById('continueToReceipt');
    const planSelection = document.getElementById('planSelection');
    const whishPayment = document.getElementById('whishPayment');
    const receiptUpload = document.getElementById('receiptUpload');
    const uploadArea = document.getElementById('uploadArea');
    const receiptFile = document.getElementById('receiptFile');
    const previewContainer = document.getElementById('previewContainer');
    const previewImage = document.getElementById('previewImage');
    const receiptForm = document.getElementById('receiptForm');
    const successModal = document.getElementById('successModal');
    
    // Steps
    const step2 = document.getElementById('step2');
    const step3 = document.getElementById('step3');
    
    let selectedPlan = null;
    let selectedPrice = 0;
    let receiptData = null;
    
    // Get plan from URL if present
    const urlParams = new URLSearchParams(window.location.search);
    const planFromUrl = urlParams.get('plan');
    
    if (planFromUrl) {
        const planCard = document.querySelector(`[data-plan="${planFromUrl}"]`);
        if (planCard) {
            planCard.click();
        }
    }
    
    // ========================================
    // Step 1: Plan Selection
    // ========================================
    
    planCards.forEach(card => {
        card.addEventListener('click', function() {
            // Remove selected class from all cards
            planCards.forEach(c => c.classList.remove('selected'));
            
            // Add selected class to clicked card
            this.classList.add('selected');
            
            // Get plan details
            selectedPlan = this.dataset.plan;
            selectedPrice = this.dataset.price;
            const duration = this.dataset.duration;
            
            // Store duration for display
            window.selectedDuration = duration;
            
            // Enable continue button
            continueToPaymentBtn.disabled = false;
            
            console.log('Selected plan:', selectedPlan, 'Price:', selectedPrice, 'Duration:', duration);
        });
    });
    
    // Continue to payment
    if (continueToPaymentBtn) {
        continueToPaymentBtn.addEventListener('click', function() {
            if (!selectedPlan) {
                showNotification('Please select a membership plan', 'error');
                return;
            }
            
            // Hide plan selection
            planSelection.style.display = 'none';
            
            // Show Whish payment
            whishPayment.style.display = 'block';
            
            // Update payment details
            const duration = window.selectedDuration || '';
            document.getElementById('selectedPlanName').textContent = selectedPlan.charAt(0).toUpperCase() + selectedPlan.slice(1) + (duration ? ' (' + duration + ')' : '');
            document.getElementById('amountToPay').textContent = '$' + selectedPrice;
            
            // Activate step 2
            step2.classList.add('active');
            
            // Scroll to top
            window.scrollTo({ top: 0, behavior: 'smooth' });
        });
    }
    
    // ========================================
    // Step 2: Payment Confirmation
    // ========================================
    
    if (continueToReceiptBtn) {
        continueToReceiptBtn.addEventListener('click', function() {
            // Hide Whish payment
            whishPayment.style.display = 'none';
            
            // Show receipt upload
            receiptUpload.style.display = 'block';
            
            // Activate step 3
            step3.classList.add('active');
            
            // Scroll to top
            window.scrollTo({ top: 0, behavior: 'smooth' });
        });
    }
    
    // ========================================
    // Step 3: Receipt Upload
    // ========================================
    
    // Click to upload
    if (uploadArea) {
        uploadArea.addEventListener('click', function() {
            receiptFile.click();
        });
    }
    
    // Drag and drop
    if (uploadArea) {
        uploadArea.addEventListener('dragover', function(e) {
            e.preventDefault();
            this.classList.add('dragover');
        });
        
        uploadArea.addEventListener('dragleave', function(e) {
            e.preventDefault();
            this.classList.remove('dragover');
        });
        
        uploadArea.addEventListener('drop', function(e) {
            e.preventDefault();
            this.classList.remove('dragover');
            
            const files = e.dataTransfer.files;
            if (files.length > 0) {
                handleFileUpload(files[0]);
            }
        });
    }
    
    // File input change
    if (receiptFile) {
        receiptFile.addEventListener('change', function(e) {
            if (this.files.length > 0) {
                handleFileUpload(this.files[0]);
            }
        });
    }
    
    // Handle file upload
    function handleFileUpload(file) {
        // Validate file
        if (!file.type.startsWith('image/')) {
            showNotification('Please upload an image file', 'error');
            return;
        }
        
        if (file.size > 5 * 1024 * 1024) { // 5MB
            showNotification('File size must be less than 5MB', 'error');
            return;
        }
        
        // Read file
        const reader = new FileReader();
        
        reader.onload = function(e) {
            receiptData = e.target.result;
            previewImage.src = receiptData;
            previewContainer.classList.add('active');
            uploadArea.style.display = 'none';
        };
        
        reader.readAsDataURL(file);
    }
    
    // Remove receipt
    window.removeReceipt = function() {
        receiptData = null;
        previewImage.src = '';
        previewContainer.classList.remove('active');
        uploadArea.style.display = 'block';
        receiptFile.value = '';
    };
    
    // ========================================
    // Form Submission
    // ========================================
    
    if (receiptForm) {
        receiptForm.addEventListener('submit', function(e) {
            e.preventDefault();
            
            // Get form data
            const name = document.getElementById('memberName').value;
            const email = document.getElementById('memberEmail').value;
            const phone = document.getElementById('memberPhone').value;
            
            if (!receiptData) {
                showNotification('Please upload your payment receipt', 'error');
                return;
            }
            
            // Create payment record
            const paymentRecord = {
                id: Date.now(),
                timestamp: new Date().toISOString(),
                name: name,
                email: email,
                phone: phone,
                plan: selectedPlan,
                amount: selectedPrice,
                receipt: receiptData,
                status: 'pending'
            };
            
            // Save to localStorage (in production, send to backend)
            savePaymentRecord(paymentRecord);
            
            // Show success modal
            successModal.classList.add('active');
            
            // Send email notification (in production)
            console.log('Payment record saved:', paymentRecord);
        });
    }
    
    // ========================================
    // Local Storage Functions
    // ========================================
    
    function savePaymentRecord(record) {
        let payments = JSON.parse(localStorage.getItem('moov_payments')) || [];
        payments.push(record);
        localStorage.setItem('moov_payments', JSON.stringify(payments));
    }
    
    // ========================================
    // Utility Functions
    // ========================================
    
    window.copyToClipboard = function(text) {
        navigator.clipboard.writeText(text).then(function() {
            showNotification('Copied to clipboard!', 'success');
        }, function() {
            showNotification('Failed to copy', 'error');
        });
    };
    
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
    
    window.closeModal = function() {
        successModal.classList.remove('active');
    };
    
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

