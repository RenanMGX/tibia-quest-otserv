/**
 * Admin Panel JavaScript
 * Handles common admin panel interactions
 */

(function() {
	'use strict';

	const AdminPanel = {
		init: function() {
			this.setupEventListeners();
			this.setupMobileMenu();
			this.setupFormValidation();
			this.setupDeleteConfirmation();
		},

		setupEventListeners: function() {
			// Add event listeners for common admin actions
			document.addEventListener('DOMContentLoaded', () => {
				this.setupFormValidation();
			});
		},

		setupMobileMenu: function() {
			// Mobile menu toggle
			const toggleBtn = document.querySelector('.admin-menu-toggle');
			const sidebar = document.querySelector('.admin-sidebar');

			if(toggleBtn && sidebar) {
				toggleBtn.addEventListener('click', () => {
					sidebar.classList.toggle('mobile-visible');
				});

				// Close menu when clicking outside
				document.addEventListener('click', (e) => {
					if(!e.target.closest('.admin-sidebar') && !e.target.closest('.admin-menu-toggle')) {
						sidebar.classList.remove('mobile-visible');
					}
				});
			}
		},

		setupFormValidation: function() {
			const forms = document.querySelectorAll('.admin-form');

			forms.forEach(form => {
				form.addEventListener('submit', (e) => {
					if(!this.validateForm(form)) {
						e.preventDefault();
					}
				});
			});
		},

		validateForm: function(form) {
			let isValid = true;

			// Check required fields
			const requiredFields = form.querySelectorAll('[required]');
			requiredFields.forEach(field => {
				if(!field.value.trim()) {
					this.showFieldError(field, 'Este campo é obrigatório');
					isValid = false;
				}
			});

			// Check email fields
			const emailFields = form.querySelectorAll('input[type="email"]');
			emailFields.forEach(field => {
				if(field.value.trim() && !this.isValidEmail(field.value)) {
					this.showFieldError(field, 'Email inválido');
					isValid = false;
				}
			});

			// Check password fields
			const passwordFields = form.querySelectorAll('input[type="password"]');
			passwordFields.forEach(field => {
				if(field.value.length > 0 && field.minLength && field.value.length < field.minLength) {
					this.showFieldError(field, `Mínimo ${field.minLength} caracteres`);
					isValid = false;
				}
			});

			return isValid;
		},

		showFieldError: function(field, message) {
			field.classList.add('error');
			field.setAttribute('title', message);

			// Remove error class on user input
			field.addEventListener('input', () => {
				field.classList.remove('error');
			}, { once: true });
		},

		isValidEmail: function(email) {
			const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
			return emailRegex.test(email);
		},

		setupDeleteConfirmation: function() {
			// Add confirmation to delete links
			const deleteLinks = document.querySelectorAll('a[href*="delete"], a[href*="remove"]');

			deleteLinks.forEach(link => {
				link.addEventListener('click', (e) => {
					if(!confirm('Tem certeza que deseja deletar este item? Esta ação não pode ser desfeita.')) {
						e.preventDefault();
					}
				});
			});
		},

		showNotification: function(message, type = 'info') {
			const container = document.querySelector('.admin-notifications') || this.createNotificationContainer();
			const notification = document.createElement('div');
			notification.className = `notification notification-${type}`;
			notification.textContent = message;

			container.appendChild(notification);

			// Auto-remove after 5 seconds
			setTimeout(() => {
				notification.remove();
			}, 5000);
		},

		createNotificationContainer: function() {
			const container = document.createElement('div');
			container.className = 'admin-notifications';
			container.style.cssText = `
				position: fixed;
				top: 20px;
				right: 20px;
				z-index: 1000;
				max-width: 400px;
			`;
			document.body.appendChild(container);
			return container;
		},

		// Utility functions
		formatDate: function(dateString) {
			const date = new Date(dateString);
			const options = { year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit' };
			return date.toLocaleDateString('pt-BR', options);
		},

		// AJAX helper
		ajax: function(url, options = {}) {
			const method = options.method || 'GET';
			const data = options.data || null;
			const headers = options.headers || {};

			const config = {
				method: method,
				headers: {
					'Content-Type': 'application/json',
					...headers
				}
			};

			if(data && method !== 'GET') {
				config.body = JSON.stringify(data);
			}

			return fetch(url, config)
				.then(response => {
					if(!response.ok) {
						throw new Error(`HTTP error! status: ${response.status}`);
					}
					return response.json();
				})
				.catch(error => {
					this.showNotification('Erro ao processar requisição: ' + error.message, 'error');
					throw error;
				});
		}
	};

	// Initialize when DOM is ready
	if(document.readyState === 'loading') {
		document.addEventListener('DOMContentLoaded', () => AdminPanel.init());
	} else {
		AdminPanel.init();
	}

	// Expose globally if needed
	window.AdminPanel = AdminPanel;
})();

/* Additional styles for admin panel JavaScript features */
<style>
.error {
	border-color: #dc3545 !important;
	background-color: #fff5f5 !important;
}

.admin-notifications {
	position: fixed;
	top: 20px;
	right: 20px;
	z-index: 1000;
	max-width: 400px;
}

.notification {
	background: white;
	border: 1px solid #ddd;
	border-radius: 4px;
	padding: 12px 15px;
	margin-bottom: 10px;
	box-shadow: 0 2px 8px rgba(0,0,0,0.15);
	animation: slideInRight 0.3s ease-in;
}

@keyframes slideInRight {
	from {
		transform: translateX(100%);
		opacity: 0;
	}
	to {
		transform: translateX(0);
		opacity: 1;
	}
}

.notification-success {
	border-left: 4px solid #28a745;
	background-color: #d4edda;
	color: #155724;
}

.notification-error {
	border-left: 4px solid #dc3545;
	background-color: #f8d7da;
	color: #721c24;
}

.notification-info {
	border-left: 4px solid #17a2b8;
	background-color: #d1ecf1;
	color: #0c5460;
}

.notification-warning {
	border-left: 4px solid #ffc107;
	background-color: #fff3cd;
	color: #856404;
}
</style>
