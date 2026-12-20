<?php
if(!defined('INITIALIZED'))
	exit;

// CONFIG
$auctionDaysDefault = 3;

$vdark = $config['site']['vdarkborder'];
$dark  = $config['site']['darkborder'];
$light = $config['site']['lightborder'];

function houseTimeToEndString($end)
{
	$timeLeft = (int)$end - time();
	if($timeLeft <= 0)
		return 'auction finished';
	elseif($timeLeft >= 86400)
	{
		$d = floor($timeLeft / 86400);
		return $d . ($d == 1 ? ' day left' : ' days left');
	}
	elseif($timeLeft >= 3600)
	{
		$h = floor($timeLeft / 3600);
		return $h . ($h == 1 ? ' hour left' : ' hours left');
	}
	elseif($timeLeft >= 60)
	{
		$m = floor($timeLeft / 60);
		return $m . ($m == 1 ? ' minute left' : ' minutes left');
	}
	else
		return $timeLeft . ($timeLeft == 1 ? ' second left' : ' seconds left');
}

function houseGetTownName($townId, $townsList)
{
	if(isset($townsList[$townId]))
		return $townsList[$townId];
	return 'Town #' . (int)$townId;
}

function houseFormatBeds($beds)
{
	$beds = (int)$beds;
	return $beds . ($beds === 1 ? ' bed' : ' beds');
}

function houseBoxMessage($title, $htmlBody, $layoutName, $isError = false)
{
	$color = $isError ? '#b30000' : '#006600';
	return '<div class="TableContainer">
		<table class="Table1" cellpadding="0" cellspacing="0">
			<div class="CaptionContainer">
				<div class="CaptionInnerContainer">
					<span class="CaptionEdgeLeftTop" style="background-image:url('.$layoutName.'/images/content/box-frame-edge.gif);"></span>
					<span class="CaptionEdgeRightTop" style="background-image:url('.$layoutName.'/images/content/box-frame-edge.gif);"></span>
					<span class="CaptionBorderTop" style="background-image:url('.$layoutName.'/images/content/table-headline-border.gif);"></span>
					<span class="CaptionVerticalLeft" style="background-image:url('.$layoutName.'/images/content/box-frame-vertical.gif);"></span>
					<div class="Text">'.htmlspecialchars($title).'</div>
					<span class="CaptionVerticalRight" style="background-image:url('.$layoutName.'/images/content/box-frame-vertical.gif);"></span>
					<span class="CaptionBorderBottom" style="background-image:url('.$layoutName.'/images/content/table-headline-border.gif);"></span>
					<span class="CaptionEdgeLeftBottom" style="background-image:url('.$layoutName.'/images/content/box-frame-edge.gif);"></span>
					<span class="CaptionEdgeRightBottom" style="background-image:url('.$layoutName.'/images/content/box-frame-edge.gif);"></span>
				</div>
			</div>
			<tr>
				<td>
					<div class="InnerTableContainer">
						<table style="width:100%;"><tr><td style="color:'.$color.';">'.$htmlBody.'</td></tr></table>
					</div>
				</td>
			</tr>
		</table>
	</div>';
}

$action = isset($action) ? (string)$action : '';

if($action == '')
{
	$houses_town  = isset($_REQUEST['town']) ? (int)$_REQUEST['town'] : 0;
	$houses_owner = isset($_REQUEST['owner']) ? (int)$_REQUEST['owner'] : 0;
	$houses_order = isset($_REQUEST['order']) ? (int)$_REQUEST['order'] : 0;
	$houses_search = isset($_REQUEST['search']) ? trim((string)$_REQUEST['search']) : '';
	$show_id      = isset($_GET['show']) ? (int)$_GET['show'] : 0;

	if($houses_town > 0 && !isset($towns_list[$houses_town]))
		$houses_town = 0;

	##-- List Houses --##
	if($show_id <= 0)
	{
		// Single optimized query with owner & highest_bidder names
		$allHousesRaw = $SQL->query('
			SELECT h.*, p_owner.name AS owner_name, p_bidder.name AS bidder_name
			FROM houses h
			LEFT JOIN players p_owner ON h.owner = p_owner.id
			LEFT JOIN players p_bidder ON h.highest_bidder = p_bidder.id
			ORDER BY h.name ASC
		')->fetchAll(PDO::FETCH_ASSOC);

		$now = time();
		$townCounts = array();
		$totalCount = 0;
		$freeCount = 0;
		$auctionCount = 0;
		$rentedCount = 0;
		$housesData = array();

		foreach($allHousesRaw as $h)
		{
			$tid = (int)$h['town_id'];
			if(!isset($townCounts[$tid]))
				$townCounts[$tid] = 0;
			$townCounts[$tid]++;
			$totalCount++;

			$ownerId = (int)$h['owner'];
			$bidderId = (int)$h['highest_bidder'];
			$bidEnd = (int)$h['bid_end'];
			$lastBid = (int)$h['last_bid'];

			if($ownerId > 0)
			{
				$state = 'rented';
				$rentedCount++;
			}
			elseif($bidderId > 0)
			{
				$state = 'auction';
				$auctionCount++;
			}
			else
			{
				$state = 'free';
				$freeCount++;
			}

			$housesData[] = array(
				'id' => (int)$h['id'],
				'name' => (string)$h['name'],
				'town_id' => $tid,
				'town' => houseGetTownName($tid, $towns_list),
				'size' => (int)$h['size'],
				'beds' => (int)$h['beds'],
				'rent' => (int)$h['rent'],
				'owner_id' => $ownerId,
				'owner_name' => $h['owner_name'] !== null ? (string)$h['owner_name'] : '',
				'bidder_id' => $bidderId,
				'bidder_name' => $h['bidder_name'] !== null ? (string)$h['bidder_name'] : '',
				'last_bid' => $lastBid,
				'bid_end' => $bidEnd,
				'state' => $state
			);
		}

		// Build towns dropdown list (include all configured towns that have houses, plus any extra DB town_ids)
		$townOptions = array();
		if(is_array($towns_list))
		{
			foreach($towns_list as $tid => $tname)
			{
				if(isset($townCounts[$tid]) && $townCounts[$tid] > 0)
					$townOptions[$tid] = $tname . ' (' . $townCounts[$tid] . ')';
			}
		}
		foreach($townCounts as $tid => $cnt)
		{
			if(!isset($townOptions[$tid]))
				$townOptions[$tid] = houseGetTownName($tid, $towns_list) . ' (' . $cnt . ')';
		}

		$initialStateFilter = 'all';
		if($houses_owner === 1)
			$initialStateFilter = 'available';
		elseif($houses_owner === 2)
			$initialStateFilter = 'rented';

		$initialSortField = 'name';
		$initialSortDir = 'asc';
		if($houses_order === 1)
		{
			$initialSortField = 'size';
			$initialSortDir = 'desc';
		}
		elseif($houses_order === 2)
		{
			$initialSortField = 'rent';
			$initialSortDir = 'desc';
		}

		$main_content .= '
		<style>
			.houses-summary { display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 10px; }
			.houses-stat { flex: 1 1 110px; background: '.$light.'; border: 1px solid #8a7352; padding: 6px 10px; text-align: center; border-radius: 3px; cursor: pointer; transition: background 0.15s; }
			.houses-stat:hover { background: #e8d8b8; }
			.houses-stat-num { font-size: 16px; font-weight: bold; color: #5A2800; display: block; }
			.houses-stat-label { font-size: 11px; color: #5A2800; }
			.houses-filters { background: '.$dark.'; border: 1px solid #8a7352; padding: 8px; margin-bottom: 10px; }
			.houses-filter-grid { display: flex; flex-wrap: wrap; gap: 8px; align-items: flex-end; }
			.houses-filter-item { display: flex; flex-direction: column; gap: 2px; flex: 1 1 140px; }
			.houses-filter-item label { font-size: 11px; font-weight: bold; color: #5A2800; }
			.houses-filter-item input, .houses-filter-item select { padding: 4px 6px; border: 1px solid #8a7352; background: #fff; font-size: 12px; width: 100%; box-sizing: border-box; }
			.houses-btn-reset { padding: 5px 10px; background: '.$vdark.'; color: #fff; border: 1px solid #3a230a; cursor: pointer; font-size: 11px; font-weight: bold; border-radius: 2px; }
			.houses-btn-reset:hover { opacity: 0.9; }
			.houses-table th, .houses-table td { padding: 5px 6px; font-size: 12px; }
			.houses-sortable { cursor: pointer; user-select: none; white-space: nowrap; }
			.houses-sortable:hover { text-decoration: underline; }
			.house-badge { display: inline-block; padding: 2px 6px; border-radius: 3px; font-size: 11px; font-weight: bold; }
			.house-badge-free { background: #dff0d8; color: #2b542c; border: 1px solid #b2dba1; }
			.house-badge-auction { background: #fcf8e3; color: #8a6d3b; border: 1px solid #f5e79e; }
			.house-badge-rented { background: #f2dede; color: #843534; border: 1px solid #ebccd1; }
			.houses-pagination { display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 8px; margin-top: 8px; padding: 6px; background: '.$dark.'; border: 1px solid #8a7352; font-size: 12px; }
			.houses-page-btns button { padding: 3px 8px; margin: 0 2px; background: '.$light.'; border: 1px solid #8a7352; cursor: pointer; font-size: 11px; font-weight: bold; color: #5A2800; }
			.houses-page-btns button.active { background: '.$vdark.'; color: #fff; }
			.houses-page-btns button:disabled { opacity: 0.45; cursor: default; }
			.houses-action-btn { display: inline-block; padding: 3px 8px; background: #006600; color: #fff !important; text-decoration: none; border-radius: 2px; font-size: 11px; font-weight: bold; }
			.houses-action-btn:hover { background: #004d00; }
			.houses-view-btn { display: inline-block; padding: 3px 8px; background: '.$vdark.'; color: #fff !important; text-decoration: none; border-radius: 2px; font-size: 11px; font-weight: bold; }
			.houses-view-btn:hover { opacity: 0.85; }
		</style>

		<p style="margin-top:0;">Here you can browse, search and bid on all houses, flats and guildhalls on <b>'.htmlspecialchars($config['server']['serverName']).'</b>. Use the filters below or click any column header to sort.</p>

		<div style="background:'.$light.'; border:1px solid #8a7352; padding:8px 10px; margin-bottom:10px; border-radius:3px; font-size:12px;">
			<b style="color:#5A2800;">Comandos de House no Jogo:</b>
			<code>!house</code> (info e validade) &bull;
			<code>!buyhouse</code> (usa mochila + banco) &bull;
			<code>!sellhouse &lt;nome&gt;</code> &bull;
			<code>!leavehouse</code><br>
			<b>Gerenciamento:</b>
			<code>aleta sio</code> / <code>!aletasio</code> (convidados) &bull;
			<code>aleta som</code> / <code>!aletasom</code> (sub-donos) &bull;
			<code>aleta grav</code> / <code>!aletagrav</code> (porta à frente) &bull;
			<code>alana sio [nome]</code> / <code>!alanasio</code> (expulsar/sair)
		</div>

		<div class="houses-summary">
			<div class="houses-stat" data-quick-state="all" title="Show all houses">
				<span class="houses-stat-num">'.$totalCount.'</span>
				<span class="houses-stat-label">Total Houses</span>
			</div>
			<div class="houses-stat" data-quick-state="free" title="Show houses with no bids yet">
				<span class="houses-stat-num" style="color:#2b542c;">'.$freeCount.'</span>
				<span class="houses-stat-label">Available (No Bid)</span>
			</div>
			<div class="houses-stat" data-quick-state="auction" title="Show houses currently in auction">
				<span class="houses-stat-num" style="color:#8a6d3b;">'.$auctionCount.'</span>
				<span class="houses-stat-label">Active Auctions</span>
			</div>
			<div class="houses-stat" data-quick-state="rented" title="Show rented houses">
				<span class="houses-stat-num" style="color:#843534;">'.$rentedCount.'</span>
				<span class="houses-stat-label">Rented</span>
			</div>
		</div>

		<div class="houses-filters">
			<div class="houses-filter-grid">
				<div class="houses-filter-item" style="flex: 1.5 1 180px;">
					<label for="houseSearchInput">Search (House or Player)</label>
					<input type="text" id="houseSearchInput" value="'.htmlspecialchars($houses_search).'" placeholder="Type house or player name..." />
				</div>
				<div class="houses-filter-item">
					<label for="houseTownSelect">Town</label>
					<select id="houseTownSelect">
						<option value="0">All Towns ('.$totalCount.')</option>';
						foreach($townOptions as $tid => $label)
						{
							$sel = ($houses_town === (int)$tid) ? ' selected="selected"' : '';
							$main_content .= '<option value="'.(int)$tid.'"'.$sel.'>'.htmlspecialchars($label).'</option>';
						}
		$main_content .= '
					</select>
				</div>
				<div class="houses-filter-item">
					<label for="houseStateSelect">Status</label>
					<select id="houseStateSelect">
						<option value="all"'.($initialStateFilter === 'all' ? ' selected="selected"' : '').'>All States</option>
						<option value="available"'.($initialStateFilter === 'available' ? ' selected="selected"' : '').'>Available (Free + Auction)</option>
						<option value="free">Free (No Bid Yet)</option>
						<option value="auction">Active Auctions</option>
						<option value="rented"'.($initialStateFilter === 'rented' ? ' selected="selected"' : '').'>Rented</option>
					</select>
				</div>
				<div class="houses-filter-item" style="flex: 0.7 1 95px;">
					<label for="houseBedsSelect">Min Beds</label>
					<select id="houseBedsSelect">
						<option value="0">Any</option>
						<option value="1">1+ bed</option>
						<option value="2">2+ beds</option>
						<option value="3">3+ beds</option>
						<option value="5">5+ beds</option>
					</select>
				</div>
				<div class="houses-filter-item" style="flex: 0.6 1 80px;">
					<label for="housePerPageSelect">Show</label>
					<select id="housePerPageSelect">
						<option value="25" selected="selected">25</option>
						<option value="50">50</option>
						<option value="100">100</option>
						<option value="0">All</option>
					</select>
				</div>
				<div class="houses-filter-item" style="flex: 0 0 auto;">
					<button type="button" id="houseResetBtn" class="houses-btn-reset">Reset</button>
				</div>
			</div>
		</div>

		<table border="0" cellspacing="1" cellpadding="4" width="100%" class="houses-table" id="housesListTable">
			<thead>
				<tr bgcolor="'.$vdark.'" class="white">
					<td class="houses-sortable" data-sort="name" style="color:white;"><b>Name</b> <span class="sort-ind"></span></td>
					<td class="houses-sortable" data-sort="town" style="color:white;"><b>Town</b> <span class="sort-ind"></span></td>
					<td class="houses-sortable" data-sort="size" width="10%" style="color:white;"><b>Size</b> <span class="sort-ind"></span></td>
					<td class="houses-sortable" data-sort="beds" width="9%" style="color:white;"><b>Beds</b> <span class="sort-ind"></span></td>
					<td class="houses-sortable" data-sort="rent" width="13%" style="color:white;"><b>Rent</b> <span class="sort-ind"></span></td>
					<td class="houses-sortable" data-sort="state" width="25%" style="color:white;"><b>Status</b> <span class="sort-ind"></span></td>
					<td width="13%" style="color:white;" align="center"><b>Actions</b></td>
				</tr>
			</thead>
			<tbody id="housesTableBody">
				<tr bgcolor="'.$light.'"><td colspan="7" align="center">Loading houses...</td></tr>
			</tbody>
		</table>

		<div class="houses-pagination" id="housesPaginationBar">
			<div id="housesResultInfo"></div>
			<div class="houses-page-btns" id="housesPageButtons"></div>
		</div>

		<noscript>
			<div style="margin-top:10px;padding:8px;background:#fcf8e3;border:1px solid #f5e79e;">
				JavaScript is required for interactive filtering. Please enable JavaScript to use the dynamic house browser.
			</div>
		</noscript>

		<script type="text/javascript">
		(function() {
			var HOUSES_DATA = '.json_encode($housesData, JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT | JSON_HEX_AMP).';
			var SERVER_TIME = '.(int)$now.';
			var PAGE_LOAD_MS = Date.now();
			var LIGHT_BG = '.json_encode($light).';
			var DARK_BG = '.json_encode($dark).';

			var state = {
				search: '.json_encode($houses_search).',
				town: '.(int)$houses_town.',
				status: '.json_encode($initialStateFilter).',
				minBeds: 0,
				perPage: 25,
				page: 1,
				sortField: '.json_encode($initialSortField).',
				sortDir: '.json_encode($initialSortDir).'
			};

			var elSearch  = document.getElementById("houseSearchInput");
			var elTown    = document.getElementById("houseTownSelect");
			var elStatus  = document.getElementById("houseStateSelect");
			var elBeds    = document.getElementById("houseBedsSelect");
			var elPerPage = document.getElementById("housePerPageSelect");
			var elReset   = document.getElementById("houseResetBtn");
			var elBody    = document.getElementById("housesTableBody");
			var elInfo    = document.getElementById("housesResultInfo");
			var elPages   = document.getElementById("housesPageButtons");

			function escHtml(str) {
				return String(str)
					.replace(/&/g, "&amp;")
					.replace(/</g, "&lt;")
					.replace(/>/g, "&gt;")
					.replace(/"/g, "&quot;")
					.replace(/\'/g, "&#039;");
			}

			function formatNumber(n) {
				return Number(n).toLocaleString("en-US");
			}

			function getCurrentUnix() {
				return SERVER_TIME + Math.floor((Date.now() - PAGE_LOAD_MS) / 1000);
			}

			function timeLeftStr(endTs) {
				var left = endTs - getCurrentUnix();
				if (left <= 0) return "auction finished";
				if (left >= 86400) {
					var d = Math.floor(left / 86400);
					return d + (d === 1 ? " day left" : " days left");
				}
				if (left >= 3600) {
					var h = Math.floor(left / 3600);
					return h + (h === 1 ? " hour left" : " hours left");
				}
				if (left >= 60) {
					var m = Math.floor(left / 60);
					return m + (m === 1 ? " minute left" : " minutes left");
				}
				return left + (left === 1 ? " second left" : " seconds left");
			}

			function buildFilterQuery() {
				var ownerParam = 0;
				if (state.status === "available" || state.status === "free" || state.status === "auction") ownerParam = 1;
				else if (state.status === "rented") ownerParam = 2;
				var orderParam = 0;
				if (state.sortField === "size") orderParam = 1;
				else if (state.sortField === "rent") orderParam = 2;
				return "town=" + state.town + "&owner=" + ownerParam + "&order=" + orderParam;
			}

			function getFilteredSorted() {
				var q = state.search.toLowerCase().trim();
				var filtered = HOUSES_DATA.filter(function(h) {
					if (state.town > 0 && h.town_id !== state.town) return false;
					if (state.minBeds > 0 && h.beds < state.minBeds) return false;
					if (state.status === "free" && h.state !== "free") return false;
					if (state.status === "auction" && h.state !== "auction") return false;
					if (state.status === "available" && h.state === "rented") return false;
					if (state.status === "rented" && h.state !== "rented") return false;
					if (q !== "") {
						var hay = (h.name + " " + h.town + " " + h.owner_name + " " + h.bidder_name).toLowerCase();
						if (hay.indexOf(q) === -1) return false;
					}
					return true;
				});

				var dir = state.sortDir === "asc" ? 1 : -1;
				var field = state.sortField;
				filtered.sort(function(a, b) {
					var va = a[field], vb = b[field];
					if (typeof va === "string") {
						return va.localeCompare(vb) * dir;
					}
					if (va < vb) return -1 * dir;
					if (va > vb) return 1 * dir;
					return a.name.localeCompare(b.name);
				});

				return filtered;
			}

			function updateSortIndicators() {
				var headers = document.querySelectorAll("#housesListTable .houses-sortable");
				for (var i = 0; i < headers.length; i++) {
					var th = headers[i];
					var ind = th.querySelector(".sort-ind");
					if (th.getAttribute("data-sort") === state.sortField) {
						ind.textContent = state.sortDir === "asc" ? "▲" : "▼";
					} else {
						ind.textContent = "";
					}
				}
			}

			function render() {
				updateSortIndicators();
				var list = getFilteredSorted();
				var total = list.length;
				var perPage = state.perPage;
				var totalPages = perPage > 0 ? Math.max(1, Math.ceil(total / perPage)) : 1;
				if (state.page > totalPages) state.page = totalPages;
				if (state.page < 1) state.page = 1;

				var startIdx = perPage > 0 ? (state.page - 1) * perPage : 0;
				var endIdx = perPage > 0 ? Math.min(total, startIdx + perPage) : total;
				var slice = list.slice(startIdx, endIdx);

				if (slice.length === 0) {
					elBody.innerHTML = "<tr bgcolor=\"" + LIGHT_BG + "\"><td colspan=\"7\" align=\"center\" style=\"padding:16px;\">No houses match your current filters.</td></tr>";
				} else {
					var filterQs = buildFilterQuery();
					var nowUnix = getCurrentUnix();
					var html = "";
					for (var i = 0; i < slice.length; i++) {
						var h = slice[i];
						var bg = (i % 2 === 0) ? LIGHT_BG : DARK_BG;
						var statusHtml = "";
						var canBid = false;

						if (h.owner_id > 0) {
							var ownerLink = h.owner_name
								? "<a href=\"?subtopic=characters&name=" + encodeURIComponent(h.owner_name) + "\">" + escHtml(h.owner_name) + "</a>"
								: "Player #" + h.owner_id;
							statusHtml = "<span class=\"house-badge house-badge-rented\">Rented</span> by " + ownerLink;
						} else if (h.bidder_id > 0) {
							if (h.bid_end === 0 || h.bid_end > nowUnix) {
								canBid = true;
								statusHtml = "<span class=\"house-badge house-badge-auction\">Auction</span> " + formatNumber(h.last_bid) + " gp (" + timeLeftStr(h.bid_end) + ")";
							} else {
								statusHtml = "<span class=\"house-badge house-badge-auction\">Finished</span> " + formatNumber(h.last_bid) + " gp";
							}
						} else {
							canBid = true;
							statusHtml = "<span class=\"house-badge house-badge-free\">Available</span> (no bid yet)";
						}

						var actionsHtml = "<a class=\"houses-view-btn\" href=\"index.php?subtopic=houses&show=" + h.id + "&" + filterQs + "\">View</a>";
						if (canBid) {
							actionsHtml += " <a class=\"houses-action-btn\" href=\"index.php?subtopic=houses&action=bid&house=" + h.id + "\">Bid</a>";
						}

						html += "<tr bgcolor=\"" + bg + "\">" +
							"<td><b><a href=\"index.php?subtopic=houses&show=" + h.id + "&" + filterQs + "\">" + escHtml(h.name) + "</a></b></td>" +
							"<td>" + escHtml(h.town) + "</td>" +
							"<td>" + formatNumber(h.size) + " sqm</td>" +
							"<td>" + h.beds + "</td>" +
							"<td>" + formatNumber(h.rent) + " gp</td>" +
							"<td>" + statusHtml + "</td>" +
							"<td align=\"center\" style=\"white-space:nowrap;\">" + actionsHtml + "</td>" +
						"</tr>";
					}
					elBody.innerHTML = html;
				}

				if (total === 0) {
					elInfo.textContent = "Showing 0 houses";
				} else {
					elInfo.textContent = "Showing " + (startIdx + 1) + "-" + endIdx + " of " + total + " houses";
				}

				// Pagination buttons
				if (totalPages <= 1) {
					elPages.innerHTML = "";
				} else {
					var pHtml = "<button type=\"button\" data-page=\"" + (state.page - 1) + "\"" + (state.page <= 1 ? " disabled" : "") + ">&laquo; Prev</button>";
					var startP = Math.max(1, state.page - 2);
					var endP = Math.min(totalPages, state.page + 2);
					if (startP > 1) pHtml += "<button type=\"button\" data-page=\"1\">1</button>" + (startP > 2 ? " ... " : "");
					for (var p = startP; p <= endP; p++) {
						pHtml += "<button type=\"button\" data-page=\"" + p + "\" class=\"" + (p === state.page ? "active" : "") + "\">" + p + "</button>";
					}
					if (endP < totalPages) pHtml += (endP < totalPages - 1 ? " ... " : "") + "<button type=\"button\" data-page=\"" + totalPages + "\">" + totalPages + "</button>";
					pHtml += "<button type=\"button\" data-page=\"" + (state.page + 1) + "\"" + (state.page >= totalPages ? " disabled" : "") + ">Next &raquo;</button>";
					elPages.innerHTML = pHtml;
				}
			}

			elSearch.addEventListener("input", function() { state.search = this.value; state.page = 1; render(); });
			elTown.addEventListener("change", function() { state.town = parseInt(this.value, 10) || 0; state.page = 1; render(); });
			elStatus.addEventListener("change", function() { state.status = this.value; state.page = 1; render(); });
			elBeds.addEventListener("change", function() { state.minBeds = parseInt(this.value, 10) || 0; state.page = 1; render(); });
			elPerPage.addEventListener("change", function() { state.perPage = parseInt(this.value, 10); state.page = 1; render(); });

			elReset.addEventListener("click", function() {
				state.search = "";
				state.town = 0;
				state.status = "all";
				state.minBeds = 0;
				state.page = 1;
				state.sortField = "name";
				state.sortDir = "asc";
				elSearch.value = "";
				elTown.value = "0";
				elStatus.value = "all";
				elBeds.value = "0";
				render();
			});

			var statCards = document.querySelectorAll(".houses-stat[data-quick-state]");
			for (var i = 0; i < statCards.length; i++) {
				statCards[i].addEventListener("click", function() {
					var st = this.getAttribute("data-quick-state");
					state.status = st;
					elStatus.value = st;
					state.page = 1;
					render();
				});
			}

			var sortHeaders = document.querySelectorAll("#housesListTable .houses-sortable");
			for (var j = 0; j < sortHeaders.length; j++) {
				sortHeaders[j].addEventListener("click", function() {
					var field = this.getAttribute("data-sort");
					if (state.sortField === field) {
						state.sortDir = state.sortDir === "asc" ? "desc" : "asc";
					} else {
						state.sortField = field;
						state.sortDir = (field === "size" || field === "rent" || field === "beds") ? "desc" : "asc";
					}
					state.page = 1;
					render();
				});
			}

			elPages.addEventListener("click", function(e) {
				if (e.target && e.target.tagName === "BUTTON" && !e.target.disabled) {
					var p = parseInt(e.target.getAttribute("data-page"), 10);
					if (p >= 1) {
						state.page = p;
						render();
					}
				}
			});

			render();
		})();
		</script>';
	}
	##-- Show House --##
	else
	{
		$house = $SQL->query('
			SELECT h.*, p_owner.name AS owner_name, p_bidder.name AS bidder_name
			FROM houses h
			LEFT JOIN players p_owner ON h.owner = p_owner.id
			LEFT JOIN players p_bidder ON h.highest_bidder = p_bidder.id
			WHERE h.id = '.(int)$show_id.'
			LIMIT 1
		')->fetch(PDO::FETCH_ASSOC);

		$backUrl = 'index.php?subtopic=houses&town='.(int)$houses_town.'&owner='.(int)$houses_owner.'&order='.(int)$houses_order;

		if(!$house)
		{
			$main_content .= houseBoxMessage('House Not Found', 'The requested house does not exist.', $layout_name, true);
			$main_content .= '<br /><center><a href="'.$backUrl.'"><img src="'.$layout_name.'/images/buttons/sbutton_back.gif" border="0" alt="Back" /></a></center>';
		}
		else
		{
			$bedText = houseFormatBeds($house['beds']);
			$townName = houseGetTownName((int)$house['town_id'], $towns_list);
			$doorsHtml = (isset($house['doors']) && (int)$house['doors'] > 0) ? ('<b>'.((int)$house['doors'] + 1).' doors</b> and ') : '';

			$paid = '';
			if((int)$house['owner'] > 0)
			{
				$ownerDisplay = !empty($house['owner_name'])
					? '<a href="?subtopic=characters&name='.urlencode($house['owner_name']).'">'.htmlspecialchars($house['owner_name']).'</a>'
					: 'Player #'.(int)$house['owner'];
				if((int)$house['paid'] > 0)
					$paid = ' and paid until <b>'.date("M j Y, H:i:s", (int)$house['paid']).' CET</b>';
				$ownerText = 'This house is currently rented by '.$ownerDisplay.$paid.'.';
			}
			else
			{
				if((int)$house['highest_bidder'] > 0)
				{
					$bidderDisplay = !empty($house['bidder_name'])
						? '<a href="?subtopic=characters&name='.urlencode($house['bidder_name']).'">'.htmlspecialchars($house['bidder_name']).'</a>'
						: 'Player #'.(int)$house['highest_bidder'];

					if((int)$house['bid_end'] === 0 || (int)$house['bid_end'] > time())
					{
						$endText = ((int)$house['bid_end'] > 0)
							? ' Auction will end at <b>'.date("M j Y, H:i:s", (int)$house['bid_end']).'</b> ('.houseTimeToEndString((int)$house['bid_end']).').'
							: '';
						$ownerText = 'This house is currently being auctioned. The highest bid so far is <b>'.number_format((int)$house['last_bid']).' gold</b> by '.$bidderDisplay.'.'.$endText;
					}
					else
					{
						$ownerText = 'This house auction is finished. '.$bidderDisplay.' won this auction with a bid of <b>'.number_format((int)$house['last_bid']).' gold</b> on '.date("M j Y, H:i:s", (int)$house['bid_end']).'.';
					}
				}
				else
				{
					$ownerText = 'This house is currently being auctioned. No bid has been submitted so far.';
				}
			}

			$backUrl = 'index.php?subtopic=houses&town='.(int)($houses_town > 0 ? $houses_town : $house['town_id']).'&owner='.(int)$houses_owner.'&order='.(int)$houses_order;

			$main_content .= '
			<table border="0" cellspacing="1" cellpadding="4" width="100%" bgcolor="'.$dark.'" style="border:1px solid #8a7352;">
				<tr bgcolor="'.$vdark.'">
					<td colspan="2" style="color:white;"><b>'.htmlspecialchars($house['name']).'</b> ('.htmlspecialchars($townName).')</td>
				</tr>
				<tr>
					<td width="160" valign="top" align="center" bgcolor="'.$light.'" style="padding:10px;">
						<img src="images/house/house.jpg" alt="house image" style="border:1px solid #8a7352; max-width:140px;" />
					</td>
					<td valign="top" bgcolor="'.$light.'" style="padding:10px; line-height:1.6;">
						This house has '.$doorsHtml.'<b>'.$bedText.'</b> and is located in <b>'.htmlspecialchars($townName).'</b>.<br />
						Size: <b>'.number_format((int)$house['size']).' square meters</b><br />
						Monthly rent: <b>'.number_format((int)$house['rent']).' gold</b> (debited from bank account on <b>'.htmlspecialchars($config['server']['serverName']).'</b>)<br /><br />
						'.$ownerText;

			if(Visitor::isLogged())
			{
				$houseBidded = $SQL->query('SELECT `houses`.`id` house_id, `players`.`id` bidder_id FROM `houses`, `players` WHERE `players`.`id` = `houses`.`highest_bidder` AND `players`.`account_id` = ' . (int)Visitor::getAccount()->getID())->fetch(PDO::FETCH_ASSOC);
				if($houseBidded && (int)$houseBidded['house_id'] === (int)$house['id'])
				{
					$main_content .= '<div style="margin-top:10px;padding:8px;background:#dff0d8;border:1px solid #b2dba1;color:#2b542c;">
						<b>YOUR MAXIMUM OFFER IS HIGHEST ON THIS AUCTION: '.number_format((int)$house['bid']).' GOLD COINS.</b>
					</div>';
				}
			}

			$main_content .= '
					</td>
				</tr>
			</table><br />';

			$canBid = ((int)$house['owner'] === 0 && ((int)$house['bid_end'] > time() || (int)$house['bid_end'] === 0));
			$main_content .= '<table border="0" cellspacing="0" cellpadding="0" width="100%"><tr>';
			if($canBid)
				$main_content .= '<td align="center"><a href="index.php?subtopic=houses&action=bid&house='.(int)$house['id'].'"><img src="'.$layout_name.'/images/buttons/sbutton_bid.gif" border="0" alt="Bid" /></a></td>';
			$main_content .= '<td align="center"><a href="'.$backUrl.'"><img src="'.$layout_name.'/images/buttons/sbutton_back.gif" border="0" alt="Back" /></a></td>';
			$main_content .= '</tr></table>';
		}
	}
}
elseif($action == 'bid')
{
	if(Visitor::isLogged())
	{
		$accountId = (int)Visitor::getAccount()->getID();
		$houseOwned = $SQL->query('SELECT `houses`.`id` house_id, `players`.`id` owner_id FROM `houses`, `players` WHERE `players`.`id` = `houses`.`owner` AND `players`.`account_id` = ' . $accountId . ' LIMIT 1')->fetch(PDO::FETCH_ASSOC);
		if($houseOwned === false)
		{
			if(isset($_REQUEST['house']))
			{
				$house = new House((int)$_REQUEST['house']);
				if($house->isLoaded())
				{
					if((int)$house->getOwner() === 0)
					{
						if((int)$house->getBidEnd() === 0 || (int)$house->getBidEnd() > time())
						{
							$houseBidded = $SQL->query('SELECT `houses`.`id` house_id, `players`.`id` bidder_id FROM `houses`, `players` WHERE `players`.`id` = `houses`.`highest_bidder` AND `players`.`account_id` = ' . $accountId)->fetch(PDO::FETCH_ASSOC);
							$isSameAuction = ($houseBidded !== false && (int)$houseBidded['house_id'] === (int)$house->getID());

							if($houseBidded === false || $isSameAuction)
							{
								$bidded = false;
								if(isset($_REQUEST['do_bid']))
								{
									if(isset($_REQUEST['bid']) && isset($_REQUEST['bidder']))
									{
										$bidder = new Player((int)$_REQUEST['bidder']);
										$bid = (int)$_REQUEST['bid'];
										if($bidder->isLoaded() && (int)$bidder->getAccountID() === $accountId)
										{
											if($bid <= 0)
											{
												$main_content .= houseBoxMessage('Invalid Bid', 'Your offer must be greater than 0 gold coins.', $layout_name, true) . '<br />';
											}
											elseif((int)$bidder->getBalance() >= $bid)
											{
												if($bid > (int)$house->getBid() || $isSameAuction)
												{
													if($houseBidded === false)
													{
														$house->setLastBid((int)$house->getBid() + 1);
													}
													if($bid >= (int)$house->getLastBid())
													{
														$house->setBid($bid);
													}
													$house->setHighestBidder($bidder->getID());
													if((int)$house->getBidEnd() === 0)
													{
														$auctionEnd = time() + $auctionDaysDefault * 86400;
														if(isset($config['server']['serverSaveEnabled']) && $config['server']['serverSaveEnabled'] == 'yes')
														{
															$serverSaveHour = (int)$config['server']['serverSaveHour'];
															if($serverSaveHour >= 0 && $serverSaveHour <= 24)
															{
																$timeNow = time();
																$timeInfo = localtime($timeNow, true);
																if($serverSaveHour == 0)
																	$serverSaveHour = 23;
																else
																	$serverSaveHour--;

																$timeInfo['tm_hour'] = $serverSaveHour;
																$timeInfo['tm_min'] = 55;
																$timeInfo['tm_sec'] = 0;
																$difference = mktime($timeInfo['tm_hour'], $timeInfo['tm_min'], $timeInfo['tm_sec'], (int)$timeInfo['tm_mon'] + 1, $timeInfo['tm_mday'], (int)$timeInfo['tm_year'] + 1900) - $timeNow;
																if($difference < 0)
																	$difference += 86400;
																$auctionEnd = time() + $difference + ($auctionDaysDefault - 1) * 86400;
															}
														}
														$house->setBidEnd($auctionEnd);
													}
													$house->save();
													$msg = 'Your offer is now the highest on this auction. Current price is <b>'.number_format((int)$house->getLastBid()).' gold</b>, your maximum offer is <b>'.number_format((int)$house->getBid()).' gold</b>. Character <b>'.htmlspecialchars($bidder->getName()).'</b> will receive the house if you win.';
													$main_content .= houseBoxMessage('Bid Placed', $msg, $layout_name, false) . '<br />';
													$main_content .= '<center><a href="index.php?subtopic=houses&show='.(int)$house->getID().'"><img src="'.$layout_name.'/images/buttons/sbutton_back.gif" border="0" alt="Back" /></a></center>';
													$bidded = true;
												}
												else
												{
													if($bid >= (int)$house->getLastBid())
													{
														$house->setLastBid($bid);
														$house->save();
													}
													$msg = 'Your offer of <b>'.number_format($bid).' gold</b> is lower than another player\'s maximum bid. Current bid is now <b>'.number_format((int)$house->getLastBid()).' gold</b>.';
													$main_content .= houseBoxMessage('Outbid', $msg, $layout_name, true) . '<br />';
												}
											}
											else
											{
												$msg = 'Character <b>'.htmlspecialchars($bidder->getName()).'</b> only has <b>'.number_format((int)$bidder->getBalance()).' gold</b> in the bank. Please deposit more gold and re-login in game to update your bank balance.';
												$main_content .= houseBoxMessage('Insufficient Bank Balance', $msg, $layout_name, true) . '<br />';
											}
										}
										else
											$main_content .= houseBoxMessage('Error', 'Selected player is not on your account.', $layout_name, true) . '<br />';
									}
									else
										$main_content .= houseBoxMessage('Error', 'Missing bid parameters.', $layout_name, true) . '<br />';
								}

								if(!$bidded)
								{
									$minBid = $isSameAuction ? (int)$house->getLastBid() : ((int)$house->getLastBid() + 1);
									$defaultOffer = $isSameAuction ? (int)$house->getBid() : $minBid;
									$townName = houseGetTownName((int)$house->getTown(), $towns_list);
									$endInfo = ((int)$house->getBidEnd() > 0)
										? date("M j Y, H:i:s", (int)$house->getBidEnd()) . ' (' . houseTimeToEndString((int)$house->getBidEnd()) . ')'
										: $auctionDaysDefault . ' days after first bid';

									$main_content .= '<form action="index.php" method="post" id="houseBidForm">
									<input type="hidden" name="subtopic" value="houses" />
									<input type="hidden" name="action" value="bid" />
									<input type="hidden" name="house" value="'.(int)$house->getID().'" />
									<input type="hidden" name="do_bid" value="1" />
									<table border="0" cellspacing="1" cellpadding="4" width="100%">
										<tr bgcolor="'.$vdark.'" class="white">
											<td colspan="2" style="color:white;"><b>Bid on '.htmlspecialchars($house->getName()).' ('.htmlspecialchars($townName).')</b></td>
										</tr>
										<tr bgcolor="'.$light.'">
											<td width="200"><b>House Info:</b></td>
											<td>'.number_format((int)$house->getSize()).' sqm, '.houseFormatBeds($house->getBeds()).', Rent: <b>'.number_format((int)$house->getRent()).' gold/month</b></td>
										</tr>
										<tr bgcolor="'.$dark.'">
											<td><b>Character:</b></td>
											<td><select name="bidder" id="bidderSelect">';
											foreach(Visitor::getAccount()->getPlayers() as $accountPlayer)
											{
												$sel = ((int)$accountPlayer->getID() === (int)$house->getHighestBidder()) ? ' selected="selected"' : '';
												$bal = (int)$accountPlayer->getBalance();
												$main_content .= '<option value="'.(int)$accountPlayer->getID().'" data-balance="'.$bal.'"'.$sel.'>'.htmlspecialchars($accountPlayer->getName()).' (Bank: '.number_format($bal).' gp)</option>';
											}
									$main_content .= '</select>
											<div id="bidBalanceHint" style="font-size:11px;margin-top:3px;"></div>
											</td>
										</tr>
										<tr bgcolor="'.$light.'">
											<td><b>Current bid:</b></td>
											<td><b>'.number_format((int)$house->getLastBid()).' gold</b> &bull; Ends: '.$endInfo.'</td>
										</tr>
										<tr bgcolor="'.$dark.'">
											<td><b>Your maximum offer:</b></td>
											<td>
												<input type="number" min="'.max(1, $minBid).'" step="1" style="width:130px;padding:3px;" name="bid" id="bidAmountInput" value="'.$defaultOffer.'" /> gold coins
												<span style="margin-left:8px;">
													<button type="button" class="bid-quick-btn" data-set="'.$minBid.'">Min ('.number_format($minBid).')</button>
													<button type="button" class="bid-quick-btn" data-add="1000">+1k</button>
													<button type="button" class="bid-quick-btn" data-add="10000">+10k</button>
												</span>
											</td>
										</tr>
										<tr bgcolor="'.$light.'">
											<td></td>
											<td>
												<input type="image" name="Submit" alt="Submit Bid" src="'.$layout_name.'/images/buttons/sbutton_bid.gif" border="0" width="120" height="18" />
												&nbsp;&nbsp;
												<a href="index.php?subtopic=houses&show='.(int)$house->getID().'"><img src="'.$layout_name.'/images/buttons/sbutton_back.gif" border="0" alt="Back" /></a>
											</td>
										</tr>
									</table>
									</form>
									<br />
									<div style="font-size:11px;line-height:1.5;">
										If your offer is already highest, you can submit again to adjust your maximum offer (not lower than current bid) or change which character on your account receives the house.
									</div>
									<script type="text/javascript">
									(function() {
										var sel = document.getElementById("bidderSelect");
										var inp = document.getElementById("bidAmountInput");
										var hint = document.getElementById("bidBalanceHint");
										function updateHint() {
											if (!sel || !inp || !hint) return;
											var opt = sel.options[sel.selectedIndex];
											var bal = parseInt(opt.getAttribute("data-balance") || "0", 10);
											var bid = parseInt(inp.value || "0", 10);
											if (bal < bid) {
												hint.style.color = "#b30000";
												hint.textContent = "Warning: Selected character bank balance (" + bal.toLocaleString("en-US") + " gp) is lower than your offer.";
											} else {
												hint.style.color = "#2b542c";
												hint.textContent = "Available bank balance: " + bal.toLocaleString("en-US") + " gp";
											}
										}
										if (sel) sel.addEventListener("change", updateHint);
										if (inp) inp.addEventListener("input", updateHint);
										var btns = document.querySelectorAll(".bid-quick-btn");
										for (var i = 0; i < btns.length; i++) {
											btns[i].addEventListener("click", function() {
												if (this.hasAttribute("data-set")) {
													inp.value = this.getAttribute("data-set");
												} else if (this.hasAttribute("data-add")) {
													inp.value = (parseInt(inp.value || "0", 10) + parseInt(this.getAttribute("data-add"), 10));
												}
												updateHint();
											});
										}
										updateHint();
									})();
									</script>';
								}
							}
							else
								$main_content .= houseBoxMessage('Already Bidding', 'You are already bidding on another house auction.', $layout_name, true);
						}
						else
							$main_content .= houseBoxMessage('Auction Finished', 'This auction is already finished.', $layout_name, true);
					}
					else
						$main_content .= houseBoxMessage('Not On Auction', 'This house is not on auction.', $layout_name, true);
				}
				else
					$main_content .= houseBoxMessage('Not Found', 'This house does not exist.', $layout_name, true);
			}
			else
				$main_content .= houseBoxMessage('Error', 'Please choose a house first.', $layout_name, true);
		}
		else
			$main_content .= houseBoxMessage('Error', 'You already own one house. You can\'t buy more.', $layout_name, true);
	}
	else
		$main_content .= 'Please enter your account name and your password.<br/><a href="?subtopic=createaccount">Create an account</a> if you do not have one yet.<br/><br/><form action="?subtopic=accountmanagement" method="post"><div class="TableContainer"><table class="Table1" cellpadding="0" cellspacing="0"><div class="CaptionContainer"><div class="CaptionInnerContainer"><span class="CaptionEdgeLeftTop" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);"></span><span class="CaptionEdgeRightTop" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);"></span><span class="CaptionBorderTop" style="background-image:url('.$layout_name.'/images/content/table-headline-border.gif);"></span><span class="CaptionVerticalLeft" style="background-image:url('.$layout_name.'/images/content/box-frame-vertical.gif);"></span><div class="Text">Account Login</div><span class="CaptionVerticalRight" style="background-image:url('.$layout_name.'/images/content/box-frame-vertical.gif);"></span><span class="CaptionBorderBottom" style="background-image:url('.$layout_name.'/images/content/table-headline-border.gif);"></span><span class="CaptionEdgeLeftBottom" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);"></span><span class="CaptionEdgeRightBottom" style="background-image:url('.$layout_name.'/images/content/box-frame-edge.gif);"></span></div></div><tr><td><div class="InnerTableContainer"><table style="width:100%;"><tr><td class="LabelV"><span>Account Name:</span></td><td style="width:100%;"><input type="password" name="account_login" size="10" maxlength="10"></td></tr><tr><td class="LabelV"><span>Password:</span></td><td><input type="password" name="password_login" size="30" maxlength="29"></td></tr></table></div></td></tr></table></div><br/><table width="100%"><tr align="center"><td><table border="0" cellspacing="0" cellpadding="0"><tr><td style="border:0px;"><div class="BigButton" style="background-image:url('.$layout_name.'/images/buttons/sbutton.gif)"><div onMouseOver="MouseOverBigButton(this);" onMouseOut="MouseOutBigButton(this);"><div class="BigButtonOver" style="background-image:url('.$layout_name.'/images/buttons/sbutton_over.gif);"></div><input class="ButtonText" type="image" name="Submit" alt="Submit" src="'.$layout_name.'/images/buttons/_sbutton_submit.gif"></div></div></td></tr></form></table></td><td><table border="0" cellspacing="0" cellpadding="0"><form action="?subtopic=lostaccount" method="post"><tr><td style="border:0px;"><div class="BigButton" style="background-image:url('.$layout_name.'/images/buttons/sbutton.gif)"><div onMouseOver="MouseOverBigButton(this);" onMouseOut="MouseOutBigButton(this);"><div class="BigButtonOver" style="background-image:url('.$layout_name.'/images/buttons/sbutton_over.gif);"></div><input class="ButtonText" type="image" name="Account lost?" alt="Account lost?" src="'.$layout_name.'/images/buttons/_sbutton_accountlost.gif"></div></div></td></tr></form></table></td></tr></table>';
}
