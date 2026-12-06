(function () {
	var body = document.body;
	if (!body) return;

	var isChristmas = body.classList.contains('seasonal-theme-christmas');
	var isNewYear = body.classList.contains('seasonal-theme-new_year');
	if (!isChristmas && !isNewYear) return;

	var layer = document.createElement('div');
	layer.id = 'seasonal-particles-layer';
	layer.setAttribute('aria-hidden', 'true');
	body.appendChild(layer);

	var count = window.innerWidth < 768 ? 22 : 42;
	var christmasChars = ['❄', '❅', '❆', '•'];
	var newYearChars = ['✦', '★', '✧', '•'];
	var newYearColors = ['#facc15', '#fef08a', '#38bdf8', '#f472b6', '#ffffff'];

	for (var i = 0; i < count; i++) {
		var el = document.createElement('span');
		el.className = 'seasonal-particle';

		if (isChristmas) {
			el.textContent = christmasChars[i % christmasChars.length];
			el.style.color = i % 5 === 0 ? '#fde68a' : '#ffffff';
			el.style.textShadow = '0 0 6px rgba(255,255,255,0.75)';
		} else {
			el.textContent = newYearChars[i % newYearChars.length];
			el.style.color = newYearColors[i % newYearColors.length];
			el.style.textShadow = '0 0 8px rgba(250,204,21,0.85)';
		}

		var size = 10 + Math.floor(Math.random() * 12);
		var left = Math.random() * 100;
		var duration = 6 + Math.random() * 8;
		var delay = -(Math.random() * duration);
		var drift = Math.round((Math.random() - 0.5) * 70) + 'px';

		el.style.fontSize = size + 'px';
		el.style.left = left.toFixed(2) + '%';
		el.style.animationDuration = duration.toFixed(2) + 's';
		el.style.animationDelay = delay.toFixed(2) + 's';
		el.style.setProperty('--drift', drift);

		layer.appendChild(el);
	}
})();
