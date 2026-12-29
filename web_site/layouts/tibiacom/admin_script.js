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
			this.setupItemSearch();
			this.setupQuickNavigation();
			this.setupMultiItemSender();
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

		setupItemSearch: function() {
			const input = document.getElementById('item-search-input');
			if(!input)
				return;

			const results = document.getElementById('item-search-results');
			const empty = document.getElementById('item-search-empty');
			const status = document.getElementById('item-search-status');
			let timer = null;
			let requestId = 0;

			const setStatus = (message, loading = false) => {
				status.textContent = message;
				status.classList.toggle('loading', loading);
			};

			const escapeText = (value) => String(value == null ? '' : value);

			const formatAttributes = (attributes) => {
				if(!attributes || typeof attributes !== 'object')
					return [];

				return Object.keys(attributes).map((key) => ({
					key: key,
					value: escapeText(attributes[key])
				}));
			};

			const renderItem = (item) => {
				const card = document.createElement('article');
				card.className = 'item-search-card';

				const imageWrap = document.createElement('div');
				imageWrap.className = 'item-search-image';
				const image = document.createElement('img');
				image.alt = '';
				image.loading = 'lazy';
				const imgVer = input.dataset.itemImageVersion ? ('?v=' + encodeURIComponent(input.dataset.itemImageVersion)) : '';
				image.src = input.dataset.itemImageUrl + item.id + input.dataset.itemImageExtension + imgVer;
				image.onerror = () => {
					image.onerror = null;
					image.src = input.dataset.itemImageUrl + 'blank.gif';
				};
				imageWrap.appendChild(image);

				const body = document.createElement('div');
				body.className = 'item-search-card-body';

				const title = document.createElement('div');
				title.className = 'item-search-card-title';
				const name = document.createElement('h3');
				name.textContent = (item.article ? item.article + ' ' : '') + item.name;
				const idBadges = document.createElement('div');
				idBadges.className = 'item-search-id-group';
				const id = document.createElement('button');
				id.type = 'button';
				id.className = 'item-search-id';
				id.textContent = 'Server ID ' + item.id;
				id.title = 'Copiar Server ID ' + item.id;
				id.addEventListener('click', () => {
					if(navigator.clipboard)
						navigator.clipboard.writeText(String(item.id));
					setStatus('Server ID ' + item.id + ' copiado');
				});
				idBadges.appendChild(id);
				if(item.clientId)
				{
					const cid = document.createElement('button');
					cid.type = 'button';
					cid.className = 'item-search-id item-search-id--client';
					cid.textContent = 'Bot/Client ' + item.clientId;
					cid.title = 'Copiar Client ID (Bot) ' + item.clientId;
					cid.addEventListener('click', () => {
						if(navigator.clipboard)
							navigator.clipboard.writeText(String(item.clientId));
						setStatus('Client ID ' + item.clientId + ' copiado');
					});
					idBadges.appendChild(cid);
				}
				title.appendChild(name);
				title.appendChild(idBadges);

				const attributes = formatAttributes(item.attributes);
				const description = attributes.find((attribute) => attribute.key.toLowerCase() === 'description');
				const weight = attributes.find((attribute) => attribute.key.toLowerCase() === 'weight');

				const details = document.createElement('dl');
				details.className = 'item-search-details';

				if(weight)
				{
					const grams = Number(weight.value);
					const weightText = Number.isFinite(grams)
						? (grams / 100).toFixed(2) + ' oz'
						: weight.value;
					const term = document.createElement('dt');
					const detail = document.createElement('dd');
					term.textContent = 'Peso';
					detail.textContent = weightText;
					details.appendChild(term);
					details.appendChild(detail);
				}

				if(description)
				{
					const term = document.createElement('dt');
					const detail = document.createElement('dd');
					term.textContent = 'Descrição';
					detail.textContent = description.value;
					details.appendChild(term);
					details.appendChild(detail);
				}

				const otherAttributes = attributes.filter((attribute) =>
					!['description', 'weight'].includes(attribute.key.toLowerCase())
				);
				otherAttributes.slice(0, 8).forEach((attribute) => {
					const term = document.createElement('dt');
					const detail = document.createElement('dd');
					term.textContent = attribute.key;
					detail.textContent = attribute.value;
					details.appendChild(term);
					details.appendChild(detail);
				});

				body.appendChild(title);
				if(details.children.length)
					body.appendChild(details);
				card.appendChild(imageWrap);
				card.appendChild(body);
				return card;
			};

			const render = (items) => {
				results.replaceChildren();
				if(!items.length)
				{
					empty.textContent = 'Nenhum item encontrado.';
					empty.style.display = 'block';
					setStatus('0 resultados');
					return;
				}

				empty.style.display = 'none';
				items.forEach((item) => results.appendChild(renderItem(item)));
				setStatus(items.length + (items.length === 1 ? ' resultado' : ' resultados'));
			};

			const search = async () => {
				const query = input.value.trim();
				const currentRequest = ++requestId;
				if(query.length < 1)
				{
					results.replaceChildren();
					empty.textContent = 'Digite pelo menos uma letra ou um ID para pesquisar.';
					empty.style.display = 'block';
					setStatus('');
					return;
				}

				empty.style.display = 'none';
				setStatus('Pesquisando...', true);

				try
				{
					const separator = input.dataset.itemSearchUrl.includes('?') ? '&' : '?';
					const response = await fetch(input.dataset.itemSearchUrl + separator + 'q=' + encodeURIComponent(query), {
						headers: { 'X-Requested-With': 'XMLHttpRequest' },
						cache: 'no-store'
					});
					if(!response.ok)
						throw new Error('Falha na consulta');
					const data = await response.json();
					if(currentRequest === requestId)
						render(Array.isArray(data.items) ? data.items : []);
				}
				catch(error)
				{
					if(currentRequest === requestId)
					{
						results.replaceChildren();
						empty.textContent = 'Não foi possível consultar os itens.';
						empty.style.display = 'block';
						setStatus('Erro');
					}
				}
			};

			input.addEventListener('input', () => {
				clearTimeout(timer);
				timer = setTimeout(search, 160);
			});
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
		},

		setupQuickNavigation: function() {
			const searchInput = document.getElementById('adminQuickJump');
			const tabsContainer = document.getElementById('adminNavTabs');
			if(searchInput && tabsContainer) {
				const tabs = Array.from(tabsContainer.querySelectorAll('.admin-tibia-tab'));
				searchInput.addEventListener('input', () => {
					const term = searchInput.value.trim().toLowerCase();
					tabs.forEach(tab => {
						const haystack = (tab.getAttribute('data-module-name') || tab.textContent || '').toLowerCase();
						tab.classList.toggle('is-hidden', term !== '' && haystack.indexOf(term) === -1);
					});
				});
				searchInput.addEventListener('keydown', (e) => {
					if(e.key === 'Enter') {
						const firstVisible = tabs.find(t => !t.classList.contains('is-hidden'));
						if(firstVisible) {
							window.location.href = firstVisible.href;
						}
					}
				});
			}

			const mobileSelect = document.getElementById('adminMobileSelect');
			if(mobileSelect) {
				mobileSelect.addEventListener('change', () => {
					if(mobileSelect.value) {
						window.location.href = mobileSelect.value;
					}
				});
			}
		},

		setupMultiItemSender: function() {
			const addBtn = document.getElementById('adminAddItemRow');
			const container = document.getElementById('adminItemRows');
			if(!addBtn || !container) {
				return;
			}

			const updateRemoveButtons = () => {
				const rows = container.querySelectorAll('.admin-item-row');
				rows.forEach(row => {
					const remBtn = row.querySelector('.admin-remove-item-row');
					if(remBtn) {
						remBtn.style.display = rows.length > 1 ? 'inline-block' : 'none';
					}
				});
			};

			addBtn.addEventListener('click', () => {
				const firstRow = container.querySelector('.admin-item-row');
				if(!firstRow) {
					return;
				}
				const clone = firstRow.cloneNode(true);
				clone.querySelectorAll('input').forEach(input => {
					if(input.name === 'item_count[]') {
						input.value = '1';
					} else {
						input.value = '';
					}
				});
				container.appendChild(clone);
				updateRemoveButtons();
			});

			container.addEventListener('click', (e) => {
				if(e.target.classList.contains('admin-remove-item-row')) {
					const row = e.target.closest('.admin-item-row');
					if(row && container.querySelectorAll('.admin-item-row').length > 1) {
						row.remove();
						updateRemoveButtons();
					}
				}
			});

			updateRemoveButtons();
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
